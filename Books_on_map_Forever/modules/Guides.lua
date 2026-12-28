-- Books on map (Forever): guides tab: one page per faction and per race, in normal and in hardcore mode, and the
-- dangers of the books shown in hardcore mode (skulls in the list, lines in the tooltips). Data: Data/Guides.lua
local _, ns = ...
local L = ns.L
local S = ns.Skin
local C = S.C

local PANEL_W = 372
local INNER = PANEL_W - 28
local ROW_H = 34
local FACTIONS = { "Alliance", "Horde" }

local panel
local byKey = {}
local view = {} -- faction, race (key of ns.GUIDE_RACES, or nil: the faction's page), hardcore

local function atlas(tex, name)
  if name and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(name) then
    tex:SetAtlas(name)
    return true
  end
  return false
end
ns.SetAtlasIf = atlas

local function other(faction) return faction == "Alliance" and "Horde" or "Alliance" end

-- lines of advice for a book, for a character of that faction
local function tips(b, faction)
  local info, T, out = ns.BOOK_INFO[b.key], ns.TIPS, {}
  if not info then return out end
  if info.town == other(faction) then out[#out + 1] = L[T.town]
  elseif info.zone == other(faction) then out[#out + 1] = L[T.zone] end
  if info.enemies then out[#out + 1] = L[T.enemies]:format(info.enemies) end
  for _, t in ipairs(info.tips or {}) do out[#out + 1] = L[T[t]] end
  return out
end

-- 0 to 3; the towns of the other faction are as deadly as it gets
local function danger(b, faction)
  local info = ns.BOOK_INFO[b.key]
  if not info then return 0 end
  if info.town == other(faction) then return 3 end
  return math.min(3, info.danger + (info.zone == other(faction) and 1 or 0))
end

local function myFaction()
  return UnitFactionGroup("player") == "Horde" and "Horde" or "Alliance"
end

-- Hardcore mode elsewhere in the addon --------------------------------------
-- (Core.lua: every tooltip of a book)
function ns.AddDanger(b, tt)
  local info = ns.BOOK_INFO[b.key]
  if not info then return end
  local ready = UnitLevel("player") >= info.hc
  tt:AddLine(L["Hardcore: advised level %d"]:format(info.hc), ready and 0.42 or 1, ready and 0.86 or 0.45, ready and 0.55 or 0.25)
  for _, t in ipairs(tips(b, myFaction())) do tt:AddLine(t, 1, 0.7, 0.45, true) end
end

local function skulls(parent, size)
  local h = CreateFrame("Frame", nil, parent)
  h:SetSize(3 * (size + 1), size)
  h.t = {}
  for i = 1, 3 do
    local t = h:CreateTexture(nil, "ARTWORK")
    t:SetTexture(S.MEDIA .. "Skull")
    t:SetSize(size, size)
    t:SetPoint("RIGHT", -(i - 1) * (size + 1), 0)
    h.t[i] = t
  end
  function h:Set(n) -- (as wide as its skulls: the texts beside it take the rest)
    self:SetWidth(math.max(0.01, n * (size + 1)))
    for i, t in ipairs(self.t) do
      t:SetShown(i <= n)
      if n == 3 then t:SetVertexColor(1, 0.25, 0.18) elseif n == 2 then t:SetVertexColor(1, 0.55, 0.2)
      else t:SetVertexColor(0.95, 0.8, 0.45) end
    end
  end
  return h
end

-- (Options.lua: the rows of the book list)
function ns.DangerMark(row, b)
  if not S.HARDCORE then return end
  local n = danger(b, myFaction())
  if n == 0 then return end
  local h = skulls(row, 11)
  h:Set(n)
  return h
end

-- Page content: widgets taken from pools, stacked --------------------------------
local pools = { text = {}, row = {}, head = {} }
local used = { text = 0, row = 0, head = 0 }
local content, y
local cols, col, rowW = 1, 0, INNER - 14 -- (default theme: the books in two columns)

local function endRow() if col > 0 then col, y = 0, y + ROW_H + 2 end end

local function take(kind, build)
  used[kind] = used[kind] + 1
  local w = pools[kind][used[kind]]
  if not w then
    w = build()
    pools[kind][used[kind]] = w
  end
  w:Show()
  w:ClearAllPoints()
  return w
end

local function buildText()
  local f = CreateFrame("Frame", nil, content)
  f.dot = f:CreateTexture(nil, "ARTWORK")
  f.dot:SetTexture(S.MEDIA .. "Dot")
  f.dot:SetSize(7, 7)
  f.dot:SetPoint("TOPLEFT", 2, -4)
  f.text = S.Text(f, 12, "text")
  f.text:SetWordWrap(true)
  f.text:SetSpacing(2)
  return f
end

local function addText(text, tint, bullet)
  endRow()
  local f = take("text", buildText)
  local x = bullet and 16 or 0
  f.dot:SetShown(bullet and true or false)
  f.dot:SetVertexColor(S.Color(bullet or C.gold))
  f.text:SetPoint("TOPLEFT", x, 0)
  f.text:SetWidth(INNER - 14 - x)
  f.text:SetTextColor(S.Color(tint or C.text))
  f.text:SetText(text)
  local h = math.ceil(f.text:GetStringHeight())
  f:SetSize(INNER - 14, h)
  f:SetPoint("TOPLEFT", 0, -y)
  y = y + h + 8
end

local function addHead(text, right)
  endRow()
  y = y + 4
  local h = take("head", function() return S.Section(content, "") end)
  h:SetPoint("TOPLEFT", 0, -y)
  h:SetWidth(INNER - 14)
  h.label:SetText(text)
  h.right:SetText(right or "")
  y = y + 30
end

local function rowTooltip(self)
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  local b, loc = self.book, self.loc
  GameTooltip:AddLine(b and b.name or loc[4], 1, 0.82, 0)
  if b then
    GameTooltip:AddLine(("%s (%.1f, %.1f)"):format(loc[4], loc[2], loc[3]), 1, 1, 1, true)
    local info = ns.BOOK_INFO[b.key]
    if info then
      GameTooltip:AddLine((view.hardcore and L["Hardcore: advised level %d"] or L["Level %d"]):format(view.hardcore and info.hc or info.lv),
        S.Color(C.gold))
    end
    for _, t in ipairs(tips(b, view.faction)) do GameTooltip:AddLine(t, 1, 0.7, 0.45, true) end
  end
  GameTooltip:AddLine(" ")
  GameTooltip:AddLine(L["Click: open the map there"], 0.5, 1, 0.5)
  local hint = ns.WaypointHint()
  if hint then GameTooltip:AddLine(hint, 0.5, 1, 0.5) end
  GameTooltip:Show()
end

local function buildRow()
  local r = CreateFrame("Button", nil, content)
  r:SetSize(rowW, ROW_H)
  r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  r.icon = S.Icon(r, 24)
  r.icon:SetPoint("LEFT", 4, 0)
  r.icon:EnableMouse(false)
  r.level = S.Text(r, 13, "gold")
  r.level:SetPoint("RIGHT", -6, 0)
  r.level:SetWidth(24)
  r.level:SetJustifyH("RIGHT")
  r.skulls = skulls(r, 11)
  r.skulls:SetPoint("RIGHT", r.level, "LEFT", -2, 0)
  r.name = S.Text(r, 12)
  r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 8, 1)
  r.name:SetPoint("RIGHT", r.skulls, "LEFT", -4, 0)
  r.name:SetWordWrap(false)
  r.where = S.Text(r, 10, "muted")
  r.where:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 8, -1)
  r.where:SetPoint("RIGHT", r.skulls, "LEFT", -4, 0)
  r.where:SetWordWrap(false)
  r:SetScript("OnEnter", rowTooltip)
  r:SetScript("OnLeave", function() GameTooltip:Hide() end)
  r:SetScript("OnClick", function(self, button)
    if button == "RightButton" then ns.Waypoint(self.loc, self.book and self.book.name or self.loc[4])
    elseif ns.GamepadUI and ns.GamepadUI() and self.book then ns.BookMenu(self, self.book, self.loc)
    else ns.OpenMapAt(self.loc) end
  end)
  S.RowHighlight(r)
  return r
end

local function addBook(key)
  local b = byKey[key]
  if not b then return end
  local r = take("row", buildRow)
  local info, done, hc = ns.BOOK_INFO[key], ns.IsDone(b), view.hardcore
  r.book, r.loc = b, b.locs[1]
  r.icon.tex:SetTexture(ns.BookIcon(b))
  r.icon.tex:SetDesaturated(done and true or false)
  r.name:SetText(b.name)
  r.name:SetTextColor(S.Color(done and C.good or C.text))
  r.where:SetText(r.loc[4])
  local lv = info and (hc and info.hc or info.lv)
  r.level:SetText(lv or "")
  r.level:SetTextColor(S.Color(done and C.good or (lv and UnitLevel("player") >= lv) and C.text or C.muted))
  r.skulls:Set(hc and danger(b, view.faction) or 0)
  r:SetAlpha(done and 0.6 or 1)
  r:SetPoint("TOPLEFT", col * (rowW + 12), -y)
  col = col + 1
  if col == cols then endRow() end
end

local function addPlace(loc, icon)
  endRow()
  local r = take("row", buildRow)
  r.book, r.loc = nil, loc
  r.icon.tex:SetTexture("Interface\\Icons\\" .. icon)
  r.icon.tex:SetDesaturated(false)
  r.name:SetText(loc[4])
  r.name:SetTextColor(S.Color(C.gold))
  r.where:SetText(("%.1f, %.1f"):format(loc[2], loc[3]))
  r.level:SetText("")
  r.skulls:Set(0)
  r:SetAlpha(1)
  r:SetPoint("TOPLEFT", 0, -y)
  y = y + ROW_H + 8
end

-- hardcore order of the first books: the race's own, by steps of level (12, 21, then the rest), without the three
-- that are left aside
local function safeOrder(first, skip)
  local out = {}
  for step = 1, 3 do
    for _, key in ipairs(first) do
      local hc = ns.BOOK_INFO[key].hc
      local at = hc <= 12 and 1 or hc <= 21 and 2 or 3
      if at == step and not skip[key] then out[#out + 1] = key end
    end
  end
  return out
end

local function countDone(keys)
  local n, total = 0, 0
  for _, key in ipairs(keys) do
    if byKey[key] then
      total = total + 1
      if ns.IsDone(byKey[key]) then n = n + 1 end
    end
  end
  return ("%d / %d"):format(n, total)
end

local function addStage(title, keys)
  addHead(title, countDone(keys))
  for _, key in ipairs(keys) do addBook(key) end
end

local function spellInfo(id)
  if C_Spell and C_Spell.GetSpellInfo then
    local i = C_Spell.GetSpellInfo(id)
    if i then return i.name, i.iconID end
  end
  if GetSpellInfo then
    local name, _, icon = GetSpellInfo(id)
    return name, icon
  end
end

local function raceKey(faction, race)
  return race == "Skyborne" and "Skyborne" .. faction or race
end

local function fill(animate)
  local faction = ns.GUIDE_FACTIONS[view.faction]
  local race = view.race and ns.GUIDE_RACES[raceKey(view.faction, view.race)]
  local hc = view.hardcore

  -- header
  panel.hero.name:SetText(race and L[race.name] or L[view.faction])
  panel.hero.sub:SetText(race and L[view.faction] or L["Faction guide"])
  local col = faction.color
  if not atlas(panel.hero.art, race and race.art and "charactercreate-startingzone-" .. race.art
      or not race and "pvpqueue-bg-" .. view.faction:lower() or nil) then
    panel.hero.art:SetTexture("Interface\\Buttons\\WHITE8x8")
    S.Gradient(panel.hero.art, { col[1] * 0.35, col[2] * 0.35, col[3] * 0.35, 1 }, { 0.02, 0.02, 0.03, 1 })
  else
    panel.hero.art:SetVertexColor(1, 1, 1, 1)
  end
  panel.hero.tint:SetVertexColor(hc and 0.5 or 0, 0, 0, hc and 0.35 or 0.1)
  if not atlas(panel.hero.icon, race and "raceicon128-" .. race.icon .. "-male" or faction.emblem) then
    panel.hero.icon:SetTexture(ns.ADDON_ICON)
  end
  panel.hero.halo:SetVertexColor(col[1], col[2], col[3])
  panel.hero.embers:SetOn(hc)
  panel.hero.motes:SetOn(not hc)

  -- buttons
  for id, b in pairs(panel.factions) do b:Select(id == view.faction) end
  panel.modes.normal:Select(not hc)
  panel.modes.hardcore:Select(hc)
  for i, b in ipairs(panel.races) do
    local r = i > 1 and faction.races[i - 1] or nil
    b.race = r
    local g = r and ns.GUIDE_RACES[raceKey(view.faction, r)]
    b.label = g and L[g.name] or L["Faction guide"]
    if not atlas(b.icon, g and "raceicon128-" .. g.icon .. "-male" or faction.emblem) then
      b.icon:SetTexture(ns.ADDON_ICON)
    end
    b:Select(r == view.race)
  end

  -- page
  for kind, list in pairs(pools) do
    used[kind] = 0
    for _, w in ipairs(list) do w:Hide() end
  end
  y, col = 4, 0
  local skip = {}
  if hc then for _, key in ipairs(ns.GUIDE_SKIP[view.faction]) do skip[key] = true end end

  if race then
    addText(L[race.start])
    local name, icon = spellInfo(race.racial)
    addText((icon and ("|T%s:14:14:0:0:64:64:5:59:5:59|t "):format(icon) or "") .. S.HEX .. (name or L["Your racial"]) .. "|r  "
      .. L[race.help], C.muted)
    if hc then addText(L[ns.GUIDE_RULES.hardcore[3]], C.bad, C.bad) end
    local first = race.first or faction.first
    addStage(L["Levels %s"]:format("1-20"), hc and safeOrder(first, skip) or first)
    for _, stage in ipairs(ns.GUIDE_STAGES) do
      local keys = stage[2]
      if hc then -- lowest advised level first
        keys = {}
        for i, key in ipairs(stage[2]) do keys[i] = key end
        table.sort(keys, function(a, b)
          local x, z = ns.BOOK_INFO[a].hc, ns.BOOK_INFO[b].hc
          if x ~= z then return x < z end
          return a < b
        end)
      end
      addStage(L["Levels %s"]:format(stage[1]), keys)
    end
    if hc then addStage(L["To leave aside"], ns.GUIDE_SKIP[view.faction]) end
  else
    addHead(L["The library"])
    addText(L[faction.hand])
    addPlace(faction.library, "INV_Misc_Book_09")
    addHead(hc and L["Rules to stay alive"] or L["Good to know"])
    for _, line in ipairs(ns.GUIDE_RULES[hc and "hardcore" or "normal"]) do
      addText(L[line], nil, hc and C.bad or C.gold)
    end
    if hc then addStage(L["To leave aside"], ns.GUIDE_SKIP[view.faction]) end
    addHead(L["Choose your race for the full path"])
  end
  endRow()
  content:SetHeight(y + 8)

  if animate then
    panel.scroll.bar:SetValue(0)
    content:SetAlpha(0)
    S.FadeTo(content, 1, 0.35)
    S.Tween(panel.hero.icon, { dur = 0.45, from = 34, to = panel.hero.size or 58, ease = "outBack",
      set = function(v) panel.hero.icon:SetSize(v, v) end })
  end
end

function ns.RefreshGuides()
  if panel and panel:IsShown() then fill() end
end

-- shows the page of a faction and a race (nil: the faction's own)
function ns.SetGuide(faction, race, hardcore)
  view.faction, view.race = faction, race
  if hardcore ~= nil then view.hardcore = hardcore end
  if panel then fill(panel:IsShown()) end
end

-- Buttons ----------------------------------------------------------------------
-- rounded choice with an icon or a text, lit when selected
local function choice(parent, w, h, onClick)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(w, h)
  S.Rounded(b, 7, C.btn1, C.btn2, C.trim)
  b.glow = b:CreateTexture(nil, "BACKGROUND", nil, 3)
  b.glow:SetPoint("TOPLEFT", 3, -3)
  b.glow:SetPoint("BOTTOMRIGHT", -3, 3)
  S.Gradient(b.glow, { C.glow[1], C.glow[2], C.glow[3], 0.05 }, { C.glow[1], C.glow[2], C.glow[3], 0.42 })
  b.glow:SetAlpha(0)
  b:SetScript("OnEnter", function(self)
    if not self.on then S.FadeTo(self.glow, 0.6, 0.12) end
    if self.label then
      GameTooltip:SetOwner(self, "ANCHOR_TOP")
      GameTooltip:AddLine(self.label, 1, 1, 1)
      GameTooltip:Show()
    end
  end)
  b:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
    if not self.on then S.FadeTo(self.glow, 0, 0.25) end
  end)
  b:SetScript("OnClick", onClick)
  function b:Select(on)
    self.on = on
    S.FadeTo(self.glow, on and 1 or 0, 0.2)
    self:SetBorderColor(S.Color(on and C.gold or C.trim))
    if self.text then self.text:SetTextColor(S.Color(on and C.text or C.muted)) end
    if self.icon then
      self.icon:SetDesaturated(not on)
      self.icon:SetAlpha(on and 1 or 0.7)
    end
  end
  return b
end

local function textChoice(parent, w, h, icon, isAtlas, text, onClick)
  local b = choice(parent, w, h, onClick)
  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetSize(h - 8, h - 8)
  b.text = S.Text(b, 12)
  b.text:SetText(text)
  S.FitText(b.text, w - h - 14, 12)
  b.text:SetWidth(math.min(w - h - 14, math.ceil(b.text:GetStringWidth()) + 2))
  b.text:SetPoint("CENTER", (h - 4) / 2, 0)
  b.icon:SetPoint("RIGHT", b.text, "LEFT", -5, 0)
  if isAtlas then
    if not atlas(b.icon, icon) then b.icon:SetTexture(ns.ADDON_ICON) end
  else
    b.icon:SetTexture(S.MEDIA .. icon)
  end
  return b
end

local function createHero(p, top)
  local hero = CreateFrame("Frame", nil, p)
  hero:SetPoint("TOPLEFT", 14, -top)
  hero:SetSize(INNER, 92)
  if S.FOREVER then S.Box(hero, { 0, 0, 0, 1 }, C.trim) else S.Card(hero, 10) end
  local box = CreateFrame("Frame", nil, hero)
  local edge = S.FOREVER and 1 or 2
  box:SetPoint("TOPLEFT", edge, -edge)
  box:SetPoint("BOTTOMRIGHT", -edge, edge)
  if box.SetClipsChildren then pcall(box.SetClipsChildren, box, true) end
  local clip = CreateFrame("Frame", nil, box) -- (a frame clips its children, not its own textures)
  clip:SetAllPoints()
  hero.art = clip:CreateTexture(nil, "BACKGROUND")
  hero.art:SetSize(INNER, INNER * 0.65)
  hero.art:SetPoint("CENTER", 0, 0)
  hero.tint = clip:CreateTexture(nil, "BORDER")
  hero.tint:SetAllPoints()
  hero.tint:SetTexture("Interface\\Buttons\\WHITE8x8")
  local shade = clip:CreateTexture(nil, "BORDER", nil, 1)
  shade:SetAllPoints()
  S.Gradient(shade, { 0, 0, 0, 0.85 }, { 0, 0, 0, 0.05 }, true)

  -- the painting drifts slowly up and down
  local clock = 0
  clip:SetScript("OnUpdate", function(_, elapsed)
    clock = clock + elapsed
    hero.art:SetPoint("CENTER", 0, 22 * math.sin(clock * 0.18))
  end)
  hero.motes = S.Motes(clip, { n = 12, alpha = 0.55, level = 1 })
  hero.embers = S.Embers(clip, { n = 20, alpha = 0.8, level = 1 })

  local top2 = CreateFrame("Frame", nil, hero)
  top2:SetAllPoints()
  top2:SetFrameLevel(clip:GetFrameLevel() + 3)
  hero.halo = top2:CreateTexture(nil, "BACKGROUND")
  hero.halo:SetTexture(S.MEDIA .. "Glow")
  hero.halo:SetBlendMode("ADD")
  hero.halo:SetSize(120, 120)
  hero.halo:SetPoint("CENTER", top2, "LEFT", 46, 0)
  hero.halo:SetAlpha(0.7)
  hero.icon = top2:CreateTexture(nil, "ARTWORK")
  hero.icon:SetSize(58, 58)
  hero.icon:SetPoint("CENTER", top2, "LEFT", 46, 0)
  hero.name = S.Text(top2, 20, "text")
  hero.name:SetPoint("TOPLEFT", 90, -24)
  hero.name:SetWidth(INNER - 100)
  hero.name:SetWordWrap(false)
  hero.sub = S.Text(top2, 12, "gold")
  hero.sub:SetPoint("TOPLEFT", hero.name, "BOTTOMLEFT", 0, -5)
  return hero
end

function ns.CreateGuidesTab(f)
  for _, b in ipairs(ns.BOOKS) do byKey[b.key] = b end
  -- (the window can be built again, in the colors of another mode)
  pools = { text = {}, row = {}, head = {} }
  used = { text = 0, row = 0, head = 0 }

  local modern = ns.Modern and ns.Modern()
  if modern then -- (default theme: a page of the window)
    PANEL_W = ns.PAGE_W
    INNER = PANEL_W - 28
    ROW_H, cols = 40, 2
  end
  rowW = (INNER - 14 - (cols - 1) * 12) / cols
  panel = ns.CreateSidePanel(f, L["Guides"], PANEL_W)
  panel:SetHeight(ns.WINDOW_H + panel.shift)
  local top = 48 + panel.shift

  -- default theme: a large banner with the races on it, then the faction and the mode on one line
  if modern then
    panel.hero = createHero(panel, top)
    panel.hero:SetHeight(150)
    panel.hero.size = 88
    S.Mask(panel.hero.icon:GetParent(), panel.hero.icon, "Circle")
    panel.hero.halo:SetSize(190, 190)
    panel.hero.halo:SetPoint("CENTER", panel.hero, "LEFT", 72, 0)
    panel.hero.icon:SetPoint("CENTER", panel.hero, "LEFT", 72, 0)
    panel.hero.name:SetFontObject(S.Font(28))
    panel.hero.name:SetPoint("TOPLEFT", 140, -34)
  end

  -- faction, race, mode
  panel.factions = {}
  local half = (INNER - 8) / 2
  if modern then half, top = (INNER - 24) / 4, top + 162 end
  for i, id in ipairs(FACTIONS) do
    local b = textChoice(panel, half, 30, ns.GUIDE_FACTIONS[id].emblem, true, L[id], function() ns.SetGuide(id, nil) end)
    b:SetPoint("TOPLEFT", 14 + (i - 1) * (half + 8), -top)
    panel.factions[id] = b
  end
  if not modern then top = top + 38 end
  panel.races = {}
  local size = modern and 40 or (INNER - 5 * 6) / 6
  for i = 1, 6 do
    local b
    b = choice(panel, size, size, function() ns.SetGuide(view.faction, b.race) end)
    if modern then
      b:SetPoint("BOTTOMLEFT", panel.hero, "BOTTOMLEFT", 140 + (i - 1) * (size + 6), 18)
      b:SetFrameLevel(panel.hero:GetFrameLevel() + 12)
    else
      b:SetPoint("TOPLEFT", 14 + (i - 1) * (size + 6), -top)
    end
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("TOPLEFT", 5, -5)
    b.icon:SetPoint("BOTTOMRIGHT", -5, 5)
    panel.races[i] = b
  end
  if not modern then
    top = top + size + 8
    panel.hero = createHero(panel, top)
    top = top + 100
  end
  panel.modes = {
    normal = textChoice(panel, half, 26, "Shield", false, L["Normal"], function() ns.SetGuide(view.faction, view.race, false) end),
    hardcore = textChoice(panel, half, 26, "Skull", false, L["Hardcore"], function() ns.SetGuide(view.faction, view.race, true) end),
  }
  local modeX = modern and 14 + 2 * (half + 8) or 14
  panel.modes.normal:SetPoint("TOPLEFT", modeX, -top)
  panel.modes.hardcore:SetPoint("TOPLEFT", modeX + half + 8, -top)
  if modern then panel.modes.normal:SetHeight(30); panel.modes.hardcore:SetHeight(30); top = top + 8 end
  top = top + 34

  local scroll
  scroll, content = S.Scroll(panel)
  scroll:SetPoint("TOPLEFT", 14, -top)
  scroll:SetPoint("BOTTOMRIGHT", -24, 14)
  content:SetWidth(INNER - 14)
  panel.scroll = scroll

  if not view.faction then
    view.faction = myFaction()
    local _, race = UnitRace("player")
    for _, r in ipairs(ns.GUIDE_FACTIONS[view.faction].races) do
      if r == race then view.race = r end
    end
  end
  view.hardcore = ns.IsHardcore()
  panel:HookScript("OnShow", function() fill(true) end)
  ns.AddSideTab(f, "guides", "Interface\\Icons\\INV_Misc_Book_11",
    L["Guides"], L["Your path, faction by faction and race by race, in normal and in hardcore mode"], panel)
end
