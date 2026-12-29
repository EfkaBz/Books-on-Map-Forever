-- Books on map (Forever): constants, saved state, collection API, startup
local ADDON, ns = ...
local L = ns.L
local BOOKS = ns.BOOKS

ns.ICON = "Interface\\Icons\\INV_Misc_Book_09"
ns.ADDON_ICON = "Interface\\AddOns\\Books_on_map_Forever\\adds\\icon"
ns.PREFIX = "|cff33ff99Books on map|r: "
ns.COMPLETION_SOUND = "Interface\\AddOns\\Books_on_map_Forever\\adds\\Sounds\\Completion.ogg"

-- library reward goals (books): necklace, ring, bow/crest/light, necklace/shield
ns.GOALS = { 10, 20, 25, 35 }
ns.GOAL_LABELS = { [10] = "Necklace unlocked", [20] = "Ring unlocked", [25] = "Bow, crest or light unlocked",
  [35] = "Necklace or shield unlocked" }

-- books the other faction can't loot (e.g. Rumi for the Horde): removed from the list (once, at load)
local function removeOtherFactionBooks()
  local faction = UnitFactionGroup("player")
  for _, list in ipairs({ BOOKS, ns.ALL_BOOKS }) do
    for i = #list, 1, -1 do
      local f = list[i].faction
      if f and faction and f ~= faction then table.remove(list, i) end
    end
  end
end

-- display names/places in the chosen language (once, at load)
local function localizeBooks()
  for _, b in ipairs(ns.ALL_BOOKS) do
    b.name = L[b.name]
    for _, loc in ipairs(b.locs) do
      loc[4] = L[loc[4]]
      if loc.entrance then loc.entrance[4] = L[loc.entrance[4]] end
    end
    if b.warn then b.warn = L[b.warn] end
    if b.hint then b.hint = L[b.hint] end
  end
end

-- World positions --------------------------------------------------------
-- continent/instance ID and position in yards of a map position (0-1)
function ns.WorldPos(mapID, x, y)
  if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then return end
  local cont, pos = C_Map.GetWorldPosFromMapPos(mapID, CreateVector2D(x, y))
  if cont and pos then return cont, pos.x, pos.y end
end

local function isSecret(v) return issecretvalue and issecretvalue(v) end

-- UnitPosition gives the same coordinates without creating any table (this runs many times a second);
-- the map is asked when it has no usable answer
function ns.PlayerWorldPos()
  if UnitPosition then
    local x, y, _, cont = UnitPosition("player") -- (north, west)
    if not (isSecret(x) or isSecret(y) or isSecret(cont)) and type(x) == "number" and type(y) == "number"
      and type(cont) == "number" and (x ~= 0 or y ~= 0) then
      return cont, x, y
    end
  end
  local mapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
  local p = mapID and C_Map.GetPlayerMapPosition(mapID, "player")
  if p then return ns.WorldPos(mapID, p.x, p.y) end
end

-- Game mode --------------------------------------------------------------
-- normal (PvE, PvP, roleplay) or hardcore: read from the realm, or chosen for this character
-- (intro, settings). It changes the colors and the icon of the addon, the dangers shown and the guides
function ns.DetectedHardcore()
  local api = C_GameRules and C_GameRules.IsHardcoreActive
  if not api then return false end
  local ok, on = pcall(api)
  return ok and on and true or false
end

function ns.IsHardcore()
  local mode = ns.db and ns.db.mode
  if mode then return mode == "hardcore" end
  return ns.DetectedHardcore()
end

-- colors and icons of the current mode (the windows already built keep theirs: see ns.RebuildWindow)
function ns.ApplyMode()
  local hardcore = ns.IsHardcore()
  ns.Skin.ApplyTheme(ns.global.theme, hardcore)
  ns.ADDON_ICON = "Interface\\AddOns\\Books_on_map_Forever\\adds\\" .. (hardcore and "icon_hc" or "icon")
  if ns.brokerObject then ns.brokerObject.icon = ns.ADDON_ICON end -- (minimap button, Titan Panel...)
  if ns.UpdateMapButtonIcon then ns.UpdateMapButtonIcon() end
end

-- mode: "normal", "hardcore" or nil (automatic). The realm's own mode is not saved, so that a
-- character who leaves the hardcore realms goes back to normal by itself
function ns.SetMode(mode)
  if mode and (mode == "hardcore") == ns.DetectedHardcore() then mode = nil end
  ns.db.mode = mode
  ns.ApplyMode()
end

-- Modules ----------------------------------------------------------------
-- the parts that can be turned off, for the whole account (settings tab, welcome page)
ns.MODULES = { "explore", "group", "guild", "history", "alts" }
ns.moduleHooks = {} -- [id] = function(on), called when the module is turned on or off

-- (anything that isn't a module, e.g. the rewards tab, is always on)
function ns.ModuleOn(id)
  local off = ns.global and ns.global.modulesOff
  return not (off and off[id])
end

function ns.SetModule(id, on)
  on = on and true or false
  if ns.ModuleOn(id) == on then return end
  ns.global.modulesOff = ns.global.modulesOff or {}
  ns.global.modulesOff[id] = not on or nil
  if ns.moduleHooks[id] then ns.moduleHooks[id](on) end
  ns.RefreshSideTabs()
  ns.Refresh()
end

function ns.SetAllModules(on)
  for _, id in ipairs(ns.MODULES) do ns.SetModule(id, on) end
end

-- true when every module is on (or off, with on = false)
function ns.AllModules(on)
  for _, id in ipairs(ns.MODULES) do
    if ns.ModuleOn(id) ~= on then return false end
  end
  return true
end

-- a command of a module that is off: says so; true when it is
function ns.ModuleOffNotice(id)
  if ns.ModuleOn(id) then return false end
  print(ns.PREFIX .. L["This module is turned off. Turn it on in the settings: /bom settings"])
  return true
end

-- Collection state -------------------------------------------------------
function ns.IsDone(b) return ns.db.collected[b.key] end

function ns.CountDone()
  local n = 0
  for _, b in ipairs(BOOKS) do if ns.IsDone(b) then n = n + 1 end end
  return n
end

function ns.Refresh()
  if not ns.db then return end
  ns.RefreshMap()
  ns.RefreshMinimapPins()
  ns.RefreshOptions()
  ns.RefreshRoute()
  ns.RefreshBroker()
  ns.RefreshMapButton()
  ns.RefreshHistory()
  ns.RefreshAlts()
  ns.RefreshGuild()
end

function ns.SetDone(b, value, silent)
  if (ns.db.collected[b.key] or false) == value then return end
  ns.db.collected[b.key] = value or nil
  if b.unconfirmed then -- (not in the total: no count, no history, nothing sent)
    if value and not silent then
      print(ns.PREFIX .. L["You found %s! Nobody had confirmed this book yet: please tell us on Discord (/bom bug)."]:format(b.name))
    end
    ns.Refresh()
    return
  end
  ns.RecordHistory(b, value, silent)
  if not silent then
    print(ns.PREFIX .. ("%s %s (%d/%d)"):format(b.name,
      value and L["|cff00ff00collected|r"] or L["|cffff5555shown on map again|r"], ns.CountDone(), #BOOKS))
    if value then ns.NotifyCollected(b) end
  end
  ns.Refresh()
  ns.SendGroupState()
  ns.SaveCharacter()
  ns.SendGuildProgress()
end

-- replaces the whole collection: has(book) = collected
function ns.SetCollection(has)
  for _, b in ipairs(ns.ALL_BOOKS) do ns.db.collected[b.key] = has(b) and true or nil end
  ns.Refresh()
  ns.SendGroupState()
  ns.SaveCharacter()
  ns.SendGuildProgress()
end

-- (a book that isn't confirmed is never ticked with the others)
function ns.SetAll(collected)
  ns.SetCollection(function(b)
    if b.unconfirmed and collected then return ns.IsDone(b) end
    return collected
  end)
end

-- Book places --------------------------------------------------------------
-- red line under a book's place, for the faction that has trouble there (b.warn, b.warnFaction);
-- orange one for a book nobody confirmed; green one to say how to get it (b.hint)
function ns.AddWarning(b, tt)
  if b.unconfirmed then
    tt:AddLine(L["Not confirmed: this book is in the game because Forever uses the Season of Discovery database, but it may not be lootable. It doesn't count in the total."], 1, 0.6, 0.2, true)
  end
  if b.hint then tt:AddLine(b.hint, 0.5, 1, 0.5, true) end
  if b.warn and UnitFactionGroup("player") == b.warnFaction then tt:AddLine(b.warn, 1, 0.3, 0.3, true) end
  if ns.IsHardcore() and ns.AddDanger then ns.AddDanger(b, tt) end -- (Guides.lua)
end

local passed = {} -- loc -> true once the player went through its entrance
local AT_ENTRANCE = 20 -- yards

-- where to walk first for a book place: its entrance (a cave) until the player is inside, then the place itself
function ns.NextPoint(loc)
  local door = loc.entrance
  if not door then return loc end
  local goal, gate = ns.LocWorld(loc), ns.LocWorld(door)
  local cont, px, py = ns.PlayerWorldPos()
  if not (goal and gate) then return loc end
  if cont ~= goal.cont then passed[loc] = nil return door end
  local function dist(a, x, y) return math.sqrt((a.x - x) ^ 2 + (a.y - y) ^ 2) end
  if dist(goal, px, py) > dist(goal, gate.x, gate.y) + 2 * AT_ENTRANCE then
    passed[loc] = nil -- too far away to be inside
  elseif IsIndoors() or dist(gate, px, py) <= AT_ENTRANCE then
    passed[loc] = true
  end
  return passed[loc] and loc or door
end

-- Startup ----------------------------------------------------------------
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(_, event, arg1)
  if event == "ADDON_LOADED" and arg1 == ADDON then
    -- (a character the addon has never seen: the intro plays, until it has been closed)
    BooksOnMapForeverDB = BooksOnMapForeverDB or { introPending = true }
    ns.db = BooksOnMapForeverDB
    BooksOnMapForeverGlobal = BooksOnMapForeverGlobal or {} -- account-wide (welcome page)
    ns.global = BooksOnMapForeverGlobal
    ns.ApplyMode() -- theme and mode: before any window is built (changing them reloads the UI)
    ns.db.collected = ns.db.collected or {}
    removeOtherFactionBooks()
    ns.ApplyLanguage(ns.db.lang)
    localizeBooks()
    -- names in the Key Bindings window, in that language (Gamepad.lua: a new file, only loaded once the
    -- game has been restarted after an update)
    if ns.InitBindings then ns.InitBindings() end
  elseif event == "PLAYER_LOGIN" then
    removeOtherFactionBooks() -- again, in case the faction wasn't known yet at ADDON_LOADED
    ns.ApplyMode() -- (the realm's rules may not have been known either)
    ns.InitMap()
    ns.InitMapButton()
    ns.InitBroker()
    ns.InitMinimapButton() -- (after the broker: it's the button's data object)
    ns.InitMinimapPins()
    ns.InitNearby()
    ns.InitHistory() -- (before the detection: a book found at login gets its date)
    ns.InitDetection()
    ns.InitAlts() -- (after the detection: this character's books are all known)
    ns.InitGuild()
    ns.InitChatLinks()
    ns.InitRoute()
    ns.InitExploration()
    ns.InitGroup()
    ns.InitWelcome()
    ns.InitWhatsNew()
    ns.InitVersion()
    if ns.InitGamepad then ns.InitGamepad() end
  end
end)
