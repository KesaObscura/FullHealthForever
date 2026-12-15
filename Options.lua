-- Full Health Forever - settings window, profiles window, "what's new" window. The series'
-- windows (Full Mana Forever): plain frames, no Blizzard templates (templates change between
-- client versions). Every control that can be clicked has a tooltip, also while greyed out.

local _, ns = ...
local L = ns.L
local win, pwin, nwin, panelButton
local widgets = {}        -- widgets that need Refresh()
local openList            -- the dropdown list that is open right now (only one at a time)
local popups = {}         -- windows that open over the settings: [key] = frame
local popupClosedAt, winHiddenAt
local UpdateShade, OnSettingsShown, RefreshProfiles

local W, PAD = 440, 16
-- fixed columns inside a settings column: every dropdown has the same width and left edge,
-- stepper values start where dropdown texts start, the arrows right around them
local DD_W = 230
local VALUE_X = W - PAD - DD_W + 10
local MINUS_X, FIELD_X, FIELD_W = VALUE_X, VALUE_X + 26, 52
local PLUS_X = FIELD_X + FIELD_W + 4
local Skin = ns.Skin
local GOLD, WHITE, GREY = Skin.GOLD, Skin.WHITE, Skin.GREY

-- Esc closes the windows the game finds by name in UISpecialFrames. A frame built anew (a
-- language change) takes the name again, so Esc does not look at an old hidden frame.
local function EscListed(frame, name)
  if not frame then return end
  if _G[name] ~= frame then _G[name] = frame end
  if not UISpecialFrames then return end
  for _, n in ipairs(UISpecialFrames) do if n == name then return end end
  table.insert(UISpecialFrames, name)
end

-- widget helpers (the series' own) ------------------------------------------------------------

-- labels in gold, values in white, like the game's own settings
local function Label(parent, text, font)
  local fs = parent:CreateFontString(nil, "OVERLAY", font or "GameFontNormal")
  fs:SetJustifyH("LEFT")
  fs:SetText(text or "")
  return fs
end

local function FitWidth(b, minW)
  local fs = b:GetFontString()
  if fs and fs.GetStringWidth then b:SetWidth(math.max(minW, math.ceil(fs:GetStringWidth() or 0) + 20)) end
end

-- tooltip: title in white, the explanation wrapped below; also on greyed-out controls
local function Tip(frame, title, text)
  if not text then return end
  if frame.SetMotionScriptsWhileDisabled then frame:SetMotionScriptsWhileDisabled(true) end
  frame:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(title, 1, 1, 1)
    GameTooltip:AddLine(text, 0.82, 0.82, 0.82, true)
    GameTooltip:Show()
  end)
  frame:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

-- a mouse area over a text, so the text itself can carry a tooltip
local function TipArea(parent, fs, title, text)
  local f = CreateFrame("Frame", nil, parent)
  f:SetAllPoints(fs)
  f:EnableMouse(true)
  Tip(f, title, text)
  return f
end

local function TipBoth(parent, label, widget, title, text)
  TipArea(parent, label, title, text)
  Tip(widget, title, text)
end

-- a flat button: dropdown bodies and list rows
local function PlainButton(parent, text, w, h)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(w, h or 22)
  local hl = b:CreateTexture(nil, "HIGHLIGHT")
  hl:SetAllPoints()
  hl:SetColorTexture(1, 0.82, 0, 0.12)
  b:SetNormalFontObject("GameFontHighlightSmall")
  b:SetHighlightFontObject("GameFontHighlightSmall")
  b:SetDisabledFontObject("GameFontDisableSmall")
  b:SetText(text)
  FitWidth(b, w)
  return b
end

-- an action button: the red button of the game's dialogs
local function Button(parent, text, w, h)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(w, h or 22)
  Skin.RedButton(b)
  b:SetNormalFontObject("GameFontNormalSmall")
  b:SetHighlightFontObject("GameFontHighlightSmall")
  b:SetDisabledFontObject("GameFontDisableSmall")
  b:SetText(text)
  FitWidth(b, w)
  return b
end

-- a small square button with ◄ or ►; "-" / "+" when the client lacks the textures
local function ArrowButton(parent, dir)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(22, 22)
  if not Skin.Arrow(b, dir) then
    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.16, 0.15, 0.13, 0.95)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 0.82, 0, 0.2)
    b:SetNormalFontObject("GameFontHighlightSmall")
    b:SetText(dir < 0 and "-" or "+")
  end
  return b
end

local function CloseButton(parent)
  return Skin.Close(parent) or PlainButton(parent, "X", 22)
end

local function Check(parent, text, get, set, tip, enabledIf)
  local cb = CreateFrame("CheckButton", nil, parent)
  cb:SetSize(24, 24)
  if not Skin.Check(cb) then
    cb:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up")
    cb:SetPushedTexture("Interface\\Buttons\\UI-CheckBox-Down")
    cb:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight", "ADD")
    cb:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
    cb:SetDisabledCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check-Disabled")
  end
  cb.label = Label(parent, text)
  cb.label:SetPoint("LEFT", cb, "RIGHT", 4, 0)
  -- the label is part of the button: it toggles the box and shows the tooltip
  cb:SetHitRectInsets(0, -math.ceil((cb.label:GetStringWidth() or 0) + 4), 0, 0)
  Tip(cb, text, tip)
  cb:SetScript("OnClick", function(self)
    set(self:GetChecked() and true or false)
    ns.Changed()
  end)
  cb.Refresh = function()
    cb:SetChecked(get() and true or false)
    if enabledIf then
      local on = enabledIf() and true or false
      cb:SetEnabled(on)
      cb:SetAlpha(on and 1 or 0.6)
      local c = on and GOLD or GREY
      cb.label:SetTextColor(c[1], c[2], c[3])
    end
  end
  widgets[#widgets + 1] = cb
  return cb
end

-- "Label:      ◄ [value] ►" with the value and the arrows in fixed columns. x = where the label
-- starts. o: step, lo, hi, fmt, tip, title, scale (100 for percent), next(v, dir), input(n)
local function Stepper(parent, x, text, get, set, o)
  local s = { x = x }
  s.label = Label(parent, text .. ":")
  s.field = CreateFrame("Frame", nil, parent)
  s.field:SetSize(FIELD_W, 20)
  s.field:SetPoint("LEFT", s.label, "LEFT", FIELD_X - x, 0)
  Skin.Field(s.field)
  s.value = Label(s.field, "", "GameFontHighlight")
  s.value:SetPoint("CENTER", s.field, "CENTER", 0, 0)
  s.minus = ArrowButton(parent, -1)
  s.plus = ArrowButton(parent, 1)
  s.minus:SetPoint("LEFT", s.label, "LEFT", MINUS_X - x, 0)
  s.plus:SetPoint("LEFT", s.label, "LEFT", PLUS_X - x, 0)
  local title = o.title or text
  TipArea(parent, s.label, title, o.tip)
  Tip(s.minus, title, o.tip)
  Tip(s.plus, title, o.tip)
  local function step(v, dir)
    if o.next then return o.next(v, dir) end
    return tonumber(("%.2f"):format(math.min(o.hi, math.max(o.lo, v + dir * o.step))))
  end
  local function change(dir)
    local v = get()
    local nv = step(v, dir)
    if nv ~= v then set(nv) end
    ns.Changed()
  end
  s.minus:SetScript("OnClick", function() change(-1) end)
  s.plus:SetScript("OnClick", function() change(1) end)
  -- a click on the value lets you type it: Enter applies, Esc cancels
  s.valueBtn = CreateFrame("Button", nil, parent)
  s.valueBtn:SetAllPoints(s.field)
  Tip(s.valueBtn, title, (o.tip and (o.tip .. "\n\n") or "") .. L.tipTypeValue)
  s.edit = CreateFrame("EditBox", nil, parent)
  s.edit:SetSize(FIELD_W, 20)
  s.edit:SetPoint("LEFT", s.field, "LEFT", 0, 0)
  s.edit:SetAutoFocus(false)
  s.edit:SetFontObject("ChatFontNormal")
  s.edit:SetMaxLetters(6)
  s.edit:SetTextInsets(4, 4, 0, 0)
  local ebg = s.edit:CreateTexture(nil, "BACKGROUND")
  ebg:SetAllPoints()
  ebg:SetColorTexture(0, 0, 0, 0.8)
  s.edit:Hide()
  Tip(s.edit, title, L.tipTypeValue)
  local function closeEdit()
    s.edit:ClearFocus(); s.edit:Hide(); s.value:Show()
  end
  local function typed(n)
    if o.input then return o.input(n) end
    local v = math.floor(n + 0.5) / (o.scale or 1)
    return tonumber(("%.2f"):format(math.min(o.hi, math.max(o.lo, v))))
  end
  s.edit:SetScript("OnEnterPressed", function(self)
    local n = tonumber(((self:GetText() or ""):gsub(",", "."):gsub("[^%d%.%-]", "")))
    closeEdit()
    if n then
      local v = typed(n)
      if v ~= nil and v ~= get() then set(v) end
    end
    ns.Changed()
  end)
  s.edit:SetScript("OnEscapePressed", closeEdit)
  s.edit:SetScript("OnEditFocusLost", closeEdit)
  s.valueBtn:SetScript("OnClick", function()
    local v = get() or 0
    s.edit:SetText(tostring(math.floor(v * (o.scale or 1) + 0.5)))
    s.value:Hide(); s.edit:Show(); s.edit:SetFocus(); s.edit:HighlightText()
  end)
  local buttons = { { s.minus, -1 }, { s.plus, 1 } }
  s.Refresh = function()
    local v = get()
    s.value:SetText(o.fmt(v))
    -- a button that would not change anything is greyed out
    for _, b in ipairs(buttons) do
      local on = step(v, b[2]) ~= v
      b[1]:SetEnabled(on)
      b[1]:SetAlpha(on and 1 or 0.35)
    end
  end
  widgets[#widgets + 1] = s
  return s
end

-- a button that opens a list of choices below it; dd.Select(value) = a click on a row
local function Dropdown(parent, width, entries, getText, onPick, tip)
  local dd = PlainButton(parent, " ", width)
  dd:SetWidth(width)
  Skin.Field(dd)
  dd.entries = entries
  local fs = dd:GetFontString()
  if fs then
    fs:ClearAllPoints()
    fs:SetPoint("LEFT", 10, 0)
    fs:SetPoint("RIGHT", -24, 0)
    fs:SetJustifyH("LEFT")
    if fs.SetWordWrap then fs:SetWordWrap(false) end
  end
  if not Skin.DropArrow(dd) then
    local arrow = dd:CreateTexture(nil, "OVERLAY")
    arrow:SetTexture("Interface\\ChatFrame\\ChatFrameExpandArrow")
    arrow:SetSize(12, 12)
    arrow:SetPoint("RIGHT", -6, 0)
    arrow:SetRotation(-math.pi / 2)
  end
  local list = CreateFrame("Frame", nil, dd)
  list.ddList = true -- its rows are the choices; the dropdown itself carries the tooltip
  list:SetFrameStrata("FULLSCREEN_DIALOG")
  list:SetPoint("TOPRIGHT", dd, "BOTTOMRIGHT", 0, -2)
  list:SetClampedToScreen(true)
  list:EnableMouse(true)
  local lbg = list:CreateTexture(nil, "BACKGROUND")
  lbg:SetAllPoints()
  lbg:SetColorTexture(Skin.BG[1], Skin.BG[2], Skin.BG[3], 0.98)
  Skin.Edge(list, Skin.EDGE, 1)
  list:Hide()
  function dd.Select(value)
    list:Hide()
    onPick(value)
    ns.Changed()
  end
  local maxW = width
  dd.rows = {}
  for i, e in ipairs(entries) do
    local r = PlainButton(list, e.text, width, 20)
    local rfs = r:GetFontString()
    if rfs then
      rfs:ClearAllPoints()
      rfs:SetPoint("LEFT", 10, 0)
    end
    r:SetPoint("TOPLEFT", list, "TOPLEFT", 2, -2 - (i - 1) * 21)
    r:SetScript("OnClick", function() dd.Select(e.value) end)
    Tip(r, e.text, e.tip or tip) -- every row: the choice and what the setting does
    maxW = math.max(maxW, r:GetWidth())
    dd.rows[i] = r
  end
  for _, r in ipairs(dd.rows) do r:SetWidth(maxW) end
  list:SetSize(maxW + 4, #entries * 21 + 3)
  dd:SetScript("OnClick", function()
    if list:IsShown() then list:Hide() return end
    if openList and openList ~= list then openList:Hide() end
    openList = list
    list:Show()
  end)
  dd:SetScript("OnHide", function() list:Hide() end)
  dd.Refresh = function()
    local text = getText()
    if text ~= dd.text then
      dd.text = text
      dd:SetText(text)
    end
  end
  widgets[#widgets + 1] = dd
  return dd
end

-- a section header: white text with the game's divider under it
local function Header(parent, text)
  local fs = Label(parent, text, _G.GameFontHighlightMedium and "GameFontHighlightMedium" or "GameFontHighlight")
  local line = Skin.Divider(parent)
  line:SetPoint("TOPLEFT", fs, "BOTTOMLEFT", 0, -3)
  line:SetPoint("RIGHT", parent, "RIGHT", -PAD, 0)
  return fs
end

-- settings window ---------------------------------------------------------------------------

local function DB() return ns.DB() end
local function Pct(v) return ("%d%%"):format(math.floor(v * 100 + 0.5)) end
local function Num(v) return tostring(v) end

local ROLE_TEXT = { auto = "roleAuto", tank = "roleTank", healer = "roleHealer", dps = "roleDps" }
local TEXT_TEXT = { percent = "htPercent", value = "htValue", both = "htBoth", off = "htOff" }
local SHADOW_SECS = { 0, 1, 2, 3, 5 }

local Build
local function Rebuild()
  local point
  if win then
    point = { win:GetPoint() }
    win:Hide()
  end
  win = nil
  wipe(widgets)
  Build()
  if point and point[1] then
    win:ClearAllPoints()
    win:SetPoint(point[1], UIParent, point[3], point[4], point[5])
  end
  win:Show()
  ns.RefreshOptions()
end

Build = function()
  win = CreateFrame("Frame", "FullHealthForeverOptions", UIParent)
  -- its own place, kept for the account; first time at the right edge, away from the frame
  local op = ns.Acct().optPoint
  if type(op) == "table" and type(op[1]) == "number" and type(op[2]) == "number" then
    win:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", op[1], op[2])
  else
    win:SetPoint("RIGHT", UIParent, "RIGHT", -20, 0)
  end
  win:SetFrameStrata("DIALOG")
  win:SetToplevel(true)
  win:SetMovable(true)
  win:EnableMouse(true)
  win:SetClampedToScreen(true)
  win:Hide()
  EscListed(win, "FullHealthForeverOptions")
  Skin.Window(win, 38, { portrait = Skin.LOGO })
  local T = Skin.Top(win) -- the content starts below a title band inside the window
  -- moved by its title band (a tooltip over the whole window would be in the way)
  local titleBar = CreateFrame("Frame", nil, win)
  titleBar:SetPoint("TOPLEFT")
  titleBar:SetPoint("TOPRIGHT")
  titleBar:SetHeight(32)
  titleBar:EnableMouse(true)
  titleBar:RegisterForDrag("LeftButton")
  titleBar:SetScript("OnDragStart", function() win:StartMoving() end)
  titleBar:SetScript("OnDragStop", function()
    win:StopMovingOrSizing()
    local l, t = win:GetLeft(), win:GetTop()
    if l and t then ns.Acct().optPoint = { l, t } end
  end)
  Tip(titleBar, L.addonName, L.tipDragWindow)

  -- while a window is open over the settings they are dimmed and take no clicks
  local shade = CreateFrame("Frame", nil, win)
  shade:SetAllPoints()
  shade:SetFrameLevel((win:GetFrameLevel() or 1) + 50)
  shade:EnableMouse(true)
  local shadeTex = shade:CreateTexture(nil, "OVERLAY")
  shadeTex:SetAllPoints()
  shadeTex:SetColorTexture(0, 0, 0, 0.6)
  shade:Hide()
  win.shade = shade
  -- a small question over the settings before a reset
  local ask = CreateFrame("Frame", nil, win)
  ask:SetAllPoints()
  ask:SetFrameLevel((win:GetFrameLevel() or 1) + 60)
  ask:EnableMouse(true)
  local askBg = ask:CreateTexture(nil, "BACKGROUND")
  askBg:SetAllPoints()
  askBg:SetColorTexture(0, 0, 0, 0.85)
  local askText = Label(ask, "", "GameFontHighlight")
  askText:SetPoint("CENTER", 0, 18)
  askText:SetWidth(360)
  askText:SetJustifyH("CENTER")
  local askYes = Button(ask, L.yes, 100)
  askYes:SetPoint("TOPRIGHT", askText, "BOTTOM", -6, -14)
  local askNo = Button(ask, L.no, 100)
  askNo:SetPoint("TOPLEFT", askText, "BOTTOM", 6, -14)
  askNo:SetScript("OnClick", function() ask:Hide() end)
  Tip(askNo, L.no, L.tipNo)
  Tip(askYes, L.yes, L.confirmResetPos)
  ask:Hide()
  win.ask, win.askYes = ask, askYes
  function ns.Confirm(text, action)
    askText:SetText(text)
    askYes:SetScript("OnClick", function()
      ask:Hide()
      action()
      ns.Changed()
    end)
    Tip(askYes, L.yes, text)
    ask:Show()
  end
  win:SetScript("OnShow", function()
    ns.optionsOpen = true
    ns.UpdateVisibility()
    OnSettingsShown()
  end)
  -- a reset question never waits for the next opening
  win:SetScript("OnHide", function()
    ask:Hide()
    winHiddenAt = GetTime()
    ns.optionsOpen = false
    ns.UpdateVisibility()
    UpdateShade()
  end)

  local title = Label(win, L.addonName .. "  |cff888888v" .. ns.VersionText() .. "|r", "GameFontNormalLarge")
  Skin.PlaceTitle(title, win, PAD)
  local close = CloseButton(win)
  Skin.PlaceClose(close, win)
  close:SetScript("OnClick", function() win:Hide() end)
  Tip(close, L.btnClose, L.tipClose)

  -- the profile in use: Shared or this character's own; rare actions in "Profiles..."
  local P = ns.Profiles
  local profBtn = Button(win, L.optProfiles, 120)
  if T > 0 then
    profBtn:SetPoint("TOPRIGHT", win, "TOPRIGHT", -PAD, -9 - T)
  else
    profBtn:SetPoint("RIGHT", close, "LEFT", -12, 0)
  end
  profBtn:SetScript("OnClick", function() ns.ToggleProfiles(true) end)
  Tip(profBtn, L.optProfiles, L.tipProfiles)
  local prof = Dropdown(win, 190, {
    { value = "shared", text = L.profSharedName }, { value = "own", text = L.profOwnName },
  }, function() return P.IsOwn() and L.profOwnName or L.profSharedName end,
  function(v)
    if (v == "own") == P.IsOwn() then return end
    if not P.Use(v) then ns.Print(L.profNone) end
  end, L.tipProfile)
  prof:SetPoint("RIGHT", profBtn, "LEFT", -8, 0)
  Tip(prof, L.optProfile, L.tipProfile)
  local profLabel = Label(win, L.optProfile .. ":")
  profLabel:SetPoint("RIGHT", prof, "LEFT", -8, 0)
  TipArea(win, profLabel, L.optProfile, L.tipProfile)

  -- two columns: the frame's look on the left, when it shows and lights up on the right
  local function Column(index)
    local col = CreateFrame("Frame", nil, win)
    col:SetPoint("TOPLEFT", win, "TOPLEFT", (index - 1) * W, -T)
    col:SetSize(W, 10)
    local c = { frame = col, y = -44 }
    function c.Row(frame, x, dy)
      frame:SetPoint("TOPLEFT", col, "TOPLEFT", x or PAD, c.y)
      c.y = c.y - (dy or 26)
    end
    function c.Right(frame)
      frame:SetPoint("TOPRIGHT", col, "TOPRIGHT", -PAD, c.y + 3)
    end
    return c
  end
  local left, right = Column(1), Column(2)
  local sep = win:CreateTexture(nil, "ARTWORK")
  sep:SetColorTexture(Skin.EDGE[1], Skin.EDGE[2], Skin.EDGE[3], 0.6)
  sep:SetWidth(1)

  -- settings that only matter in some cases stay in place, greyed out (after the widgets'
  -- own Refresh)
  local function ActiveIf(cond, ...)
    local list = { ... }
    widgets[#widgets + 1] = { Refresh = function()
      local on = cond() and true or false
      for _, w in ipairs(list) do
        if w.minus then
          local lc, vc = on and GOLD or GREY, on and WHITE or GREY
          w.label:SetTextColor(lc[1], lc[2], lc[3])
          w.value:SetTextColor(vc[1], vc[2], vc[3])
          if not on then
            for _, b in ipairs({ w.minus, w.plus }) do b:SetEnabled(false); b:SetAlpha(0.35) end
          end
          if w.valueBtn then w.valueBtn:SetEnabled(on) end
        elseif w.SetEnabled then
          w:SetEnabled(on)
          w:SetAlpha(on and 1 or 0.5)
        else
          local lc = on and GOLD or GREY
          w:SetTextColor(lc[1], lc[2], lc[3])
        end
      end
    end }
  end

  local c, col
  local function LabeledDD(text, x, entries, getText, onPick, tip)
    local lab = Label(col, text .. ":")
    local dd = Dropdown(col, DD_W, entries, getText, onPick, tip)
    c.Right(dd)
    c.Row(lab, x, 30)
    TipBoth(col, lab, dd, text, tip)
    return lab, dd
  end

  ------------------------------------------------------------ left column: the frame
  c, col = left, left.frame
  c.Row(Header(col, L.secPlacement), PAD, 24)
  c.Row(Check(col, L.optUnlock, function() return not DB().locked end, function(v) ns.SetLocked(not v) end,
    L.tipUnlock))
  c.Row(Check(col, L.optOnTop, function() return DB().onTop end, function(v) DB().onTop = v end, L.tipOnTop))
  c.y = c.y - 8

  c.Row(Header(col, L.secIcons), PAD, 26)
  -- the four groups, two per row
  for i, g in ipairs(ns.GROUPS) do
    local cb = Check(col, L["grp_" .. g], function() return DB().groups[g] end, function(v) DB().groups[g] = v end,
      L["tipGrp_" .. g])
    if i % 2 == 1 then
      cb:SetPoint("TOPLEFT", col, "TOPLEFT", PAD, c.y)
    else
      cb:SetPoint("TOPLEFT", col, "TOPLEFT", PAD + math.floor(W / 2) - 8, c.y)
      c.y = c.y - 26
    end
  end
  c.y = c.y - 4
  local size = Stepper(col, PAD + 4, L.optIconSize, function() return DB().iconSize end,
    function(v) DB().iconSize = v end, { step = 4, lo = 24, hi = 96, fmt = Num, tip = L.tipIconSize })
  c.Row(size.label, PAD + 4, 28)
  local gap = Stepper(col, PAD + 4, L.optIconGap, function() return DB().iconGap end,
    function(v) DB().iconGap = v end, { step = 2, lo = 0, hi = 24, fmt = Num, tip = L.tipIconGap })
  c.Row(gap.label, PAD + 4, 30)
  c.Row(Check(col, L.optCalm, function() return DB().calmIcons end, function(v) DB().calmIcons = v end, L.tipCalm))
  -- in danger an icon already shows (grey, counting down) this many seconds before it is ready
  local cdShow = Stepper(col, PAD + 4, L.optCdShow, function() return DB().cdShow or 0 end,
    function(v) DB().cdShow = v end, { step = 5, lo = 0, hi = 120, tip = L.tipCdShow,
      fmt = function(v) return v > 0 and L.secondsFmt:format(v) or L.cdShowOff end })
  c.Row(cdShow.label, PAD + 4, 30)
  c.y = c.y - 6

  c.Row(Header(col, L.secBar), PAD, 26)
  LabeledDD(L.optBarPos, PAD + 4, {
    { value = "below", text = L.barBelow }, { value = "above", text = L.barAbove },
  }, function() return DB().barPosition == "above" and L.barAbove or L.barBelow end,
  function(v) DB().barPosition = v end, L.tipBarPos)
  LabeledDD(L.optBarStyle, PAD + 4, {
    { value = true, text = L.bsFull }, { value = false, text = L.bsPlain },
  }, function() return DB().barBorder == false and L.bsPlain or L.bsFull end,
  function(v) DB().barBorder = v end, L.tipBarStyle)
  -- which line marks the bar shows (as the mana bar's marks)
  local markText = { all = L.marksAll, main = L.marksMain, none = L.marksNone }
  LabeledDD(L.optMarks, PAD + 4, {
    { value = "all", text = L.marksAll }, { value = "main", text = L.marksMain }, { value = "none", text = L.marksNone },
  }, function() return markText[DB().barMarks or "all"] or L.marksAll end,
  function(v) DB().barMarks = v end, L.tipMarks)
  local colors = {}
  for _, bc in ipairs(ns.HUD.COLORS) do colors[#colors + 1] = { value = bc.key, text = L["col_" .. bc.key] } end
  LabeledDD(L.optBarColor, PAD + 4, colors, function() return L["col_" .. (DB().barColor or "green")] or L.col_green end,
    function(v) DB().barColor = v end, L.tipBarColor)
  local thick = Stepper(col, PAD + 4, L.optBarThick, function() return DB().barThickness end,
    function(v) DB().barThickness = v end, { step = 1, lo = 4, hi = 40, fmt = Num, tip = L.tipBarThick })
  c.Row(thick.label, PAD + 4, 28)
  -- length: 0 = auto. Leaving auto starts at the auto length; below one icon it goes back to auto
  local LEN_STEP, LEN_MAX = 10, 800
  local blen = Stepper(col, PAD + 4, L.optBarLen, function() return DB().barLength end,
    function(v) DB().barLength = v end, {
      fmt = function(v) return v == 0 and L.lenAuto or tostring(v) end,
      tip = L.tipBarLen,
      input = function(n)
        if n <= 0 then return 0 end
        return math.min(LEN_MAX, math.max(DB().iconSize, math.floor(n + 0.5)))
      end,
      next = function(v, dir)
        if v == 0 then
          if dir < 0 then return 0 end
          local auto = ns.HUD.BarLength(DB(), ns.IconSlots())
          return math.min(LEN_MAX, math.ceil(auto / LEN_STEP) * LEN_STEP)
        end
        local nv = math.min(LEN_MAX, v + dir * LEN_STEP)
        if nv >= DB().iconSize then return nv end
        if dir < 0 then return 0 end
        return math.min(LEN_MAX, math.ceil(DB().iconSize / LEN_STEP) * LEN_STEP)
      end,
    })
  c.Row(blen.label, PAD + 4, 30)
  local texts = {}
  for _, k in ipairs({ "percent", "value", "both", "off" }) do texts[#texts + 1] = { value = k, text = L[TEXT_TEXT[k]] } end
  LabeledDD(L.optHealthText, PAD + 4, texts, function() return L[TEXT_TEXT[DB().healthText] or "htPercent"] end,
    function(v) DB().healthText = v end, L.tipHealthText)
  local tsize = Stepper(col, PAD + 30, L.optTextSize, function() return DB().textScale end,
    function(v) DB().textScale = v end, { step = 0.1, lo = 0.5, hi = 2, fmt = Pct, tip = L.tipTextSize, scale = 100 })
  c.Row(tsize.label, PAD + 30, 30)
  ActiveIf(function() return DB().healthText ~= "off" end, tsize)
  local shadows = {}
  for _, s in ipairs(SHADOW_SECS) do
    shadows[#shadows + 1] = { value = s, text = s == 0 and L.shadowOff or L.secondsFmt:format(s) }
  end
  LabeledDD(L.optShadow, PAD + 4, shadows, function()
    local s = DB().shadowSec or 0
    return s == 0 and L.shadowOff or L.secondsFmt:format(s)
  end, function(v) DB().shadowSec = v end, L.tipShadow)

  ------------------------------------------------------------ right column: when
  c, col = right, right.frame
  c.Row(Header(col, L.secShow), PAD, 24)
  c.Row(Check(col, L.optOnlyCombat, function() return DB().onlyCombat end, function(v) DB().onlyCombat = v end,
    L.tipOnlyCombat))
  -- the bar and its text can fade (as the mana bar): how far, then when
  local fade = Stepper(col, PAD + 4, L.optFade, function() return DB().fadeAlpha or 1 end,
    function(v) DB().fadeAlpha = v end, { step = 0.1, lo = 0, hi = 1, tip = L.tipFade, scale = 100,
      fmt = function(v) return v >= 1 and L.fadeOff or ("%d%%"):format(math.floor(v * 100 + 0.5)) end })
  c.Row(fade.label, PAD + 4, 30)
  ActiveIf(function() return not DB().onlyCombat end, fade)
  local fwText = { full = L.fwFull, after = L.fwAfter, combat = L.fwFullCombat }
  local function FadeWhen()
    if DB().fadeFull == false then return "after" end
    return DB().fadeCombat and "combat" or "full"
  end
  local fwLabel, fwDD = LabeledDD(L.optFadeWhen, PAD + 30, {
    { value = "full", text = L.fwFull }, { value = "combat", text = L.fwFullCombat },
    { value = "after", text = L.fwAfter },
  }, function() return fwText[FadeWhen()] end, function(v)
    DB().fadeFull, DB().fadeCombat = v ~= "after", v == "combat"
  end, L.tipFadeWhen)
  ActiveIf(function() return not DB().onlyCombat and (DB().fadeAlpha or 1) < 1 end, fwLabel, fwDD)
  local showLabel = Label(col, L.optShowIn .. ":")
  c.Row(showLabel, PAD + 4, 24)
  TipArea(col, showLabel, L.optShowIn, L.tipShowIn)
  local x = PAD + 26
  for _, key in ipairs({ "showSolo", "showParty", "showRaid" }) do
    local cb = Check(col, L[key], function() return DB()[key] end, function(v) DB()[key] = v end, L.tipShowIn)
    cb:SetPoint("TOPLEFT", col, "TOPLEFT", x, c.y)
    -- the next box right after this label (label lengths differ a lot between languages)
    x = x + 28 + math.max(60, math.ceil(cb.label:GetStringWidth() or 80)) + 18
  end
  c.y = c.y - 40

  c.Row(Header(col, L.secDanger), PAD, 26)
  local roles = {}
  for _, r in ipairs({ "auto", "tank", "healer", "dps" }) do roles[#roles + 1] = { value = r, text = L[ROLE_TEXT[r]] } end
  -- "Automatic (Tank)": the role the group gave you
  LabeledDD(L.optRole, PAD + 4, roles, function()
    local r = DB().role
    if r == "auto" then
      -- in a group that gave you no role: said so (the damage dealer lines are used)
      return (ns.state.roleNone and L.roleAutoNone or L.roleAutoIs):format(L[ROLE_TEXT[ns.state.role or "dps"]] or L.roleDps)
    end
    return L[ROLE_TEXT[r] or "roleAuto"]
  end, function(v) DB().role = v end, L.tipRole)
  -- the lines: the ones your role does not use are greyed out
  local function Line(key, text, tip, cond)
    local s = Stepper(col, PAD + 4, text, function() return DB()[key] end, function(v) DB()[key] = v end,
      { step = 0.05, lo = 0.1, hi = 0.8, fmt = Pct, tip = tip, scale = 100 })
    c.Row(s.label, PAD + 4, 28)
    ActiveIf(cond, s)
  end
  local function Tank() return ns.state.role == "tank" end
  Line("thrAggro", L.optThrAggro, L.tipThrAggro, function() return not Tank() end)
  Line("thrNoAggro", L.optThrNoAggro, L.tipThrNoAggro, function() return not Tank() end)
  Line("thrTank", L.optThrTank, L.tipThrTank, Tank)
  c.y = c.y - 2
  c.Row(Check(col, L.optThreat, function() return DB().threatIcon end, function(v) DB().threatIcon = v end,
    L.tipThreat))

  -- footer across both columns: what belongs to the whole window or the account
  local fy = math.min(left.y, right.y) - 6 - T
  local fline = win:CreateTexture(nil, "ARTWORK")
  fline:SetColorTexture(Skin.EDGE[1], Skin.EDGE[2], Skin.EDGE[3], 0.6)
  fline:SetHeight(1)
  fline:SetPoint("TOPLEFT", win, "TOPLEFT", PAD, fy)
  fline:SetPoint("TOPRIGHT", win, "TOPRIGHT", -PAD, fy)
  sep:SetPoint("TOP", win, "TOPLEFT", W, -44 - T)
  sep:SetPoint("BOTTOM", win, "TOPLEFT", W, fy - 2)
  local fcy = fy - 12
  local HALF = math.floor((W - 2 * PAD - 8) / 2)
  local langLabel = Label(win, L.optLanguage .. ":")
  local entries = { { value = "auto", text = L.langAuto .. " (" .. ns.LanguageName(ns.GameLanguage()) .. ")" } }
  for _, l in ipairs(ns.LANGUAGES) do entries[#entries + 1] = { value = l.code, text = l.name } end
  local lang = Dropdown(win, DD_W, entries, function()
    local code = ns.Acct().language
    if code == "auto" then return L.langAuto end
    return ns.LanguageName(code)
  end, function(code)
    if code == ns.Acct().language then return end -- rebuilding creates new frames: only on a change
    ns.Acct().language = code
    ns.SetLanguage(code)
    if ns.HUD.OnLanguageChanged then ns.HUD.OnLanguageChanged() end
    if panelButton then panelButton:SetText(L.btnOpen); FitWidth(panelButton, 160) end
    Rebuild()
    if pwin then pwin:Hide(); pwin = nil end
  end, L.tipLanguage)
  lang:SetPoint("TOPRIGHT", win, "TOPLEFT", W - PAD, fcy + 3)
  langLabel:SetPoint("TOPLEFT", win, "TOPLEFT", PAD + 4, fcy)
  TipBoth(win, langLabel, lang, L.optLanguage, L.tipLanguage)
  local resetPos = Button(win, L.btnResetPos, HALF)
  resetPos:SetWidth(HALF)
  resetPos:SetPoint("TOPLEFT", win, "TOPLEFT", W + PAD, fcy + 4)
  resetPos:SetScript("OnClick", function() ns.Confirm(L.confirmResetPos, ns.ResetPosition) end)
  Tip(resetPos, L.btnResetPos, L.tipResetPos)
  local resetSize = Button(win, L.btnResetSize, HALF)
  resetSize:SetWidth(HALF)
  resetSize:SetPoint("TOPLEFT", win, "TOPLEFT", W + PAD + HALF + 8, fcy + 4)
  resetSize:SetScript("OnClick", function() ns.Confirm(L.confirmResetSize, ns.ResetSize) end)
  Tip(resetSize, L.btnResetSize, L.tipResetSize)
  win.resetPos, win.resetSize = resetPos, resetSize
  fcy = fcy - 34
  local news = Check(win, L.optShowNews, function() return DB().showNews ~= false end,
    function(v) DB().showNews = v end, L.tipShowNews)
  news:SetPoint("TOPLEFT", win, "TOPLEFT", PAD, fcy + 4)
  fcy = fcy - 28

  win:SetWidth(2 * W)
  win:SetHeight(-fcy + 4)
  -- small screens or a big UI scale: the whole window stays on the screen
  local sh = UIParent:GetHeight() or 0
  local wh = win:GetHeight() or 0
  if sh > 0 and wh > sh * 0.95 then win:SetScale(sh * 0.95 / wh) end

  -- the role from the group can change while the window is open
  local acc = 0
  win:SetScript("OnUpdate", function(_, elapsed)
    acc = acc + (elapsed or 0)
    if acc > 0.5 then
      acc = 0
      local ok, err = pcall(ns.RefreshOptions)
      if not ok then acc = -math.huge; ns.Print(tostring(err)) end
    end
  end)
end

function ns.RefreshOptions()
  if not win then return end
  for _, w in ipairs(widgets) do w.Refresh() end
end

-- every change: apply, redraw the window
function ns.Changed()
  ns.Relayout()
  ns.RefreshOptions()
end

function ns.ToggleOptions(forceShow)
  if not ns.DB() then return end
  if not win then Build() end
  if forceShow or not win:IsShown() then
    EscListed(win, "FullHealthForeverOptions")
    win:Show()
    win:Raise()
    ns.RefreshOptions()
  else
    win:Hide()
  end
end

-- windows over the settings ------------------------------------------------------------------

UpdateShade = function()
  if not win or not win.shade then return end
  local open = false
  for _, p in pairs(popups) do
    if p:IsShown() then open = true end
  end
  win.shade:SetShown(open and win:IsShown())
end

local function CenterOnSettings(f)
  if win and win:IsShown() then
    f:ClearAllPoints()
    f:SetPoint("CENTER", win, "CENTER", 0, 0)
  end
end

OnSettingsShown = function()
  for _, p in pairs(popups) do
    if p:IsShown() then CenterOnSettings(p); p:Raise() end
  end
  UpdateShade()
end

local function RegisterPopup(f, key)
  popups[key] = f
  f:SetFrameStrata("FULLSCREEN")
  local shadow = f:CreateTexture(nil, "BACKGROUND", nil, -8)
  shadow:SetPoint("TOPLEFT", -10, 10)
  shadow:SetPoint("BOTTOMRIGHT", 10, -10)
  shadow:SetColorTexture(0, 0, 0, 0.55)
  f:HookScript("OnShow", function() CenterOnSettings(f); UpdateShade() end)
  f:HookScript("OnHide", function() popupClosedAt = GetTime(); UpdateShade() end)
end

-- profiles window: copy from another character, reset, delete, undo ---------------------------

local PW = 540

local function ClassHex(class)
  local c = RAID_CLASS_COLORS and class and RAID_CLASS_COLORS[class]
  if c and c.colorStr then return c.colorStr end
  if c and c.r then return ("ff%02x%02x%02x"):format(c.r * 255, c.g * 255, c.b * 255) end
  return "ffffffff"
end

local function SeenText(t)
  if not t or t == 0 then return "" end
  local d = math.floor(((time and time() or t) - t) / 86400)
  if d <= 0 then return L.seenToday end
  return L.seenDays:format(d)
end

local function BuildProfiles()
  local P = ns.Profiles
  pwin = CreateFrame("Frame", "FullHealthForeverProfiles", UIParent)
  pwin:SetPoint("CENTER", 0, 40)
  pwin:SetWidth(PW)
  pwin:SetFrameStrata("DIALOG")
  pwin:SetToplevel(true)
  pwin:SetMovable(true)
  pwin:EnableMouse(true)
  pwin:SetClampedToScreen(true)
  pwin:RegisterForDrag("LeftButton")
  pwin:SetScript("OnDragStart", pwin.StartMoving)
  pwin:SetScript("OnDragStop", pwin.StopMovingOrSizing)
  Tip(pwin, L.profTitle, L.tipDragWindow)
  pwin:Hide()
  EscListed(pwin, "FullHealthForeverProfiles")
  Skin.Window(pwin, 0, { portrait = Skin.LOGO })
  local T0 = 44 + Skin.ContentTop(pwin)
  local title = Label(pwin, L.profTitle, "GameFontNormalLarge")
  Skin.PlaceTitle(title, pwin, PAD)
  local close = CloseButton(pwin)
  Skin.PlaceClose(close, pwin)
  close:SetScript("OnClick", function() pwin:Hide() end)
  Tip(close, L.btnClose, L.tipClose)

  local uses = Label(pwin, "", "GameFontHighlight")
  uses:SetPoint("TOPLEFT", PAD, -44 + T0)
  local header = Header(pwin, L.profCopyFrom)
  header:SetPoint("TOPLEFT", PAD, -72 + T0)
  local none = Label(pwin, L.profNoOthers, "GameFontDisableSmall")
  none:SetPoint("TOPLEFT", PAD + 4, -104 + T0)

  -- a small question over the window before anything is replaced or deleted
  local confirm = CreateFrame("Frame", nil, pwin)
  confirm:SetAllPoints()
  confirm:SetFrameLevel((pwin:GetFrameLevel() or 1) + 20)
  confirm:EnableMouse(true)
  local cbg = confirm:CreateTexture(nil, "BACKGROUND")
  cbg:SetAllPoints()
  cbg:SetColorTexture(0, 0, 0, 0.85)
  local ctext = Label(confirm, "", "GameFontHighlight")
  ctext:SetPoint("CENTER", 0, 18)
  ctext:SetWidth(PW - 4 * PAD)
  ctext:SetJustifyH("CENTER")
  local yes = Button(confirm, L.yes, 100)
  yes:SetPoint("TOPRIGHT", ctext, "BOTTOM", -6, -14)
  local no = Button(confirm, L.no, 100)
  no:SetPoint("TOPLEFT", ctext, "BOTTOM", 6, -14)
  no:SetScript("OnClick", function() confirm:Hide() end)
  Tip(no, L.no, L.tipNo)
  Tip(yes, L.yes, L.tipProfReset)
  confirm:Hide()
  local function Ask(text, tip, action)
    ctext:SetText(text)
    yes:SetScript("OnClick", function()
      confirm:Hide()
      action()
      RefreshProfiles()
    end)
    Tip(yes, L.yes, tip)
    confirm:Show()
  end
  pwin.confirm, pwin.yes, pwin.no = confirm, yes, no

  local rows = {}
  local function Row(i)
    if rows[i] then return rows[i] end
    local r = CreateFrame("Frame", nil, pwin)
    r:SetSize(PW - 2 * PAD, 24)
    r.name = Label(r, "")
    r.name:SetPoint("LEFT", 4, 0)
    r.name:SetWidth(150)
    if r.name.SetWordWrap then r.name:SetWordWrap(false) end
    r.info = Label(r, "", "GameFontHighlightSmall")
    r.info:SetPoint("LEFT", 160, 0)
    r.info:SetWidth(170)
    if r.info.SetWordWrap then r.info:SetWordWrap(false) end
    r.info:SetTextColor(0.7, 0.7, 0.7)
    r.del = Button(r, L.profDelete, 80)
    r.del:SetPoint("RIGHT", 0, 0)
    Tip(r.del, L.profDelete, L.tipProfDelete)
    r.copy = Button(r, L.profCopy, 80)
    r.copy:SetPoint("RIGHT", r.del, "LEFT", -6, 0)
    Tip(r.copy, L.profCopy, L.tipProfCopy)
    rows[i] = r
    return r
  end

  local reset = Button(pwin, L.btnProfReset, 160)
  Tip(reset, L.btnProfReset, L.tipProfReset)
  local undoBtn = Button(pwin, L.profUndo, 120)
  Tip(undoBtn, L.profUndo, L.tipProfUndo)
  reset:SetScript("OnClick", function()
    Ask(P.IsOwn() and L.profConfirmReset or L.profConfirmResetShared, L.tipProfReset, function()
      P.Reset()
      ns.Print(L.profReset)
    end)
  end)
  undoBtn:SetScript("OnClick", function() P.Undo(); RefreshProfiles() end)
  pwin.reset, pwin.undo = reset, undoBtn

  RefreshProfiles = function()
    if not pwin then return end
    uses:SetText(L.profUses:format("|cffffd100" .. (P.IsOwn() and L.profOwnName or L.profSharedName) .. "|r"))
    local list = {}
    if P.IsOwn() then list[1] = { key = P.SHARED, shared = true } end
    local myRealm = P.MyRealm()
    for _, o in ipairs(P.Others()) do list[#list + 1] = o end
    for i, o in ipairs(list) do
      local r = Row(i)
      r:ClearAllPoints()
      r:SetPoint("TOPLEFT", PAD, -96 + T0 - (i - 1) * 28)
      if o.shared then
        r.name:SetText("|cffffd100" .. L.profSharedName .. "|r")
        r.info:SetText("")
        r.del:Hide()
      else
        local shown = o.name .. ((o.realm and o.realm ~= myRealm) and ("-" .. o.realm) or "")
        r.name:SetText("|c" .. ClassHex(o.class) .. shown .. "|r")
        r.info:SetText(o.level and L.profInfo:format(o.level, SeenText(o.seen)) or SeenText(o.seen))
        r.del:Show()
        r.del:SetScript("OnClick", function()
          Ask(L.profConfirmDelete:format(shown), L.tipProfDelete, function() P.Delete(o.key) end)
        end)
      end
      local label = o.shared and L.profSharedName or o.name
      r.copy:SetScript("OnClick", function()
        Ask(L.profConfirmCopy:format(label), L.tipProfCopy, function() P.CopyFrom(o.key) end)
      end)
      r:Show()
    end
    for i = #list + 1, #rows do rows[i]:Hide() end
    none:SetShown(#list == 0)
    local y = -96 + T0 - math.max(1, #list) * 28 - 12
    reset:ClearAllPoints()
    reset:SetPoint("TOPLEFT", PAD, y)
    undoBtn:ClearAllPoints()
    undoBtn:SetPoint("LEFT", reset, "RIGHT", 8, 0)
    local canUndo = P.CanUndo()
    undoBtn:SetEnabled(canUndo)
    undoBtn:SetAlpha(canUndo and 1 or 0.5)
    pwin:SetHeight(-y + 22 + 16)
    local sh, ph = UIParent:GetHeight() or 0, pwin:GetHeight() or 0
    pwin:SetScale((sh > 0 and ph > sh * 0.9) and sh * 0.9 / ph or 1)
  end
  pwin:SetScript("OnShow", function() RefreshProfiles() end)
  pwin:SetScript("OnHide", function() confirm:Hide() end)
  RegisterPopup(pwin, "profiles")
end

function ns.ToggleProfiles(forceShow)
  if not pwin then BuildProfiles() end
  if forceShow or not pwin:IsShown() then
    EscListed(pwin, "FullHealthForeverProfiles")
    pwin:Show()
    pwin:Raise()
    RefreshProfiles()
  else
    pwin:Hide()
  end
end
function ns.ProfilesWindow() if not pwin then BuildProfiles() end return pwin end

-- another profile is in use: the windows show its values
function ns.OnProfileChanged()
  ns.RefreshOptions()
  if pwin and pwin:IsShown() then RefreshProfiles(); pwin:Raise() end
end

-- Esc: one window per press; a window over the settings closes first, the settings stay
if hooksecurefunc and CloseSpecialWindows then
  hooksecurefunc("CloseSpecialWindows", function()
    local now = GetTime()
    if popupClosedAt ~= now then
      for _, p in pairs(popups) do
        if p:IsShown() then p:Hide() end
      end
    end
    if popupClosedAt == now then
      if win and winHiddenAt == now and not win:IsShown() then win:Show() end
      return
    end
    for _, f in ipairs({ win, pwin }) do
      if f and f:IsShown() then f:Hide() end
    end
  end)
end

-- entry in the game's settings (Esc > Options > AddOns): one button that opens the window ------

function ns.InitOptions()
  if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
  local panel = CreateFrame("Frame")
  local t = Label(panel, L.addonName, "GameFontNormalLarge")
  t:SetPoint("TOPLEFT", 16, -16)
  panelButton = Button(panel, L.btnOpen, 160, 24)
  panelButton:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -12)
  panelButton:SetScript("OnClick", function()
    -- closing the game's panel from addon code is only safe out of combat
    if SettingsPanel and not InCombatLockdown() then pcall(HideUIPanel, SettingsPanel) end
    ns.ToggleOptions(true)
  end)
  Tip(panelButton, L.btnOpen, L.tipOpen)
  local category = Settings.RegisterCanvasLayoutCategory(panel, L.addonName)
  Settings.RegisterAddOnCategory(category)
  ns.settingsPanel, ns.settingsButton = panel, panelButton
end

-- "what's new" after an update: only for versions with news, only out of combat, once per
-- version; a switch in the settings turns it off -------------------------------------------------

-- version -> locale keys of its lines; the newest first
-- popup: shown on its own after an update (else only with /fhf news)
ns.NEWS = {
  ["0.1.4"] = { "news014a", "news014b", "news014c", popup = true },
}

local function VersionParts(v)
  local a, b, c = tostring(v or ""):match("^(%d+)%.(%d+)%.?(%d*)")
  return tonumber(a) or 0, tonumber(b) or 0, tonumber(c) or 0
end
local function NotNewer(v, than)
  local a1, b1, c1 = VersionParts(v)
  local a2, b2, c2 = VersionParts(than)
  if a1 ~= a2 then return a1 < a2 end
  if b1 ~= b2 then return b1 < b2 end
  return c1 <= c2
end
-- the news of this version, or else of the newest version before it
function ns.NewsVersion(version)
  if not ns.NEWS then return nil end
  if ns.NEWS[version] then return version end
  local best
  for v in pairs(ns.NEWS) do
    if NotNewer(v, version) and (not best or NotNewer(best, v)) then best = v end
  end
  return best
end
-- after an update from seen to version: the news to show, or nil when the player saw them already
-- (someone updating from 0.1.3 to 0.1.5 gets the news of 0.1.4)
function ns.NewsAfterUpdate(seen, version)
  local best
  for v, n in pairs(ns.NEWS or {}) do
    if n.popup and NotNewer(v, version) and not (seen and NotNewer(v, seen))
      and (not best or NotNewer(best, v)) then best = v end
  end
  return best
end
local NW = 420
local function BuildNews(version)
  nwin = CreateFrame("Frame", "FullHealthForeverNews", UIParent)
  nwin:SetPoint("CENTER", 0, 120)
  nwin:SetWidth(NW)
  nwin:SetFrameStrata("DIALOG")
  nwin:SetToplevel(true)
  nwin:SetMovable(true)
  nwin:EnableMouse(true)
  nwin:SetClampedToScreen(true)
  nwin:RegisterForDrag("LeftButton")
  nwin:SetScript("OnDragStart", nwin.StartMoving)
  nwin:SetScript("OnDragStop", nwin.StopMovingOrSizing)
  Tip(nwin, L.newsTitle:format(version), L.tipDragWindow)
  nwin:Hide()
  EscListed(nwin, "FullHealthForeverNews")
  Skin.Window(nwin, 0, { portrait = Skin.LOGO })
  local T0 = 44 + Skin.ContentTop(nwin)
  local title = Label(nwin, L.newsTitle:format(version), "GameFontNormalLarge")
  Skin.PlaceTitle(title, nwin, PAD)
  local close = CloseButton(nwin)
  Skin.PlaceClose(close, nwin)
  close:SetScript("OnClick", function() nwin:Hide() end)
  Tip(close, L.btnClose, L.tipClose)
  local y = -48 + T0
  nwin.lines = {}
  for _, key in ipairs(ns.NEWS[version] or {}) do
    local line = Label(nwin, "• " .. (L[key] or key), "GameFontHighlight")
    line:SetWidth(NW - 2 * PAD)
    line:SetJustifyH("LEFT")
    line:SetPoint("TOPLEFT", PAD, y)
    nwin.lines[#nwin.lines + 1] = line
    y = y - math.max(18, line:GetStringHeight() or 18) - 8
  end
  -- the same switch as at the bottom of the settings, with the same name (one idea, one name)
  local again = Check(nwin, L.optShowNews, function() return not (ns.DB() and ns.DB().showNews == false) end,
    function(v) if ns.DB() then ns.DB().showNews = v end end, L.tipShowNews)
  again:SetPoint("TOPLEFT", nwin, "TOPLEFT", PAD, y)
  nwin.again = again
  y = y - 32
  local open = Button(nwin, L.newsSettings, 160)
  open:SetPoint("TOPLEFT", PAD, y)
  open:SetScript("OnClick", function() nwin:Hide(); ns.ToggleOptions(true) end)
  Tip(open, L.newsSettings, L.tipNewsSettings)
  local ok = Button(nwin, L.newsOk, 100)
  ok:SetPoint("TOPRIGHT", nwin, "TOPRIGHT", -PAD, y)
  ok:SetScript("OnClick", function() nwin:Hide() end)
  Tip(ok, L.newsOk, L.tipNewsOk)
  nwin:SetHeight(-y + 40)
end

-- shows the news of this version now, or after the fight; true when there is something to show
-- on its own only news marked popup; /fhf news (force) the news of this version
function ns.ShowNews(version, force)
  version = force and ns.NewsVersion(version) or (ns.NEWS and ns.NEWS[version] and ns.NEWS[version].popup and version)
  if not version then return false end
  local db = ns.DB()
  if not force and db and db.showNews == false then return false end
  if InCombatLockdown() then
    local f = CreateFrame("Frame")
    f:RegisterEvent("PLAYER_REGEN_ENABLED")
    f:SetScript("OnEvent", function(self) self:UnregisterAllEvents(); pcall(ns.ShowNews, version, force) end)
    return true
  end
  -- built once per version and language
  local acct = ns.Acct and ns.Acct()
  local key = version .. (acct and acct.language or "")
  if not nwin or nwin.key ~= key then
    if nwin then nwin:Hide() end
    BuildNews(version)
    nwin.key = key
  end
  -- waiting news count as seen only once the window really shows (not while it waits for a fight)
  if not force and acct and acct.newsPending == version then acct.newsPending = nil end
  if nwin.again then nwin.again.Refresh() end
  nwin:Show()
  nwin:Raise()
  return true
end
function ns.NewsWindow() return nwin end

-- for the tests
function ns.OptionsWidgets() return widgets end
function ns.OptionsWindow() if not win then Build() end return win end
