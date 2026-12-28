-- Books on map (Forever): the main window of the default theme: a navigation rail on the left, one page at a time
-- on the right. The first page: a painted banner with the progress ring and the rewards, then the books as cards.
-- (The Forever theme keeps the game's window and its side tabs: Options.lua, SideTabs.lua)
local ADDON, ns = ...
local L = ns.L
local S = ns.Skin
local C, MEDIA = S.C, S.MEDIA

local WIDTH, HEIGHT = 894, 660
local RAIL_X, RAIL_W = 8, 78
local PAGE_X = RAIL_X + RAIL_W + 8
local PAD = 14 -- of the pages
local HEAD = 62 -- where the content of a page starts
ns.PAGE_W, ns.PAGE_H = WIDTH - PAGE_X - 8, HEIGHT
local INNER = ns.PAGE_W - 2 * PAD

function ns.Modern() return not S.FOREVER end

-- a frame clips its children, not its own textures: the clipping one, and the one to draw in
local function clipped(parent, inset)
  local c = CreateFrame("Frame", nil, parent)
  c:SetPoint("TOPLEFT", inset, -inset)
  c:SetPoint("BOTTOMRIGHT", -inset, inset)
  if c.SetClipsChildren then pcall(c.SetClipsChildren, c, true) end
  local inner = CreateFrame("Frame", nil, c)
  inner:SetAllPoints()
  inner:EnableMouse(false)
  return inner
end

-- Navigation rail ------------------------------------------------------------
local NAV_H, NAV_W = 56, 70
local GLYPHS = { books = "NavBooks", guides = "NavGuides", rewards = "NavRewards", group = "NavGroup",
  history = "NavHistory", alts = "NavAlts", guild = "NavGuild", explore = "NavExplore", settings = "NavSettings" }

local function createRail(f)
  local rail = CreateFrame("Frame", nil, f)
  rail:SetPoint("TOPLEFT", RAIL_X, -8)
  rail:SetPoint("BOTTOMLEFT", RAIL_X, 8)
  rail:SetWidth(RAIL_W)
  S.Rounded(rail, 9, C.card1, C.card2, C.line)
  f.rail = rail

  local halo = rail:CreateTexture(nil, "ARTWORK")
  halo:SetTexture(MEDIA .. "Glow")
  halo:SetBlendMode("ADD")
  halo:SetSize(96, 96)
  halo:SetPoint("CENTER", rail, "TOP", 0, -36)
  halo:SetVertexColor(C.glow[1], C.glow[2], C.glow[3], 0.35)
  local logo = rail:CreateTexture(nil, "OVERLAY")
  logo:SetSize(50, 50)
  logo:SetPoint("CENTER", rail, "TOP", 0, -36)
  logo:SetTexture("Interface\\AddOns\\" .. ADDON .. "\\adds\\" .. (S.HARDCORE and "logo_hc" or "logo"))

  -- the lit block that slides to the open page
  local mark = CreateFrame("Frame", nil, rail)
  mark:SetSize(NAV_W, NAV_H - 4)
  mark:SetFrameLevel(rail:GetFrameLevel() + 1)
  S.Shadow(mark, 12, 0.45, C.halo)
  S.Rounded(mark, 8, C.primary1, C.primary2, C.ring)
  rail.mark = mark
  function rail:MoveMark(y)
    if not self.y or not self:IsVisible() then
      self.y = y
      S.StopTween(mark)
      mark:SetPoint("TOP", self, "TOP", 0, y)
      return
    end
    S.Tween(mark, { dur = 0.32, from = self.y, to = y, ease = "outCubic", set = function(v)
      self.y = v
      mark:SetPoint("TOP", self, "TOP", 0, v)
    end })
  end
  return rail
end

-- one entry: a glyph and its name (SideTabs.lua places it)
function ns.NavButton(f, id, label)
  local b = CreateFrame("Button", nil, f.rail)
  b:SetSize(NAV_W, NAV_H - 4)
  b:SetFrameLevel(f.rail:GetFrameLevel() + 4)
  local light = S.RoundLight(b, 8, C.spark, 0.14, 0.05)
  S.HoverFade(b, light)
  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetTexture(MEDIA .. GLYPHS[id])
  b.icon:SetSize(24, 24)
  b.icon:SetPoint("TOP", 0, -8)
  b.text = S.Text(b, 10, "muted")
  b.text:SetText(label)
  S.FitText(b.text, NAV_W, 10)
  b.text:SetJustifyH("CENTER")
  b.text:SetPoint("BOTTOM", 0, 6)
  function b:Lit(on)
    local col = on and { 1, 1, 1, 1 } or C.muted
    self.icon:SetVertexColor(S.Color(col))
    self.text:SetTextColor(S.Color(col))
  end
  return b
end

-- places the entries (settings at the bottom) and lights the open one
function ns.LayoutNav(f, buttons, current)
  local n = 0
  for _, e in ipairs(buttons) do
    e.button:SetShown(e.on)
    if e.on then
      local y = e.id == "settings" and -(HEIGHT - 16 - NAV_H - 2) or -(74 + n * NAV_H)
      if e.id ~= "settings" then n = n + 1 end
      e.button:ClearAllPoints()
      e.button:SetPoint("TOP", f.rail, "TOP", 0, y)
      e.button:Lit(e.id == current)
      if e.id == current then f.rail:MoveMark(y) end
    end
  end
end

-- empty page; p.shift: how much lower than in a side panel its content starts
local pages = 0
function ns.CreatePage(f, title)
  pages = pages + 1
  local p = CreateFrame("Frame", "BooksOnMapForeverSidePanel" .. pages, f)
  p:SetPoint("TOPLEFT", PAGE_X, 0)
  p:SetSize(ns.PAGE_W, HEIGHT)
  p.SetHeight = function() end -- (a page is as high as the window)
  p.shift = HEAD - 46
  p.pageTitle = title
  p:HookScript("OnShow", function(self) S.AnimateOpen(self, 22, 0) end)
  p:Hide()
  return p
end
function ns.ResetPages() pages = 0 end

-- Banner ---------------------------------------------------------------------
local HERO_H, RING = 160, 132

-- one light per book around the number, lit one after the other
local function createRing(parent)
  local ring = CreateFrame("Frame", nil, parent)
  ring:SetSize(RING, RING)
  local back = ring:CreateTexture(nil, "BACKGROUND")
  back:SetTexture(MEDIA .. "Circle")
  back:SetPoint("CENTER")
  back:SetSize(RING + 8, RING + 8)
  back:SetVertexColor(C.bg2[1], C.bg2[2], C.bg2[3], 0.72)
  local rays = ring:CreateTexture(nil, "BORDER")
  rays:SetTexture(MEDIA .. "Rays")
  rays:SetBlendMode("ADD")
  rays:SetPoint("CENTER")
  rays:SetSize(RING * 0.98, RING * 0.98)
  rays:SetVertexColor(C.glow[1], C.glow[2], C.glow[3], 0.3)
  S.Spin(ring, rays, 0.12)
  ring.num = S.Text(ring, 34, "text")
  ring.num:SetPoint("CENTER", 0, 7)
  ring.num:SetJustifyH("CENTER")
  ring.total = S.Text(ring, 13, "muted")
  ring.total:SetPoint("TOP", ring.num, "BOTTOM", 0, -1)

  local ticks, shown = {}, 0
  local function draw(v, total)
    shown = v
    for i, t in ipairs(ticks) do
      local lit = math.max(0, math.min(1, v - i + 1))
      t:SetVertexColor(C.trim[1] + (t.col[1] - C.trim[1]) * lit, C.trim[2] + (t.col[2] - C.trim[2]) * lit,
        C.trim[3] + (t.col[3] - C.trim[3]) * lit, 0.75 + 0.25 * lit)
    end
    ring.num:SetText(math.floor(v + 0.5))
  end
  function ring:Set(done, total)
    if #ticks ~= total then
      for i = #ticks + 1, total do
        ticks[i] = self:CreateTexture(nil, "ARTWORK")
        ticks[i]:SetTexture(MEDIA .. "Tick")
        ticks[i]:SetAllPoints()
      end
      for i = total + 1, #ticks do ticks[i]:Hide(); ticks[i] = nil end
      for i, t in ipairs(ticks) do
        t:SetRotation(-2 * math.pi * (i - 0.5) / total)
        local k = (i - 1) / math.max(1, total - 1)
        t.col = { C.fill2[1] + (C.fill1[1] - C.fill2[1]) * k, C.fill2[2] + (C.fill1[2] - C.fill2[2]) * k,
          C.fill2[3] + (C.fill1[3] - C.fill2[3]) * k }
      end
    end
    self.total:SetText("/ " .. total)
    if self:IsVisible() and done ~= shown then
      S.Tween(ticks, { dur = math.min(1.2, 0.3 + math.abs(done - shown) * 0.05), from = shown, to = done, set = draw })
    elseif not self:IsVisible() or done == shown then
      S.StopTween(ticks)
      draw(done)
    end
  end
  return ring
end

-- a reward on the bar: its item in a circle, the number of books under it
local function createMedal(parent, tier)
  local m = CreateFrame("Button", nil, parent)
  m:SetSize(40, 40)
  m.goal, m.id = tier.goal, tier.items[1][1]
  m.halo = m:CreateTexture(nil, "BACKGROUND", nil, -2)
  m.halo:SetTexture(MEDIA .. "Glow")
  m.halo:SetBlendMode("ADD")
  m.halo:SetPoint("CENTER")
  m.halo:SetSize(84, 84)
  m.halo:SetVertexColor(1, 0.75, 0.3)
  local back = m:CreateTexture(nil, "BACKGROUND")
  back:SetTexture(MEDIA .. "Circle")
  back:SetPoint("CENTER")
  back:SetSize(44, 44)
  back:SetVertexColor(S.Color(C.bg2))
  m.icon = m:CreateTexture(nil, "ARTWORK")
  m.icon:SetPoint("CENTER")
  m.icon:SetSize(36, 36)
  m.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  S.Mask(m, m.icon, "Circle")
  m.edge = m:CreateTexture(nil, "OVERLAY")
  m.edge:SetTexture(MEDIA .. "CircleEdge")
  m.edge:SetPoint("CENTER")
  m.edge:SetSize(41, 41)
  m.text = S.Text(m, 12, "muted")
  m.text:SetPoint("TOP", m, "BOTTOM", 0, -3)
  m.text:SetText(tier.goal)
  m:SetScript("OnEnter", function(self)
    S.Tween(self, { dur = 0.15, from = self.icon:GetWidth(), to = 40, set = function(v) self.icon:SetSize(v, v) end })
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:AddLine(L[tier.label], 1, 0.82, 0)
    for _, item in ipairs(tier.items) do GameTooltip:AddLine(L[item[2]], 1, 1, 1) end
    GameTooltip:Show()
  end)
  m:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
    S.Tween(self, { dur = 0.2, from = self.icon:GetWidth(), to = 36, set = function(v) self.icon:SetSize(v, v) end })
  end)
  m:SetScript("OnClick", function() ns.OpenTab("rewards") end)
  function m:Set(done)
    local on = done >= self.goal
    self.icon:SetTexture((C_Item and C_Item.GetItemIconByID or GetItemIcon)(self.id) or "Interface\\Icons\\INV_Misc_QuestionMark")
    self.icon:SetDesaturated(not on)
    self.icon:SetVertexColor(on and 1 or 0.62, on and 1 or 0.66, on and 1 or 0.75)
    self.edge:SetVertexColor(S.Color(on and C.gold1 or C.trim))
    self.text:SetTextColor(S.Color(on and C.gold1 or C.muted))
    S.FadeTo(self.halo, on and 0.5 or 0, 0.4)
  end
  return m
end

local function heroArt(tex)
  local _, race = UnitRace("player")
  local g = race and ns.GUIDE_RACES and ns.GUIDE_RACES[race]
  if ns.SetAtlasIf and ns.SetAtlasIf(tex, g and g.art and "charactercreate-startingzone-" .. g.art
    or "pvpqueue-bg-" .. (UnitFactionGroup("player") == "Horde" and "horde" or "alliance")) then return end
  tex:SetTexture("Interface\\Buttons\\WHITE8x8")
  S.Gradient(tex, C.primary2, C.bg2)
end

local function createHero(p)
  local h = CreateFrame("Frame", nil, p)
  h:SetPoint("TOPLEFT", PAD, -HEAD)
  h:SetSize(INNER, HERO_H)
  S.Shadow(h, 12, 0.5)
  S.Rounded(h, 10, C.card1, C.card2, C.line)

  local art = clipped(h, 2)
  local tex = art:CreateTexture(nil, "BACKGROUND")
  tex:SetSize(INNER, INNER * 0.62)
  tex:SetPoint("CENTER", 0, 0)
  heroArt(tex)
  local clock = 0
  art:SetScript("OnUpdate", function(_, elapsed) -- the painting drifts slowly
    clock = clock + elapsed
    tex:SetPoint("CENTER", 0, 70 * math.sin(clock * 0.1))
  end)
  local shade = art:CreateTexture(nil, "BORDER")
  shade:SetAllPoints()
  S.Gradient(shade, { C.bg2[1], C.bg2[2], C.bg2[3], 0.94 }, { C.bg2[1], C.bg2[2], C.bg2[3], 0.35 }, true)
  local floor = art:CreateTexture(nil, "BORDER", nil, 1)
  floor:SetPoint("BOTTOMLEFT"); floor:SetPoint("BOTTOMRIGHT"); floor:SetHeight(HERO_H * 0.7)
  S.Gradient(floor, { C.bg2[1], C.bg2[2], C.bg2[3], 0 }, { C.bg2[1], C.bg2[2], C.bg2[3], 0.92 })
  if S.HARDCORE then S.Embers(art, { n = 26, alpha = 0.85, level = 1 })
  else S.Motes(art, { n = 18, alpha = 0.6, level = 1 }) end

  local top = CreateFrame("Frame", nil, h)
  top:SetAllPoints()
  top:SetFrameLevel(art:GetFrameLevel() + 4)
  h.ring = createRing(top)
  h.ring:SetPoint("LEFT", 16, 0)

  local x = RING + 40
  h.caption = S.Text(top, 12, "gold")
  h.caption:SetPoint("TOPLEFT", x, -20)
  h.badge = ns.ModeBadge(top)
  h.badge:SetPoint("LEFT", h.caption, "RIGHT", 10, 0)
  h.reward = S.Text(top, 20, "text")
  h.reward:SetPoint("TOPLEFT", x, -38)
  h.rewardW = INNER - x - 190
  local go = S.Button(top, L["Optimized route"], 158, 32, function() ns.ToggleRoute() end, true)
  go:SetPoint("TOPRIGHT", -16, -18)
  local icon = go:CreateTexture(nil, "OVERLAY")
  icon:SetTexture(MEDIA .. "Route")
  icon:SetSize(16, 16)
  icon:SetPoint("LEFT", 10, 0)
  go.fitWidth = 158 - 42
  go:SetText(L["Optimized route"])
  go.text:ClearAllPoints()
  go.text:SetPoint("CENTER", 10, 0)
  go:SetScript("OnMouseDown", nil)
  go:SetScript("OnMouseUp", nil)

  local w = INNER - x - 30
  h.bar = S.ProgressBar(top, 9)
  h.bar:SetPoint("TOPLEFT", x, -98)
  h.bar:SetWidth(w)
  h.medals = {}
  for i, tier in ipairs(ns.REWARD_TIERS) do 
    h.medals[i] = createMedal(top, tier)
    h.medals[i]:SetFrameLevel(h.bar:GetFrameLevel() + 6) -- (over the bar)
  end

  function h:Refresh(done)
    local total = #ns.BOOKS
    self.ring:Set(done, total)
    self.bar:SetMinMaxValues(0, total)
    self.bar:SetValue(done)
    local nextTier
    for i, m in ipairs(self.medals) do
      m:SetShown(m.goal <= total)
      m:SetPoint("CENTER", self.bar, "LEFT", w * m.goal / math.max(1, total), 0)
      m:Set(done)
      if done < m.goal and not nextTier then nextTier = ns.REWARD_TIERS[i] end
    end
    self.caption:SetText(nextTier and L["Next reward"] or L["Rewards"])
    self.reward:SetText(nextTier and L[nextTier.label] or L["All the rewards are unlocked"])
    S.FitText(self.reward, self.rewardW, 20)
  end
  return h
end

-- Search ---------------------------------------------------------------------
local function createSearch(p, width, onChange)
  local box = CreateFrame("EditBox", nil, p)
  box:SetSize(width, 30)
  S.Rounded(box, 8, C.well, C.well, C.line)
  box:SetAutoFocus(false)
  box:SetFontObject(S.Font(12))
  box:SetTextColor(S.Color(C.text))
  box:SetTextInsets(32, 26, 0, 0)
  box:SetMaxLetters(40)
  local icon = box:CreateTexture(nil, "ARTWORK")
  icon:SetTexture(MEDIA .. "Search")
  icon:SetSize(15, 15)
  icon:SetPoint("LEFT", 10, 0)
  icon:SetVertexColor(S.Color(C.muted))
  local hint = S.Text(box, 12, "muted")
  hint:SetText(L["Search a book or a place"])
  S.FitText(hint, width - 42, 12)
  hint:SetPoint("LEFT", 32, 0)
  local clear = CreateFrame("Button", nil, box)
  clear:SetSize(20, 20)
  clear:SetPoint("RIGHT", -5, 0)
  local x = clear:CreateTexture(nil, "ARTWORK")
  x:SetTexture(MEDIA .. "Cross")
  x:SetPoint("CENTER")
  x:SetSize(12, 12)
  x:SetVertexColor(S.Color(C.muted))
  clear:SetScript("OnClick", function() box:SetText(""); box:ClearFocus() end)
  clear:Hide()
  box:SetScript("OnTextChanged", function(self)
    local text = self:GetText() or ""
    hint:SetShown(text == "")
    clear:SetShown(text ~= "")
    onChange(text)
  end)
  box:SetScript("OnEscapePressed", function(self) self:SetText(""); self:ClearFocus() end)
  box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
  box:SetScript("OnEditFocusGained", function(self) self:SetBorderColor(S.Color(C.ring)); icon:SetVertexColor(S.Color(C.gold)) end)
  box:SetScript("OnEditFocusLost", function(self) self:SetBorderColor(S.Color(C.line)); icon:SetVertexColor(S.Color(C.muted)) end)
  return box
end

local function matches(b, query)
  if query == "" then return true end
  if b.name:lower():find(query, 1, true) then return true end
  for _, l in ipairs(b.locs) do
    if l[4] and l[4]:lower():find(query, 1, true) then return true end
  end
  return false
end

-- Window ---------------------------------------------------------------------
-- kit: what Options.lua shares (rows, headers, confirmation, sets)
local CARD_H, GAP = 50, 8
function ns.CreateHome(kit)
  local f = S.Window("BooksOnMapForeverOptions", UIParent, WIDTH, HEIGHT, "Books on map")
  f.modern = true
  f:SetPoint("CENTER")
  f:SetFrameStrata("DIALOG")
  f.titleBar:SetHeight(56)
  S.Draggable(f, f.titleBar)
  ns.CloseWithEscape(f)
  S.Ambient(f)
  createRail(f)

  -- the name of the page, the addon and its version under it, the controls on the right
  f.title:ClearAllPoints()
  f.title:SetPoint("TOPLEFT", f, "TOPLEFT", PAGE_X + PAD, -13)
  f.title:SetFontObject(S.Font(20))
  f.title:SetTextColor(S.Color(C.text))
  local getMeta = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
  local sub = S.Text(f.titleBar, 11, "muted")
  sub:SetPoint("TOPLEFT", f, "TOPLEFT", PAGE_X + PAD, -37)
  sub:SetText("Books on map " .. S.HEX .. (S.HARDCORE and "Hardcore" or "Forever") .. "|r  v" .. (getMeta(ADDON, "Version") or "?"))
  f.lang = ns.LanguageSelector(f.titleBar)
  f.lang:SetPoint("RIGHT", f.close, "LEFT", -10, 0)
  local bug = ns.BugButton(f.titleBar)
  bug:SetHeight(22)
  bug:SetPoint("RIGHT", f.lang, "LEFT", -6, 0)
  f.theme = ns.ThemeSelector(f.titleBar)
  f.theme:SetPoint("RIGHT", bug, "LEFT", -6, 0)

  -- first page
  local p = CreateFrame("Frame", nil, f)
  p:SetPoint("TOPLEFT", PAGE_X, 0)
  p:SetSize(ns.PAGE_W, HEIGHT)
  p:HookScript("OnShow", function(self) S.AnimateOpen(self, 22, 0) end)
  f.books = p
  f.hero = createHero(p)

  local y = HEAD + HERO_H + 12
  local query = ""
  f.search = createSearch(p, 250, function(text)
    query = text:lower():gsub("^%s+", ""):gsub("%s+$", "")
    if f.headers then
      f:LayoutList()
      f.scroll.bar:SetValue(0)
    end
  end)
  f.search:SetPoint("TOPLEFT", PAD, -y)
  local function filter(label, key, x)
    local c = S.Check(p, label)
    c:FitLabel(208)
    c:SetPoint("TOPLEFT", x, -y - 6)
    c:SetScript("OnClick", function(self) ns.db[key] = self:GetChecked() or nil; ns.RefreshOptions() end)
    return c
  end
  f.hideDone = filter(L["Hide collected books"], "hideCollected", PAD + 270)
  f.myLevel = filter(L["Only sets for my level"], "myLevelOnly", PAD + 520)

  local scroll, content = S.Scroll(p)
  scroll:SetPoint("TOPLEFT", PAD, -y - 42)
  scroll:SetPoint("BOTTOMRIGHT", -PAD - 10, 50)
  local width = INNER - 12
  local cardW = (width - GAP) / 2
  content:SetWidth(width)
  f.content, f.scroll = content, scroll
  f.none = S.Text(content, 13, "muted")
  f.none:SetPoint("TOP", 0, -30)
  f.none:SetText(L["No book found"])

  f.rows = {}
  local headers = {}
  for _, set in ipairs(kit.sets) do
    local h = kit.header(content, set, 0, width)
    headers[#headers + 1] = h
    for _, b in ipairs(ns.ALL_BOOKS) do
      if b.set == set.id then
        local row = kit.row(h.body, b, 0, cardW, CARD_H)
        f.rows[#f.rows + 1] = row
        h.rows[#h.rows + 1] = row
      end
    end
  end
  f.headers = headers -- (last: their fold animation calls LayoutList as soon as they are known)

  function f:LayoutList()
    local level, top, any = UnitLevel("player"), 0, false
    for _, h in ipairs(self.headers) do
      local n = 0
      if query ~= "" or not ns.db.myLevelOnly or h.level <= level then
        for _, row in ipairs(h.rows) do
          local show = matches(row.book, query) and not (ns.db.hideCollected and ns.IsDone(row.book))
          row:SetShown(show)
          if show then
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", (n % 2) * (cardW + GAP), -math.floor(n / 2) * (CARD_H + GAP) - 4)
            n = n + 1
          end
        end
      else
        n = -1
      end
      local visible = n > 0 or n == 0 and query == ""
      h:SetShown(visible)
      h.body:SetShown(visible)
      if visible then
        any = true
        h:SetPoint("TOPLEFT", 0, -top)
        top = top + 28
        local inner = math.ceil(n / 2) * (CARD_H + GAP)
        local open = query ~= "" and 1 or h.foldShown() -- (a search opens every set)
        h.body:SetPoint("TOPLEFT", 0, -top)
        h.body:SetHeight(math.max(0.01, inner * open))
        h.body:SetAlpha(open)
        if open < 0.01 then h.body:Hide() end
        top = top + inner * open + 8
      end
    end
    self.none:SetShown(not any)
    self.content:SetHeight(math.max(top, any and 1 or 80))
  end

  function f:RefreshHome(done)
    self.hero:Refresh(done)
    for _, row in ipairs(self.rows) do
      local on = ns.IsDone(row.book)
      row:SetBorderColor(S.Color(on and { C.good[1], C.good[2], C.good[3], 0.45 } or C.line))
    end
  end

  local detect = S.Button(p, L["Detect my books"], 170, 28, kit.detect)
  detect:SetPoint("BOTTOMLEFT", PAD, 14)
  local all = S.Button(p, L["Mark all"], 130, 28, kit.markAll)
  all:SetPoint("LEFT", detect, "RIGHT", 8, 0)
  local hint = S.Text(p, 11, "muted")
  hint:SetPoint("BOTTOMRIGHT", -PAD - 10, 22)
  hint:SetText(L["Click: open the map there"])
  p:Hide()
  return f
end
