-- Books on map (Forever): history. The date each book was collected, the play sessions that found
-- books, and a "History" side tab: progress curve (books over time, reward goals as dashed lines,
-- sweeps in from the left), three key figures, the books by date and the sessions.
-- Dates are only known for books collected since this module exists: older ones are "date unknown"
-- and start the curve. A book ticked by hand (or found already in the bank) gets no date either.
local _, ns = ...
local L = ns.L
local S = ns.Skin
local BOOKS = ns.BOOKS

local PANEL_W, PANEL_H = 300, 560
local CURVE_H = 120
local ROW_H = 30
local MAX_SESSIONS = 30
local WHITE = "Interface\\Buttons\\WHITE8x8"
local DAY = 86400

local panel
local session -- this login: { start = time(), books = n } (saved in ns.db.sessions once it found a book)

-- Recording ----------------------------------------------------------------
local function db()
  ns.db.history = ns.db.history or {}
  ns.db.sessions = ns.db.sessions or {}
  return ns.db.history, ns.db.sessions
end

-- called by ns.SetDone: a book found (not silent) gets today's date, once
function ns.RecordHistory(b, value, silent)
  if not value or silent then return end
  local history, sessions = db()
  if history[b.key] then return end
  session = session or { start = time(), books = 0, length = 0 }
  local now = time()
  history[b.key] = now
  session.books = session.books + 1
  session.length = now - session.start
  if session.books == 1 then
    table.insert(sessions, 1, session)
    while #sessions > MAX_SESSIONS do table.remove(sessions) end
  end
  ns.RefreshHistory()
end

-- Formatting ---------------------------------------------------------------
local function fmtDate(t) return date(L["%m/%d/%Y"], t) end

local function midnight(t)
  local d = date("*t", t)
  return time({ year = d.year, month = d.month, day = d.day, hour = 12 }) -- (noon: DST-proof)
end

-- calendar days, not 24 h blocks
local function fmtAgo(t)
  local days = math.floor((midnight(time()) - midnight(t)) / DAY + 0.5)
  if days <= 0 then return L["today"] end
  if days == 1 then return L["yesterday"] end
  return L["%d days ago"]:format(days)
end
ns.FormatAgo = fmtAgo

local function fmtLength(sec)
  local m = math.floor((sec or 0) / 60)
  if m < 60 then return L["%d min"]:format(math.max(1, m)) end
  return L["%d h %02d min"]:format(math.floor(m / 60), m % 60)
end

-- collected books with a date (oldest first) and the number collected without one
local function dated()
  local history = db()
  local list, undated = {}, 0
  for _, b in ipairs(BOOKS) do
    if ns.IsDone(b) then
      if history[b.key] then list[#list + 1] = { book = b, t = history[b.key] }
      else undated = undated + 1 end
    end
  end
  table.sort(list, function(a, c) return a.t < c.t end)
  return list, undated
end

-- Curve --------------------------------------------------------------------
local function pooled(pool, i, make)
  local o = pool[i]
  if not o then o = make(); pool[i] = o end
  o:Show()
  return o
end

local function hidePool(pool, from)
  for i = from, #pool do pool[i]:Hide() end
end

local function drawCurve(list, undated)
  local c = panel.curve
  local w, h = c.canvas:GetWidth(), c.canvas:GetHeight()
  if w <= 1 then return end
  local total = #BOOKS
  local nLines, nAreas, nDots, nGoals = 0, 0, 0, 0

  -- reward goals: faint dashed lines with their count
  for _, goal in ipairs(ns.GOALS) do
    if goal <= total then
      nGoals = nGoals + 1
      local g = pooled(c.goals, nGoals, function()
        local holder = CreateFrame("Frame", nil, c.canvas)
        holder:SetHeight(1)
        holder.dashes = {}
        for i = 1, 40 do
          local d = holder:CreateTexture(nil, "BORDER")
          d:SetTexture(WHITE)
          d:SetSize(3, 1)
          holder.dashes[i] = d
        end
        holder.label = S.Text(holder, 9, "muted")
        holder.label:SetPoint("BOTTOMRIGHT", holder, "TOPRIGHT", 0, 1)
        return holder
      end)
      g:ClearAllPoints()
      g:SetPoint("BOTTOMLEFT", c.canvas, "BOTTOMLEFT", 0, goal / total * h)
      g:SetWidth(w)
      local reached = (#list + undated) >= goal
      local r, gg, b = S.Color(reached and S.C.good or S.C.gold)
      for i, d in ipairs(g.dashes) do
        d:ClearAllPoints()
        d:SetPoint("LEFT", g, "LEFT", (i - 1) * (w / #g.dashes), 0)
        d:SetVertexColor(r, gg, b, 0.35)
      end
      g.label:SetText(goal)
      g.label:SetTextColor(r, gg, b, 0.8)
    end
  end
  hidePool(c.goals, nGoals + 1)

  c.empty:SetShown(#list == 0)
  if #list == 0 then
    hidePool(c.lines, 1); hidePool(c.areas, 1); hidePool(c.dots, 1)
    return
  end

  -- x: from the first dated book (a little before, so the first step shows) to now
  local t0 = list[1].t
  local t1 = math.max(time(), t0 + 1)
  local span = t1 - t0
  t0 = t0 - span * 0.04
  span = t1 - t0
  local function X(t) return (t - t0) / span * w end
  local function Y(n) return n / total * h end

  local fr, fg, fb = S.Color(S.C.gold)
  local function segment(x1, y1, x2, y2)
    if not c.canvas.CreateLine then return end
    nLines = nLines + 1
    local l = pooled(c.lines, nLines, function()
      local ln = c.canvas:CreateLine(nil, "ARTWORK")
      ln:SetTexture(WHITE)
      ln:SetThickness(2)
      return ln
    end)
    l:SetStartPoint("BOTTOMLEFT", c.canvas, x1, y1)
    l:SetEndPoint("BOTTOMLEFT", c.canvas, x2, y2)
    l:SetVertexColor(fr, fg, fb, 1)
  end
  local function area(x1, x2, y)
    if x2 - x1 < 0.5 or y <= 0 then return end
    nAreas = nAreas + 1
    local a = pooled(c.areas, nAreas, function()
      local tex = c.canvas:CreateTexture(nil, "BACKGROUND", nil, 2)
      tex:SetTexture(WHITE)
      return tex
    end)
    a:ClearAllPoints()
    a:SetPoint("BOTTOMLEFT", c.canvas, "BOTTOMLEFT", x1, 0)
    a:SetSize(x2 - x1, y)
    S.Gradient(a, { fr, fg, fb, 0.28 }, { fr, fg, fb, 0.02 })
  end

  -- steps: flat until a book, then up by one
  local n = undated
  local x, y = 0, Y(n)
  for _, e in ipairs(list) do
    local nx = X(e.t)
    segment(x, y, nx, y)
    area(x, nx, y)
    n = n + 1
    local ny = Y(n)
    segment(nx, y, nx, ny)
    nDots = nDots + 1
    local d = pooled(c.dots, nDots, function()
      local tex = c.canvas:CreateTexture(nil, "OVERLAY")
      tex:SetTexture(S.MEDIA .. "Dot")
      tex:SetSize(7, 7)
      return tex
    end)
    d:ClearAllPoints()
    d:SetPoint("CENTER", c.canvas, "BOTTOMLEFT", nx, ny)
    d:SetVertexColor(1, 1, 1, 1)
    x, y = nx, ny
  end
  segment(x, y, w, y)
  area(x, w, y)
  hidePool(c.lines, nLines + 1); hidePool(c.areas, nAreas + 1); hidePool(c.dots, nDots + 1)

  c.startLabel:SetText(fmtDate(list[1].t))
  c.endLabel:SetText(L["today"])
end

-- the curve sweeps in from the left (the clip frame grows)
local function sweep()
  local clip = panel.curve.clip
  if not panel.curve.canClip then clip:SetWidth(panel.curve.canvas:GetWidth()) return end
  local full = panel.curve.canvas:GetWidth()
  S.Tween(clip, { dur = 0.9, from = 1, to = full, ease = "outCubic", set = function(v) clip:SetWidth(v) end })
end

local function createCurve(p, y)
  local c = CreateFrame("Frame", nil, p)
  c:SetPoint("TOPLEFT", 14, -y)
  c:SetPoint("TOPRIGHT", -14, -y)
  c:SetHeight(CURVE_H + 18)
  S.Card(c)

  -- clip frame (grows for the sweep) holding the canvas
  local clip = CreateFrame("Frame", nil, c)
  clip:SetPoint("TOPLEFT", 8, -8)
  clip:SetHeight(CURVE_H - 8)
  clip:SetWidth(PANEL_W - 28 - 16)
  c.canClip = clip.SetClipsChildren and pcall(clip.SetClipsChildren, clip, true)
  local canvas = CreateFrame("Frame", nil, clip)
  canvas:SetPoint("TOPLEFT")
  canvas:SetSize(PANEL_W - 28 - 16, CURVE_H - 8)
  c.clip, c.canvas = clip, canvas
  c.lines, c.areas, c.dots, c.goals = {}, {}, {}, {}

  c.startLabel = S.Text(c, 10, "muted")
  c.startLabel:SetPoint("BOTTOMLEFT", 8, 5)
  c.endLabel = S.Text(c, 10, "muted")
  c.endLabel:SetPoint("BOTTOMRIGHT", -8, 5)

  c.empty = S.Text(c, 11, "muted")
  c.empty:SetPoint("CENTER", 0, 6)
  c.empty:SetWidth(PANEL_W - 60)
  c.empty:SetJustifyH("CENTER")
  c.empty:SetText(L["The curve starts with the next book you collect."])
  return c
end

-- Key figures --------------------------------------------------------------
local function createFigure(p, x, y, w, label)
  local f = CreateFrame("Frame", nil, p)
  f:SetPoint("TOPLEFT", x, -y)
  f:SetSize(w, 40)
  S.Card(f)
  f.value = S.Text(f, 15, "gold", "extrabold")
  f.value:SetPoint("TOP", 0, -5)
  f.label = S.Text(f, 10, "muted")
  f.label:SetPoint("BOTTOM", 0, 5)
  f.label:SetText(label)
  S.FitText(f.label, w - 6, 10)
  return f
end

-- List rows ----------------------------------------------------------------
local function rowClick(self)
  if ns.TryInsertBookLink(self.book) then return end
  local l = self.book and self.book.locs[1]
  if not l then return end
  ns.OpenMapAt(l)
end

local function rowTooltip(self)
  if not self.book then return end
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  GameTooltip:AddLine(self.book.name, 1, 0.82, 0)
  local l = self.book.locs[1]
  if l then GameTooltip:AddLine(("%s (%.1f, %.1f)"):format(l[4], l[2], l[3]), 1, 1, 1, true) end
  if self.t then GameTooltip:AddLine(date(L["%m/%d/%Y"] .. " %H:%M", self.t), 0.6, 0.8, 1) end
  GameTooltip:AddLine(L["Click: map"], 0.5, 1, 0.5)
  GameTooltip:Show()
end

local function createRow(content, width)
  local row = CreateFrame("Button", nil, content)
  row:SetSize(width, ROW_H)
  row.icon = S.Icon(row, 22)
  row.icon:SetPoint("LEFT", 2, 0)
  row.name = S.Text(row, 12)
  row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, 1)
  row.name:SetPoint("RIGHT", -2, 0)
  row.name:SetWordWrap(false)
  row.sub = S.Text(row, 10, "muted")
  row.sub:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 8, -1)
  row.sub:SetPoint("RIGHT", -2, 0)
  row.sub:SetWordWrap(false)
  row:SetScript("OnEnter", rowTooltip)
  row:SetScript("OnLeave", function() GameTooltip:Hide() end)
  S.RowHighlight(row) -- (hooks OnEnter/OnLeave: after them)
  row:SetScript("OnClick", rowClick)
  return row
end

-- Refresh ------------------------------------------------------------------
function ns.RefreshHistory()
  if not panel or not panel:IsShown() then return end
  local list, undated = dated()
  local _, sessions = db()

  -- figures: last 7 days, best day, last book
  local week, perDay, best = 0, {}, 0
  for _, e in ipairs(list) do
    if time() - e.t < 7 * DAY then week = week + 1 end
    local d = date("%Y%m%d", e.t)
    perDay[d] = (perDay[d] or 0) + 1
    best = math.max(best, perDay[d])
  end
  panel.week.value:SetText(week)
  panel.best.value:SetText(best)
  panel.last.value:SetText(#list > 0 and fmtAgo(list[#list].t) or "-")
  S.FitText(panel.last.value, panel.last:GetWidth() - 6, 15)

  drawCurve(list, undated)

  -- books, newest first, then the ones without a date
  local content, y, i = panel.content, 0, 0
  local width = content:GetWidth()
  local cols = width > 600 and 2 or 1 -- (default theme: two columns)
  local rowW = (width - (cols - 1) * 12) / cols
  local function row(b, t)
    i = i + 1
    local col = (i - 1) % cols
    local r = pooled(panel.rows, i, function() return createRow(content, rowW) end)
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", col * (rowW + 12), -y)
    r.book, r.t = b, t
    r.icon.tex:SetTexture(b.icon and ("Interface\\Icons\\" .. b.icon) or ns.ICON)
    r.name:SetText(b.name)
    r.sub:SetText(t and ("%s - %s"):format(fmtDate(t), fmtAgo(t)) or L["date unknown"])
    if col == cols - 1 then y = y + ROW_H end
  end

  panel.booksHeader:ClearAllPoints()
  panel.booksHeader:SetPoint("TOPLEFT", 0, -y)
  panel.booksHeader.right:SetText(("%d / %d"):format(#list + undated, #BOOKS))
  y = y + 28
  for k = #list, 1, -1 do row(list[k].book, list[k].t) end
  for _, b in ipairs(BOOKS) do
    if ns.IsDone(b) and not db()[b.key] then row(b, nil) end
  end
  if i % cols ~= 0 then y = y + ROW_H end
  hidePool(panel.rows, i + 1)
  panel.noBooks:SetShown(i == 0)
  if i == 0 then
    panel.noBooks:ClearAllPoints()
    panel.noBooks:SetPoint("TOPLEFT", 6, -y)
    y = y + 22
  end

  -- sessions that found books
  y = y + 10
  panel.sessionsHeader:ClearAllPoints()
  panel.sessionsHeader:SetPoint("TOPLEFT", 0, -y)
  y = y + 28
  local nS = 0
  for _, s in ipairs(sessions) do
    nS = nS + 1
    local line = pooled(panel.sessionLines, nS, function()
      local l = CreateFrame("Frame", nil, content)
      l:SetSize(width, 20)
      l.left = S.Text(l, 11, "text")
      l.left:SetPoint("LEFT", 4, 0)
      l.right = S.Text(l, 11, "muted")
      l.right:SetPoint("RIGHT", -4, 0)
      return l
    end)
    line:ClearAllPoints()
    line:SetPoint("TOPLEFT", 0, -y)
    line.left:SetText(date(L["%m/%d/%Y"] .. " %H:%M", s.start))
    line.right:SetText(("%s  -  " .. S.HEX .. "%s|r"):format(fmtLength(s.length),
      s.books == 1 and L["1 book"] or L["%d books"]:format(s.books)))
    y = y + 20
  end
  hidePool(panel.sessionLines, nS + 1)
  panel.noSessions:SetShown(nS == 0)
  if nS == 0 then
    panel.noSessions:ClearAllPoints()
    panel.noSessions:SetPoint("TOPLEFT", 6, -y)
    y = y + 22
  end
  content:SetHeight(y + 6)
end

function ns.CreateHistoryTab(f)
  if ns.Modern and ns.Modern() then PANEL_W, PANEL_H = ns.PAGE_W, ns.PAGE_H end -- (default theme: a page of the window)
  if ns.Modern and ns.Modern() then CURVE_H = 170 end
  panel = ns.CreateSidePanel(f, L["History"], PANEL_W)
  panel:SetHeight(PANEL_H + panel.shift)
  local y = 46 + panel.shift

  panel.curve = createCurve(panel, y)
  y = y + CURVE_H + 18 + 8

  local fw = (PANEL_W - 28 - 12) / 3
  panel.week = createFigure(panel, 14, y, fw, L["Last 7 days"])
  panel.best = createFigure(panel, 14 + fw + 6, y, fw, L["Best day"])
  panel.last = createFigure(panel, 14 + 2 * (fw + 6), y, fw, L["Last book"])
  y = y + 40 + 10

  local scroll, content = S.Scroll(panel)
  scroll:SetPoint("TOPLEFT", 14, -y)
  scroll:SetPoint("BOTTOMRIGHT", -24, 14)
  content:SetWidth(PANEL_W - 14 - 24)
  panel.content = content
  panel.rows, panel.sessionLines = {}, {}

  panel.booksHeader = S.Section(content, L["Books collected"])
  panel.booksHeader:SetWidth(content:GetWidth())
  panel.noBooks = S.Text(content, 11, "muted")
  panel.noBooks:SetText(L["No book collected yet."])
  panel.sessionsHeader = S.Section(content, L["Sessions"])
  panel.sessionsHeader:SetWidth(content:GetWidth())
  panel.noSessions = S.Text(content, 11, "muted")
  panel.noSessions:SetWidth(content:GetWidth() - 12)
  panel.noSessions:SetText(L["Your play sessions that find books are listed here."])

  panel:HookScript("OnShow", function()
    -- (one frame later: the canvas has its size once the panel is shown)
    C_Timer.After(0, function()
      ns.RefreshHistory()
      sweep()
    end)
  end)
  ns.AddSideTab(f, "history", "Interface\\Icons\\INV_Misc_PocketWatch_01",
    L["History"], L["When you collected each book, your sessions and your progress curve"], panel)
end

-- Session ------------------------------------------------------------------
function ns.InitHistory()
  db()
  session = session or { start = time(), books = 0, length = 0 }
  local f = CreateFrame("Frame")
  f:RegisterEvent("PLAYER_LOGOUT")
  f:SetScript("OnEvent", function()
    if session and session.books > 0 then session.length = time() - session.start end
  end)
end
