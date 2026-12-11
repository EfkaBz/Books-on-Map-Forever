-- Books on map (Forever): "What's new" window. Shown once after an update (not on a first install:
-- the welcome page is shown then); /bom new shows it again.
-- A hero header (addon icon with a breathing halo, version pill, light sweep, sparks rising), then
-- one card per novelty, each in its own color: they slide in one after the other, their icon pops,
-- hover lights their border and halo.
local ADDON, ns = ...
local L = ns.L
local S = ns.Skin

local W = 640
local PAD = 18
local HERO_H = 104
local ICON = 40
local GAP = 10
local COLS = 2
local SPARKS = 14

-- the new things of this version: icon, title, text (English keys, translated in the locales),
-- color (a palette key of the skin)
local NEWS = {
  { "INV_Misc_Gear_01", "Gamepad",
    "Gamepad interface: the D-pad moves through the addon's windows (A presses, B closes) and the map cursor shows a book's tooltip. Five key bindings are in the game's key bindings (AddOns), one of them for the actions of the book under the map cursor.",
    "fill1" },
  { "INV_Misc_Book_09", "Alt Dashboard Forever",
    "Alt Dashboard Forever now has a Books tab: every library book of all your characters, side by side.",
    "ring" },
  { "INV_Misc_PocketWatch_01", "History tab",
    "A new tab next to the book list: the date each book was collected, your play sessions and your progress curve.",
    "gold" },
  { "INV_Misc_Bag_10", "Baganator",
    "Library books are marked with a small book in Baganator's bags. Greyed out: already handed in to the library.",
    "good" },
  { "INV_Letter_15", "New version alert",
    "When a guildmate or a group member has a newer version, a line in the chat tells you to update. /bom version off turns it off.",
    "gold1" },
  { "INV_Misc_Head_Human_01", "Characters tab",
    "All your characters in one tab: the books each one has, and the account's progress. Map pins tell which of your characters have a book.",
    "ring" },
  { "INV_Shirt_GuildTabard_01", "Guild leaderboard",
    "A Guild tab ranks the guildmates who have the addon, and the chat tells you when one of them reaches a reward goal.",
    "fill1" },
  { "INV_Scroll_03", "Book links in the chat",
    "Shift-click a book with the chat box open: players with the addon get a link with its place on the map.",
    "bad" },
}

local frame

local function version()
  local getMeta = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
  return getMeta(ADDON, "Version") or "?"
end

-- small rounded pill with a text (version, "NEW")
local function pill(parent, text, size, col)
  local p = CreateFrame("Frame", nil, parent)
  S.Rounded(p, 6, S.C.pill1, S.C.pill2, col or S.C.gold)
  p.text = S.Text(p, size or 10, "text")
  p.text:SetPoint("CENTER", 0, 0)
  p.text:SetText(text)
  p:SetSize(math.ceil(p.text:GetStringWidth()) + 14, (size or 10) + 8)
  return p
end

-- Hero -----------------------------------------------------------------------
local function createHero(f, y)
  local hero = CreateFrame("Frame", nil, f)
  hero:SetPoint("TOPLEFT", PAD, -y)
  hero:SetPoint("TOPRIGHT", -PAD, -y)
  hero:SetHeight(HERO_H)
  local g = S.C.glow
  S.Rounded(hero, 10, { g[1] * 0.22, g[2] * 0.22, g[3] * 0.22, 1 }, S.C.bg2, S.C.trim)
  local canClip = hero.SetClipsChildren and pcall(hero.SetClipsChildren, hero, true)

  -- wash of light from the icon side
  local wash = hero:CreateTexture(nil, "BACKGROUND", nil, 2)
  wash:SetPoint("TOPLEFT", 2, -2)
  wash:SetPoint("BOTTOMLEFT", 2, 2)
  wash:SetWidth((W - 2 * PAD) * 0.6)
  S.Gradient(wash, { g[1], g[2], g[3], 0.16 }, { g[1], g[2], g[3], 0 }, true)

  -- sparks rising behind the texts (only when the hero clips them)
  hero.sparks = {}
  if canClip then
    for i = 1, SPARKS do
      local s = hero:CreateTexture(nil, "BACKGROUND", nil, 3)
      s:SetTexture(S.MEDIA .. "Dot")
      s:SetBlendMode("ADD")
      s:SetVertexColor(g[1], g[2], g[3], 1)
      s.speed = 8 + math.random() * 14
      s.size = 2 + math.random() * 3
      s.x = math.random() * (W - 2 * PAD)
      s.y = math.random() * HERO_H
      s.phase = math.random() * 6
      s:SetSize(s.size, s.size)
      hero.sparks[i] = s
    end
  end

  -- addon icon and its halo
  hero.halo = hero:CreateTexture(nil, "BACKGROUND", nil, 4)
  hero.halo:SetTexture(S.MEDIA .. "Glow")
  hero.halo:SetBlendMode("ADD")
  hero.halo:SetSize(130, 130)
  hero.halo:SetVertexColor(g[1], g[2], g[3], 0.5)
  hero.logo = hero:CreateTexture(nil, "ARTWORK")
  hero.logo:SetSize(60, 60)
  hero.logo:SetPoint("LEFT", 20, 0)
  hero.logo:SetTexture(ns.ADDON_ICON)
  hero.halo:SetPoint("CENTER", hero.logo)

  local x = 20 + 60 + 18
  hero.kicker = S.Text(hero, 11, "gold")
  hero.kicker:SetPoint("TOPLEFT", x, -18)
  hero.kicker:SetText(L["New version"])

  hero.title = S.Text(hero, 22, "text")
  hero.title:SetPoint("TOPLEFT", hero.kicker, "BOTTOMLEFT", 0, -3)
  hero.title:SetText(L["What's new"])

  hero.version = pill(hero, "v" .. version(), 11)
  hero.version:SetPoint("LEFT", hero.title, "RIGHT", 10, 0)

  hero.sub = S.Text(hero, 11, "muted")
  hero.sub:SetPoint("TOPLEFT", hero.title, "BOTTOMLEFT", 0, -7)
  hero.sub:SetWidth(W - 2 * PAD - x - 16)
  hero.sub:SetText(L["Thanks for using Books on map! Here is what this version brings."])

  -- light sweep across the header when the window opens
  if canClip then
    hero.shine = hero:CreateTexture(nil, "OVERLAY")
    hero.shine:SetTexture(S.MEDIA .. "Shine")
    hero.shine:SetBlendMode("ADD")
    hero.shine:SetSize(140, HERO_H)
    hero.shine:SetVertexColor(1, 1, 1, 0.35)
    hero.shine:Hide()
  end

  -- idle: halo breathing, sparks rising and twinkling
  local clock = 0
  local driver = CreateFrame("Frame", nil, hero)
  driver:SetScript("OnUpdate", function(_, elapsed)
    clock = clock + elapsed
    hero.halo:SetAlpha(0.55 + 0.25 * math.sin(clock * 2.2))
    for _, s in ipairs(hero.sparks) do
      s.y = s.y + s.speed * elapsed
      if s.y > HERO_H + 4 then
        s.y, s.x = -4, math.random() * (W - 2 * PAD)
      end
      s:ClearAllPoints()
      s:SetPoint("CENTER", hero, "BOTTOMLEFT", s.x, s.y)
      local fade = math.min(1, s.y / 30, (HERO_H - s.y) / 30)
      s:SetAlpha(math.max(0, fade) * (0.35 + 0.3 * math.sin(clock * 3 + s.phase)))
    end
  end)
  return hero
end

local function playHero(hero)
  -- logo pop and halo burst
  S.Tween(hero.logo, { dur = 0.5, from = 0.6, to = 1, ease = "outBack",
    set = function(v) hero.logo:SetSize(60 * v, 60 * v) end })
  S.Tween(hero.halo, { dur = 0.7, from = 200, to = 130, ease = "outCubic",
    set = function(v) hero.halo:SetSize(v, v) end })
  if hero.shine then
    local w = W - 2 * PAD
    hero.shine:Hide()
    C_Timer.After(0.3, function()
      hero.shine:Show()
      S.Tween(hero.shine, { dur = 0.9, from = -140, to = w + 140, ease = "inOutCubic",
        set = function(v) hero.shine:SetPoint("CENTER", hero, "LEFT", v, 0) end,
        done = function() hero.shine:Hide() end })
    end)
  end
end

-- Cards ----------------------------------------------------------------------
local function createCard(f, n, x, y, w, textW)
  local col = S.C[n[4]] or S.C.gold
  local card = CreateFrame("Frame", nil, f)
  card:SetPoint("TOPLEFT", x, -y)
  card:SetWidth(w)
  card:EnableMouse(true)
  S.Rounded(card, 8, S.C.btn1, S.C.btn2, { col[1], col[2], col[3], 0.45 })
  card.col, card.x, card.y = col, x, y

  -- colored stripe on the left and a wash fading to the right
  local stripe = card:CreateTexture(nil, "ARTWORK")
  stripe:SetPoint("TOPLEFT", 3, -8)
  stripe:SetPoint("BOTTOMLEFT", 3, 8)
  stripe:SetWidth(3)
  S.Gradient(stripe, { col[1], col[2], col[3], 1 }, { col[1], col[2], col[3], 0.35 })
  local wash = card:CreateTexture(nil, "BACKGROUND", nil, 2)
  wash:SetPoint("TOPLEFT", 2, -2)
  wash:SetPoint("BOTTOMLEFT", 2, 2)
  wash:SetWidth(220)
  S.Gradient(wash, { col[1], col[2], col[3], 0.12 }, { col[1], col[2], col[3], 0 }, true)

  -- icon with its halo
  card.halo = card:CreateTexture(nil, "BACKGROUND", nil, 3)
  card.halo:SetTexture(S.MEDIA .. "Glow")
  card.halo:SetBlendMode("ADD")
  card.halo:SetSize(84, 84)
  card.halo:SetVertexColor(col[1], col[2], col[3], 1)
  card.halo:SetAlpha(0.3)
  card.iconHome = CreateFrame("Frame", nil, card)
  card.iconHome:SetSize(ICON, ICON)
  card.iconHome:SetPoint("TOPLEFT", 16, -12)
  card.icon = S.Icon(card, ICON)
  card.icon:SetPoint("CENTER", card.iconHome)
  card.icon.tex:SetTexture("Interface\\Icons\\" .. n[1])
  if card.icon.SetBorderColor then card.icon:SetBorderColor(col[1], col[2], col[3], 1) end
  card.halo:SetPoint("CENTER", card.iconHome)

  local badge = pill(card, L["NEW"], 9, col)
  badge.text:SetTextColor(col[1], col[2], col[3], 1)
  badge:SetPoint("TOPRIGHT", -10, -10)

  local title = S.Text(card, 14, "text")
  title:SetPoint("TOPLEFT", card.iconHome, "TOPRIGHT", 14, -1)
  title:SetTextColor(col[1], col[2], col[3], 1)
  title:SetText(L[n[2]])
  S.FitText(title, textW - badge:GetWidth() - 10, 14)

  local desc = S.Text(card, 11, "dim")
  desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -5)
  desc:SetWidth(textW)
  desc:SetWordWrap(true)
  desc:SetJustifyV("TOP")
  desc:SetSpacing(2)
  desc:SetText(L[n[3]])
  desc:SetHeight(desc:GetStringHeight() + 2)

  local h = math.max(ICON + 24, 12 + title:GetStringHeight() + 5 + desc:GetStringHeight() + 14)
  card:SetHeight(h)

  -- hover: border in full color, halo brighter
  card:SetScript("OnEnter", function(self)
    if self.SetBorderColor then self:SetBorderColor(col[1], col[2], col[3], 1) end
    S.FadeTo(self.halo, 0.75, 0.15)
  end)
  card:SetScript("OnLeave", function(self)
    if self.SetBorderColor then self:SetBorderColor(col[1], col[2], col[3], 0.45) end
    S.FadeTo(self.halo, 0.3, 0.3)
  end)
  return card, h
end

-- slides in from the right, then the icon pops
local function playCard(card, delay)
  card:SetAlpha(0)
  C_Timer.After(delay, function()
    S.Tween(card, { dur = 0.4, from = 0, to = 1, ease = "outCubic", set = function(v)
      local dx = 28 * (1 - v)
      card:SetAlpha(v)
      card:SetPoint("TOPLEFT", card.x + dx, -card.y)
    end })
    S.Tween(card.icon, { dur = 0.5, from = 0.4, to = 1, ease = "outBack",
      set = function(v) card.icon:SetSize(ICON * v, ICON * v) end })
    S.Tween(card.halo, { dur = 0.6, from = 1, to = 0.3, ease = "outCubic",
      set = function(v) card.halo:SetAlpha(v) end })
  end)
end

-- Window ---------------------------------------------------------------------
local function create()
  local f = S.Window("BooksOnMapForeverWhatsNew", UIParent, W, 200, "Books on map |cff5cc8ffForever|r")
  f:SetPoint("CENTER", 0, 40)
  f:SetFrameStrata("FULLSCREEN_DIALOG")
  f:SetToplevel(true)
  S.Draggable(f, f.titleBar)
  ns.CloseWithEscape(f) -- close with Escape (modules/Gamepad.lua)

  local y = 48 + f.shift
  f.hero = createHero(f, y)
  y = y + HERO_H + 16

  local section = S.Section(f, L["In this version"])
  section:SetPoint("TOPLEFT", PAD, -y)
  section:SetPoint("TOPRIGHT", -PAD, -y)
  section.right:SetText(#NEWS == 1 and L["1 novelty"] or L["%d novelties"]:format(#NEWS))
  y = y + 22 + 10

  -- cards in two columns; each row as tall as its tallest card (the text wraps, longer in some
  -- languages), both cards of a row the same height
  local cw = (W - 2 * PAD - (COLS - 1) * GAP) / COLS
  local textW = cw - 16 - ICON - 14 - 14
  f.cards = {}
  local rowCards, rowH = {}, 0
  local function closeRow()
    for _, c in ipairs(rowCards) do c:SetHeight(rowH) end
    if #rowCards > 0 then y = y + rowH + GAP end
    rowCards, rowH = {}, 0
  end
  for i, n in ipairs(NEWS) do
    local col = (i - 1) % COLS
    local card, h = createCard(f, n, PAD + col * (cw + GAP), y, cw, textW)
    f.cards[i] = card
    rowCards[#rowCards + 1] = card
    rowH = math.max(rowH, h)
    if col == COLS - 1 then closeRow() end
  end
  closeRow()
  y = y - GAP + 14

  local rule = S.Rule(f, S.C.ring, 0.5)
  rule:SetPoint("TOPLEFT", PAD, -y)
  rule:SetPoint("TOPRIGHT", -PAD, -y)
  f:SetHeight(y + 54)

  local hint = S.Text(f, 11, "muted")
  hint:SetPoint("BOTTOMLEFT", PAD, 22)
  hint:SetText(L["/bom new: this window again"])

  local ok = S.Button(f, L["Let's go!"], 120, 28, function() S.Close(f) end, true)
  ok:SetPoint("BOTTOMRIGHT", -PAD, 14)
  local history = S.Button(f, L["See the history"], 160, 28, function()
    S.Close(f)
    ns.OpenHistory()
  end)
  history:SetPoint("RIGHT", ok, "LEFT", -8, 0)
  S.FitText(hint, W - 2 * PAD - 120 - 160 - 24, 11)
  -- Forever theme: the buttons stand on the parchment, under the dark box
  if f.inset then f.inset:SetPoint("BOTTOMRIGHT", -8, 52) end

  f:HookScript("OnShow", function(self)
    playHero(self.hero)
    for i, card in ipairs(self.cards) do playCard(card, 0.25 + i * 0.12) end
    if SOUNDKIT and SOUNDKIT.IG_QUEST_LIST_OPEN then pcall(PlaySound, SOUNDKIT.IG_QUEST_LIST_OPEN) end
  end)
  f:Hide()
  return f
end

function ns.ShowWhatsNew()
  frame = frame or create()
  if not frame:IsShown() then frame:Show() end
end

-- once per version, after an update (a first install gets the welcome page instead)
function ns.InitWhatsNew()
  local v = version()
  if ns.global.newsSeen == v then return end
  local updated = ns.global.welcomeSeen ~= nil
  ns.global.newsSeen = v
  if updated then C_Timer.After(6, ns.ShowWhatsNew) end
end
