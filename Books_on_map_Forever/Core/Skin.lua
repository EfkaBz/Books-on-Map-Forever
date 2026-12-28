-- Books on map (Forever): skin. Default theme: custom (no game templates): rounded gradient windows with a soft
-- shadow, gold trim, eased animations (open/close, hover fades, progress fill,
-- glint and shine), buttons, checkboxes, sliders, scroll bars, sections. Forever theme: the
-- game's own frames and widgets (see Themes below)
local ADDON, ns = ...

local S = {}
ns.Skin = S

local WHITE = "Interface\\Buttons\\WHITE8x8"
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\adds\\UI\\"
S.MEDIA = MEDIA

-- Palette ------------------------------------------------------------------
local function hex(h)
  return { tonumber(h:sub(2, 3), 16) / 255, tonumber(h:sub(4, 5), 16) / 255, tonumber(h:sub(6, 7), 16) / 255, 1 }
end

local C = {
  bg1      = hex("#0F1524"), -- window gradient, top
  bg2      = hex("#090C15"), -- window gradient, bottom
  card1    = hex("#182135"), -- cards, top
  card2    = hex("#121929"), -- cards, bottom
  line     = hex("#26334D"), -- thin edge of the cards and windows
  well     = hex("#0A0E18"), -- inside of boxes, checkboxes, tracks
  trim     = hex("#324668"), -- borders
  ring     = hex("#4C9BFF"), -- active / hover border
  rule     = hex("#1E293F"), -- dividers
  bar      = { 0, 0, 0, 0.30 },
  gold     = hex("#5CC8FF"), -- accent (the icon's blue glow)
  text     = hex("#EEF3FB"),
  muted    = hex("#8A98B3"),
  dim      = hex("#8C9AB2"),
  good     = hex("#5FE3A1"),
  bad      = hex("#FF6B6B"),
  btn1     = hex("#212D46"), btn2 = hex("#1A2338"),
  primary1 = hex("#3D8BFF"), primary2 = hex("#2361D6"),
  pill1    = hex("#1F4F8F"), pill2 = hex("#163A6C"),
  fill1    = hex("#7FD8FF"), fill2 = hex("#2B7BFF"),
  gold1    = hex("#FFD978"), gold2 = hex("#F09A2B"), -- progress bar fill
}
C.glow = { 0.3, 0.72, 1, 1 } -- additive halos (hover, selection)
C.halo = { 0.12, 0.4, 0.95, 1 } -- around the windows
C.edge = { 0.24, 0.55, 1, 1 } -- inside their edges
C.wash = { 0.30, 0.55, 0.88, 1 } -- behind the headers
C.spark = { 0.36, 0.78, 1, 1 } -- buttons, particles
C.accent, C.border, C.card, C.bg = C.gold, C.trim, C.well, C.bg2
S.C = C

-- Themes -------------------------------------------------------------------
-- "default": the addon's own look (above). "forever": the game's own interface, as in Dungeon
-- Quests Forever: gold-bordered dialog windows, tooltip-bordered panels, panel buttons, check
-- boxes and sliders of the game, gold texts. The windows are built differently, so the theme
-- is set once at load (Core.lua, before any window exists) and changing it reloads the UI.
local FOREVER = {
  bg1 = { 0.09, 0.07, 0.05, 1 }, bg2 = { 0.03, 0.025, 0.02, 1 },
  well = { 0.04, 0.03, 0.02, 1 },
  trim = { 0.6, 0.5, 0.2, 1 }, ring = { 1, 0.82, 0, 1 },
  rule = { 0.32, 0.26, 0.12, 1 },
  gold = { 1, 0.82, 0, 1 }, -- the game's yellow (GameFontNormal)
  text = { 1, 1, 1, 1 },
  muted = { 0.66, 0.62, 0.52, 1 }, dim = { 0.72, 0.68, 0.58, 1 },
  btn1 = { 0.2, 0.15, 0.08, 1 }, btn2 = { 0.08, 0.06, 0.03, 1 },
  primary1 = { 0.55, 0.12, 0.08, 1 }, primary2 = { 0.3, 0.05, 0.03, 1 },
  pill1 = { 0.35, 0.27, 0.1, 1 }, pill2 = { 0.16, 0.12, 0.05, 1 },
  fill1 = { 1, 0.9, 0.5, 1 }, fill2 = { 0.8, 0.55, 0.1, 1 },
  glow = { 1, 0.8, 0.3, 1 },
}

-- Hardcore mode: the colors of the hardcore icon (embers and dark iron)
local HARDCORE = {
  bg1 = hex("#1C0C0F"), bg2 = hex("#0D0607"), well = hex("#0F0506"),
  card1 = hex("#2E1418"), card2 = hex("#220E11"), line = hex("#4A2023"),
  trim = hex("#6E2C2C"), ring = hex("#F0563F"), rule = hex("#3A171A"),
  gold = hex("#FF7A55"), text = hex("#F8ECE6"), muted = hex("#B4938B"), dim = hex("#BFA098"),
  bad = hex("#FFB23E"),
  btn1 = hex("#43191D"), btn2 = hex("#331216"),
  primary1 = hex("#E0432F"), primary2 = hex("#A3221B"),
  pill1 = hex("#8A201D"), pill2 = hex("#5E1615"),
  fill1 = hex("#FFB08A"), fill2 = hex("#C9281D"),
  glow = { 1, 0.32, 0.18, 1 }, halo = { 0.85, 0.12, 0.07, 1 }, edge = { 1, 0.24, 0.14, 1 },
  wash = { 0.80, 0.22, 0.16, 1 }, spark = { 1, 0.48, 0.22, 1 },
}
-- the same in the Forever theme: the game's gold stays, its frames turn red
local HARDCORE_FOREVER = {
  trim = { 0.66, 0.24, 0.16, 1 }, rule = { 0.36, 0.14, 0.1, 1 },
  pill1 = { 0.5, 0.1, 0.08, 1 }, pill2 = { 0.22, 0.04, 0.03, 1 },
  glow = { 1, 0.36, 0.18, 1 }, wash = { 0.80, 0.22, 0.16, 1 }, spark = { 1, 0.48, 0.22, 1 },
}
local BASE = {}
for key, col in pairs(C) do BASE[key] = { col[1], col[2], col[3], col[4] } end

-- the palette tables are changed in place: modules keep references to them (S.C.gold, ...)
local function paint(palette)
  for key, col in pairs(palette) do
    local t = C[key]
    t[1], t[2], t[3], t[4] = col[1], col[2], col[3], col[4]
  end
end

-- S.HEX: the accent color inside a text
function S.ApplyTheme(theme, hardcore)
  S.FOREVER = theme == "forever"
  S.HARDCORE = hardcore and true or false
  S.HEX = hardcore and "|cffff7a55" or "|cff5cc8ff"
  paint(BASE)
  if S.FOREVER then paint(FOREVER) end
  if hardcore then paint(S.FOREVER and HARDCORE_FOREVER or HARDCORE) end
end
S.HEX = "|cff5cc8ff"

-- the game's backdrops (Forever theme)
local DIALOG = {
  bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
  edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border",
  tile = true, tileSize = 32, edgeSize = 24,
  insets = { left = 6, right = 6, top = 6, bottom = 6 },
}
local SMALL = { -- small panels (route tracker, alerts, tabs, menus): dark dialog, thin gold border
  bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
  edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border",
  tile = true, tileSize = 32, edgeSize = 16,
  insets = { left = 4, right = 4, top = 4, bottom = 4 },
}
local SLIDER = {
  bgFile = "Interface\\Buttons\\UI-SliderBar-Background",
  edgeFile = "Interface\\Buttons\\UI-SliderBar-Border",
  tile = true, tileSize = 8, edgeSize = 8,
  insets = { left = 3, right = 3, top = 6, bottom = 6 },
}

-- sets a game backdrop on any frame (the backdrop mixin is added when the frame has none)
local function backdrop(f, def, bg, border)
  if not f.SetBackdrop then
    if not (Mixin and BackdropTemplateMixin) then return end
    Mixin(f, BackdropTemplateMixin)
    f:HookScript("OnSizeChanged", f.OnBackdropSizeChanged)
  end
  f:SetBackdrop(def)
  f:SetBackdropColor(unpack(bg or { 1, 1, 1, 1 }))
  f:SetBackdropBorderColor(unpack(border or { 1, 1, 1, 1 }))
  f.SetBorderColor = function(self, r, g, b, a) self:SetBackdropBorderColor(r, g, b, a or 1) end
  f.borders = f.borders or {}
end

local function color(t, a) return t[1], t[2], t[3], a or t[4] end
S.Color = color

local function lerp(a, b, p) return a + (b - a) * p end
local function lerpColor(c1, c2, p)
  return lerp(c1[1], c2[1], p), lerp(c1[2], c2[2], p), lerp(c1[3], c2[3], p), lerp(c1[4] or 1, c2[4] or 1, p)
end

-- gradient: c1 -> c2, top to bottom (or left to right when horizontal)
local function gradient(tex, c1, c2, horizontal, keepTexture)
  if not keepTexture then tex:SetTexture(WHITE) end
  tex:SetVertexColor(1, 1, 1, 1)
  local o = horizontal and "HORIZONTAL" or "VERTICAL"
  -- VERTICAL runs bottom -> top, HORIZONTAL left -> right
  local a, b = c1, c2
  if not horizontal then a, b = c2, c1 end
  if tex.SetGradient then
    local function col(c) return { r = c[1], g = c[2], b = c[3], a = c[4] or 1 } end
    if pcall(tex.SetGradient, tex, o, col(a), col(b)) then return end
  end
  if tex.SetGradientAlpha and pcall(tex.SetGradientAlpha, tex, o,
    a[1], a[2], a[3], a[4] or 1, b[1], b[2], b[3], b[4] or 1) then return end
  tex:SetVertexColor(color(c1))
end
S.Gradient = gradient

-- Tweens -------------------------------------------------------------------
local ease = {
  linear = function(p) return p end,
  outCubic = function(p) return 1 - (1 - p) ^ 3 end,
  inOutCubic = function(p) return p < 0.5 and 4 * p ^ 3 or 1 - (-2 * p + 2) ^ 3 / 2 end,
  outBack = function(p) local c = 1.70158; return 1 + (c + 1) * (p - 1) ^ 3 + c * (p - 1) ^ 2 end,
}
S.Ease = ease

local tweens = {}
local running = {} -- snapshot: set/done callbacks may start or replace tweens mid-loop
local driver = CreateFrame("Frame")
driver:Hide()
driver:SetScript("OnUpdate", function(self, elapsed)
  wipe(running)
  for key, t in pairs(tweens) do running[key] = t end
  for key, t in pairs(running) do
    if tweens[key] == t then -- not replaced or stopped by an earlier callback
      t.t = t.t + elapsed
      local p = math.min(1, t.t / t.dur)
      t.set(lerp(t.from, t.to, t.ease(p)), p)
      if p >= 1 and tweens[key] == t then
        tweens[key] = nil
        if t.done then t.done() end
      end
    end
  end
  if not next(tweens) then self:Hide() end
end)

-- S.Tween(key, { dur, from, to, ease, set(value, p), done }); same key = replaces the running one
function S.Tween(key, a)
  a.t, a.dur = 0, a.dur or 0.25
  a.ease = type(a.ease) == "function" and a.ease or ease[a.ease or "outCubic"]
  tweens[key] = a
  driver:Show()
end

function S.StopTween(key) tweens[key] = nil end

-- fades a region's alpha to a value
function S.FadeTo(region, alpha, dur, done)
  S.Tween(region, { dur = dur or 0.15, from = region:GetAlpha(), to = alpha,
    set = function(v) region:SetAlpha(v) end, done = done })
end

-- Fonts --------------------------------------------------------------------
-- the game font, with a soft shadow
local fonts = {}
local function font(size, lang)
  lang = lang or ns.LANG
  local key = lang .. tostring(size)
  if not fonts[key] then
    local f = CreateFont("BooksOnMapForeverFont" .. key)
    f:SetFont(ns.FontPath(lang), size, "")
    if not f:GetFont() then f:SetFont(STANDARD_TEXT_FONT, size, "") end
    f:SetShadowColor(0, 0, 0, 0.9)
    f:SetShadowOffset(1, -1)
    fonts[key] = f
  end
  return fonts[key]
end

S.Font = font

-- fontstring: size, palette color name (weight: kept for callers, the game font has one)
function S.Text(parent, size, col, weight, layer)
  local fs = parent:CreateFontString(nil, layer or "OVERLAY")
  fs:SetFontObject(font(size or 13))
  fs:SetTextColor(color(C[col or "text"]))
  fs:SetJustifyH("LEFT")
  return fs
end

-- makes a one-line text fit a width (translations are longer or shorter than the English
-- layout): smaller font down to 9, then cut with "..."
function S.FitText(fs, maxWidth, size, lang)
  local r, g, b, a = fs:GetTextColor()
  fs:SetWidth(0)
  for s = size, 9, -1 do
    fs:SetFontObject(font(s, lang))
    if fs:GetStringWidth() <= maxWidth then
      fs:SetTextColor(r, g, b, a)
      return
    end
  end
  fs:SetTextColor(r, g, b, a)
  fs:SetWordWrap(false)
  fs:SetWidth(maxWidth)
end

-- Boxes --------------------------------------------------------------------
local function setBorderColor(f, r, g, b, a)
  for _, t in ipairs(f.borders) do
    if t.isCorner then t:SetVertexColor(r, g, b, a or 1) else t:SetColorTexture(r, g, b, a or 1) end
  end
end

local function frameLines(f, layer, sub, inset)
  local t, b, l, r = f:CreateTexture(nil, layer, nil, sub), f:CreateTexture(nil, layer, nil, sub),
    f:CreateTexture(nil, layer, nil, sub), f:CreateTexture(nil, layer, nil, sub)
  t:SetPoint("TOPLEFT", inset, -inset); t:SetPoint("TOPRIGHT", -inset, -inset); t:SetHeight(1)
  b:SetPoint("BOTTOMLEFT", inset, inset); b:SetPoint("BOTTOMRIGHT", -inset, inset); b:SetHeight(1)
  l:SetPoint("TOPLEFT", inset, -inset); l:SetPoint("BOTTOMLEFT", inset, inset); l:SetWidth(1)
  r:SetPoint("TOPRIGHT", -inset, -inset); r:SetPoint("BOTTOMRIGHT", -inset, inset); r:SetWidth(1)
  return { t, b, l, r }
end

-- square box: background (color, or {top, bottom} gradient) + 1px border (false: none)
function S.Box(f, bg, border)
  f.bg = f:CreateTexture(nil, "BACKGROUND", nil, -8)
  f.bg:SetAllPoints()
  if bg and type(bg[1]) == "table" then gradient(f.bg, bg[1], bg[2])
  else f.bg:SetColorTexture(color(bg or C.well)) end
  if border ~= false then
    f.borders = frameLines(f, "BORDER", 0, 0)
    f.SetBorderColor = setBorderColor
    f:SetBorderColor(color(border or C.trim))
  end
  return f
end

-- 9-slice: a square texture with `margin` px corners (out of `size`) stretched over a frame,
-- corners drawn at `cs` px; returns the pieces keyed by point, each with .row = TOP/MID/BOTTOM
local POINTS = {
  { "TOPLEFT", "TOP" }, { "TOP", "TOP" }, { "TOPRIGHT", "TOP" },
  { "LEFT", "MID" }, { "CENTER", "MID" }, { "RIGHT", "MID" },
  { "BOTTOMLEFT", "BOTTOM" }, { "BOTTOM", "BOTTOM" }, { "BOTTOMRIGHT", "BOTTOM" },
}
-- (rel: the region whose corners it covers, the frame itself by default)
local function slice9(f, file, size, margin, cs, layer, sub, rel)
  local m = margin / size
  local u = { 0, m, 1 - m, 1 }
  local tex = {}
  for i, p in ipairs(POINTS) do
    local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
    local t = f:CreateTexture(nil, layer, nil, sub)
    t:SetTexture(file)
    t:SetTexCoord(u[col + 1], u[col + 2], u[row + 1], u[row + 2])
    t.row = p[2]
    tex[p[1]] = t
  end
  for _, k in ipairs({ "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT" }) do
    tex[k]:SetSize(cs, cs); tex[k]:SetPoint(k, rel or f, k)
  end
  tex.TOP:SetPoint("TOPLEFT", tex.TOPLEFT, "TOPRIGHT"); tex.TOP:SetPoint("BOTTOMRIGHT", tex.TOPRIGHT, "BOTTOMLEFT")
  tex.BOTTOM:SetPoint("TOPLEFT", tex.BOTTOMLEFT, "TOPRIGHT"); tex.BOTTOM:SetPoint("BOTTOMRIGHT", tex.BOTTOMRIGHT, "BOTTOMLEFT")
  tex.LEFT:SetPoint("TOPLEFT", tex.TOPLEFT, "BOTTOMLEFT"); tex.LEFT:SetPoint("BOTTOMRIGHT", tex.BOTTOMLEFT, "TOPRIGHT")
  tex.RIGHT:SetPoint("TOPLEFT", tex.TOPRIGHT, "BOTTOMLEFT"); tex.RIGHT:SetPoint("BOTTOMRIGHT", tex.BOTTOMRIGHT, "TOPRIGHT")
  tex.CENTER:SetPoint("TOPLEFT", tex.TOPLEFT, "BOTTOMRIGHT"); tex.CENTER:SetPoint("BOTTOMRIGHT", tex.BOTTOMRIGHT, "TOPLEFT")
  return tex
end

-- rounded fill (radius r) over a frame, inset by `inset`: its pieces, colored top to bottom
local function roundFill(f, r, layer, sub, top, bottom, add, inset)
  local rel = f
  if inset then
    rel = CreateFrame("Frame", nil, f)
    rel:SetPoint("TOPLEFT", inset, -inset); rel:SetPoint("BOTTOMRIGHT", -inset, inset)
  end
  local pieces = slice9(f, MEDIA .. "RoundFill", 64, 16, r * 16 / 12, layer, sub, rel)
  for _, t in pairs(pieces) do
    if add then t:SetBlendMode("ADD") end
    if t.row == "TOP" then t:SetVertexColor(color(top))
    elseif t.row == "BOTTOM" then t:SetVertexColor(color(bottom))
    else gradient(t, top, bottom, false, true) end
  end
  return pieces
end

-- card of the default theme: raised surface, thin edge (Forever theme: the dark box)
function S.Card(f, r)
  if S.FOREVER then return S.Box(f, { 0, 0, 0, 0.35 }, C.rule) end
  return S.Rounded(f, r or 9, C.card1, C.card2, C.line)
end

-- light over a rounded frame, for the hover (its own frame: fades as a whole)
function S.RoundLight(f, r, col, a1, a2)
  local h = CreateFrame("Frame", nil, f)
  h:SetAllPoints()
  h:SetFrameLevel(f:GetFrameLevel())
  roundFill(h, r, "BACKGROUND", -6, { col[1], col[2], col[3], a1 }, { col[1], col[2], col[3], a2 }, true)
  return h
end

-- horizontal pill as wide as the frame, whatever its width; returns a function(c1, c2) that colors it
function S.Pill(f, layer, sub)
  local function piece(u1, u2)
    local t = f:CreateTexture(nil, layer or "ARTWORK", nil, sub or 0)
    t:SetTexture(MEDIA .. "Pill")
    t:SetTexCoord(u1, u2, 0, 1)
    return t
  end
  local l, m, r = piece(0, 0.25), piece(0.25, 0.75), piece(0.75, 1)
  l:SetPoint("TOPLEFT"); l:SetPoint("BOTTOMLEFT")
  r:SetPoint("TOPRIGHT"); r:SetPoint("BOTTOMRIGHT")
  m:SetPoint("TOPLEFT", l, "TOPRIGHT"); m:SetPoint("BOTTOMRIGHT", r, "BOTTOMLEFT")
  local function fit()
    local w = math.max(0.01, math.min(f:GetHeight(), f:GetWidth()) / 2)
    l:SetWidth(w); r:SetWidth(w)
  end
  f:HookScript("OnSizeChanged", fit)
  fit()
  return function(c1, c2)
    c2 = c2 or c1
    local a = { lerpColor(c1, c2, 0.1) }
    local b = { lerpColor(c1, c2, 0.9) }
    l:SetVertexColor(color(a)); r:SetVertexColor(color(b))
    gradient(m, a, b, true, true)
  end
end

-- thin rounded bar that slides to its value: bar:SetFraction(0 to 1, color left, color right)
function S.MiniBar(parent, height)
  local bar = CreateFrame("Frame", nil, parent)
  bar:SetHeight(height)
  S.Pill(bar, "BACKGROUND")(C.well)
  local fill = CreateFrame("Frame", nil, bar)
  fill:SetPoint("TOPLEFT"); fill:SetPoint("BOTTOMLEFT")
  fill:SetWidth(0.01)
  local paintFill = S.Pill(fill)
  bar.shown = 0
  local function place(v)
    bar.shown = v
    fill:SetWidth(math.max(height, bar:GetWidth() * v))
    fill:SetShown(v > 0.005)
  end
  function bar:SetFraction(frac, c1, c2)
    paintFill(c1, c2)
    if not self:IsVisible() or math.abs(frac - self.shown) < 0.001 then S.StopTween(fill); place(frac) return end
    S.Tween(fill, { dur = 0.7, from = self.shown, to = frac, ease = "outCubic", set = place })
  end
  bar:HookScript("OnSizeChanged", function() place(bar.shown) end)
  return bar
end

-- a mask cutting a texture ("IconMask": rounded square, "Circle")
function S.Mask(parent, tex, file)
  if not (parent.CreateMaskTexture and tex.AddMaskTexture) then return end
  local m = parent:CreateMaskTexture()
  m:SetTexture(MEDIA .. (file or "IconMask"), "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
  m:SetAllPoints(tex)
  tex:AddMaskTexture(m)
  return m
end

-- soft halo around a frame (black by default, or col)
function S.Shadow(f, size, alpha, col)
  size = size or 14
  local holder = CreateFrame("Frame", nil, f)
  if S.FOREVER then -- the game's frames have no halo (an empty holder: callers read f.shadow)
    f.shadow = holder
    return holder
  end
  holder:SetPoint("TOPLEFT", -size, size)
  holder:SetPoint("BOTTOMRIGHT", size, -size)
  holder:SetFrameLevel(math.max(0, f:GetFrameLevel() - 1))
  col = col or { 0, 0, 0 }
  for _, t in pairs(slice9(holder, MEDIA .. "Shadow", 64, 16, size * 1.6, "BACKGROUND", -8)) do
    t:SetVertexColor(col[1], col[2], col[3], alpha or 0.7)
  end
  f.shadow = holder
  return holder
end

-- rounded box (radius r): vertical gradient (top, bottom) and a 1px border, both from
-- pre-drawn rounded textures so the corners line up exactly
function S.Rounded(f, r, top, bottom, border)
  r, top, bottom = r or 12, top or C.bg1, bottom or C.bg2
  if S.FOREVER then -- the game's small dialog frame: dark background, thin gold border
    backdrop(f, SMALL, { 1, 1, 1, 1 }, border or { 1, 1, 1, 1 })
    return f
  end
  local cs = r * 16 / 12 -- textures: radius 12 in a 16px margin
  for _, t in pairs(slice9(f, MEDIA .. "RoundFill", 64, 16, cs, "BACKGROUND", -7)) do
    if t.row == "TOP" then t:SetVertexColor(color(top))
    elseif t.row == "BOTTOM" then t:SetVertexColor(color(bottom))
    else gradient(t, top, bottom, false, true) end
  end
  f.borders = {}
  for _, t in pairs(slice9(f, MEDIA .. "RoundEdge", 64, 16, cs, "BORDER", 1)) do
    t.isCorner = true
    f.borders[#f.borders + 1] = t
  end
  f.SetBorderColor = setBorderColor
  f:SetBorderColor(color(border or C.trim))
  return f
end

-- line fading out on both sides (gold in the middle)
function S.Rule(parent, col, alpha)
  local holder = CreateFrame("Frame", nil, parent)
  holder:SetHeight(1)
  local c1, c2 = { col[1], col[2], col[3], 0 }, { col[1], col[2], col[3], alpha or 1 }
  local l = holder:CreateTexture(nil, "ARTWORK")
  l:SetPoint("TOPLEFT"); l:SetPoint("BOTTOMRIGHT", holder, "BOTTOM")
  gradient(l, c1, c2, true)
  local r = holder:CreateTexture(nil, "ARTWORK")
  r:SetPoint("TOPLEFT", holder, "TOP"); r:SetPoint("BOTTOMRIGHT")
  gradient(r, c2, c1, true)
  return holder
end

-- icon with a thin trim frame, cropped edges
function S.Icon(parent, size, layer)
  local holder = CreateFrame("Frame", nil, parent)
  holder:SetSize(size, size)
  if not S.FOREVER then -- rounded corners, a thin edge
    local tex = holder:CreateTexture(nil, layer or "ARTWORK")
    tex:SetAllPoints()
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    S.Mask(holder, tex)
    holder.tex, holder.borders = tex, {}
    local edge = CreateFrame("Frame", nil, holder)
    edge:SetAllPoints()
    for _, t in pairs(slice9(edge, MEDIA .. "RoundEdge", 64, 16, size * 0.29, "OVERLAY", 1)) do
      t.isCorner = true
      holder.borders[#holder.borders + 1] = t
    end
    holder.SetBorderColor = setBorderColor
    holder:SetBorderColor(1, 1, 1, 0.14)
    return holder
  end
  S.Box(holder, { 0, 0, 0, 1 }, C.trim)
  local tex = holder:CreateTexture(nil, layer or "ARTWORK")
  tex:SetPoint("TOPLEFT", 1, -1)
  tex:SetPoint("BOTTOMRIGHT", -1, 1)
  tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  holder.tex = tex
  return holder
end

-- smooth hover: a highlight region fades in/out with the mouse
function S.HoverFade(frame, region, alpha)
  region:SetAlpha(0)
  frame:HookScript("OnEnter", function() S.FadeTo(region, alpha or 1, 0.12) end)
  frame:HookScript("OnLeave", function() S.FadeTo(region, 0, 0.25) end)
end

-- row highlight: gold wash fading to the right + gold bar on the left
function S.RowHighlight(row)
  local hl = CreateFrame("Frame", nil, row)
  hl:SetAllPoints()
  if not S.FOREVER then
    roundFill(hl, 6, "BACKGROUND", 1, { C.glow[1], C.glow[2], C.glow[3], 0.1 }, { C.glow[1], C.glow[2], C.glow[3], 0.1 })
    S.HoverFade(row, hl)
    return hl
  end
  local wash = hl:CreateTexture(nil, "BACKGROUND", nil, 1)
  wash:SetAllPoints()
  gradient(wash, { C.glow[1], C.glow[2], C.glow[3], 0.14 }, { C.glow[1], C.glow[2], C.glow[3], 0 }, true)
  local bar = hl:CreateTexture(nil, "ARTWORK")
  bar:SetPoint("TOPLEFT"); bar:SetPoint("BOTTOMLEFT"); bar:SetWidth(2)
  bar:SetColorTexture(color(C.gold))
  S.HoverFade(row, hl)
  return hl
end

-- Close button: gold x, red-gold glow on hover --------------------------------
function S.CloseButton(parent, onClick)
  if S.FOREVER then -- the game's red x
    local b = CreateFrame("Button", nil, parent, "UIPanelCloseButton")
    b:SetSize(28, 28)
    b:SetScript("OnClick", onClick or function() S.Close(parent) end)
    return b
  end
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(24, 24)
  local disc = b:CreateTexture(nil, "BACKGROUND")
  disc:SetTexture(MEDIA .. "Circle")
  disc:SetAllPoints()
  disc:SetVertexColor(0.9, 0.24, 0.28)
  S.HoverFade(b, disc)
  local x = b:CreateTexture(nil, "ARTWORK")
  x:SetTexture(MEDIA .. "Cross")
  x:SetSize(16, 16)
  x:SetPoint("CENTER")
  x:SetVertexColor(color(C.muted))
  b:HookScript("OnEnter", function() x:SetVertexColor(1, 1, 1) end)
  b:HookScript("OnLeave", function() x:SetVertexColor(color(C.muted)) end)
  b:SetScript("OnClick", onClick or function() S.Close(parent) end)
  return b
end

-- Windows ------------------------------------------------------------------
-- opening: fade + short rise with a soft overshoot
function S.AnimateOpen(f, dx, dy)
  local p, rel, rp, x, y = f:GetPoint(1)
  if not p then return end
  f.home = f.home or { p, rel, rp, x, y }
  local h = f.home
  dx, dy = dx or 0, dy or -12
  f:SetAlpha(0)
  S.Tween(f, { dur = 0.32, from = 0, to = 1, ease = "outBack", set = function(v, pr)
    f:SetAlpha(math.min(1, pr * 2.5))
    f:ClearAllPoints()
    f:SetPoint(h[1], h[2], h[3], h[4] + dx * (1 - v), h[5] + dy * (1 - v))
  end })
end

-- closing: quick fade, then hide
function S.Close(f)
  if not f:IsShown() then return end
  S.Tween(f, { dur = 0.14, from = f:GetAlpha(), to = 0, set = function(v) f:SetAlpha(v) end,
    done = function() f:Hide(); f:SetAlpha(1) end })
end

-- closing the other way round from AnimateOpen: slides back (dx, dy) while fading, then hides
function S.AnimateClose(f, dx, dy)
  if not f:IsShown() then return end
  local p, rel, rp, x, y = f:GetPoint(1)
  f.home = f.home or { p, rel, rp, x, y }
  local h = f.home
  dx, dy = dx or 0, dy or -12
  local a0 = f:GetAlpha()
  S.Tween(f, { dur = 0.2, from = 0, to = 1, ease = "inOutCubic", set = function(v)
    f:SetAlpha(a0 * (1 - v))
    f:ClearAllPoints()
    f:SetPoint(h[1], h[2], h[3], h[4] + dx * v, h[5] + dy * v)
  end, done = function()
    f.closing = nil
    f:Hide()
    f:SetAlpha(1)
    f:ClearAllPoints()
    f:SetPoint(h[1], h[2], h[3], h[4], h[5])
  end })
end

-- collapsible section: clicking the header folds the body (height + fade), with a +/- sign
-- that morphs; isOpen() / setOpen(bool) store the state
function S.Collapsible(header, body, height, isOpen, setOpen)
  if body.SetClipsChildren then pcall(body.SetClipsChildren, body, true) end
  S.Foldable(header, isOpen, setOpen, function(p)
    body:SetHeight(math.max(0.01, height * p))
    body:SetAlpha(p)
    body:SetShown(p > 0.01)
  end)
end

-- clickable header with a +/- sign (left of `anchor`, or at the right edge); apply(p) gets the
-- open fraction (1 = open, 0 = folded) at every step of the eased animation
function S.Foldable(header, isOpen, setOpen, apply, anchor)
  header:EnableMouse(true)
  local sign = CreateFrame("Frame", nil, header)
  sign:SetSize(10, 10)
  if anchor then sign:SetPoint("RIGHT", anchor, "LEFT", -10, 0) else sign:SetPoint("RIGHT", 0, 2) end
  local hLine = sign:CreateTexture(nil, "OVERLAY")
  hLine:SetSize(10, 2); hLine:SetPoint("CENTER")
  local vLine = sign:CreateTexture(nil, "OVERLAY")
  vLine:SetSize(2, 10); vLine:SetPoint("CENTER")
  local function tint(col) for _, l in ipairs({ hLine, vLine }) do l:SetColorTexture(color(col)) end end
  tint(C.muted)

  local shown = isOpen() and 1 or 0
  local function step(v)
    shown = v
    vLine:SetHeight(math.max(0.01, 10 * (1 - v))) -- minus when open, plus when folded
    apply(v)
  end
  step(shown)
  header.foldShown = function() return shown end

  header:SetScript("OnMouseUp", function()
    local open = not isOpen()
    setOpen(open)
    S.Tween(header, { dur = 0.3, from = shown, to = open and 1 or 0, ease = "outCubic", set = step })
  end)
  header:SetScript("OnEnter", function() header.label:SetTextColor(1, 1, 1); tint(C.gold) end)
  header:SetScript("OnLeave", function() header.label:SetTextColor(color(header.labelColor or C.gold)); tint(C.muted) end)
end

-- blue light along the inner edges, fading toward the dark centre; depth 48 matches the
-- rounded box corners (radius 12), smaller depths give tighter corners
-- the glow breathes slowly
function S.EdgeGlow(f, depth, alpha)
  if S.FOREVER then return end -- not on the game's frames
  depth, alpha = depth or 48, alpha or 0.24
  -- the corners of a deep glow overlap on a small frame (edges with a negative size: light slabs)
  local w, h = f:GetSize()
  if w and h and w > 0 and h > 0 then depth = math.min(depth, math.floor(math.min(w, h) / 2) - 2) end
  local pieces = slice9(f, MEDIA .. "RoundGlow", 128, 48, depth, "BACKGROUND", -5)
  for _, t in pairs(pieces) do t:SetVertexColor(C.edge[1], C.edge[2], C.edge[3], alpha) end

  -- own driver frame: the owner's OnUpdate stays free; runs only while visible
  local driver = CreateFrame("Frame", nil, f)
  local clock = math.random() * 6
  driver:SetScript("OnUpdate", function(_, elapsed)
    clock = clock + elapsed
    local a = 0.9 + 0.1 * math.sin(clock * 1.6) -- ~4 s cycle, gentle
    for _, t in pairs(pieces) do t:SetAlpha(a) end
  end)
end

-- Forever theme: the game's portrait window, as in Dungeon Quests Forever: the addon icon in the
-- round portrait, the title in the strip along the top, the red close button, spellbook
-- parchment, and a dark box holding the content (light texts stay readable). Its header is
-- FOREVER_SHIFT px taller than the default one: f.shift tells the callers how much lower the
-- content starts. f.titleBar is the row under the title, right of the portrait (drag handle,
-- controls); f.corner is what right-side controls anchor to (the close button by default).
local FOREVER_SHIFT, FOREVER_HEADER = 22, 60

local function atlasExists(name)
  return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(name) ~= nil
end

-- spellbook page behind a window, from `top` px under its top edge
local function parchment(f, top)
  local page = f:CreateTexture(nil, "BACKGROUND", nil, 2)
  page:SetPoint("TOPLEFT", 6, -top)
  page:SetPoint("BOTTOMRIGHT", -6, 6)
  if atlasExists("spellbook-background-evergreen-left") then
    page:SetAtlas("spellbook-background-evergreen-left")
  else
    page:SetTexture("Interface\\Spellbook\\Spellbook-Page-1")
    page:SetTexCoord(0, 0.86, 0, 0.9)
  end
  if S.HARDCORE then page:SetVertexColor(1, 0.66, 0.6) end -- (hardcore mode: a red tint)
  return page
end

local function gameWindow(name, parent, width, height, title)
  local ok, f = pcall(CreateFrame, "Frame", name, parent or UIParent, "PortraitFrameTemplate")
  if not ok or not f then -- (template missing: the gold-bordered dialog box)
    f = CreateFrame("Frame", name, parent or UIParent)
    backdrop(f, DIALOG)
    f.CloseButton = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    f.CloseButton:SetPoint("TOPRIGHT", -4, -4)
  end
  f:SetSize(width, height + FOREVER_SHIFT)
  f.shift = FOREVER_SHIFT
  f:EnableMouse(true)
  f:SetClampedToScreen(true)

  -- portrait: the addon icon, cut round
  local tex = (f.PortraitContainer and f.PortraitContainer.portrait) or f.portrait
  if not tex then
    tex = f:CreateTexture(nil, "OVERLAY")
    tex:SetSize(58, 58)
    tex:SetPoint("TOPLEFT", -5, 7)
  end
  tex:SetTexture(ns.ADDON_ICON)
  if tex.SetMask then pcall(tex.SetMask, tex, "Interface\\CharacterFrame\\TempPortraitAlphaMask") end
  f.portraitTex = tex

  -- title in the strip along the top
  f.title = f.TitleText or (f.TitleContainer and f.TitleContainer.TitleText)
  if not f.title then
    f.title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    f.title:SetPoint("TOP", 0, -5)
  end
  f.title:SetText(title or "")

  -- the title strip: a drag handle (S.Draggable picks it up along with the title bar)
  f.dragStrip = CreateFrame("Frame", nil, f)
  f.dragStrip:SetPoint("TOPLEFT", 58, 0)
  f.dragStrip:SetPoint("TOPRIGHT", -28, 0)
  f.dragStrip:SetHeight(22)

  -- spellbook page, and the dark box the content sits in: drawn on the window itself, above the
  -- page and under every text (f.inset only places it: callers may move its bottom up to leave
  -- room for buttons on the page)
  f.parchment = parchment(f, FOREVER_HEADER)
  f.inset = CreateFrame("Frame", nil, f)
  f.inset:SetPoint("TOPLEFT", 8, -(FOREVER_HEADER + 2))
  f.inset:SetPoint("BOTTOMRIGHT", -8, 8)
  for _, t in pairs(slice9(f, MEDIA .. "RoundFill", 64, 16, 8, "BACKGROUND", 3, f.inset)) do
    t:SetVertexColor(0.03, 0.025, 0.02, 0.88)
  end
  for _, t in pairs(slice9(f, MEDIA .. "RoundEdge", 64, 16, 8, "BACKGROUND", 4, f.inset)) do
    t:SetVertexColor(C.trim[1], C.trim[2], C.trim[3], 0.9)
  end

  -- row under the title, right of the portrait
  local bar = CreateFrame("Frame", nil, f)
  bar:SetPoint("TOPLEFT", 58, -22)
  bar:SetPoint("TOPRIGHT", -6, -22)
  bar:SetHeight(FOREVER_HEADER - 24)
  f.titleBar = bar
  f.corner = CreateFrame("Frame", nil, bar)
  f.corner:SetSize(1, 1)
  f.corner:SetPoint("RIGHT", bar, "RIGHT", 0, 0)

  -- the template's close button goes through HideUIPanel (blocked in combat)
  f.close = f.CloseButton
  f.close:SetScript("OnClick", function() S.Close(f) end)
  f:HookScript("OnShow", function(self) S.AnimateOpen(self, self.openDX, self.openDY) end)
  return f
end

-- rounded gradient window, shadow, title row with a fading gold rule under it
local window

-- a window; the top-level ones join the game's gamepad navigation (modules/Gamepad.lua)
function S.Window(name, parent, width, height, title)
  local f = S.FOREVER and gameWindow(name, parent, width, height, title) or window(name, parent, width, height, title)
  if (parent or UIParent) == UIParent and ns.GamepadWindow then
    ns.GamepadWindow(f, false, function() if f.close then f.close:Click() else S.Close(f) end end)
  end
  return f
end

function window(name, parent, width, height, title)
  local f = CreateFrame("Frame", name, parent or UIParent)
  f:SetSize(width, height)
  f:EnableMouse(true)
  f:SetClampedToScreen(true)
  S.Shadow(f, 26, 0.85) -- soft black shadow
  S.Rounded(f, 12, C.bg1, C.bg2, C.line)
  S.EdgeGlow(f, 48, 0.05)
  local light = S.Rule(f, C.ring, 0.8) -- a line of light along the top edge
  light:SetPoint("TOPLEFT", 60, 0)
  light:SetPoint("TOPRIGHT", -60, 0)
  f.shift = 0

  local bar = CreateFrame("Frame", nil, f)
  bar:SetPoint("TOPLEFT", 1, -1)
  bar:SetPoint("TOPRIGHT", -1, -1)
  bar:SetHeight(38)
  f.titleBar = bar
  f.title = S.Text(bar, 16, "text", "extrabold")
  f.title:SetPoint("LEFT", 14, 0)
  f.title:SetText(title or "")

  f.close = S.CloseButton(f)
  f.close:SetPoint("RIGHT", bar, "RIGHT", -8, 0)
  f.corner = f.close
  f.close:SetFrameLevel(bar:GetFrameLevel() + 5) -- above the title bar, which takes the mouse for dragging
  f:HookScript("OnShow", function(self) S.AnimateOpen(self, self.openDX, self.openDY) end)
  return f
end

-- makes a frame draggable by a handle (onStop: after moving)
function S.Draggable(f, handle, onStop)
  f:SetMovable(true)
  handle = handle or f
  local function start() S.StopTween(f); f:SetAlpha(1); f:StartMoving() end
  local function stop()
    f:StopMovingOrSizing()
    local p, rel, rp, x, y = f:GetPoint(1)
    f.home = { p, rel, rp, x, y }
    if onStop then onStop(f) end
  end
  local handles = { handle }
  -- Forever theme: the title strip along the top also moves the window
  if handle == f.titleBar and f.dragStrip then handles[2] = f.dragStrip end
  for _, h in ipairs(handles) do
    h:EnableMouse(true)
    h:RegisterForDrag("LeftButton")
    h:SetScript("OnDragStart", start)
    h:SetScript("OnDragStop", stop)
  end
end

-- Section header: gold label, optional right text, rule fading to the right
function S.Section(parent, text)
  local h = CreateFrame("Frame", nil, parent)
  h:SetHeight(22)
  local dot = h:CreateTexture(nil, "ARTWORK")
  if S.FOREVER then
    dot:SetSize(4, 4)
    dot:SetPoint("LEFT", 0, 2)
    dot:SetColorTexture(color(C.gold))
  else
    dot:SetSize(3, 12)
    dot:SetPoint("LEFT", 0, 1)
    gradient(dot, C.fill1, C.fill2)
    h.labelColor = C.text
  end
  h.label = S.Text(h, 13, S.FOREVER and "gold" or "text", "extrabold")
  h.label:SetPoint("LEFT", dot, "RIGHT", 7, 0)
  h.label:SetText(text or "")
  h.right = S.Text(h, 12, "muted", "medium")
  h.right:SetPoint("RIGHT", 0, 2)
  local line = h:CreateTexture(nil, "BORDER")
  line:SetPoint("BOTTOMLEFT"); line:SetPoint("BOTTOMRIGHT"); line:SetHeight(1)
  gradient(line, { C.ring[1], C.ring[2], C.ring[3], S.FOREVER and 0.7 or 0.28 }, { C.ring[1], C.ring[2], C.ring[3], 0 }, true)
  return h
end

-- Buttons ------------------------------------------------------------------
-- Forever theme: the game's red panel button; a text too wide for it takes the small font
local function gameButton(parent, text, width, height, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(width or 120, height or 26)
  b.fitWidth = (width or 120) - 8
  local setText = b.SetText
  local function fit(self)
    local small = self.text and self.text:GetStringWidth() > self.fitWidth
    self:SetNormalFontObject(small and GameFontNormalSmall or GameFontNormal)
    self:SetHighlightFontObject(small and GameFontHighlightSmall or GameFontHighlight)
    self:SetDisabledFontObject(small and GameFontDisableSmall or GameFontDisable)
  end
  function b:SetText(t)
    self:SetNormalFontObject(GameFontNormal) -- measured at full size first
    setText(self, t or "")
    self.text = self:GetFontString()
    fit(self)
  end
  b:SetText(text)
  b:SetScript("OnClick", onClick)
  return b
end

-- gradient button with gloss; hover = border tweens to gold + inner glow. primary = gold
function S.Button(parent, text, width, height, onClick, primary)
  if S.FOREVER then return gameButton(parent, text, width, height, onClick) end
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(width or 120, height or 26)
  local border = primary and C.ring or C.trim
  local radius = math.min(7, (height or 26) * 0.3)
  if primary then S.Rounded(b, radius, C.primary1, C.primary2, border)
  else S.Rounded(b, radius, C.btn1, C.btn2, border) end
  S.HoverFade(b, S.RoundLight(b, radius, C.spark, primary and 0.28 or 0.16, primary and 0.1 or 0.05))

  b.text = S.Text(b, 12, "text")
  b.text:SetPoint("CENTER")
  b.text:SetJustifyH("CENTER")
  b.fitWidth = (width or 120) - 8
  b.text:SetText(text)
  S.FitText(b.text, b.fitWidth, 12)
  local function tint(to)
    local from = b.borderNow or border
    S.Tween(b.borders, { dur = 0.18, from = 0, to = 1, set = function(v)
      local r, g, bl, a = lerpColor(from, to, v)
      b.borderNow = { r, g, bl, a }
      b:SetBorderColor(r, g, bl, a)
    end })
  end
  b:HookScript("OnEnter", function() tint(C.gold) end)
  b:HookScript("OnLeave", function() tint(border) end)
  b:SetScript("OnMouseDown", function(self) self.text:SetPoint("CENTER", 0, -1) end)
  b:SetScript("OnMouseUp", function(self) self.text:SetPoint("CENTER") end)
  b:SetScript("OnClick", onClick)
  function b:SetText(t)
    self.text:SetText(t)
    S.FitText(self.text, self.fitWidth, 12)
  end
  return b
end

-- Dropdown ------------------------------------------------------------------
-- button with a chevron that flips, and a rounded menu that slides and fades in; a click
-- anywhere else closes it. options = { {value, button text, menu text, language of its font}, ... }
local MENU_ROW, MENU_PAD = 22, 5
function S.Dropdown(parent, options, width, menuWidth, getValue, onSelect, tooltip)
  local b = S.Button(parent, "", width, 22)
  b.fitWidth = width - 22 -- room for the chevron
  b.text:ClearAllPoints()
  b.text:SetPoint("CENTER", -6, 0)
  if not S.FOREVER then -- (the game's button keeps its own pressed look)
    b:SetScript("OnMouseDown", nil)
    b:SetScript("OnMouseUp", nil)
  end

  -- chevron drawn with two rotated lines (the game font has no arrow glyph)
  local function chevronBar(x)
    local t = b:CreateTexture(nil, "OVERLAY")
    t:SetTexture(WHITE)
    t:SetSize(6, 1.6)
    t:SetPoint("CENTER", b, "RIGHT", x, 0)
    t:SetVertexColor(color(C.gold))
    return t
  end
  local barL, barR = chevronBar(-13), chevronBar(-8.6)
  local angle = 40
  local function setChevron(a)
    angle = a
    barL:SetRotation(math.rad(-a))
    barR:SetRotation(math.rad(a))
  end
  local function flipChevron(to)
    S.Tween(barL, { dur = 0.2, from = angle, to = to, set = setChevron })
  end
  setChevron(angle)

  local menu, catcher, rows

  local function close(instant)
    if not menu or not menu:IsShown() then return end
    catcher:Hide()
    flipChevron(40)
    if instant then
      S.StopTween(menu)
      menu:Hide()
      menu:SetAlpha(1)
    else
      S.Close(menu)
    end
  end

  local function refreshLabel()
    local v = getValue()
    for _, o in ipairs(options) do
      if o[1] == v then b:SetText(o[2]) end
    end
  end

  local function refreshRows()
    local v = getValue()
    for _, row in ipairs(rows) do
      local on = row.value == v
      row.dot:SetShown(on)
      row.text:SetTextColor(color(on and C.gold or C.text))
    end
  end

  local function build()
    catcher = CreateFrame("Button", nil, UIParent)
    catcher:SetAllPoints(UIParent)
    catcher:SetFrameStrata("TOOLTIP")
    catcher:SetFrameLevel(10)
    catcher:RegisterForClicks("AnyUp")
    catcher:SetScript("OnClick", function() close() end)
    catcher:Hide()

    menu = CreateFrame("Frame", nil, UIParent)
    menu:SetFrameStrata("TOOLTIP")
    menu:SetFrameLevel(20)
    menu:SetSize(menuWidth, #options * MENU_ROW + 2 * MENU_PAD)
    menu:SetPoint("TOPRIGHT", b, "BOTTOMRIGHT", 0, -4)
    menu:SetClampedToScreen(true)
    menu:EnableMouse(true)
    S.Shadow(menu, 10, 0.6)
    S.Rounded(menu, 6)
    menu:Hide()
    menu:HookScript("OnHide", function() catcher:Hide() end)
    if ns.GamepadWindow then ns.GamepadWindow(menu, true, function() close() end) end -- (gamepad: D-pad on its rows)

    rows = {}
    for i, o in ipairs(options) do
      local row = CreateFrame("Button", nil, menu)
      row:SetPoint("TOPLEFT", MENU_PAD, -MENU_PAD - (i - 1) * MENU_ROW)
      row:SetPoint("TOPRIGHT", -MENU_PAD, -MENU_PAD - (i - 1) * MENU_ROW)
      row:SetHeight(MENU_ROW)
      row.value = o[1]
      row.dot = row:CreateTexture(nil, "OVERLAY")
      row.dot:SetTexture(MEDIA .. "Dot")
      row.dot:SetSize(7, 7)
      row.dot:SetPoint("LEFT", 7, 0)
      row.dot:SetVertexColor(color(C.gold))
      -- each language is written in its own alphabet, whatever the active language is
      row.text = S.Text(row, 12)
      row.text:SetFontObject(font(12, o[4]))
      row.text:SetPoint("LEFT", 20, 0)
      row.text:SetText(o[3])
      S.FitText(row.text, menuWidth - 2 * MENU_PAD - 26, 12, o[4])
      row:SetScript("OnEnter", function(self) self.text:SetTextColor(1, 1, 1) end)
      row:SetScript("OnLeave", refreshRows)
      S.RowHighlight(row) -- (hooks OnEnter/OnLeave: after them)
      row:SetScript("OnClick", function()
        close()
        onSelect(o[1])
        refreshLabel()
      end)
      rows[i] = row
    end
  end

  b:SetScript("OnClick", function()
    if not menu then build() end
    if menu:IsShown() and catcher:IsShown() then
      close()
      return
    end
    GameTooltip:Hide()
    refreshRows()
    catcher:Show()
    menu:Show()
    flipChevron(-40)
    S.AnimateOpen(menu, 0, 8)
  end)
  if tooltip then
    b:HookScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
      GameTooltip:AddLine(tooltip, 1, 1, 1)
      GameTooltip:Show()
    end)
    b:HookScript("OnLeave", function() GameTooltip:Hide() end)
  end
  b:HookScript("OnHide", function() close(true) end)
  b.Refresh = refreshLabel
  refreshLabel()
  return b
end

-- Action menu --------------------------------------------------------------
-- small menu next to a frame, a title then one row per action: items = { { text, func }, ... }.
-- A click outside (or B) closes it. Every action is one plain click away (gamepad cursor)
local actionMenu, actionCatcher

function S.CloseActionMenu(instant)
  if not actionMenu or not actionMenu:IsShown() then return end
  actionCatcher:Hide()
  if instant then
    S.StopTween(actionMenu)
    actionMenu:Hide()
    actionMenu:SetAlpha(1)
  else
    S.Close(actionMenu)
  end
end

local function buildActionMenu()
  actionCatcher = CreateFrame("Button", nil, UIParent)
  actionCatcher:SetAllPoints(UIParent)
  actionCatcher:SetFrameStrata("TOOLTIP")
  actionCatcher:SetFrameLevel(10)
  actionCatcher:RegisterForClicks("AnyUp")
  actionCatcher:SetScript("OnClick", function() S.CloseActionMenu() end)
  actionCatcher:Hide()

  actionMenu = CreateFrame("Frame", "BooksOnMapForeverActionMenu", UIParent)
  actionMenu:SetFrameStrata("TOOLTIP")
  actionMenu:SetFrameLevel(20)
  actionMenu:SetClampedToScreen(true)
  actionMenu:EnableMouse(true)
  S.Shadow(actionMenu, 10, 0.6)
  S.Rounded(actionMenu, 6)
  actionMenu.title = S.Text(actionMenu, 12, "gold")
  actionMenu.title:SetPoint("TOPLEFT", MENU_PAD + 8, -MENU_PAD - 5)
  actionMenu.title:SetWordWrap(false)
  actionMenu.rule = S.Rule(actionMenu, C.gold, 0.6)
  actionMenu.rule:SetPoint("TOPLEFT", MENU_PAD + 4, -MENU_PAD - 22)
  actionMenu.rule:SetPoint("TOPRIGHT", -MENU_PAD - 4, -MENU_PAD - 22)
  actionMenu.rows = {}
  actionMenu:SetScript("OnHide", function() actionCatcher:Hide() end) -- (Escape)
  actionMenu:Hide()
  -- (not in UISpecialFrames: under the gamepad interface that list taints the game menu, Myslot notes; B and a
  -- click outside close it)
  if ns.GamepadWindow then ns.GamepadWindow(actionMenu, true, S.CloseActionMenu) end -- (a popup: D-pad on its rows)
end

local function actionRow(i)
  local row = actionMenu.rows[i]
  if row then return row end
  row = CreateFrame("Button", nil, actionMenu)
  row:SetHeight(MENU_ROW)
  row.text = S.Text(row, 12)
  row.text:SetPoint("LEFT", 10, 0)
  row.text:SetPoint("RIGHT", -6, 0)
  row.text:SetWordWrap(false)
  row:SetScript("OnEnter", function(self) self.text:SetTextColor(1, 1, 1) end)
  row:SetScript("OnLeave", function(self) self.text:SetTextColor(color(C.text)) end)
  S.RowHighlight(row) -- (hooks OnEnter/OnLeave: after them)
  row:SetScript("OnClick", function(self)
    S.CloseActionMenu()
    if self.func then self.func() end
  end)
  actionMenu.rows[i] = row
  return row
end

-- full width of a text, even when its fontstring is narrower
local function textWidth(fs)
  return math.ceil(fs.GetUnboundedStringWidth and fs:GetUnboundedStringWidth() or fs:GetStringWidth())
end

function S.ActionMenuShown()
  return actionMenu ~= nil and actionMenu:IsShown()
end

function S.ActionMenu(anchor, title, items)
  if not actionMenu then buildActionMenu() end
  S.CloseActionMenu(true)
  actionMenu.title:SetText(title or "")
  local width = math.max(170, textWidth(actionMenu.title) + 2 * MENU_PAD + 20)
  local top = MENU_PAD + 26
  for i, item in ipairs(items) do
    local row = actionRow(i)
    row.text:SetText(item[1])
    row.text:SetTextColor(color(C.text))
    row.func = item[2]
    width = math.max(width, textWidth(row.text) + 2 * MENU_PAD + 24)
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", MENU_PAD, -top - (i - 1) * MENU_ROW)
    row:SetPoint("TOPRIGHT", -MENU_PAD, -top - (i - 1) * MENU_ROW)
    row:Show()
  end
  for i = #items + 1, #actionMenu.rows do actionMenu.rows[i]:Hide() end
  width = math.min(width, 320)
  actionMenu.title:SetWidth(width - 2 * MENU_PAD - 16)
  actionMenu:SetSize(width, top + #items * MENU_ROW + MENU_PAD)
  -- at the cursor (also the gamepad's): the minimap pins move and the map pins are recycled
  local x, y = GetCursorPosition()
  local scale = UIParent:GetEffectiveScale()
  actionMenu:ClearAllPoints()
  if x and x > 0 and not (ns.GamepadUI and ns.GamepadUI()) then -- (gamepad: next to the pin)
    actionMenu:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / scale + 8, y / scale - 8)
  else
    actionMenu:SetPoint("TOPLEFT", anchor, "BOTTOMRIGHT", 2, -2)
  end
  actionMenu.home = nil -- (a new place each time: AnimateOpen keeps the first one otherwise)
  GameTooltip:Hide()
  actionCatcher:Show()
  actionMenu:Show()
  S.AnimateOpen(actionMenu, 0, 8)
end

-- Checkbox -----------------------------------------------------------------
-- dark well, trim border, gold check that pops in; the label is part of the clickable area
-- the label part, shared by both themes
local function checkLabel(c, label)
  c.text = S.Text(c, 13, "text", "medium")
  c.text:SetPoint("LEFT", c, "RIGHT", S.FOREVER and 4 or 9, 0)
  c.text:SetText(label)
  c:SetHitRectInsets(0, -(c.text:GetStringWidth() + 10), -3, -3)
  c:HookScript("OnEnter", function(self) self.text:SetTextColor(1, 1, 1) end)
  c:HookScript("OnLeave", function(self) self.text:SetTextColor(color(C.text)) end)
  local lost = c:GetWidth() - 18 -- (a switch is wider than the box the callers count with)
  if S.FOREVER then lost = 0 end
  function c:FitLabel(maxWidth)
    maxWidth = maxWidth - lost
    S.FitText(self.text, maxWidth, 13)
    self:SetHitRectInsets(0, -(math.min(self.text:GetStringWidth(), maxWidth) + 10), -3, -3)
  end
  -- same size for every label: too long, it goes on a second line; returns the height that adds
  function c:WrapLabel(maxWidth)
    local t = self.text
    maxWidth = maxWidth - lost
    if t:GetStringWidth() <= maxWidth then return 0 end
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT", self, "TOPRIGHT", S.FOREVER and 4 or 8, -(self:GetHeight() - 13) / 2)
    t:SetWordWrap(true)
    t:SetWidth(maxWidth)
    local extra = math.max(0, math.ceil(t:GetStringHeight()) - 13)
    self:SetHitRectInsets(0, -(maxWidth + 10), -3, -3 - extra)
    return extra
  end
end

function S.Check(parent, label, size)
  size = size or 18
  if S.FOREVER then -- the game's check box (a bit bigger: its art has a margin)
    local c = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    c:SetSize(size + 8, size + 8)
    if c.text then c.text:SetText("") end -- the template's own label stays empty
    if label then checkLabel(c, label) end
    return c
  end
  local c = CreateFrame("CheckButton", nil, parent)
  local glow = c:CreateTexture(nil, "BACKGROUND", nil, -7)
  glow:SetTexture(MEDIA .. "Glow")
  glow:SetBlendMode("ADD")
  glow:SetVertexColor(C.glow[1], C.glow[2], C.glow[3], 0.6)
  local place -- draws the state, from 0 (off) to 1 (on)
  if label then -- a switch: its knob slides
    c:SetSize(32, size)
    local off, on = CreateFrame("Frame", nil, c), CreateFrame("Frame", nil, c)
    for _, t in ipairs({ off, on }) do t:SetPoint("LEFT"); t:SetSize(32, 17) end
    S.Pill(off)(C.trim)
    S.Pill(on)(C.fill2, C.ring)
    local top = CreateFrame("Frame", nil, c)
    top:SetAllPoints()
    top:SetFrameLevel(on:GetFrameLevel() + 1)
    local knob = top:CreateTexture(nil, "OVERLAY")
    knob:SetTexture(MEDIA .. "Circle")
    knob:SetSize(13, 13)
    glow:SetPoint("CENTER", knob)
    glow:SetSize(40, 40)
    place = function(v)
      knob:SetPoint("CENTER", c, "LEFT", 8.5 + 15 * v, 0)
      knob:SetVertexColor(0.72 + 0.28 * v, 0.77 + 0.23 * v, 0.86 + 0.14 * v)
      on:SetAlpha(v)
      off:SetAlpha(1 - v)
    end
  else -- a round box, filled with its check mark
    c:SetSize(size, size)
    local edge = c:CreateTexture(nil, "ARTWORK")
    edge:SetTexture(MEDIA .. "CircleEdge")
    edge:SetAllPoints()
    edge:SetVertexColor(color(C.trim))
    local disc = c:CreateTexture(nil, "ARTWORK", nil, 1)
    disc:SetTexture(MEDIA .. "Circle")
    disc:SetPoint("CENTER")
    disc:SetVertexColor(color(C.good))
    local mark = c:CreateTexture(nil, "OVERLAY")
    mark:SetTexture(MEDIA .. "Check")
    mark:SetPoint("CENTER")
    mark:SetVertexColor(color(C.bg2))
    glow:SetPoint("CENTER")
    glow:SetSize(size * 2.2, size * 2.2)
    place = function(v)
      disc:SetSize(math.max(0.01, size * v), math.max(0.01, size * v))
      mark:SetSize(math.max(0.01, size * 0.66 * v), math.max(0.01, size * 0.66 * v))
      disc:SetAlpha(math.min(1, v * 2))
      mark:SetAlpha(math.min(1, v * 2))
    end
    c:HookScript("OnEnter", function() edge:SetVertexColor(color(C.gold)) end)
    c:HookScript("OnLeave", function() edge:SetVertexColor(color(C.trim)) end)
  end
  glow:SetAlpha(0)

  local shown = 0
  local function update(self, animate)
    local to = self:GetChecked() and 1 or 0
    S.StopTween(self)
    if animate then
      S.Tween(self, { dur = 0.22, from = shown, to = to, set = function(v) shown = v; place(v) end })
      if to == 1 then
        glow:SetAlpha(1)
        S.FadeTo(glow, 0, 0.5)
      end
    else
      shown = to
      place(to)
    end
  end
  local setChecked = c.SetChecked
  -- (a refresh right after the click keeps the move going)
  function c:SetChecked(v)
    setChecked(self, v)
    if self:IsVisible() and shown ~= (self:GetChecked() and 1 or 0) then update(self, true) else update(self) end
  end
  c:SetScript("PostClick", function(self) update(self, true) end) -- callers own OnClick
  update(c)

  if label then checkLabel(c, label) end
  return c
end

-- Slider -------------------------------------------------------------------
-- label above the track (left), value in gold (right); "%d" in the label is dropped
function S.Slider(parent, width, min, max, label, onChange)
  local s = CreateFrame("Slider", nil, parent)
  s:SetOrientation("HORIZONTAL")
  s:SetSize(width, 16)
  s:SetMinMaxValues(min, max)
  s:SetValueStep(1)
  if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
  s:SetHitRectInsets(0, 0, -6, -6)
  s:EnableMouseWheel(true)

  if S.FOREVER then -- the game's slider: grooved bar, gold-rimmed thumb
    s:SetHeight(17)
    backdrop(s, SLIDER)
    s:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
    local thumb = s:GetThumbTexture()
    if thumb then thumb:SetSize(32, 32) end
  else
    local track = CreateFrame("Frame", nil, s)
    track:SetPoint("LEFT"); track:SetPoint("RIGHT"); track:SetHeight(5)
    track:SetFrameLevel(s:GetFrameLevel())
    S.Pill(track, "BACKGROUND")(C.trim)

    local thumb = s:CreateTexture(nil, "OVERLAY", nil, 2)
    thumb:SetTexture(MEDIA .. "Circle")
    thumb:SetSize(14, 14)
    s:SetThumbTexture(thumb)
    local fill = CreateFrame("Frame", nil, s)
    fill:SetFrameLevel(s:GetFrameLevel())
    fill:SetPoint("LEFT", track); fill:SetHeight(5)
    fill:SetPoint("RIGHT", thumb, "CENTER")
    S.Pill(fill, "ARTWORK")(C.fill2, C.fill1)
    local glow = s:CreateTexture(nil, "OVERLAY", nil, 0)
    glow:SetTexture(MEDIA .. "Glow")
    glow:SetBlendMode("ADD")
    glow:SetSize(36, 36)
    glow:SetVertexColor(C.glow[1], C.glow[2], C.glow[3], 0.7)
    glow:SetPoint("CENTER", thumb)
    S.HoverFade(s, glow)
  end

  s.label = S.Text(s, 12, "text", "medium")
  s.label:SetPoint("BOTTOMLEFT", s, "TOPLEFT", 0, 5)
  s.label:SetText((label:gsub("%s*:?%s*%%d", "")))
  S.FitText(s.label, width - 30, 12)
  s.value = S.Text(s, 12, "gold")
  s.value:SetPoint("BOTTOMRIGHT", s, "TOPRIGHT", 0, 5)

  s:SetScript("OnValueChanged", function(self, value)
    value = math.floor(value + 0.5)
    self.value:SetText(value)
    onChange(value)
  end)
  s:SetScript("OnMouseWheel", function(self, d) self:SetValue(self:GetValue() + d) end)
  return s
end

-- Progress bar -------------------------------------------------------------
-- gold gradient fill that eases to new values, gloss, glint on the leading edge,
-- and a shine sweeping over the fill every few seconds
local function pillBar(parent, height)
  local bar = CreateFrame("Frame", nil, parent)
  bar:SetHeight(height)
  bar.min, bar.max, bar.value = 0, 1, 0
  S.Pill(bar, "BACKGROUND")(C.well)
  local fill = CreateFrame("Frame", nil, bar)
  fill:SetPoint("TOPLEFT"); fill:SetPoint("BOTTOMLEFT")
  S.Pill(fill)(C.gold2, C.gold1)
  local clip = CreateFrame("Frame", nil, fill)
  clip:SetPoint("TOPLEFT", height / 2, -1); clip:SetPoint("BOTTOMRIGHT", -height / 2, 1)
  local canClip = clip.SetClipsChildren and pcall(clip.SetClipsChildren, clip, true)
  local inner = CreateFrame("Frame", nil, clip) -- (a frame clips its children, not its own textures)
  inner:SetAllPoints()
  local shine = inner:CreateTexture(nil, "OVERLAY")
  shine:SetTexture(MEDIA .. "Shine")
  shine:SetBlendMode("ADD")
  shine:SetSize(60, height)
  shine:SetVertexColor(1, 0.95, 0.75, 0.6)
  shine:Hide()
  local halo = fill:CreateTexture(nil, "OVERLAY")
  halo:SetTexture(MEDIA .. "Glow")
  halo:SetBlendMode("ADD")
  halo:SetSize(height * 3.4, height * 3.4)
  halo:SetPoint("CENTER", fill, "RIGHT", -height / 2, 0)
  halo:SetVertexColor(1, 0.8, 0.35, 0.8)

  local shown = 0
  local function place(frac)
    shown = frac
    fill:SetWidth(math.max(height, bar:GetWidth() * frac))
    fill:SetShown(frac > 0.002)
  end
  place(0)
  function bar:SetMinMaxValues(lo, hi) self.min, self.max = lo, hi end
  function bar:SetValue(v)
    self.value = v
    local to = (self.max > self.min) and math.max(0, math.min(1, (v - self.min) / (self.max - self.min))) or 0
    if not self:IsVisible() then S.StopTween(fill); place(to) return end
    S.Tween(fill, { dur = 0.8, from = shown, to = to, ease = "outCubic", set = place })
  end
  bar:SetScript("OnSizeChanged", function() place(shown) end)

  local clock, nextSweep = 0, 1.5
  bar:SetScript("OnUpdate", function(_, elapsed)
    clock = clock + elapsed
    halo:SetAlpha(0.5 + 0.3 * math.sin(clock * 3))
    if not canClip then return end
    local w = clip:GetWidth()
    if clock >= nextSweep and w > 20 then
      local t = clock - nextSweep
      if t >= 1.1 then
        shine:Hide()
        nextSweep = clock + 4
      else
        shine:Show()
        shine:SetPoint("LEFT", clip, "LEFT", -60 + (w + 120) * (t / 1.1), 0)
      end
    end
  end)
  return bar
end

function S.ProgressBar(parent, height)
  if not S.FOREVER then return pillBar(parent, height or 12) end
  local bar = CreateFrame("Frame", nil, parent)
  bar:SetHeight(height or 12)
  S.Box(bar, { 0.02, 0.016, 0.012, 1 }, C.trim)
  bar.min, bar.max, bar.value = 0, 1, 0

  local fill = bar:CreateTexture(nil, "ARTWORK", nil, 0)
  fill:SetPoint("TOPLEFT", 1, -1)
  fill:SetPoint("BOTTOMLEFT", 1, 1)
  gradient(fill, C.gold1, C.gold2)
  fill:SetWidth(0.01)

  local gloss = bar:CreateTexture(nil, "ARTWORK", nil, 3)
  gloss:SetPoint("TOPLEFT", fill); gloss:SetPoint("BOTTOMRIGHT", fill)
  gloss:SetTexture(MEDIA .. "Gloss")

  local glint = bar:CreateTexture(nil, "OVERLAY", nil, 1)
  glint:SetSize(3, (height or 12) + 4)
  glint:SetPoint("CENTER", fill, "RIGHT")
  glint:SetColorTexture(1, 0.97, 0.8, 1)
  local halo = bar:CreateTexture(nil, "OVERLAY", nil, 0)
  halo:SetTexture(MEDIA .. "Glow")
  halo:SetBlendMode("ADD")
  halo:SetSize(36, 36)
  halo:SetPoint("CENTER", glint)
  halo:SetVertexColor(1, 0.85, 0.3, 0.7)

  -- shine: clipped to the fill
  local clip = CreateFrame("Frame", nil, bar)
  clip:SetPoint("TOPLEFT", fill); clip:SetPoint("BOTTOMRIGHT", fill)
  local canClip = clip.SetClipsChildren and pcall(clip.SetClipsChildren, clip, true)
  local shine = clip:CreateTexture(nil, "OVERLAY")
  shine:SetTexture(MEDIA .. "Shine")
  shine:SetBlendMode("ADD")
  shine:SetSize(60, height or 12)
  shine:SetVertexColor(1, 0.95, 0.75, 0.55)
  shine:Hide()

  local inner = function() return math.max(0, bar:GetWidth() - 2) end
  local shown = 0 -- displayed fraction
  local function place(frac)
    shown = frac
    local w = inner() * frac
    fill:SetWidth(math.max(0.01, w))
    fill:SetShown(w > 0.5)
    glint:SetShown(w > 0.5 and frac < 1)
    halo:SetShown(w > 0.5 and frac < 1)
  end

  function bar:SetMinMaxValues(lo, hi) self.min, self.max = lo, hi end
  function bar:SetValue(v)
    self.value = v
    local to = (self.max > self.min) and math.max(0, math.min(1, (v - self.min) / (self.max - self.min))) or 0
    if not self:IsVisible() then place(to) return end
    S.Tween(fill, { dur = 0.7, from = shown, to = to, ease = "outCubic", set = place })
  end
  bar:SetScript("OnSizeChanged", function() place(shown) end)

  -- idle: glint pulse + shine sweep
  local clock, nextSweep = 0, 1.5
  bar:SetScript("OnUpdate", function(_, elapsed)
    clock = clock + elapsed
    halo:SetAlpha(0.55 + 0.35 * math.sin(clock * 3))
    if not canClip then return end
    local w = inner() * shown
    if clock >= nextSweep and w > 20 then
      local t = clock - nextSweep
      local x = -60 + (w + 120) * (t / 1.1)
      if t >= 1.1 then
        shine:Hide()
        nextSweep = clock + 4
      else
        shine:Show()
        shine:SetPoint("LEFT", clip, "LEFT", x, 0)
      end
    end
  end)
  return bar
end

-- Scroll frame with a thin bar ---------------------------------------------
-- returns the scroll frame and its content (the caller sets the content width); smooth wheel
S.scrolls = {} -- every scroll frame (modules/Gamepad.lua hands the shown one to the gamepad navigation)

function S.Scroll(parent)
  local sf = CreateFrame("ScrollFrame", nil, parent)
  S.scrolls[#S.scrolls + 1] = sf
  local content = CreateFrame("Frame", nil, sf)
  content:SetSize(1, 1)
  sf:SetScrollChild(content)

  local bar = CreateFrame("Slider", nil, parent)
  bar:SetOrientation("VERTICAL")
  bar:SetWidth(4)
  bar:SetPoint("TOPLEFT", sf, "TOPRIGHT", 4, -2)
  bar:SetPoint("BOTTOMLEFT", sf, "BOTTOMRIGHT", 4, 2)
  local track = bar:CreateTexture(nil, "BACKGROUND")
  track:SetAllPoints()
  track:SetColorTexture(0, 0, 0, 0.5)
  local thumb = bar:CreateTexture(nil, "OVERLAY")
  thumb:SetTexture(WHITE)
  thumb:SetSize(4, 30)
  thumb:SetVertexColor(color(C.trim))
  bar:SetThumbTexture(thumb)
  bar:SetMinMaxValues(0, 0)
  bar:SetValue(0)
  bar:SetScript("OnValueChanged", function(_, v) sf:SetVerticalScroll(v) end)
  -- wider to grab than it looks, and a click on the track jumps there: no wheel needed (gamepad)
  bar:EnableMouse(true)
  bar:SetHitRectInsets(-8, -8, 0, 0)
  bar:SetScript("OnMouseDown", function(self)
    local _, cy = GetCursorPosition()
    local top, h = self:GetTop(), self:GetHeight()
    if not top or h <= 0 then return end
    local y = cy / self:GetEffectiveScale()
    if thumb:GetTop() and y <= thumb:GetTop() and y >= thumb:GetBottom() then return end -- (dragging it)
    local p =math.max(0, math.min(1, (top - cy / self:GetEffectiveScale()) / h))
    local _, hi = self:GetMinMaxValues()
    S.Tween(self, { dur = 0.2, from = self:GetValue(), to = p * hi, set = function(v) self:SetValue(v) end })
  end)
  bar:SetScript("OnEnter", function() thumb:SetVertexColor(color(C.gold)) end)
  bar:SetScript("OnLeave", function() thumb:SetVertexColor(color(C.trim)) end)

  sf:SetScript("OnScrollRangeChanged", function(self)
    local range = self:GetVerticalScrollRange()
    local h = self:GetHeight()
    bar:SetMinMaxValues(0, range)
    bar:SetShown(range > 0)
    if h > 0 then thumb:SetHeight(math.max(20, h * h / (h + range))) end
    if bar:GetValue() > range then bar:SetValue(range) end
  end)
  sf:EnableMouseWheel(true)
  local target = 0
  sf:SetScript("OnMouseWheel", function(_, d)
    local _, hi = bar:GetMinMaxValues()
    target = math.max(0, math.min(hi, (tweens[bar] and target or bar:GetValue()) - d * 60))
    S.Tween(bar, { dur = 0.25, from = bar:GetValue(), to = target, set = function(v) bar:SetValue(v) end })
  end)
  bar:Hide()
  sf.bar = bar
  return sf, content
end
