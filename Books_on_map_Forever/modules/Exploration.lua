-- Books on map (Forever): exploration companion. The areas of each zone not discovered yet (Data\Exploration.lua),
-- as pins on the zone map, a guide window through them (arrow, distance; Shortest Path or TomTom can take the list too),
-- a card for each discovery, and a side
-- tab with every zone's progress.
local _, ns = ...
local L = ns.L
local S = ns.Skin
local DATA = ns.EXPLORATION
for mapID, list in pairs(DATA) do
  for i, e in ipairs(list) do e.mapID, e.i = mapID, i end
end

local ICON = "Interface\\Icons\\INV_Misc_Spyglass_03"
local EK, KALIMDOR = 1415, 1414
local FLOOD = 3 -- more discoveries than this in one update: the exploration data arrived late, no cards

local api = C_MapExplorationInfo
local state = {}   -- [mapID] = { [i] = true (discovered), n = discovered count }
local scanned = false

-- Data ---------------------------------------------------------------------

-- area name in the client's language ("A / B" for an area that covers two)
local function entryName(e)
  if e.name then return e.name end
  local names = {}
  for i = 7, #e do
    local n = C_Map.GetAreaInfo and C_Map.GetAreaInfo(e[i])
    if n and n ~= "" and not tContains(names, n) then names[#names + 1] = n end
  end
  e.name = #names > 0 and table.concat(names, " / ") or UNKNOWN
  return e.name
end

local mapNames = {}
local function mapName(mapID)
  local n = mapNames[mapID]
  if not n then
    local info = C_Map.GetMapInfo(mapID)
    n = info and info.name or tostring(mapID)
    mapNames[mapID] = n
  end
  return n
end

-- the location of an area, in the book locations' format (waypoints, map)
local function entryLoc(mapID, e)
  if not e.loc then e.loc = { mapID, e[5], e[6], mapName(mapID) } end
  return e.loc
end

-- true when the character was seen discovering the area or standing in it (ns.db.discovered, by areaID),
-- or when the game knows its areaIDs at that place
local function areaFound(mapID, e)
  local seen = ns.db.discovered
  if seen then
    for i = 7, #e do
      if seen[e[i]] then return true end
    end
  end
  if not (api.GetExploredAreaIDsAtPosition and CreateVector2D) then return false end
  local ids = api.GetExploredAreaIDsAtPosition(mapID, CreateVector2D(e[5] / 100, e[6] / 100))
  if type(ids) ~= "table" then return false end
  for i = 7, #e do
    if tContains(ids, e[i]) then return true end
  end
  return false
end

local guideArea -- (Native guide, below)

-- the explored map art the game shows for a zone: { {w, h, x, y}, ... }
local function exploredTextures(mapID)
  local out = {}
  for _, t in ipairs(api.GetExploredMapTextures(mapID) or {}) do
    out[#out + 1] = { t.textureWidth or 0, t.textureHeight or 0, t.offsetX or 0, t.offsetY or 0 }
  end
  return out
end

local SLACK = 3 -- pixels of difference still taken as the same piece of map art

-- the explored art piece of an area: the same place, about the same size (or exactly the same place)
local function textureFound(e, textures)
  for _, t in ipairs(textures) do
    local dx, dy = math.abs(t[3] - e[3]), math.abs(t[4] - e[4])
    if (dx <= SLACK and dy <= SLACK and math.abs(t[1] - e[1]) <= 2 * SLACK and math.abs(t[2] - e[2]) <= 2 * SLACK)
      or (dx == 0 and dy == 0) then
      return true
    end
  end
  return false
end

-- discovered areas of a zone: its map art, else what the game and the character know of the area itself
local function scanZone(mapID)
  local textures = exploredTextures(mapID)
  local res = { n = 0 }
  for i, e in ipairs(DATA[mapID]) do
    if (e[1] > 0 and textureFound(e, textures)) or areaFound(mapID, e) then
      res[i] = true
      res.n = res.n + 1
    end
  end
  return res
end

function ns.ExploreZoneCount(mapID)
  local s, list = state[mapID], DATA[mapID]
  if not list then return 0, 0 end
  return s and s.n or 0, #list
end

-- every zone: discovered areas, areas, zones fully explored, zones
function ns.ExploreTotals()
  local done, total, zonesDone, zones = 0, 0, 0, 0
  for mapID, list in pairs(DATA) do
    local n = state[mapID] and state[mapID].n or 0
    done, total, zones = done + n, total + #list, zones + 1
    if n == #list then zonesDone = zonesDone + 1 end
  end
  return done, total, zonesDone, zones
end

-- the zone of a map (a city or a cave map climbs to its zone), or nil
local function zoneOf(mapID)
  local guard = 0
  while mapID and guard < 5 do
    if DATA[mapID] then return mapID end
    local info = C_Map.GetMapInfo(mapID)
    mapID, guard = info and info.parentMapID, guard + 1
  end
end

function ns.PlayerZone()
  return zoneOf(C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player"))
end

-- the areas of a zone not discovered yet: { {mapID, entry}, ... }
local function missing(mapID)
  local out, s = {}, state[mapID] or {}
  for i, e in ipairs(DATA[mapID] or {}) do
    if not s[i] then out[#out + 1] = e end
  end
  return out
end

-- Discoveries ----------------------------------------------------------------
-- last: the zone's last discovery of this scan (a zone completed by several at once gets one card)
local function notify(mapID, e, last)
  if ns.db.noExploreToasts then return end
  local n, total = ns.ExploreZoneCount(mapID)
  local open = function() ns.OpenTab("explore") end
  ns.ShowToast("nearby", ICON, L["Area discovered!"], entryName(e),
    L["%s: %d/%d areas"]:format(mapName(mapID), n, total), nil, open)
  if last and n == total then
    PlaySoundFile(ns.COMPLETION_SOUND, "Master")
    local _, _, zonesDone, zones = ns.ExploreTotals()
    ns.ShowToast("news", ICON, L["Zone fully explored!"], mapName(mapID),
      L["%d/%d zones fully explored"]:format(zonesDone, zones), nil, open)
  end
end

-- reads every zone again; new discoveries get their card (not the first scan, nor a late flood of them)
-- withCards: a discovery may have happened (not only the player walking into an area found long ago)
local function rescan(withCards)
  if not ns.db or not ns.ModuleOn("explore") then return end
  local found = {}
  for mapID in pairs(DATA) do
    local old, new = state[mapID], scanZone(mapID)
    if scanned and old then
      for i in ipairs(DATA[mapID]) do
        if new[i] and not old[i] then found[#found + 1] = { mapID, DATA[mapID][i] } end
      end
    end
    state[mapID] = new
  end
  local first = not scanned
  scanned = true
  if withCards and not first and #found > 0 and #found <= FLOOD then
    for i, f in ipairs(found) do
      notify(f[1], f[2], not found[i + 1] or found[i + 1][1] ~= f[1]) -- (found is grouped by zone)
    end
  end
  ns.RefreshExploreMap()
  ns.RefreshExplorePanel()
  if ns.RefreshExploreGuide then ns.RefreshExploreGuide() end
  if ns.RefreshBroker then ns.RefreshBroker() end
  if first and ns.ResumeExploreGuide then ns.ResumeExploreGuide() end
end

-- Waypoints and route ----------------------------------------------------------
-- nearest undiscovered area of a zone from the player (map coordinates, the map is 1.5 times wider than tall),
-- or the first one when the player isn't on that map
local ASPECT = 1.5
local function playerOn(mapID)
  local p = C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(mapID, "player")
  if p and (p.x > 0 or p.y > 0) then return p.x * 100, p.y * 100 end
end

local function dist(ax, ay, bx, by) return math.sqrt(((ax - bx) * ASPECT) ^ 2 + (ay - by) ^ 2) end

-- the undiscovered areas of a zone in walking order (nearest neighbor + 2-opt, from the player)
local function zoneRoute(mapID)
  local left = missing(mapID)
  local sx, sy = playerOn(mapID)
  local path = {}
  local cx, cy = sx, sy
  while #left > 0 do
    local best, bestD = 1, nil
    if cx then
      for i, e in ipairs(left) do
        local d = dist(cx, cy, e[5], e[6])
        if not bestD or d < bestD then best, bestD = i, d end
      end
    end
    local e = table.remove(left, best)
    path[#path + 1] = e
    cx, cy = e[5], e[6]
  end
  -- 2-opt (open path), the nearest area kept first
  local function at(i)
    if i == 0 then return sx and { [5] = sx, [6] = sy } or nil end
    return path[i]
  end
  local function c(a, b) return (a and b) and dist(a[5], a[6], b[5], b[6]) or 0 end
  local improved, guard = true, 0
  while improved and guard < 30 do
    improved, guard = false, guard + 1
    for i = 2, #path - 1 do
      for j = i + 1, #path do
        local a, b, cc, d = at(i - 1), path[i], path[j], path[j + 1]
        if c(a, cc) + c(b, d) < c(a, b) + c(cc, d) - 0.05 then
          for k = 0, math.floor((j - i) / 2) do path[i + k], path[j - k] = path[j - k], path[i + k] end
          improved = true
        end
      end
    end
  end
  return path
end

-- Native guide -----------------------------------------------------------------
-- a window like the book route's (next area, distance, arrow), no other addon needed. It follows the discoveries:
-- an area found leaves the list, the next one takes its place. Shortest Path or TomTom can still take the list.
local ARRIVED = 30 -- yards: close enough, the area's name shows "here"
local guide = { path = {} } -- mapID, path (entries in walking order), single (one area only)
local guideFrame

local function isFound(e)
  local s = state[e.mapID]
  return s and s[e.i] and true or false
end

-- world position of an area (yards), or false
local function areaWorld(e)
  if e.world == nil then
    local c, x, y = ns.WorldPos(e.mapID, e[5] / 100, e[6] / 100)
    e.world = c and { cont = c, x = x, y = y } or false
  end
  return e.world
end

-- the area the guide leads to now (the map draws its pin brighter)
local function guideTarget() return guideFrame and guideFrame:IsShown() and guide.path[1] end

local function sendGuideWaypoints()
  local route = {}
  for i, e in ipairs(guide.path) do route[i] = { book = { name = entryName(e) }, loc = entryLoc(e.mapID, e) } end
  ns.SendRouteWaypoints(route)
end

local function updateGuide()
  local f = guideFrame
  local e = guide.path[1]
  if not e then return end
  local w = areaWorld(e)
  local cont, px, py = ns.PlayerWorldPos()
  if w and cont and cont == w.cont then
    local dx, dy = w.x - px, w.y - py
    local d = math.sqrt(dx * dx + dy * dy)
    f.dist:SetText(d <= ARRIVED and L["here"] or L["%d yd"]:format(math.floor(d)))
    local facing = GetPlayerFacing and GetPlayerFacing()
    if facing and d > ARRIVED then
      f.arrow:SetRotation(math.atan2(dy, dx) - facing)
      f.arrow:Show()
    else
      f.arrow:Hide()
    end
  else
    f.dist:SetText(w and L["other continent"] or "")
    f.arrow:Hide()
  end
end

-- shows the guide's state: the next area, or the end (the window closes by itself a moment later)
function ns.RefreshExploreGuide()
  local f = guideFrame
  if not (f and f:IsShown()) or f.finished then return end
  local n = #guide.path
  for i = n, 1, -1 do
    if isFound(guide.path[i]) then table.remove(guide.path, i) end
  end
  local e = guide.path[1]
  if not e then
    f.finished = true
    f.name:SetText(guide.single and L["Area discovered!"] or L["Zone fully explored!"])
    f.where:SetText(mapName(guide.mapID))
    f.dist:SetText("")
    f.arrow:Hide()
    ns.db.exploreGuide = nil
    C_Timer.After(4, function() if f.finished then S.Close(f) end end)
  else
    local done, total = ns.ExploreZoneCount(guide.mapID)
    f.name:SetText((S.HEX .. "%d/%d|r  %s"):format(done + 1, total, entryName(e)))
    f.where:SetText(("%s  |cff808080(%.1f, %.1f)|r"):format(mapName(e.mapID), e[5], e[6]))
    f.waypoints:SetShown(ns.RouteWaypointProvider() ~= nil)
    f.waypoints:SetText(ns.RouteWaypointProvider() == "Shortest Path" and L["Guide"] or "TomTom")
    updateGuide()
  end
  if n ~= #guide.path then ns.RefreshExploreMap() end
end

local function createGuide()
  local f = CreateFrame("Frame", "BooksOnMapForeverExploreGuide", UIParent)
  f:SetSize(300, 96)
  f:SetFrameStrata("DIALOG") -- (above the addon's window, which starts it)
  f:SetToplevel(true)
  S.Shadow(f, 12, 0.5, S.C.halo)
  S.Rounded(f, 12)
  S.EdgeGlow(f, 48, 0.15)
  f:SetClampedToScreen(true)
  S.Draggable(f, f, function(self)
    local p, _, rp, x, y = self:GetPoint()
    ns.db.explorePos = { p, rp, x, y }
  end)
  local pos = ns.db.explorePos
  if pos then f:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4]) else f:SetPoint("TOP", 0, -230) end

  local strip = f:CreateTexture(nil, "ARTWORK")
  strip:SetPoint("TOPLEFT", 1, -12)
  strip:SetPoint("BOTTOMLEFT", 1, 12)
  strip:SetWidth(2)
  strip:SetColorTexture(S.Color(S.C.accent))
  strip:SetShown(not S.FOREVER)

  local icon = S.Icon(f, 34)
  icon:SetPoint("TOPLEFT", 14, -12)
  icon.tex:SetTexture(ICON)

  -- arrow with a soft halo that breathes
  f.halo = f:CreateTexture(nil, "BACKGROUND", nil, 2)
  f.halo:SetTexture(S.MEDIA .. "Glow")
  f.halo:SetBlendMode("ADD")
  f.halo:SetSize(58, 58)
  f.halo:SetVertexColor(S.C.glow[1], S.C.glow[2], S.C.glow[3], 0.5)
  f.arrow = f:CreateTexture(nil, "ARTWORK")
  f.arrow:SetTexture("Interface\\Minimap\\MinimapArrow")
  f.arrow:SetSize(30, 30)
  f.arrow:SetPoint("TOPRIGHT", -14, -8)
  f.halo:SetPoint("CENTER", f.arrow)

  f.name = S.Text(f, 13)
  f.name:SetPoint("TOPLEFT", icon, "TOPRIGHT", 9, -1)
  f.name:SetPoint("RIGHT", f.arrow, "LEFT", -4, 0)
  f.name:SetWordWrap(false)
  f.where = S.Text(f, 11, "muted")
  f.where:SetPoint("TOPLEFT", f.name, "BOTTOMLEFT", 0, -4)
  f.where:SetPoint("RIGHT", f.arrow, "LEFT", -4, 0)
  f.where:SetWordWrap(false)
  f.dist = S.Text(f, 11, "accent")
  f.dist:SetPoint("TOPRIGHT", f.arrow, "BOTTOMRIGHT", 0, -6)
  f.dist:SetJustifyH("RIGHT")

  local skip = S.Button(f, L["Skip"], 66, 20, function()
    if f.finished or not guide.path[1] then return end
    table.remove(guide.path, 1)
    if #guide.path == 0 then S.Close(f); ns.db.exploreGuide = nil; ns.RefreshExploreMap() return end
    ns.RefreshExploreGuide()
    ns.RefreshExploreMap()
  end)
  skip:SetPoint("BOTTOMLEFT", 14, 12)
  local recalc = S.Button(f, L["Recalc"], 66, 20, function() ns.GuideZone(guide.mapID) end)
  recalc:SetPoint("LEFT", skip, "RIGHT", 4, 0)
  f.waypoints = S.Button(f, L["Guide"], 66, 20, sendGuideWaypoints)
  f.waypoints:SetPoint("LEFT", recalc, "RIGHT", 4, 0)
  local close = S.CloseButton(f, function()
    ns.db.exploreGuide = nil
    S.Close(f)
  end)
  close:SetPoint("BOTTOMRIGHT", -10, 11)
  f:SetScript("OnHide", function() ns.RefreshExploreMap() end)

  local elapsed, clock = 0, 0
  f:SetScript("OnUpdate", function(self, e)
    clock = clock + e
    self.halo:SetAlpha(0.35 + 0.25 * math.sin(clock * 2.5))
    elapsed = elapsed + e
    if elapsed < 0.1 or self.finished then return end
    elapsed = 0
    updateGuide()
  end)
  f:Hide()
  return f
end

local function startGuide(mapID, path, single)
  guide.mapID, guide.path, guide.single = mapID, path, single
  ns.db.exploreGuide = { map = mapID, only = single and path[1] and path[1].i or nil }
  guideFrame = guideFrame or createGuide()
  guideFrame.finished = nil
  if not guideFrame:IsShown() then
    guideFrame:Show()
    S.AnimateOpen(guideFrame, 0, 10)
  end
  guideFrame:Raise()
  ns.RefreshExploreGuide()
  ns.RefreshExploreMap()
end

-- guides through every undiscovered area of a zone (the player's by default), nearest first
function ns.GuideZone(mapID)
  if ns.ModuleOffNotice("explore") then return end
  mapID = mapID or ns.PlayerZone()
  if not mapID then print(ns.PREFIX .. L["No areas to discover here."]) return end
  local path = zoneRoute(mapID)
  if #path == 0 then
    print(ns.PREFIX .. L["%s is fully explored."]:format(mapName(mapID)))
    return
  end
  startGuide(mapID, path, false)
end

-- guides to one area
function guideArea(mapID, e) startGuide(mapID, { e }, true) end

-- /bom explore next and the panel's button: the nearest undiscovered area of the player's zone
function ns.GoToNearestArea()
  if ns.ModuleOffNotice("explore") then return end
  local mapID = ns.PlayerZone()
  local e = mapID and zoneRoute(mapID)[1]
  if not e then
    print(ns.PREFIX .. (mapID and L["%s is fully explored."]:format(mapName(mapID)) or L["No areas to discover here."]))
    return
  end
  guideArea(mapID, e)
end

-- the guide of the last session, once the areas are known again
local function resumeGuide()
  local g = ns.db.exploreGuide
  local list = g and DATA[g.map]
  if not list then ns.db.exploreGuide = nil return end
  if g.only then
    local e = list[g.only]
    if e and not isFound(e) then guideArea(g.map, e) else ns.db.exploreGuide = nil end
  else
    ns.GuideZone(g.map)
  end
end

ns.ResumeExploreGuide = resumeGuide

local function areaMenu(anchor, mapID, e)
  local loc = entryLoc(mapID, e)
  local items = {
    { L["Guide me there"], function() guideArea(mapID, e) end },
    { L["Guide through the whole zone"], function() ns.GuideZone(mapID) end },
  }
  local provider = ns.WaypointProvider()
  if provider then
    items[#items + 1] = { L["%s waypoint"]:format(provider), function() ns.Waypoint(loc, entryName(e)) end }
  end
  items[#items + 1] = { L["Hide the exploration on the map"], function()
    ns.db.showExplorePins = nil
    ns.RefreshExploreMap()
    ns.RefreshExplorePanel()
  end }
  items[#items + 1] = { L["Close"] }
  S.ActionMenu(anchor, entryName(e), items)
end

-- World map pins ---------------------------------------------------------------
-- a soft breathing halo with a bright core: a place still in the fog (books keep their item icons)
local pins, pool = {}, {}
local layer -- holds the pins, breathes them all with one OnUpdate

local function pinTooltip(p)
  local n, total = ns.ExploreZoneCount(p.mapID)
  GameTooltip:SetOwner(p, "ANCHOR_RIGHT")
  GameTooltip:AddLine(entryName(p.entry), 1, 0.82, 0)
  GameTooltip:AddLine(("%s  (%.1f, %.1f)"):format(mapName(p.mapID), p.entry[5], p.entry[6]), 1, 1, 1)
  GameTooltip:AddLine(L["Not discovered yet"], 0.36, 0.78, 1)
  GameTooltip:AddLine(L["Explored: %d/%d areas"]:format(n, total), 0.7, 0.7, 0.7)
  GameTooltip:AddLine(L["Click: actions (waypoint, whole zone...)"], 0.5, 1, 0.5)
  GameTooltip:AddLine(L["Right-click: guide me there"], 0.5, 1, 0.5)
  GameTooltip:Show()
end

local function acquire(parent)
  local p = table.remove(pool)
  if not p then
    p = CreateFrame("Frame", nil, parent)
    p:EnableMouse(true) -- (no click script: see the book pins in Map.lua, the gamepad interface)
    p.halo = p:CreateTexture(nil, "BACKGROUND")
    p.halo:SetTexture(S.MEDIA .. "Glow")
    p.halo:SetBlendMode("ADD")
    p.halo:SetPoint("CENTER")
    p.edge = p:CreateTexture(nil, "BORDER") -- bright rim: stands out on the parchment
    p.edge:SetTexture(S.MEDIA .. "Dot")
    p.edge:SetPoint("CENTER")
    p.ring = p:CreateTexture(nil, "ARTWORK")
    p.ring:SetTexture(S.MEDIA .. "Dot")
    p.ring:SetPoint("CENTER")
    p.core = p:CreateTexture(nil, "OVERLAY")
    p.core:SetTexture(S.MEDIA .. "Dot")
    p.core:SetPoint("CENTER")
    p:SetScript("OnEnter", function(self)
      S.FadeTo(self.ring, 1, 0.12)
      pinTooltip(self)
    end)
    p:SetScript("OnLeave", function(self)
      S.FadeTo(self.ring, 0.85, 0.25)
      GameTooltip:Hide()
    end)
  end
  p:SetParent(parent)
  return p
end

local function release()
  for i = #pins, 1, -1 do
    local p = pins[i]
    p:Hide()
    p:ClearAllPoints()
    pins[i] = nil
    pool[#pool + 1] = p
  end
end

local function canvasScale()
  local scale = WorldMapFrame.ScrollContainer and WorldMapFrame.ScrollContainer:GetCanvasScale() or 1
  return (scale and scale > 0) and scale or 1
end

local function sizePin(p, size)
  p:SetSize(size, size)
  p.halo:SetSize(size * 2.2, size * 2.2)
  p.edge:SetSize(size * 0.95, size * 0.95)
  p.ring:SetSize(size * 0.78, size * 0.78)
  p.core:SetSize(size * 0.42, size * 0.42)
end

local function pinSize()
  return (ns.db.pinSize or ns.DEFAULT_PIN_SIZE) * 1.4 / canvasScale() -- (the dot art fades out toward its edge)
end

local function colorPins()
  local C = S.C
  for _, p in ipairs(pins) do
    p.halo:SetVertexColor(C.glow[1], C.glow[2], C.glow[3], 0.55)
    local lit = p.target and C.gold1 or C.fill1 -- the guide's next area: warm gold
    p.edge:SetVertexColor(lit[1], lit[2], lit[3], 0.95)
    p.ring:SetVertexColor(C.bg2[1], C.bg2[2], C.bg2[3], 0.95)
    p.core:SetVertexColor(lit[1], lit[2], lit[3], 1)
  end
end

function ns.RefreshExploreMap()
  if not (layer and WorldMapFrame and WorldMapFrame:IsShown()) then return end
  release()
  local mapID = WorldMapFrame:GetMapID()
  local list = mapID and DATA[mapID]
  local target = guideTarget()
  -- (off by default: only the guide's next area is drawn then)
  local all = ns.db.showExplorePins
  if not list or not scanned or not (all or (target and target.mapID == mapID)) then layer:Hide() return end
  local canvas = WorldMapFrame:GetCanvas()
  layer:SetParent(canvas)
  layer:SetAllPoints(canvas)
  layer:SetFrameLevel((ns.MapPinLevel and ns.MapPinLevel(canvas) or canvas:GetFrameLevel() + 2000) - 4)
  local w, h = canvas:GetWidth(), canvas:GetHeight()
  local size = pinSize()
  local s = state[mapID] or {}
  for i, e in ipairs(list) do
    if not s[i] and (all or e == target) then
      local p = acquire(layer)
      p.mapID, p.entry = mapID, e
      p.target = e == target
      sizePin(p, p.target and size * 1.5 or size)
      p.ring:SetAlpha(0.85)
      p:SetPoint("CENTER", layer, "TOPLEFT", e[5] / 100 * w, -e[6] / 100 * h)
      p:SetFrameLevel(layer:GetFrameLevel() + 1)
      p:Show()
      pins[#pins + 1] = p
    end
  end
  colorPins()
  layer:SetShown(#pins > 0)
end

local function rescale()
  if not (layer and layer:IsShown()) then return end
  local size = pinSize()
  for _, p in ipairs(pins) do sizePin(p, p.target and size * 1.5 or size) end
end

-- clicks seen through GLOBAL_MOUSE_DOWN / UP, as for the book pins (Map.lua)
local pressed, pressedButton
local function underMouse(p)
  if p.IsMouseMotionFocus then return p:IsMouseMotionFocus() == true end
  return p:IsMouseOver()
end

local function initMap()
  layer = CreateFrame("Frame", nil, WorldMapFrame:GetCanvas())
  local clock = 0
  layer:SetScript("OnUpdate", function(_, elapsed)
    clock = clock + elapsed
    local a = 0.55 + 0.35 * math.sin(clock * 2.2)
    for _, p in ipairs(pins) do p.halo:SetAlpha(a) end
  end)
  layer:Hide()
  hooksecurefunc(WorldMapFrame, "OnMapChanged", ns.RefreshExploreMap)
  WorldMapFrame:HookScript("OnShow", ns.RefreshExploreMap)
  if WorldMapFrame.OnCanvasScaleChanged then hooksecurefunc(WorldMapFrame, "OnCanvasScaleChanged", rescale) end

  local clicks = CreateFrame("Frame")
  clicks:RegisterEvent("GLOBAL_MOUSE_DOWN")
  clicks:RegisterEvent("GLOBAL_MOUSE_UP")
  clicks:SetScript("OnEvent", function(_, event, button)
    if not (layer:IsVisible() and WorldMapFrame:IsVisible()) then pressed = nil return end
    if event == "GLOBAL_MOUSE_DOWN" then
      pressed, pressedButton = nil, button
      for _, p in ipairs(pins) do
        if p:IsVisible() and underMouse(p) then pressed = p break end
      end
      return
    end
    local p = pressed
    pressed = nil
    if not (p and button == pressedButton and p:IsVisible() and p.entry and underMouse(p)) then return end
    if button == "RightButton" then
      guideArea(p.mapID, p.entry)
    elseif button == "LeftButton" then
      areaMenu(p, p.mapID, p.entry)
    end
  end)
end

-- Side tab ---------------------------------------------------------------------
local PANEL_W, PANEL_H = 330, 560
local ROW_H, HEAD_H = 30, 24
local panel

local function groupOf(mapID)
  local info = C_Map.GetMapInfo(mapID)
  local parent = info and info.parentMapID
  if parent == EK or parent == KALIMDOR then return parent end
  return 0
end

local GROUPS = { EK, KALIMDOR, 0 }
local function groupName(id)
  if id == 0 then return L["Other zones"] end
  return mapName(id)
end

-- thin bar that slides to its value (a light version of the window's progress bar: one per zone)
local function miniBar(parent)
  if not S.FOREVER then
    local bar = S.MiniBar(parent, 5)
    local set = bar.SetFraction
    function bar:SetFraction(frac, done)
      if done then set(self, frac, S.C.good) else set(self, frac, S.C.gold2, S.C.gold1) end
    end
    return bar
  end
  local bar = CreateFrame("Frame", nil, parent)
  bar:SetHeight(4)
  local track = bar:CreateTexture(nil, "BACKGROUND")
  track:SetAllPoints()
  track:SetColorTexture(S.Color(S.C.well))
  bar.fill = bar:CreateTexture(nil, "ARTWORK")
  bar.fill:SetPoint("TOPLEFT")
  bar.fill:SetPoint("BOTTOMLEFT")
  bar.fill:SetWidth(0.01)
  bar.shown = 0
  function bar:SetFraction(frac, done)
    if done then S.Gradient(self.fill, S.C.good, S.C.good, true) else S.Gradient(self.fill, S.C.gold1, S.C.gold2, true) end
    local function place(v)
      self.shown = v
      self.fill:SetWidth(math.max(0.01, self:GetWidth() * v))
      self.fill:SetShown(v > 0.005)
    end
    if not self:IsVisible() or math.abs(frac - self.shown) < 0.001 then place(frac) return end
    S.Tween(self.fill, { dur = 0.6, from = self.shown, to = frac, ease = "outCubic", set = place })
  end
  return bar
end

local function rowTooltip(row)
  local mapID = row.mapID
  local n, total = ns.ExploreZoneCount(mapID)
  GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
  GameTooltip:AddLine(mapName(mapID), 1, 0.82, 0)
  GameTooltip:AddLine(L["Explored: %d/%d areas"]:format(n, total), 1, 1, 1)
  local left = missing(mapID)
  if #left > 0 then
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L["Still to discover:"], 0.36, 0.78, 1)
    for i, e in ipairs(left) do
      if i > 14 then
        GameTooltip:AddLine(L["...and %d more"]:format(#left - 14), 0.6, 0.6, 0.6)
        break
      end
      GameTooltip:AddLine("  " .. entryName(e), 0.85, 0.85, 0.85)
    end
  end
  GameTooltip:AddLine(" ")
  if not (ns.GamepadUI and ns.GamepadUI()) then GameTooltip:AddLine(L["Click: open the map there"], 0.5, 1, 0.5) end
  if #left > 0 then
    GameTooltip:AddLine(L["Right-click: guide through the zone"], 0.5, 1, 0.5)
  end
  GameTooltip:Show()
end

local function createRow(parent, width)
  local row = CreateFrame("Button", nil, parent)
  row:SetSize(width, ROW_H)
  row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  row.name = S.Text(row, 12)
  row.name:SetPoint("TOPLEFT", 8, -5)
  row.name:SetPoint("RIGHT", -60, 0)
  row.name:SetWordWrap(false)
  row.count = S.Text(row, 11, "muted")
  row.count:SetPoint("TOPRIGHT", -8, -6)
  row.bar = miniBar(row)
  row.bar:SetPoint("BOTTOMLEFT", 8, 6)
  row.bar:SetPoint("BOTTOMRIGHT", -8, 6)
  row:SetScript("OnClick", function(self, button)
    if button == "RightButton" then
      ns.GuideZone(self.mapID)
    elseif ns.GamepadUI and ns.GamepadUI() then
      ns.GuideZone(self.mapID) -- (gamepad: the map can't be opened from here)
    else
      ns.OpenMapAt({ self.mapID, 50, 50, mapName(self.mapID) })
    end
  end)
  row:SetScript("OnEnter", rowTooltip)
  row:SetScript("OnLeave", function() GameTooltip:Hide() end)
  S.RowHighlight(row)
  return row
end

local function createHeader(parent, width)
  local h = CreateFrame("Frame", nil, parent)
  h:SetSize(width, HEAD_H)
  local wash = h:CreateTexture(nil, "BACKGROUND")
  wash:SetAllPoints()
  S.Gradient(wash, { S.C.wash[1], S.C.wash[2], S.C.wash[3], 0.22 }, { S.C.wash[1], S.C.wash[2], S.C.wash[3], 0 }, true)
  local accent = h:CreateTexture(nil, "ARTWORK")
  accent:SetPoint("TOPLEFT"); accent:SetPoint("BOTTOMLEFT"); accent:SetWidth(2)
  accent:SetColorTexture(S.Color(S.C.accent))
  h.label = S.Text(h, 12, "accent", "extrabold")
  h.label:SetPoint("LEFT", 10, 0)
  h.count = S.Text(h, 11, "muted")
  h.count:SetPoint("RIGHT", -8, 0)
  return h
end

function ns.RefreshExplorePanel()
  if not (panel and panel:IsShown()) then return end
  local done, total, zonesDone, zones = ns.ExploreTotals()
  panel.bar:SetMinMaxValues(0, math.max(1, total))
  panel.bar:SetValue(done)
  panel.total:SetText(L["%d / %d areas"]:format(done, total))
  panel.zones:SetText(L["%d/%d zones fully explored"]:format(zonesDone, zones))
  panel.pins:SetChecked(ns.db.showExplorePins)
  panel.toasts:SetChecked(not ns.db.noExploreToasts)

  local here = ns.PlayerZone()
  local content = panel.content
  local width = content:GetWidth()
  local cols = width > 600 and 2 or 1 -- (default theme: two columns)
  local rowW = (width - (cols - 1) * 12) / cols
  local y, ri, hi = 0, 0, 0
  for _, g in ipairs(GROUPS) do
    local list = {}
    local gDone, gTotal = 0, 0
    for mapID in pairs(DATA) do
      if groupOf(mapID) == g then
        list[#list + 1] = mapID
        local n, t = ns.ExploreZoneCount(mapID)
        gDone, gTotal = gDone + n, gTotal + t
      end
    end
    if #list > 0 then
      table.sort(list, function(a, b) return mapName(a) < mapName(b) end)
      hi = hi + 1
      local h = panel.headers[hi] or createHeader(content, width)
      panel.headers[hi] = h
      h:ClearAllPoints()
      h:SetPoint("TOPLEFT", 0, -y)
      h.label:SetText(groupName(g))
      h.count:SetText(("%d / %d"):format(gDone, gTotal))
      h:Show()
      y = y + HEAD_H + 2
      for k, mapID in ipairs(list) do
        ri = ri + 1
        local row = panel.rows[ri] or createRow(content, rowW)
        panel.rows[ri] = row
        row.mapID = mapID
        local n, t = ns.ExploreZoneCount(mapID)
        local full = n == t
        row.name:SetText(mapName(mapID))
        row.name:SetTextColor(S.Color(mapID == here and S.C.accent or full and S.C.muted or S.C.text))
        row.count:SetText(("%d / %d"):format(n, t))
        row.count:SetTextColor(S.Color(full and S.C.good or S.C.muted))
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", ((k - 1) % cols) * (rowW + 12), -y)
        row:Show()
        row.bar:SetFraction(t > 0 and n / t or 0, full)
        if k % cols == 0 or k == #list then y = y + ROW_H end
      end
      y = y + 6
    end
  end
  for i = hi + 1, #panel.headers do panel.headers[i]:Hide() end
  for i = ri + 1, #panel.rows do panel.rows[i]:Hide() end
  content:SetHeight(math.max(1, y))
end

function ns.CreateExploreTab(f)
  if ns.Modern and ns.Modern() then PANEL_W, PANEL_H = ns.PAGE_W, ns.PAGE_H end -- (default theme: a page of the window)
  if not api then return end
  panel = ns.CreateSidePanel(f, L["Exploration"], PANEL_W)
  panel:SetHeight(PANEL_H + panel.shift)
  local y = 46 + panel.shift

  -- every zone: bar, areas and zones fully explored
  panel.total = S.Text(panel, 13, "text")
  panel.total:SetPoint("TOPLEFT", 14, -y)
  y = y + 20
  panel.bar = S.ProgressBar(panel, 10)
  panel.bar:SetPoint("TOPLEFT", 14, -y)
  panel.bar:SetPoint("TOPRIGHT", -14, -y)
  y = y + 15
  panel.zones = S.Text(panel, 11, "muted")
  panel.zones:SetPoint("TOPLEFT", 14, -y)
  y = y + 22

  panel.pins = S.Check(panel, L["Show undiscovered areas on the map"])
  panel.pins:SetPoint("TOPLEFT", 14, -y)
  if panel.pins.FitLabel then panel.pins:FitLabel((ns.Modern and ns.Modern() and PANEL_W / 2 or PANEL_W) - 28 - 30) end
  panel.pins:SetScript("OnClick", function(self)
    ns.db.showExplorePins = self:GetChecked() or nil
    ns.RefreshExploreMap()
  end)
  y = y + 24
  panel.toasts = S.Check(panel, L["Notify each discovery"])
  if ns.Modern and ns.Modern() then y = y - 24; panel.toastX = 14 + (PANEL_W - 28) / 2 end -- (on the same line)
  panel.toasts:SetPoint("TOPLEFT", panel.toastX or 14, -y)
  if panel.toasts.FitLabel then panel.toasts:FitLabel((ns.Modern and ns.Modern() and PANEL_W / 2 or PANEL_W) - 28 - 30) end
  panel.toasts:SetScript("OnClick", function(self) ns.db.noExploreToasts = not self:GetChecked() or nil end)
  y = y + 30

  -- bottom: the player's zone
  panel.here = S.Button(panel, L["Explore my zone"], 146, 24, function() ns.GuideZone() end, true)
  panel.here:SetPoint("BOTTOMLEFT", 14, 14)
  local nearest = S.Button(panel, L["Nearest area"], 146, 24, ns.GoToNearestArea)
  nearest:SetPoint("BOTTOMRIGHT", -14, 14)

  local scroll, content = S.Scroll(panel)
  scroll:SetPoint("TOPLEFT", 14, -y)
  scroll:SetPoint("BOTTOMRIGHT", -24, 48)
  content:SetWidth(PANEL_W - 14 - 24)
  panel.content = content
  panel.headers, panel.rows = {}, {}

  panel:HookScript("OnShow", ns.RefreshExplorePanel)
  ns.AddSideTab(f, "explore", ICON, L["Exploration"],
    L["The areas you haven't discovered yet, zone by zone, shown on the map"], panel)
end

-- turned off: no pins, no guide, no scan; on: the zones are read again (no cards for what was found meanwhile)
ns.moduleHooks.explore = function(on)
  if not (api and api.GetExploredMapTextures and DATA) then return end
  scanned = false
  wipe(state)
  if on then
    ns.MarkHere()
    rescan()
    return
  end
  ns.db.exploreGuide = nil
  wipe(guide.path)
  if guideFrame and guideFrame:IsShown() then S.Close(guideFrame) end
  ns.RefreshExploreMap()
end

-- broker / minimap button tooltip line
function ns.AddExploreTooltip(tt)
  if not scanned then return end
  local done, total = ns.ExploreTotals()
  tt:AddDoubleLine(L["Exploration:"], L["%d / %d areas"]:format(done, total), 0.36, 0.78, 1, 1, 1, 1)
end

-- "Discovered: %s" (and its experience version) as patterns that capture the area name
local function formatPattern(fmt)
  if type(fmt) ~= "string" then return end
  -- placeholders first (\1: a text, \2: a number), then the pattern's magic characters escaped
  local pat = fmt:gsub("%%%d*%$?s", "\1"):gsub("%%%d*%$?d", "\2")
  pat = pat:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"):gsub("\1", "(.+)"):gsub("\2", "%%d+")
  return "^" .. pat .. "$"
end
local discoveredPatterns

-- remembers the areas of the player's zone with that name as discovered; true when one is new
-- a text the addon may read: the game hands out "secret" ones (in combat, in instances) that can't be compared
local function readable(v)
  return type(v) == "string" and not (issecretvalue and issecretvalue(v))
end

local function markDiscovered(name)
  if not readable(name) or name == "" or not C_Map.GetAreaInfo then return false end
  local mapID = ns.PlayerZone()
  local new = false
  for _, e in ipairs(mapID and DATA[mapID] or {}) do
    for i = 7, #e do
      if C_Map.GetAreaInfo(e[i]) == name then
        ns.db.discovered = ns.db.discovered or {}
        if not ns.db.discovered[e[i]] then
          ns.db.discovered[e[i]] = true
          new = true
        end
      end
    end
  end
  return new
end

-- the game's discovery message
local function onDiscoveredMessage(msg)
  if not readable(msg) then return false end
  -- (the experience one first: the plain one would match it too, the experience in the name)
  discoveredPatterns = discoveredPatterns
    or { formatPattern(ERR_ZONE_EXPLORED_XP) or false, formatPattern(ERR_ZONE_EXPLORED) or false }
  for _, pat in ipairs(discoveredPatterns) do
    local name = pat and msg:match(pat)
    if name then return markDiscovered(name) end
  end
  return false
end

-- standing in an area means it was discovered: its name is the subzone text. Not on a flight path nor dead: the
-- game discovers nothing then
local function markHere()
  if (UnitOnTaxi and UnitOnTaxi("player")) or UnitIsDeadOrGhost("player") then return false end
  return markDiscovered(GetSubZoneText and GetSubZoneText())
end

ns.MarkHere = markHere

-- /bom explore reset: forgets the areas the addon remembered by itself (older versions also took the ones flown
-- over); those the game knows as explored stay
function ns.ExploreReset()
  if not scanned then return end
  ns.db.discovered = nil
  markHere()
  rescan()
  local mapID = ns.PlayerZone()
  if mapID then
    local n, total = ns.ExploreZoneCount(mapID)
    print(ns.PREFIX .. L["%s: %d/%d areas"]:format(mapName(mapID), n, total))
  end
end

-- /bom explore debug: what the game says of the player's zone, for a bug report
function ns.ExploreDebug()
  local mapID = ns.PlayerZone()
  if not mapID then print(ns.PREFIX .. "no zone (map " .. tostring(C_Map.GetBestMapForUnit("player")) .. ")") return end
  local textures = exploredTextures(mapID)
  print(ns.PREFIX .. ("%s (%d): %d explored art pieces, subzone \"%s\""):format(mapName(mapID), mapID, #textures,
    readable(GetSubZoneText and GetSubZoneText()) and GetSubZoneText() or "?"))
  local used = {}
  for _, e in ipairs(DATA[mapID]) do
    for j, t in ipairs(textures) do
      if textureFound(e, { t }) then used[j] = true end
    end
  end
  for j, t in ipairs(textures) do
    if not used[j] then print(("  art not matched: %d:%d:%d:%d"):format(t[1], t[2], t[3], t[4])) end
  end
  local s = state[mapID] or {}
  for i, e in ipairs(DATA[mapID]) do
    if not s[i] then
      print(("  not discovered: %s  %d:%d:%d:%d  (%.1f, %.1f)"):format(entryName(e), e[1], e[2], e[3], e[4], e[5], e[6]))
    end
  end
end

function ns.InitExploration()
  if not (api and api.GetExploredMapTextures and DATA) then return end
  initMap()
  local f = CreateFrame("Frame")
  f:RegisterEvent("MAP_EXPLORATION_UPDATED")
  f:RegisterEvent("PLAYER_ENTERING_WORLD")
  f:RegisterEvent("UI_INFO_MESSAGE")
  f:RegisterEvent("CHAT_MSG_SYSTEM")
  f:RegisterEvent("ZONE_CHANGED")
  f:RegisterEvent("ZONE_CHANGED_INDOORS")
  f:RegisterEvent("ZONE_CHANGED_NEW_AREA")
  -- back on foot or alive: the area there counts again
  f:RegisterEvent("PLAYER_CONTROL_GAINED")
  f:RegisterEvent("PLAYER_ALIVE")
  f:RegisterEvent("PLAYER_UNGHOST")
  local LANDED = { PLAYER_CONTROL_GAINED = true, PLAYER_ALIVE = true, PLAYER_UNGHOST = true }
  local pending, withCards = false, false
  local onEvent
  function onEvent(_, event, a1, a2)
    if not ns.ModuleOn("explore") then return end
    if LANDED[event] then -- (the flight or the death is only over a moment later)
      C_Timer.After(1, function() onEvent(nil, "ZONE_CHANGED") end)
      return
    end
    local new
    if event == "UI_INFO_MESSAGE" or event == "CHAT_MSG_SYSTEM" then
      new = onDiscoveredMessage(event == "UI_INFO_MESSAGE" and a2 or a1)
      withCards = withCards or new
    else -- the area the player stands in
      new = markHere()
    end
    if event == "MAP_EXPLORATION_UPDATED" then withCards = true end
    if event ~= "PLAYER_ENTERING_WORLD" and event ~= "MAP_EXPLORATION_UPDATED" and not new then return end
    -- (the event comes in bursts: one scan for all of them)
    if pending then return end
    pending = true
    C_Timer.After(event == "PLAYER_ENTERING_WORLD" and 2 or 0.3, function()
      pending = false
      local cards = withCards
      withCards = false
      rescan(cards)
    end)
  end
  f:SetScript("OnEvent", onEvent)
end
