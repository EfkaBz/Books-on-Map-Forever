-- Books on map (Forever): the first launch (/bom intro to see it again): a wide window opens like a curtain, the
-- player picks a faction, then the normal or the hardcore mode, and its sides close on the main window
local _, ns = ...
local L = ns.L
local S = ns.Skin
local C, MEDIA = S.C, S.MEDIA

local WIDTH = 1060
local CARD_W, CARD_H = 344, 440
local BLUE, RED, GOLD, WHITE = { 0.3, 0.62, 1 }, { 1, 0.26, 0.14 }, { 1, 0.78, 0.35 }, { 1, 1, 1 }

local SIDES = {
  { id = "Alliance", art = "charactercreate-startingzone-human", col = BLUE, bg = { 0.03, 0.09, 0.24, 1 } },
  { id = "Horde", art = "charactercreate-startingzone-orc", col = RED, bg = { 0.24, 0.04, 0.02, 1 } },
}

local MODES = {
  { id = "normal", title = "Normal", chips = "PvE, PvP, roleplay", logo = "logo", col = BLUE,
    top = { 0.05, 0.12, 0.25, 1 }, bottom = { 0.02, 0.04, 0.09, 1 }, lines = {
      "The fastest path through the library books",
      "Every zone, even the cities of the other faction",
      "Death only costs the way back" } },
  { id = "hardcore", title = "Hardcore", chips = "One life", logo = "logo_hc", col = RED,
    top = { 0.24, 0.04, 0.04, 1 }, bottom = { 0.05, 0.015, 0.015, 1 }, lines = {
      "A safer path, level by level",
      "The dangers of every book, from one to three skulls",
      "The three most exposed books are left aside" } },
}

local frame

local function sound(name)
  local id = SOUNDKIT and SOUNDKIT[name]
  if id then pcall(PlaySound, id) end
end

local function glowTex(parent, layer, sub, file, col, alpha)
  local t = parent:CreateTexture(nil, layer, nil, sub)
  t:SetTexture(MEDIA .. file)
  t:SetBlendMode("ADD")
  t:SetVertexColor(col[1], col[2], col[3])
  t:SetAlpha(alpha)
  return t
end

-- a frame clips its children, not its own textures: the clipping one, and the one to draw in
local function clipped(parent)
  local c = CreateFrame("Frame", nil, parent)
  if c.SetClipsChildren then pcall(c.SetClipsChildren, c, true) end
  local inner = CreateFrame("Frame", nil, c)
  inner:SetAllPoints()
  inner:EnableMouse(false)
  return c, inner
end

-- white flash over the whole window
local function flash(f, col, alpha)
  f.flash:SetColorTexture(col[1], col[2], col[3], 1)
  S.Tween(f.flash, { dur = 0.55, from = alpha or 0.5, to = 0, set = function(v) f.flash:SetAlpha(v) end })
end

-- Step 1: factions --------------------------------------------------------------
local function createSide(f, stage, data, index)
  local s = CreateFrame("Button", nil, stage)
  if s.SetClipsChildren then pcall(s.SetClipsChildren, s, true) end
  s.data = data
  if index == 1 then
    s:SetPoint("TOPLEFT"); s:SetPoint("BOTTOMLEFT")
  else
    s:SetPoint("TOPRIGHT"); s:SetPoint("BOTTOMRIGHT")
  end

  local back = CreateFrame("Frame", nil, s) -- (clipped, unlike the textures of s itself)
  back:SetAllPoints()
  back:EnableMouse(false)
  local bg = back:CreateTexture(nil, "BACKGROUND", nil, -8)
  bg:SetAllPoints()
  bg:SetColorTexture(S.Color(data.bg))
  s.art = back:CreateTexture(nil, "BACKGROUND", nil, -7)
  s.art:SetPoint("CENTER")
  s.artH = math.max(f.h, f.w * 0.65) * 1.05
  s.art:SetSize(s.artH / 0.65, s.artH)
  if not ns.SetAtlasIf(s.art, data.art) then s.art:Hide() end
  local tint = back:CreateTexture(nil, "BACKGROUND", nil, -6)
  tint:SetAllPoints()
  S.Gradient(tint, { data.bg[1], data.bg[2], data.bg[3], 0.35 }, { data.bg[1] * 0.5, data.bg[2] * 0.5, data.bg[3] * 0.5, 0.95 })
  s.dark = back:CreateTexture(nil, "BACKGROUND", nil, -5)
  s.dark:SetAllPoints()
  s.dark:SetColorTexture(0, 0, 0, 1)
  s.dark:SetAlpha(0.25)

  local box = CreateFrame("Frame", nil, s) -- emblem, name and races: fades with the choice
  box:SetSize(300, 420)
  box:SetPoint("CENTER", index == 1 and -26 or 26, 0)
  box:SetFrameLevel(back:GetFrameLevel() + 4)
  box:EnableMouse(false)
  s.box = box
  s.rays = glowTex(box, "BACKGROUND", 0, "Rays", data.col, 0.25)
  s.rays:SetSize(460, 460)
  s.rays:SetPoint("CENTER", 0, 50)
  S.Spin(box, s.rays, index == 1 and 0.12 or -0.12)
  s.halo = glowTex(box, "BACKGROUND", 1, "Glow", data.col, 0.55)
  s.halo:SetSize(330, 330)
  s.halo:SetPoint("CENTER", 0, 50)
  s.emblem = box:CreateTexture(nil, "ARTWORK")
  s.emblem:SetPoint("CENTER", 0, 50)
  if not ns.SetAtlasIf(s.emblem, ns.GUIDE_FACTIONS[data.id].emblem) then s.emblem:SetTexture(ns.ADDON_ICON) end
  function s.size(v) s.scale = v; s.emblem:SetSize(168 * v, 198 * v) end
  s.size(1)

  local name = S.Text(box, 30, "text")
  name:SetPoint("TOP", box, "CENTER", 0, -62)
  name:SetText(L[data.id])
  local rule = S.Rule(box, data.col, 0.9)
  rule:SetSize(230, 1)
  rule:SetPoint("TOP", name, "BOTTOM", 0, -8)
  local races = ns.GUIDE_FACTIONS[data.id].races
  for i, r in ipairs(races) do
    local g = ns.GUIDE_RACES[r] or ns.GUIDE_RACES["Skyborne" .. data.id]
    local t = box:CreateTexture(nil, "ARTWORK")
    t:SetSize(36, 36)
    t:SetPoint("TOP", rule, "BOTTOM", (i - (#races + 1) / 2) * 43, -12)
    if not ns.SetAtlasIf(t, "raceicon128-" .. g.icon .. "-male") then t:Hide() end
  end
  if UnitFactionGroup("player") == data.id then
    local mine = S.Text(box, 12, "text")
    mine:SetPoint("TOP", rule, "BOTTOM", 0, -58)
    mine:SetTextColor(data.col[1] * 0.5 + 0.5, data.col[2] * 0.5 + 0.5, data.col[3] * 0.5 + 0.5)
    mine:SetText(L["Your character"])
  end
  if index == 1 then
    S.Motes(back, { n = 26, level = 1, alpha = 0.7, colors = { BLUE, { 0.7, 0.88, 1 } }, vy = { 8, 28 } })
  else
    S.Embers(back, { n = 34, level = 1, alpha = 0.8 })
  end

  s:SetScript("OnEnter", function(self)
    if f.step ~= 1 then return end
    f:Lean(index == 1 and 0.57 or 0.43)
    S.FadeTo(self.dark, 0, 0.25)
    S.FadeTo(f.sides[3 - index].dark, 0.55, 0.25)
    S.FadeTo(self.halo, 0.95, 0.25)
    S.Tween(self.box, { dur = 0.35, from = self.scale, to = 1.14, ease = "outBack", set = self.size })
  end)
  s:SetScript("OnLeave", function(self)
    if f.step ~= 1 then return end
    f:Lean(0.5)
    S.FadeTo(self.dark, 0.25, 0.3)
    S.FadeTo(f.sides[3 - index].dark, 0.25, 0.3)
    S.FadeTo(self.halo, 0.55, 0.3)
    S.Tween(self.box, { dur = 0.3, from = self.scale, to = 1, set = self.size })
  end)
  s:SetScript("OnClick", function() f:PickFaction(index) end)
  return s
end

-- Step 2: normal or hardcore ------------------------------------------------------
local function createCard(f, parent, data, index)
  local c = CreateFrame("Button", nil, parent)
  c:SetSize(CARD_W, CARD_H)
  c.x = (index == 1 and -1 or 1) * (CARD_W / 2 + 18)
  c.data = data
  S.Shadow(c, 18, 0.7, data.col)
  S.Rounded(c, 12, data.top, data.bottom, data.col)
  c:SetBorderColor(data.col[1], data.col[2], data.col[3], 0.55)

  local clip, fx = clipped(c)
  clip:SetPoint("TOPLEFT", 3, -3)
  clip:SetPoint("BOTTOMRIGHT", -3, 3)
  if data.id == "hardcore" then
    local smoke = glowTex(fx, "BACKGROUND", 1, "Smoke", { 0.8, 0.1, 0.05 }, 0.4)
    smoke:SetSize(620, 620)
    smoke:SetPoint("CENTER", fx, "BOTTOM", 0, 60)
    S.Spin(fx, smoke, 0.06)
    S.Embers(fx, { n = 30, alpha = 0.85 })
  else
    S.Motes(fx, { n = 20, alpha = 0.6, colors = { BLUE, { 0.7, 0.9, 1 } }, vy = { 8, 24 } })
  end
  local rays = glowTex(fx, "BACKGROUND", 2, "Rays", data.col, 0.3)
  rays:SetSize(380, 380)
  rays:SetPoint("CENTER", c, "TOP", 0, -112)
  S.Spin(fx, rays, index == 1 and 0.15 or -0.15)
  c.halo = glowTex(fx, "BACKGROUND", 3, "Glow", data.col, 0.45)
  c.halo:SetSize(300, 300)
  c.halo:SetPoint("CENTER", c, "TOP", 0, -112)

  local top = CreateFrame("Frame", nil, c)
  top:SetAllPoints()
  top:SetFrameLevel(fx:GetFrameLevel() + 3)
  top:EnableMouse(false)
  c.logo = top:CreateTexture(nil, "ARTWORK")
  c.logo:SetTexture("Interface\\AddOns\\Books_on_map_Forever\\adds\\" .. data.logo)
  c.logo:SetPoint("CENTER", c, "TOP", 0, -112)
  function c.size(v) c.scale = v; c.logo:SetSize(172 * v, 172 * v) end
  c.size(1)

  local title = S.Text(top, 26, "text")
  title:SetPoint("TOP", 0, -212)
  title:SetText(L[data.title])
  local chips = S.Text(top, 13, "text")
  chips:SetPoint("TOP", title, "BOTTOM", 0, -4)
  chips:SetTextColor(data.col[1] * 0.6 + 0.4, data.col[2] * 0.6 + 0.4, data.col[3] * 0.6 + 0.4)
  chips:SetText(L[data.chips])
  local rule = S.Rule(top, data.col, 0.9)
  rule:SetPoint("TOPLEFT", 30, -274)
  rule:SetPoint("TOPRIGHT", -30, -274)
  local prev
  for _, line in ipairs(data.lines) do
    local t = S.Text(top, 13, "text")
    t:SetWidth(CARD_W - 74)
    t:SetWordWrap(true)
    if prev then t:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -9) else t:SetPoint("TOPLEFT", 50, -290) end
    t:SetText(L[line])
    local dot = top:CreateTexture(nil, "ARTWORK")
    dot:SetTexture(MEDIA .. (data.id == "hardcore" and "Skull" or "Star"))
    dot:SetSize(14, 14)
    dot:SetPoint("TOPRIGHT", t, "TOPLEFT", -7, 0)
    dot:SetVertexColor(data.col[1] * 0.7 + 0.3, data.col[2] * 0.7 + 0.3, data.col[3] * 0.7 + 0.3)
    prev = t
  end
  if (data.id == "hardcore") == ns.DetectedHardcore() then
    local here = S.Text(top, 11, "text")
    here:SetPoint("BOTTOM", 0, 14)
    here:SetTextColor(S.Color({ 0.75, 0.82, 0.9, 1 }))
    here:SetText(L["The mode of this realm"])
  end

  c:SetScript("OnEnter", function(self)
    if f.step ~= 2 then return end
    S.FadeTo(self.halo, 0.95, 0.2)
    self:SetBorderColor(data.col[1] * 0.6 + 0.4, data.col[2] * 0.6 + 0.4, data.col[3] * 0.6 + 0.4, 1)
    S.Tween(self.logo, { dur = 0.35, from = self.scale, to = 1.1, ease = "outBack", set = self.size })
    S.FadeTo(f.cards[3 - index], 0.55, 0.25)
  end)
  c:SetScript("OnLeave", function(self)
    if f.step ~= 2 then return end
    S.FadeTo(self.halo, 0.45, 0.3)
    self:SetBorderColor(data.col[1], data.col[2], data.col[3], 0.55)
    S.Tween(self.logo, { dur = 0.3, from = self.scale, to = 1, set = self.size })
    S.FadeTo(f.cards[3 - index], 1, 0.25)
  end)
  c:SetScript("OnClick", function() f:PickMode(index) end)
  c.slide, c.dx = {}, 0 -- (its own animation key: hovering the card, which fades its halo, must not stop the slide)
  function c:Place(dx) self.dx = dx; self:ClearAllPoints(); self:SetPoint("CENTER", parent, "CENTER", self.x + dx, -4) end
  return c
end

-- "books only" or everything: two small buttons under the cards
local function createContent(f, parent)
  local bar = CreateFrame("Frame", nil, parent)
  bar:SetSize(480, 28)
  bar:SetPoint("BOTTOM", 0, 20)
  local buttons = {}
  local function refresh()
    for _, b in ipairs(buttons) do
      local on = ns.AllModules(b.all)
      b:SetAlpha(on and 1 or 0.5)
    end
  end
  for i, d in ipairs({ { false, "Books only", "The books, the route and the rewards. Nothing else." },
    { true, "Everything", "Exploration, group, guild, history and characters too." } }) do
    local b = S.Button(bar, L[d[2]], 190, 26, function()
      ns.SetAllModules(d[1])
      refresh()
    end)
    b.all = d[1]
    b:SetPoint(i == 1 and "RIGHT" or "LEFT", bar, "CENTER", i == 1 and -5 or 5, 0)
    b:HookScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_TOP")
      GameTooltip:AddLine(L[d[2]])
      GameTooltip:AddLine(L[d[3]], 1, 1, 1, true)
      GameTooltip:Show()
    end)
    b:HookScript("OnLeave", function() GameTooltip:Hide() end)
    buttons[i] = b
  end
  bar.Refresh = refresh
  return bar
end

-- Window ------------------------------------------------------------------------
local function create()
  if not S.FOREVER then WIDTH = 1200 end -- (its main window is wider: the sides still have a way to go)
  local f = CreateFrame("Frame", "BooksOnMapForeverIntro", UIParent)
  f.w = math.min(WIDTH, math.floor(UIParent:GetWidth()) - 40)
  f.h = ns.WINDOW_H + (S.FOREVER and 22 or 0) -- the height of the main window: only the sides move
  f:SetSize(f.w, f.h)
  f:SetPoint("CENTER")
  f:SetFrameStrata("FULLSCREEN_DIALOG")
  f:SetToplevel(true)
  f:EnableMouse(true)
  f:Hide()
  S.Shadow(f, 22, 0.75, C.halo)
  S.Rounded(f, 12, C.bg1, C.bg2, C.trim)
  -- closed by the player (Skip, Escape): the only way, with a chosen mode, for the intro not to come back
  function f:Dismiss()
    self.finished = true
    S.Close(self)
  end
  f.close = { Click = function() f:Dismiss() end } -- (what Escape calls, Gamepad.lua)
  ns.CloseWithEscape(f)

  local stage = clipped(f)
  stage:SetPoint("TOPLEFT", 4, -4)
  stage:SetPoint("BOTTOMRIGHT", -4, 4)
  f.stage = stage
  f.split = 0.5
  f.sides = {}
  for i, data in ipairs(SIDES) do f.sides[i] = createSide(f, stage, data, i) end
  local function layout()
    local w = stage:GetWidth()
    if w < 2 then return end
    f.sides[1]:SetWidth(math.max(0.01, w * f.split))
    f.sides[2]:SetWidth(math.max(0.01, w * (1 - f.split)))
    f.seam:SetPoint("CENTER", stage, "LEFT", w * f.split, 0)
  end
  function f:Lean(to, dur, done)
    S.Tween(self.sides, { dur = dur or 0.4, from = self.split, to = to, ease = "inOutCubic",
      set = function(v) self.split = v; layout() end, done = done })
  end

  -- the seam between the two factions: a line of light and the logo of the addon
  local seam = CreateFrame("Frame", nil, stage)
  seam:SetSize(180, f.h)
  seam:SetFrameLevel(stage:GetFrameLevel() + 8)
  seam:EnableMouse(false)
  f.seam = seam
  local line = seam:CreateTexture(nil, "BACKGROUND")
  line:SetSize(2, f.h)
  line:SetPoint("CENTER")
  line:SetColorTexture(1, 0.86, 0.5, 0.9)
  local beam = glowTex(seam, "BACKGROUND", 1, "Glow", GOLD, 0.5)
  beam:SetSize(70, f.h * 1.3)
  beam:SetPoint("CENTER")
  local ring = glowTex(seam, "ARTWORK", 0, "Ring", GOLD, 0.8)
  ring:SetSize(182, 182)
  ring:SetPoint("CENTER")
  local star = glowTex(seam, "ARTWORK", -1, "Rays", GOLD, 0.45)
  star:SetSize(330, 330)
  star:SetPoint("CENTER")
  S.Spin(seam, star, 0.25)
  f.logo = seam:CreateTexture(nil, "OVERLAY")
  f.logo:SetTexture("Interface\\AddOns\\Books_on_map_Forever\\adds\\logo")
  f.logo:SetPoint("CENTER")
  f.logo:SetSize(142, 142)
  stage:SetScript("OnSizeChanged", layout)

  -- title strip and footer, over everything
  local over = CreateFrame("Frame", nil, stage)
  over:SetAllPoints()
  over:SetFrameLevel(stage:GetFrameLevel() + 30)
  over:EnableMouse(false)
  f.over = over
  local strip = over:CreateTexture(nil, "BACKGROUND")
  strip:SetPoint("TOPLEFT"); strip:SetPoint("TOPRIGHT")
  strip:SetHeight(110)
  S.Gradient(strip, { 0, 0, 0, 0.9 }, { 0, 0, 0, 0 })
  f.title = S.Text(over, 28, "text")
  f.title:SetPoint("TOP", 0, -26)
  f.title:SetJustifyH("CENTER")
  f.skip = S.Button(over, L["Skip"], 100, 24, function() f:Dismiss() end)
  f.skip:SetPoint("BOTTOMRIGHT", -16, 20)
  f.back = S.Button(over, L["Back"], 100, 24, function() f:ShowFactions() end)
  f.back:SetPoint("BOTTOMLEFT", 16, 20)
  f.lang = ns.LanguageSelector(over)
  f.lang:SetPoint("TOPRIGHT", -16, -16)

  -- the modes
  local modes = CreateFrame("Frame", nil, stage)
  modes:SetAllPoints()
  modes:SetFrameLevel(stage:GetFrameLevel() + 14)
  local shade = modes:CreateTexture(nil, "BACKGROUND")
  shade:SetAllPoints()
  shade:SetColorTexture(0, 0, 0, 0.55)
  modes:EnableMouse(true)
  modes:Hide()
  f.modes = modes
  f.cards = {}
  for i, data in ipairs(MODES) do f.cards[i] = createCard(f, modes, data, i) end
  f.content = createContent(f, modes)

  -- the last scene: the colors of the main window, and the logo
  local final = CreateFrame("Frame", nil, stage)
  final:SetAllPoints()
  final:SetFrameLevel(stage:GetFrameLevel() + 40)
  final:Hide()
  f.final = final
  final.bg = final:CreateTexture(nil, "BACKGROUND")
  final.bg:SetAllPoints()
  final.rays = glowTex(final, "BORDER", 0, "Rays", GOLD, 0.5)
  final.rays:SetSize(620, 620)
  final.rays:SetPoint("CENTER", 0, 40)
  S.Spin(final, final.rays, 0.3)
  final.ring = glowTex(final, "BORDER", 1, "Ring", GOLD, 0)
  final.ring:SetPoint("CENTER", 0, 40)
  final.logo = final:CreateTexture(nil, "ARTWORK")
  final.logo:SetPoint("CENTER", 0, 40)
  final.text = S.Text(final, 20, "text")
  final.text:SetPoint("CENTER", 0, -110)
  final.text:SetJustifyH("CENTER")
  final.motes = S.Motes(final, { n = 26, alpha = 0.6, vy = { 10, 34 } })
  final.embers = S.Embers(final, { n = 34, alpha = 0.8 })

  local fl = CreateFrame("Frame", nil, stage)
  fl:SetAllPoints()
  fl:SetFrameLevel(stage:GetFrameLevel() + 60)
  fl:EnableMouse(false)
  f.flash = fl:CreateTexture(nil, "OVERLAY")
  f.flash:SetAllPoints()
  f.flash:SetAlpha(0)

  function f:SetTitle(text)
    self.title:SetText(text)
    self.title:SetAlpha(0)
    S.FadeTo(self.title, 1, 0.5)
  end

  function f:ShowFactions()
    self.step = 1
    self:SetTitle(L["Choose your faction"])
    self.back:Hide()
    S.FadeTo(self.modes, 0, 0.25, function() self.modes:Hide() end)
    self.seam:Show()
    S.FadeTo(self.seam, 1, 0.3)
    for _, s in ipairs(self.sides) do
      s:EnableMouse(true)
      S.FadeTo(s.box, 1, 0.4)
      S.FadeTo(s.dark, 0.25, 0.4)
      s.halo:SetAlpha(0.55)
      s.size(1)
    end
    self:Lean(0.5, 0.6)
  end

  function f:PickFaction(index)
    if self.step ~= 1 then return end
    self.step = 0 -- (no click while it moves)
    local data = SIDES[index]
    self.faction = data.id
    sound("IG_CHARACTER_INFO_OPEN")
    flash(self, data.col, 0.45)
    S.Burst(self.stage, 0, 50, { rel = self.sides[index].box, n = 60, speed = 380, life = 1.4, level = 50,
      colors = { data.col, GOLD, WHITE }, size = { 10, 30 } })
    for _, s in ipairs(self.sides) do s:EnableMouse(false) end
    S.FadeTo(self.sides[index].dark, 0, 0.3)
    S.FadeTo(self.title, 0, 0.3)
    S.FadeTo(self.seam, 0, 0.45, function() self.seam:Hide() end)
    self:Lean(index == 1 and 1 or 0, 0.75, function() if self:IsShown() then self:ShowModes(index) end end)
  end

  function f:ShowModes(index)
    self.step = 2
    self:SetTitle(L["Choose your adventure"])
    self.back:Show()
    S.FadeTo(self.sides[index].box, 0, 0.3)
    self.content.Refresh()
    self.modes:SetAlpha(0)
    self.modes:Show()
    S.FadeTo(self.modes, 1, 0.35)
    for i, c in ipairs(self.cards) do
      local from = i == 1 and -140 or 140
      c:SetAlpha(1)
      c:EnableMouse(true)
      c.halo:SetAlpha(0.45)
      c.size(1)
      c:Place(from)
      S.Tween(c.slide, { dur = 0.6, from = from, to = 0, ease = "outBack", set = function(v) c:Place(v) end })
    end
  end

  function f:PickMode(index)
    if self.step ~= 2 then return end
    self.step = 3
    self.finished = true
    local c, data = self.cards[index], MODES[index]
    local before = ns.IsHardcore()
    ns.SetMode(data.id)
    if ns.IsHardcore() ~= before then ns.RebuildWindow() end
    sound(data.id == "hardcore" and "RAID_WARNING" or "IG_QUEST_LIST_COMPLETE")
    flash(self, data.col, 0.55)
    S.Burst(self.stage, 0, 108, { rel = c, n = 80, speed = 460, life = 1.5, level = 50,
      colors = { data.col, GOLD, data.id == "hardcore" and RED or WHITE }, size = { 10, 32 }, tex = data.id == "hardcore" and "Ember" or "Star" })
    for _, o in ipairs(self.cards) do o:EnableMouse(false) end
    S.FadeTo(self.cards[3 - index], 0, 0.25)
    S.FadeTo(self.title, 0, 0.3)
    S.FadeTo(self.content, 0, 0.25)
    self.back:Hide()
    self.skip:Hide()
    self.lang:Hide()
    S.Tween(c.slide, { dur = 0.5, from = c.dx, to = -c.x, ease = "inOutCubic", set = function(v) c:Place(v) end,
      done = function() if self:IsShown() then self:Ready(data) end end })
  end

  -- the logo of the mode, then the sides close
  function f:Ready(data)
    local fin = self.final
    if S.FOREVER then fin.bg:SetColorTexture(0.05, 0.035, 0.025, 1)
    else S.Gradient(fin.bg, C.bg1, C.bg2) end
    fin.logo:SetTexture("Interface\\AddOns\\Books_on_map_Forever\\adds\\" .. data.logo)
    fin.rays:SetVertexColor(data.col[1], data.col[2], data.col[3])
    fin.ring:SetVertexColor(data.col[1], data.col[2], data.col[3])
    fin.text:SetText(L["Your library is ready"])
    fin.motes:SetOn(data.id ~= "hardcore")
    fin.embers:SetOn(data.id == "hardcore")
    self:SetBorderColor(S.Color(S.FOREVER and { 1, 1, 1, 1 } or C.trim))
    for _, r in ipairs({ self.shadow:GetRegions() }) do r:SetVertexColor(C.halo[1], C.halo[2], C.halo[3], 0.75) end
    fin:SetAlpha(0)
    fin:Show()
    S.FadeTo(fin, 1, 0.3)
    S.Tween(fin.logo, { dur = 0.6, from = 60, to = 210, ease = "outBack", set = function(v) fin.logo:SetSize(v, v) end })
    S.Tween(fin.ring, { dur = 0.9, from = 0, to = 1, set = function(v)
      fin.ring:SetSize(120 + 560 * v, 120 + 560 * v)
      fin.ring:SetAlpha(0.9 * (1 - v))
    end })
    self.main = ns.PrepareWindow() -- (built now, while nothing moves)
    C_Timer.After(1.1, function() if self:IsShown() and self.step == 3 then self:Shrink() end end)
  end

  function f:Shrink()
    self.step = 4
    local main = self.main
    local x0, y0 = self:GetCenter()
    local x1, y1 = main:GetCenter()
    x1, y1 = x1 or x0, y1 or y0
    local w1 = main:GetWidth()
    sound("IG_MAINMENU_OPEN")
    S.FadeTo(self.final.text, 0, 0.35)
    S.Tween(self, { dur = 0.95, from = 0, to = 1, ease = "inOutCubic", set = function(v)
      self:SetWidth(self.w + (w1 - self.w) * v)
      self:ClearAllPoints()
      self:SetPoint("CENTER", UIParent, "CENTER", (x1 - x0) * v, (y1 - y0) * v)
    end, done = function()
      if not self:IsShown() then return end
      ns.db.sideTab = nil
      ns.RefreshSideTabs()
      main:Show()
      S.StopTween(main) -- (already in its place: no opening move)
      main:SetAlpha(1)
      if main.home then main:ClearAllPoints(); main:SetPoint(unpack(main.home, 1, 5)) end
      S.Burst(main, 0, 40, { n = 60, speed = 420, life = 1.4, level = 30, size = { 8, 26 },
        colors = S.HARDCORE and { RED, GOLD } or { BLUE, WHITE } })
      S.FadeTo(self, 0, 0.45, function() self:Hide() end)
      local faction = self.faction
      local _, race = UnitRace("player") -- (the window stays on the books; the guides tab is ready on that faction)
      ns.SetGuide(faction, UnitFactionGroup("player") == faction and ns.HasGuide(race) and race or nil, ns.IsHardcore())
    end })
  end

  f:SetScript("OnHide", function(self)
    for _, key in ipairs({ self, self.seam, self.sides, self.final }) do S.StopTween(key) end
    self:Hide() -- (when the whole interface was hidden, it would come back frozen)
    -- hidden by the game and not by the player (the cinematic of a new character): it plays again afterwards
    if not self.finished and ns.db.introPending then
      C_Timer.After(1, ns.StartIntro)
      return
    end
    ns.global.introSeen = true
    ns.db.introPending = nil
    if ns.global.welcomeSeen == nil then ns.global.welcomeSeen = ns.global.newsSeen or "intro" end
  end)
  return f
end

function ns.HasGuide(race)
  return race == "Skyborne" or (race and ns.GUIDE_RACES[race] ~= nil)
end

-- /bom intro, and the first launch
function ns.ShowIntro()
  if frame and frame:IsShown() then return end
  local open = BooksOnMapForeverOptions
  if open and open:IsShown() then open:Hide() end
  frame = frame or create()
  local f = frame
  f.finished = nil
  S.StopTween(f)
  f.final:Hide()
  f.modes:Hide()
  f.content:SetAlpha(1)
  f.final.text:SetAlpha(1)
  f.skip:Show()
  f.lang:Show()
  f.lang.Refresh()
  f:ClearAllPoints()
  f:SetPoint("CENTER")
  f:SetAlpha(1)
  f:SetWidth(160)
  f:Show()
  f:ShowFactions()
  sound("IG_MAINMENU_OPEN")
  -- the curtain opens
  S.Tween(f, { dur = 0.85, from = 160, to = f.w, ease = "inOutCubic", set = function(v) f:SetWidth(v) end,
    done = function() S.Burst(f.stage, 0, 0, { rel = f.seam, n = 40, speed = 300, level = 50, colors = { GOLD, WHITE } }) end })
  S.Tween(f.logo, { dur = 0.8, from = 40, to = 142, ease = "outBack", set = function(v) f.logo:SetSize(v, v) end })
end

-- the cinematic of a new character (or any other): the interface is hidden behind it
local function inCinematic()
  return not UIParent:IsVisible() or (InCinematic and InCinematic())
    or (CinematicFrame and CinematicFrame:IsShown()) or (MovieFrame and MovieFrame:IsShown())
end

-- first launch: never in the middle of a fight, nor during a cinematic
function ns.StartIntro()
  if not ns.db.introPending then return end -- (already seen in the meantime, with /bom intro)
  if InCombatLockdown() then C_Timer.After(5, ns.StartIntro) return end
  if inCinematic() then C_Timer.After(1, ns.StartIntro) return end
  ns.ShowIntro()
end
