-- Books on map (Forever): your characters. Each character's books are saved for the account (at login
-- and at each change), so the "Characters" side tab shows all of them: the account's progress (books
-- found by at least one character), then one block per character with every book as an icon.
-- Map pins and book links also say which of your characters have the book.
-- Alt Dashboard Forever (gold, professions, lockouts...) is recommended at the bottom, or opened.
local _, ns = ...
local L = ns.L
local S = ns.Skin
local BOOKS = ns.BOOKS

local PANEL_W, PANEL_H = 300, 560
local ICON, GAP = 24, 3
local HEADER_H = 34
local BLOCK_GAP = 12
local ALT_DASHBOARD = "AltDashboard_Forever"

local panel
local blocks = {}
local me -- this character's key

local getMeta = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
local isLoaded = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
local function altDashboardState()
  if isLoaded(ALT_DASHBOARD) then return "loaded" end
  local exists = C_AddOns and C_AddOns.DoesAddOnExist and C_AddOns.DoesAddOnExist(ALT_DASHBOARD)
  if exists == nil and GetAddOnInfo then exists = GetAddOnInfo(ALT_DASHBOARD) ~= nil end
  return exists and "installed" or "missing"
end

-- Saved state --------------------------------------------------------------
local function chars()
  ns.global.chars = ns.global.chars or {}
  return ns.global.chars
end

local function realm() return (GetNormalizedRealmName and GetNormalizedRealmName()) or GetRealmName() or "" end

-- this character's entry, refreshed (called at login and at each change)
function ns.SaveCharacter()
  if not me then return end
  local c = chars()[me] or {}
  chars()[me] = c
  local _, class = UnitClass("player")
  c.name = ns.PlayerFullName()
  c.realm = realm()
  c.class = class
  c.guid = UnitGUID("player") -- lets Alt Dashboard Forever match its characters (keyed by GUID)
  c.level = UnitLevel("player")
  c.faction = UnitFactionGroup("player")
  c.updated = time()
  c.books = c.books or {}
  wipe(c.books)
  for _, b in ipairs(BOOKS) do
    if ns.IsDone(b) then c.books[b.key] = true end
  end
  if ns.RefreshAlts then ns.RefreshAlts() end
  for _, fn in ipairs(BooksOnMapForever.callbacks) do pcall(fn) end
end

-- Public API: read by Alt Dashboard Forever (its "Books" tab) --------------
BooksOnMapForever = {
  callbacks = {},
  -- the book list (key, name and places in the chosen language, icon, set, locs = { {mapID, x, y, place} })
  GetBooks = function() return BOOKS end,
  -- the account's characters: [key] = { name, realm, guid, class, level, faction, updated, books = { [bookKey] = true } }
  GetCharacters = function() return ns.global and chars() or {} end,
  -- the book list window, with one of its side tabs open ("alts", "history"...), or toggled
  Open = function(tab)
    if tab then ns.OpenTab(tab) else ns.ToggleOptions() end
  end,
  -- the world map at the book's first place
  ShowOnMap = function(b)
    local l = b and b.locs and b.locs[1]
    if not l then return end
    ns.OpenMapAt(l)
  end,
  -- fn() is called each time a character's books are saved
  RegisterCallback = function(fn) table.insert(BooksOnMapForever.callbacks, fn) end,
}

-- characters of this account, this one first, then by books found
local function sortedChars()
  local list = {}
  for key, c in pairs(chars()) do
    local n = 0
    for _, b in ipairs(BOOKS) do if c.books and c.books[b.key] then n = n + 1 end end
    list[#list + 1] = { key = key, c = c, n = n }
  end
  table.sort(list, function(a, b)
    if (a.key == me) ~= (b.key == me) then return a.key == me end
    if a.n ~= b.n then return a.n > b.n end
    return (a.c.name or "") < (b.c.name or "")
  end)
  return list
end

local function classRGB(class)
  local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
  if c then return c.r, c.g, c.b end
  return 1, 0.82, 0
end

local function classHex(class)
  local r, g, b = classRGB(class)
  return ("|cff%02x%02x%02x"):format(r * 255, g * 255, b * 255)
end

-- "Your characters:" lines (map pin tooltip, link tooltip): who has it, who doesn't
function ns.AddAltsTooltip(b, tt)
  if b.unconfirmed or not ns.ModuleOn("alts") then return end -- (the books are still saved: Alt Dashboard reads them)
  tt = tt or GameTooltip
  local has, lacks = {}, {}
  for key, c in pairs(chars()) do
    if key ~= me then
      local name = classHex(c.class) .. (c.name or key) .. "|r"
      if c.books and c.books[b.key] then has[#has + 1] = name else lacks[#lacks + 1] = name end
    end
  end
  if #has + #lacks == 0 then return end
  table.sort(has); table.sort(lacks)
  tt:AddLine(L["Your characters:"], 0.4, 0.8, 1)
  if #has > 0 then tt:AddLine("  |cff1aff1a" .. L["collected"] .. ":|r " .. table.concat(has, ", "), 1, 1, 1, true) end
  if #lacks > 0 then tt:AddLine("  |cffff5555" .. L["missing"] .. ":|r " .. table.concat(lacks, ", "), 1, 1, 1, true) end
end

-- Blocks -------------------------------------------------------------------
local function iconTooltip(self)
  local b = self.book
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  GameTooltip:AddLine(b.name, 1, 0.82, 0)
  local l = b.locs[1]
  if l then GameTooltip:AddLine(("%s (%.1f, %.1f)"):format(l[4], l[2], l[3]), 1, 1, 1, true) end
  GameTooltip:AddDoubleLine(self.owner, self.has and L["collected"] or L["missing"], 1, 1, 1,
    self.has and 0.1 or 1, self.has and 1 or 0.3, self.has and 0.1 or 0.3)
  if l then GameTooltip:AddLine(L["Click: open the map there"], 0.5, 1, 0.5) end
  GameTooltip:Show()
end

local function iconClick(self)
  if ns.TryInsertBookLink and ns.TryInsertBookLink(self.book) then return end
  local l = self.book.locs[1]
  if not l then return end
  ns.OpenMapAt(l)
end

-- click twice (right or left: gamepad) on another character's header: forgotten (deleted or transferred characters)
local function headerClick(self)
  local blk = self:GetParent()
  if blk.key == me then return end
  if self.armed then
    chars()[blk.key] = nil
    ns.RefreshAlts()
    return
  end
  self.armed = true
  blk.count:SetText("|cffff6b6b" .. L["Click again to forget"] .. "|r")
  C_Timer.After(3, function()
    if self.armed then self.armed = nil; ns.RefreshAlts() end
  end)
end

local function createBlock(parent, width)
  local blk = CreateFrame("Frame", nil, parent)
  blk:SetWidth(width)

  local head = CreateFrame("Button", nil, blk)
  head:SetPoint("TOPLEFT"); head:SetPoint("TOPRIGHT")
  head:SetHeight(HEADER_H)
  head:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  head:SetScript("OnClick", headerClick)
  head:SetScript("OnEnter", function(self)
    if blk.key == me then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(blk.name:GetText())
    if blk.updated then GameTooltip:AddLine(L["Last seen: %s"]:format(date(L["%m/%d/%Y"], blk.updated)), 1, 1, 1) end
    GameTooltip:AddLine(L["Click twice: forget this character"], 0.6, 0.6, 0.6)
    GameTooltip:Show()
  end)
  head:SetScript("OnLeave", function() GameTooltip:Hide() end)
  blk.head = head

  blk.wash = head:CreateTexture(nil, "BACKGROUND")
  blk.wash:SetAllPoints()
  blk.accent = head:CreateTexture(nil, "ARTWORK")
  blk.accent:SetPoint("TOPLEFT"); blk.accent:SetPoint("BOTTOMLEFT"); blk.accent:SetWidth(2)

  blk.name = S.Text(head, 13)
  blk.name:SetPoint("TOPLEFT", 14, -5)
  blk.name:SetWordWrap(false)
  blk.name:SetPoint("RIGHT", head, "RIGHT", -64, 0)
  blk.name:SetJustifyH("LEFT")
  blk.level = S.Text(head, 10, "muted")
  blk.level:SetPoint("TOPLEFT", blk.name, "BOTTOMLEFT", 0, -2)
  blk.count = S.Text(head, 11, "muted")
  blk.count:SetPoint("TOPRIGHT", -14, -7)

  -- thin bar of the character's progress under the header
  blk.track = blk:CreateTexture(nil, "BACKGROUND")
  blk.track:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, -2)
  blk.track:SetPoint("TOPRIGHT", head, "BOTTOMRIGHT", 0, -2)
  blk.track:SetHeight(2)
  blk.track:SetColorTexture(0, 0, 0, 0.5)
  blk.fill = blk:CreateTexture(nil, "ARTWORK")
  blk.fill:SetPoint("TOPLEFT", blk.track)
  blk.fill:SetHeight(2)

  local perRow = math.floor((width - 6 + GAP) / (ICON + GAP))
  blk.icons = {}
  for i, b in ipairs(BOOKS) do
    local btn = CreateFrame("Button", nil, blk)
    btn:SetSize(ICON, ICON)
    local row, col = math.floor((i - 1) / perRow), (i - 1) % perRow
    btn:SetPoint("TOPLEFT", 6 + col * (ICON + GAP), -(HEADER_H + 8 + row * (ICON + GAP)))
    btn.tex = btn:CreateTexture(nil, "ARTWORK")
    btn.tex:SetAllPoints()
    btn.tex:SetTexture("Interface\\Icons\\" .. (b.icon or "INV_Misc_Book_09"))
    btn.tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    local glow = btn:CreateTexture(nil, "OVERLAY")
    glow:SetTexture(S.MEDIA .. "Glow")
    glow:SetBlendMode("ADD")
    glow:SetPoint("CENTER")
    glow:SetSize(ICON * 2, ICON * 2)
    glow:SetVertexColor(S.C.glow[1], S.C.glow[2], S.C.glow[3], 0.8)
    btn.book = b
    btn:SetScript("OnEnter", iconTooltip)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    S.HoverFade(btn, glow)
    btn:SetScript("OnClick", iconClick)
    blk.icons[i] = btn
  end
  blk:SetHeight(HEADER_H + 8 + math.ceil(#BOOKS / perRow) * (ICON + GAP))
  return blk
end

local function fillBlock(blk, entry)
  local c, isMe = entry.c, entry.key == me
  blk.key, blk.updated = entry.key, c.updated
  blk.head.armed = nil
  local name = c.name or entry.key
  if c.realm and c.realm ~= realm() then name = name .. " - " .. c.realm end
  blk.name:SetText(isMe and L["%s (you)"]:format(name) or name)
  blk.name:SetTextColor(classRGB(c.class))
  local faction = c.faction == "Horde" and "|cffff5555" .. FACTION_HORDE .. "|r"
    or c.faction == "Alliance" and "|cff5c9aff" .. FACTION_ALLIANCE .. "|r" or ""
  blk.level:SetText(L["Level %d"]:format(c.level or 0) .. (faction ~= "" and "  " .. faction or ""))
  blk.count:SetText(("%d / %d"):format(entry.n, #BOOKS))
  local r, g, b = classRGB(c.class)
  S.Gradient(blk.wash, { r, g, b, isMe and 0.3 or 0.18 }, { r, g, b, 0 }, true)
  blk.accent:SetColorTexture(r, g, b, 1)
  blk.fill:SetColorTexture(r, g, b, 0.9)
  blk.fill:SetWidth(math.max(0.01, blk:GetWidth() * entry.n / math.max(1, #BOOKS)))
  for _, btn in ipairs(blk.icons) do
    local has = c.books and c.books[btn.book.key]
    btn.has, btn.owner = has, name
    btn.tex:SetDesaturated(not has)
    btn.tex:SetAlpha(has and 1 or 0.3)
  end
end

-- Panel --------------------------------------------------------------------
function ns.RefreshAlts()
  if not panel or not panel:IsShown() then return end
  local list = sortedChars()

  -- account: books found by at least one character
  local any = 0
  for _, b in ipairs(BOOKS) do
    for _, e in ipairs(list) do
      if e.c.books and e.c.books[b.key] then any = any + 1 break end
    end
  end
  panel.account:SetText(L["Account: %d / %d books"]:format(any, #BOOKS))
  panel.accountSub:SetText(#list == 1 and L["1 character"] or L["%d characters"]:format(#list))
  panel.bar:SetMinMaxValues(0, #BOOKS)
  panel.bar:SetValue(any)

  local content, y = panel.content, 0
  for i, e in ipairs(list) do
    local blk = blocks[i] or createBlock(content, content:GetWidth() - 6)
    blocks[i] = blk
    blk:ClearAllPoints()
    blk:SetPoint("TOPLEFT", 0, -y)
    fillBlock(blk, e)
    blk:Show()
    y = y + blk:GetHeight() + BLOCK_GAP
  end
  for i = #list + 1, #blocks do blocks[i]:Hide() end
  panel.hint:ClearAllPoints()
  panel.hint:SetPoint("TOPLEFT", 4, -y)
  panel.hint:SetShown(#list < 2)
  if #list < 2 then y = y + panel.hint:GetStringHeight() + 8 end
  content:SetHeight(math.max(1, y))

  -- Alt Dashboard: open it, or where to find it
  local state = altDashboardState()
  panel.ad.icon:SetTexture(state == "missing" and "Interface\\Icons\\INV_Misc_Book_11"
    or "Interface\\AddOns\\" .. ALT_DASHBOARD .. "\\media\\icon")
  if state == "loaded" then
    panel.ad.text:SetText(L["Gold, professions, lockouts and more of all your characters."])
    panel.ad.button:SetText(L["Open"])
    panel.ad.button:Show()
  elseif state == "installed" then
    panel.ad.text:SetText(L["Alt Dashboard Forever is installed but disabled: enable it in the AddOns list."])
    panel.ad.button:Hide()
  else
    panel.ad.text:SetText(L["Gold, professions, lockouts and more of all your characters: get Alt Dashboard Forever on CurseForge."])
    panel.ad.button:Hide()
  end
  if state == "loaded" then
    panel.ad.text:SetPoint("RIGHT", panel.ad.button, "LEFT", -8, 0)
  else
    panel.ad.text:SetPoint("RIGHT", panel.ad, "RIGHT", -10, 0)
  end
end

local function createAltDashboardCard(p)
  local card = CreateFrame("Frame", nil, p)
  card:SetPoint("BOTTOMLEFT", 14, 14)
  card:SetPoint("BOTTOMRIGHT", -14, 14)
  card:SetHeight(58)
  S.Rounded(card, 8, S.C.btn1, S.C.btn2, S.C.trim)
  card.icon = card:CreateTexture(nil, "ARTWORK")
  card.icon:SetSize(34, 34)
  card.icon:SetPoint("LEFT", 10, 0)
  card.title = S.Text(card, 12, "gold")
  card.title:SetPoint("TOPLEFT", card.icon, "TOPRIGHT", 10, 1)
  card.title:SetText("Alt Dashboard " .. S.HEX .. "Forever|r")
  card.text = S.Text(card, 10, "muted")
  card.text:SetPoint("TOPLEFT", card.title, "BOTTOMLEFT", 0, -3)
  card.text:SetPoint("RIGHT", -10, 0)
  card.text:SetJustifyV("TOP")
  card.text:SetHeight(28)
  card.button = S.Button(card, L["Open"], 66, 22, function()
    if SlashCmdList.ALTDASHBOARD then SlashCmdList.ALTDASHBOARD("") end
  end, true)
  card.button:SetPoint("RIGHT", -10, 0)
  return card
end

function ns.CreateAltsTab(f)
  if ns.Modern and ns.Modern() then PANEL_W, PANEL_H = ns.PAGE_W, ns.PAGE_H end -- (default theme: a page of the window)
  if ns.Modern and ns.Modern() then ICON, GAP = 32, 5 end
  blocks = {} -- (the window can be built again)
  panel = ns.CreateSidePanel(f, L["Characters"], PANEL_W)
  panel:SetHeight(PANEL_H + panel.shift)
  local y = 46 + panel.shift

  panel.account = S.Text(panel, 13, "gold")
  panel.account:SetPoint("TOPLEFT", 16, -y)
  panel.accountSub = S.Text(panel, 11, "muted")
  panel.accountSub:SetPoint("TOPRIGHT", -16, -y - 1)
  panel.bar = S.ProgressBar(panel, 8)
  panel.bar:SetPoint("TOPLEFT", 16, -y - 20)
  panel.bar:SetPoint("TOPRIGHT", -16, -y - 20)
  y = y + 38

  panel.ad = createAltDashboardCard(panel)

  local scroll, content = S.Scroll(panel)
  scroll:SetPoint("TOPLEFT", 14, -y)
  scroll:SetPoint("BOTTOMRIGHT", panel.ad, "TOPRIGHT", -10, 10)
  content:SetWidth(PANEL_W - 14 - 24)
  panel.content = content

  panel.hint = S.Text(content, 11, "muted")
  panel.hint:SetWidth(content:GetWidth() - 8)
  panel.hint:SetText(L["Log in with your other characters once: they appear here."])

  panel:HookScript("OnShow", ns.RefreshAlts)
  ns.AddSideTab(f, "alts", "Interface\\Icons\\INV_Misc_Head_Human_01",
    L["Characters"], L["The books of all your characters"], panel)
end

function ns.InitAlts()
  me = ns.PlayerFullName() .. "-" .. realm()
  ns.SaveCharacter()
end
