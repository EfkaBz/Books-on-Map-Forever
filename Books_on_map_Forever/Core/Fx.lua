-- Books on map (Forever): particles and light effects (drifting motes, embers, bursts of sparks, turning rays) and
-- the badge of the game mode. One OnUpdate per emitter, running only while its frame is on the screen; the option
-- "Particles and light effects" turns everything off
local _, ns = ...
local L = ns.L
local S = ns.Skin
local C, MEDIA = S.C, S.MEDIA

local rnd, sin = math.random, math.sin
local emitters = {}

function S.FxOn() return not (ns.global and ns.global.noFx) end

function S.RefreshFx()
  for _, h in ipairs(emitters) do h:SetShown(S.FxOn() and not h.off) end
end

local function between(r) return r[1] + (r[2] - r[1]) * rnd() end

-- particles living in a frame, clipped to it. o:
--   n = how many, tex = texture of adds/UI, colors = { col, ... }, size/life/vx/vy = { min, max } (px, s, px/s),
--   sway = px, alpha = highest, spin = radians/s, area = function(w, h) return x, y end (from the bottom left),
--   layer, level = above the parent's own frame level, rel = the region it covers
function S.Particles(parent, o)
  local h = CreateFrame("Frame", nil, parent)
  h:SetAllPoints(o.rel or parent)
  h:SetFrameLevel(parent:GetFrameLevel() + (o.level or 0))
  h:EnableMouse(false)
  if h.SetClipsChildren then pcall(h.SetClipsChildren, h, true) end
  local inner = CreateFrame("Frame", nil, h) -- (a frame clips its children, not its own textures)
  inner:SetAllPoints()
  inner:SetFrameLevel(h:GetFrameLevel())
  inner:EnableMouse(false)
  local list = {}
  local alpha = o.alpha or 0.6

  local function spawn(p, first)
    local w, ht = h:GetSize()
    if o.area then p.x, p.y = o.area(w, ht) else p.x, p.y = rnd() * w, rnd() * ht end
    p.life, p.t = between(o.life), 0
    if first then p.t = rnd() * p.life end -- (already under way when the window opens)
    p.vx, p.vy = between(o.vx or { 0, 0 }), between(o.vy or { 0, 0 })
    p.phase, p.size = rnd() * 6.28, between(o.size)
    p.tex:SetSize(p.size, p.size)
    local col = o.colors[rnd(#o.colors)]
    p.tex:SetVertexColor(col[1], col[2], col[3])
  end

  for i = 1, o.n do
    local t = inner:CreateTexture(nil, o.layer or "ARTWORK", nil, o.sub or 0)
    t:SetTexture(MEDIA .. (o.tex or "Dot"))
    t:SetBlendMode("ADD")
    t:SetAlpha(0)
    list[i] = { tex = t }
  end

  local ready
  h:SetScript("OnUpdate", function(_, elapsed)
    if not ready then
      if h:GetWidth() < 2 then return end
      ready = true
      for _, p in ipairs(list) do spawn(p, true) end
    end
    if elapsed > 0.1 then elapsed = 0.1 end
    for _, p in ipairs(list) do
      p.t = p.t + elapsed
      if p.t >= p.life then spawn(p) end
      local k = p.t / p.life
      local x = p.x + p.vx * p.t + (o.sway and sin(p.phase + p.t * 1.7) * o.sway or 0)
      p.tex:SetPoint("CENTER", h, "BOTTOMLEFT", x, p.y + p.vy * p.t)
      local a = k < 0.2 and k / 0.2 or (1 - k) / 0.8 -- quick to light up, slow to die out
      p.tex:SetAlpha(alpha * a * (0.75 + 0.25 * sin(p.phase + p.t * 9)))
      if o.spin then p.tex:SetRotation(p.phase + p.t * o.spin) end
    end
  end)
  function h:SetOn(on) self.off = not on; self:SetShown(on and S.FxOn()) end
  emitters[#emitters + 1] = h
  h:SetShown(S.FxOn())
  return h
end

-- the two families of particles: blue dust going up slowly, or embers
function S.Motes(parent, o)
  o = o or {}
  o.tex, o.colors = o.tex or "Star", o.colors or { C.spark, C.fill1, { 1, 1, 1 } }
  o.n, o.size, o.life = o.n or 14, o.size or { 5, 15 }, o.life or { 4, 9 }
  o.vx, o.vy, o.sway = o.vx or { -4, 4 }, o.vy or { 4, 14 }, o.sway or 6
  return S.Particles(parent, o)
end

function S.Embers(parent, o)
  o = o or {}
  o.tex, o.colors = "Ember", o.colors or { { 1, 0.45, 0.12 }, { 1, 0.24, 0.08 }, { 1, 0.75, 0.3 } }
  o.n, o.size, o.life = o.n or 22, o.size or { 5, 14 }, o.life or { 2.2, 5 }
  o.vx, o.vy, o.sway = o.vx or { -8, 14 }, o.vy or { 30, 85 }, o.sway or 9
  o.area = o.area or function(w) return rnd() * w, -6 end
  return S.Particles(parent, o)
end

-- the background of a window in the current mode
function S.Ambient(f)
  if S.HARDCORE then
    f.ambient = S.Embers(f, { n = 16, alpha = 0.5 })
  else
    f.ambient = S.Motes(f, { n = 12, alpha = 0.32, colors = S.FOREVER and { C.gold } or nil })
  end
  return f.ambient
end

-- sparks thrown from a point of a frame (x, y from the center of o.rel), then falling
local bursts = {}
function S.Burst(parent, x, y, o)
  if not S.FxOn() then return end
  local b
  for _, free in ipairs(bursts) do
    if not free:IsShown() then b = free break end
  end
  if not b then
    b = CreateFrame("Frame", nil, UIParent)
    b:SetSize(1, 1)
    b:EnableMouse(false)
    b.list = {}
    b:SetScript("OnUpdate", function(self, elapsed)
      if elapsed > 0.1 then elapsed = 0.1 end
      self.t = self.t + elapsed
      local k = self.t / self.life
      if k >= 1 then self:Hide() return end
      for i = 1, self.n do
        local p = self.list[i]
        local drag = (1 - math.exp(-3 * self.t)) / 3
        p.tex:SetPoint("CENTER", self, "CENTER", p.vx * drag, p.vy * drag - 60 * self.t * self.t)
        p.tex:SetAlpha(math.min(1, (1 - k) * 1.6))
        p.tex:SetRotation(p.spin * self.t)
      end
    end)
    b:Hide()
    bursts[#bursts + 1] = b
  end
  b:SetParent(parent)
  b:SetFrameLevel(parent:GetFrameLevel() + (o.level or 12))
  b:ClearAllPoints()
  b:SetPoint("CENTER", o.rel or parent, "CENTER", x or 0, y or 0)
  b.n, b.t, b.life = o.n or 24, 0, o.life or 1.1
  for i = 1, b.n do
    local p = b.list[i]
    if not p then
      p = { tex = b:CreateTexture(nil, "OVERLAY") }
      p.tex:SetBlendMode("ADD")
      b.list[i] = p
    end
    p.tex:SetTexture(MEDIA .. (o.tex or "Star"))
    local a, v = rnd() * 6.283, (o.speed or 160) * (0.5 + 1.4 * rnd())
    p.vx, p.vy, p.spin = math.cos(a) * v, sin(a) * v, (rnd() - 0.5) * 6
    local size = between(o.size or { 8, 22 })
    p.tex:SetSize(size, size)
    local col = o.colors[rnd(#o.colors)]
    p.tex:SetVertexColor(col[1], col[2], col[3])
    p.tex:SetAlpha(1)
    p.tex:Show()
  end
  for i = b.n + 1, #b.list do b.list[i].tex:Hide() end
  b:Show()
end

-- a texture turning slowly on itself (rays, ring), driven by its own frame
function S.Spin(parent, tex, speed)
  local driver = CreateFrame("Frame", nil, parent)
  local a = rnd() * 6.28
  driver:SetScript("OnUpdate", function(_, elapsed)
    a = (a + elapsed * speed) % 6.2832
    tex:SetRotation(a)
  end)
  return driver
end

-- Mode badge ---------------------------------------------------------------
-- small pill: a blue shield and "Normal", or a skull glowing red and "Hardcore"; a click opens the settings
function ns.ModeBadge(parent, noClick)
  local hc = S.HARDCORE
  local b = CreateFrame(noClick and "Frame" or "Button", nil, parent)
  S.Rounded(b, 6, C.pill1, C.pill2, hc and C.ring or C.trim)
  local halo = b:CreateTexture(nil, "BACKGROUND", nil, -8)
  halo:SetTexture(MEDIA .. "Glow")
  halo:SetBlendMode("ADD")
  halo:SetPoint("TOPLEFT", -14, 12)
  halo:SetPoint("BOTTOMRIGHT", 14, -12)
  halo:SetVertexColor(C.glow[1], C.glow[2], C.glow[3])
  halo:SetAlpha(hc and 0.5 or 0.2)
  local icon = b:CreateTexture(nil, "ARTWORK")
  icon:SetTexture(MEDIA .. (hc and "Skull" or "Shield"))
  icon:SetSize(12, 12)
  icon:SetPoint("LEFT", 6, 0)
  icon:SetVertexColor(S.Color(hc and C.gold or C.fill1))
  b.text = S.Text(b, 10, "text")
  b.text:SetPoint("LEFT", icon, "RIGHT", 4, 0)
  b.text:SetText(hc and L["Hardcore"] or L["Normal"])
  b:SetSize(math.ceil(b.text:GetStringWidth()) + 30, 18)
  if hc then
    local clock = 0
    b:SetScript("OnUpdate", function(_, elapsed)
      clock = clock + elapsed
      halo:SetAlpha(0.45 + 0.3 * sin(clock * 2.4))
    end)
  end
  if noClick then return b end
  b:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(hc and L["Hardcore"] or L["Normal"], C.gold[1], C.gold[2], C.gold[3])
    GameTooltip:AddLine(hc and L["One life: the dangers of each book are shown, with an advised level."]
      or L["PvE, PvP, roleplay"], 1, 1, 1, true)
    GameTooltip:AddLine(L["Click: change the mode"], 0.5, 1, 0.5)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  b:SetScript("OnClick", function() ns.OpenTab("settings") end)
  return b
end
