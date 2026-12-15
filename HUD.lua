-- Full Health Forever - what is on the screen: the icon row (grey, ready, lit), the health bar
-- (health, heals in flight, shields, the shadow of a moment ago) with its text, the aggro icon,
-- the unlocked frame. The look is the series' (Full Mana Forever's mana bar and icons).

local _, ns = ...
local L = ns.L
local E = ns.Engine
local H = {}
ns.HUD = H

local FLAT = "Interface\\Buttons\\WHITE8X8"
local GLOW_TEX = "Interface\\Buttons\\UI-ActionButton-Border"
local THREAT_TEX = "Interface\\Icons\\Ability_Warrior_Challange"

-- bar colours: light on top, darker below (as the mana bar's colours); the first is the default
H.COLORS = {
  { key = "green",  top = { 0.36, 0.88, 0.36 }, bottom = { 0.08, 0.50, 0.14 } },
  { key = "light",  top = { 0.62, 0.95, 0.45 }, bottom = { 0.25, 0.62, 0.15 } },
  { key = "gold",   top = { 1.00, 0.85, 0.30 }, bottom = { 0.70, 0.45, 0.05 } },
  { key = "purple", top = { 0.72, 0.52, 1.00 }, bottom = { 0.38, 0.18, 0.78 } },
}
H.COLOR = H.COLORS[1]
local function BarColor(db)
  for _, c in ipairs(H.COLORS) do
    if db and c.key == db.barColor then return c end
  end
  return H.COLORS[1]
end

-- outlined text. The game's own outlined font objects keep the whole font family (Latin,
-- Cyrillic, Korean, Chinese); a font file set by hand would keep only that one file, so text
-- with letters (lettersToo) is never switched to a single file. Size comes from frame scale.
local OUTLINED = {
  GameFontHighlightSmall = "SystemFont_Shadow_Small_Outline",
  GameFontNormalSmall = "SystemFont_Shadow_Small_Outline",
}
local function OutlineFont(fs, template, lettersToo)
  fs:SetFontObject(_G[template] or template)
  local obj = _G[OUTLINED[template] or ""] or _G[template .. "Outline"]
  if obj then fs:SetFontObject(obj) return end
  if lettersToo then return end
  pcall(function()
    local file, cur = fs:GetFont()
    if file then fs:SetFont(file, cur, "OUTLINE") end
  end)
end
H.OutlineFont = OutlineFont

-- 1 px frame around a region, drawn just outside it
local function Border(owner, region, layer, r, g, b, a, out)
  out = out or 1
  local t = {}
  local function edge(p1, p2, x1, y1, x2, y2, w, h)
    local e = owner:CreateTexture(nil, layer, nil, 7)
    e:SetColorTexture(r, g, b, a)
    e:SetPoint(p1, region, p1, x1, y1)
    e:SetPoint(p2, region, p2, x2, y2)
    if w then e:SetWidth(w) else e:SetHeight(h) end
    t[#t + 1] = e
  end
  edge("TOPLEFT", "TOPRIGHT", -out, out, out, out, nil, 1)
  edge("BOTTOMLEFT", "BOTTOMRIGHT", -out, -out, out, -out, nil, 1)
  edge("TOPLEFT", "BOTTOMLEFT", -out, out, -out, -out, 1, nil)
  edge("TOPRIGHT", "BOTTOMRIGHT", out, out, out, -out, 1, nil)
  return t
end

local function StatusBar(parent, r, g, b, a)
  local s = CreateFrame("StatusBar", nil, parent)
  s:SetStatusBarTexture(FLAT)
  s:SetStatusBarColor(r, g, b, a or 1)
  s:SetMinMaxValues(0, 1)
  s:SetValue(0)
  return s
end

local function Tip(frame, title, text)
  if frame.SetMotionScriptsWhileDisabled then frame:SetMotionScriptsWhileDisabled(true) end
  frame:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(title, 1, 1, 1)
    GameTooltip:AddLine(text, 0.82, 0.82, 0.82, true)
    GameTooltip:Show()
  end)
  frame:SetScript("OnLeave", function() GameTooltip:Hide() end)
end
H.Tip = Tip

-- a slow, calm pulse (as the series' ready glow)
local function Pulse(tex)
  local ok, ag = pcall(tex.CreateAnimationGroup, tex)
  if not (ok and ag) then return end
  ag:SetLooping("BOUNCE")
  local a = ag:CreateAnimation("Alpha")
  if not a then return end
  a:SetFromAlpha(1)
  a:SetToAlpha(0.6)
  a:SetDuration(0.9)
  ag:Play()
end

local function PaintBar(db)
  local c = BarColor(db)
  if H.painted == c then return end
  H.painted = c
  local tex = H.health:GetStatusBarTexture()
  local ok = tex and pcall(function()
    tex:SetGradient("VERTICAL", CreateColor(c.bottom[1], c.bottom[2], c.bottom[3], 1),
      CreateColor(c.top[1], c.top[2], c.top[3], 1))
  end)
  if not ok then H.health:SetStatusBarColor(c.top[1], c.top[2], c.top[3], 1) end
end

function H.Build()
  if H.frame then return H.frame end
  local f = CreateFrame("Frame", "FullHealthForeverFrame", UIParent)
  f:SetMovable(true)
  f:SetClampedToScreen(true)
  f:SetFrameStrata("MEDIUM")
  if f.SetDontSavePosition then f:SetDontSavePosition(true) end
  H.frame = f

  -- the bar: the empty part is clearly lighter than the world behind it, so its end is always
  -- visible; a dark outline and shadow around it, a glass highlight over the top half
  local bar = CreateFrame("Frame", nil, f)
  H.bar = bar
  bar.bg = bar:CreateTexture(nil, "BACKGROUND")
  bar.bg:SetAllPoints()
  bar.bg:SetColorTexture(0.26, 0.28, 0.34, 0.92)
  bar.drop = bar:CreateTexture(nil, "BACKGROUND", nil, -7)
  bar.drop:SetPoint("TOPLEFT", -3, 3)
  bar.drop:SetPoint("BOTTOMRIGHT", 3, -3)
  bar.drop:SetColorTexture(0, 0, 0, 0.45)
  -- the shadow: where the health was a moment ago, dark red behind the fill
  H.shadow = StatusBar(bar, 0.62, 0.14, 0.12, 0.95)
  H.shadow:SetAllPoints()
  H.health = StatusBar(bar, 0.36, 0.88, 0.36)
  H.health:SetAllPoints()
  H.health:SetFrameLevel(H.shadow:GetFrameLevel() + 1)
  -- heals in flight (light blue-green) and shields (white) right after the health
  local clip = CreateFrame("Frame", nil, bar)
  clip:SetAllPoints()
  if clip.SetClipsChildren then clip:SetClipsChildren(true) end
  clip:SetFrameLevel(H.health:GetFrameLevel() + 1)
  H.incoming = StatusBar(clip, 0.55, 1, 0.95, 0.6)
  H.absorb = StatusBar(clip, 1, 1, 1, 0.5)
  local top = CreateFrame("Frame", nil, bar)
  top:SetAllPoints()
  top:SetFrameLevel(clip:GetFrameLevel() + 2)
  bar.top = top
  bar.gloss = top:CreateTexture(nil, "ARTWORK")
  bar.gloss:SetColorTexture(1, 1, 1, 0.10)
  bar.gloss:SetPoint("TOPLEFT")
  bar.gloss:SetPoint("TOPRIGHT")
  bar.border = Border(top, bar, "OVERLAY", 0, 0, 0, 1, 1)
  -- marks of the health lines (as the mana bar's marks): thick where the icons light up now,
  -- thin at the other line of your role
  bar.marks = {}
  for i = 1, 2 do
    local m = { back = top:CreateTexture(nil, "OVERLAY", nil, 2), front = top:CreateTexture(nil, "OVERLAY", nil, 3) }
    m.front:SetColorTexture(0.95, 0.95, 0.88, 1)
    m.back:SetColorTexture(0, 0, 0, 0.85)
    m.back:SetPoint("TOPLEFT", m.front, "TOPLEFT", -1, 1)
    m.back:SetPoint("BOTTOMRIGHT", m.front, "BOTTOMRIGHT", 1, -1)
    m.back:Hide(); m.front:Hide()
    bar.marks[i] = m
  end
  -- the text outside the bar, on the side away from the icons; its size by frame scale
  H.textBox = CreateFrame("Frame", nil, f)
  H.textBox:SetSize(120, 14)
  H.text = H.textBox:CreateFontString(nil, "OVERLAY")
  OutlineFont(H.text, "GameFontHighlightSmall")

  -- aggro warning left of the bar
  H.threat = CreateFrame("Frame", nil, f)
  H.threat.icon = H.threat:CreateTexture(nil, "ARTWORK")
  H.threat.icon:SetAllPoints()
  H.threat.icon:SetTexture(THREAT_TEX)
  H.threat.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  H.threat.label = H.threat:CreateFontString(nil, "OVERLAY")
  OutlineFont(H.threat.label, "GameFontHighlightSmall", true)
  H.threat.label:SetPoint("TOP", H.threat, "BOTTOM", 0, -1)
  H.threat:Hide()

  -- the icon row and its danger frames
  H.row = CreateFrame("Frame", nil, f)
  H.dangerA = CreateFrame("Frame", nil, H.row)
  H.dangerA:SetAllPoints(H.row)
  H.dangerB = CreateFrame("Frame", nil, H.dangerA)
  H.dangerB:SetAllPoints(H.row)
  local holdTop = CreateFrame("Frame", nil, H.row)
  holdTop:SetAllPoints(H.row)
  holdTop:SetFrameLevel(H.dangerB:GetFrameLevel() + 8)
  H.hold = holdTop:CreateFontString(nil, "OVERLAY")
  OutlineFont(H.hold, "GameFontNormal", true)
  H.hold:SetTextColor(1, 1, 1)
  H.hold:SetPoint("CENTER", H.row, "CENTER")
  H.hold:SetText(L.holdLabel)
  H.hold:Hide()
  H.slots = {}

  -- unlocked (as in the series): a faint fill with an edge in the addon's colour, the name above,
  -- and above it two buttons: lock, settings. The frame itself is dragged.
  local a = ns.Skin and ns.Skin.ACCENT or { 0.88, 0.2, 0.24 }
  H.unlockBg = f:CreateTexture(nil, "BACKGROUND")
  H.unlockBg:SetPoint("TOPLEFT", -4, 4)
  H.unlockBg:SetPoint("BOTTOMRIGHT", 4, -4)
  H.unlockBg:SetColorTexture(a[1], a[2], a[3], 0.12)
  H.unlockEdge = CreateFrame("Frame", nil, f)
  H.unlockEdge:SetAllPoints(H.unlockBg)
  if ns.Skin then ns.Skin.Edge(H.unlockEdge, a, 0.9, "BACKGROUND") end
  H.label = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  H.label:SetText(L.addonName)
  local function FrameButton(text, tipTitle, tipText, onClick)
    local b = CreateFrame("Button", nil, f)
    b:SetHeight(22)
    if ns.Skin then ns.Skin.RedButton(b) end
    b:SetNormalFontObject("GameFontNormalSmall")
    b:SetHighlightFontObject("GameFontHighlightSmall")
    b:SetText(text)
    local fs = b:GetFontString()
    b:SetWidth(math.max(60, math.ceil((fs and fs:GetStringWidth() or 0) + 16)))
    b:SetScript("OnClick", onClick)
    Tip(b, tipTitle, tipText)
    return b
  end
  H.lockBtn = FrameButton(L.btnLock, L.btnLock, L.tipBtnLock, function()
    if ns.SetLocked then ns.SetLocked(true) end
  end)
  H.lockBtn:SetPoint("BOTTOMRIGHT", H.label, "TOP", -2, 4)
  H.cfgBtn = FrameButton(L.btnSettings, L.btnSettings, L.tipBtnSettings, function()
    if ns.ToggleOptions then ns.ToggleOptions(true) end
  end)
  H.cfgBtn:SetPoint("BOTTOMLEFT", H.label, "TOP", 2, 4)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function(self) self:StartMoving() end)
  f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    if ns.SavePosition then ns.SavePosition() end
  end)
  Tip(f, L.addonName, L.dragTip)
  H.SetUnlocked(false)
  return f
end

-- the frame of an icon (as the series): a shadow under it, soft light from the top, the frame
-- of the game's action buttons, the count. Each layer has its own, so a hidden layer shows
-- nothing at all
local function Decor(s, parent)
  local drop = parent:CreateTexture(nil, "BACKGROUND", nil, -7)
  drop:SetPoint("TOPLEFT", s, "TOPLEFT", -3, 3)
  drop:SetPoint("BOTTOMRIGHT", s, "BOTTOMRIGHT", 3, -3)
  drop:SetColorTexture(0, 0, 0, 0.45)
  local over = CreateFrame("Frame", nil, parent)
  over:SetAllPoints(s)
  over:SetFrameLevel(parent:GetFrameLevel() + 2)
  local shine = over:CreateTexture(nil, "ARTWORK", nil, 2)
  shine:SetPoint("TOPLEFT")
  shine:SetPoint("TOPRIGHT")
  shine:SetColorTexture(1, 1, 1, 1)
  if not pcall(shine.SetGradient, shine, "VERTICAL", CreateColor(1, 1, 1, 0), CreateColor(1, 1, 1, 0.14)) then
    shine:Hide() -- no hard line without a gradient
  end
  s.shines[#s.shines + 1] = shine
  local border = over:CreateTexture(nil, "OVERLAY", nil, 1)
  if ns.Skin and ns.Skin.Atlas(border, "UI-HUD-ActionBar-IconFrame") then
    border:SetPoint("TOPLEFT", s, "TOPLEFT", -1, 1)
    border:SetPoint("BOTTOMRIGHT", s, "BOTTOMRIGHT", 2, -2)
  else
    border:Hide()
    Border(over, s, "OVERLAY", 0, 0, 0, 1, 1)
    Border(over, s, "OVERLAY", 1, 1, 1, 0.12, 0)
  end
  if not s.border then s.border = border end
  local count = over:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
  OutlineFont(count, "NumberFontNormal")
  count:SetPoint("BOTTOMRIGHT", s, "BOTTOMRIGHT", -2, 2)
  s.counts[#s.counts + 1] = count
end

-- a slot: base (grey: not ready, or an empty group while unlocked), calm (ready, no danger),
-- bright (inside the danger frames, with a glow). As the series, by default an icon shows only
-- when it lights up; "Show ready icons dimmed" shows the others too
local function Slot(i)
  local s = H.slots[i]
  if s then return s end
  s = CreateFrame("Frame", nil, H.row)
  s.shines, s.counts = {}, {}
  s.baseFrame = CreateFrame("Frame", nil, s)
  s.baseFrame:SetAllPoints(s)
  s.base = s.baseFrame:CreateTexture(nil, "ARTWORK")
  s.base:SetAllPoints(s)
  if s.base.SetDesaturated then s.base:SetDesaturated(true) end
  s.base:SetAlpha(0.35)
  Decor(s, s.baseFrame)
  s.calmReady = CreateFrame("Frame", nil, s)
  s.calmReady:SetAllPoints(s)
  s.calmGame = CreateFrame("Frame", nil, s.calmReady)
  s.calmGame:SetAllPoints(s)
  s.calm = s.calmGame:CreateTexture(nil, "ARTWORK")
  s.calm:SetAllPoints(s)
  s.calm:SetAlpha(0.6)
  Decor(s, s.calmGame)
  s.brightReady = CreateFrame("Frame", nil, H.dangerB)
  s.brightReady:SetAllPoints(s)
  s.brightGame = CreateFrame("Frame", nil, s.brightReady)
  s.brightGame:SetAllPoints(s)
  s.bright = s.brightGame:CreateTexture(nil, "ARTWORK")
  s.bright:SetAllPoints(s)
  -- the ready glow, red for danger, with the series' calm pulse
  s.glow = s.brightGame:CreateTexture(nil, "OVERLAY")
  s.glow:SetTexture(GLOW_TEX)
  if s.glow.SetBlendMode then s.glow:SetBlendMode("ADD") end
  s.glow:SetVertexColor(1, 0.25, 0.2)
  s.glow:SetPoint("CENTER", s, "CENTER")
  Pulse(s.glow)
  Decor(s, s.brightGame)
  -- nearly ready (the last seconds of its cooldown, as the series): in danger the icon already
  -- shows, grey and counting down like the action bar
  s.soonReady = CreateFrame("Frame", nil, H.dangerB)
  s.soonReady:SetAllPoints(s)
  s.soon = s.soonReady:CreateTexture(nil, "ARTWORK")
  s.soon:SetAllPoints(s)
  if s.soon.SetDesaturated then s.soon:SetDesaturated(true) end
  s.soon:SetVertexColor(0.75, 0.75, 0.75)
  local okC, cd = pcall(CreateFrame, "Cooldown", nil, s.soonReady, "CooldownFrameTemplate")
  if okC and cd then
    cd:SetAllPoints(s)
    if cd.SetHideCountdownNumbers then cd:SetHideCountdownNumbers(false) end
    if cd.SetDrawEdge then cd:SetDrawEdge(false) end
    s.cd = cd
  end
  Decor(s, s.soonReady)
  s.soonReady:SetAlpha(0)
  s.count = s.counts[1]
  H.slots[i] = s
  return s
end

local function SetCount(s, text)
  for _, c in ipairs(s.counts) do c:SetText(text) end
end

local PLACEHOLDER = {
  stone = "Interface\\Icons\\INV_Stone_04",
  potion = "Interface\\Icons\\INV_Potion_51",
  bandage = "Interface\\Icons\\INV_Misc_Bandage_15",
  defensive = "Interface\\Icons\\Spell_Holy_PowerWordShield",
}

local function Icon(entry)
  if entry.kind == "placeholder" then return PLACEHOLDER[entry.group] end
  if entry.kind == "item" then
    return E.Call(C_Item and C_Item.GetItemIconByID or GetItemIcon, entry.id) or "Interface\\Icons\\INV_Misc_QuestionMark"
  end
  return E.Call(C_Spell and C_Spell.GetSpellTexture, entry.id) or "Interface\\Icons\\INV_Misc_QuestionMark"
end

-- the auto bar length: room for every icon that can appear (at least 3), as the mana bar
function H.Span(db, slots)
  local size, gap = db.iconSize, db.iconGap
  return slots > 0 and size * slots + gap * (slots - 1) or 0
end
function H.BarLength(db, slots)
  if db.barLength and db.barLength > 0 then return db.barLength end
  return H.Span(db, math.max(slots or 0, 3))
end

-- places everything; entries: { kind = "item" | "spell" | "placeholder", id, name, group };
-- slots: icons that can appear (for the auto bar length)
function H.Layout(db, entries, slots)
  H.Build()
  local size, gap = db.iconSize, db.iconGap
  local len, thick = H.BarLength(db, slots), db.barThickness
  local n = #entries
  local rowW = math.max(0, n * size + (n - 1) * gap)
  local above = db.barPosition == "above"
  local f, bar = H.frame, H.bar

  -- icons
  H.row:SetSize(math.max(rowW, 1), size)
  H.row:ClearAllPoints()
  for i, entry in ipairs(entries) do
    local s = Slot(i)
    s.entry = entry
    s:SetSize(size, size)
    s:ClearAllPoints()
    s:SetPoint("TOPLEFT", H.row, "TOPLEFT", (i - 1) * (size + gap), 0)
    local tex = Icon(entry)
    for _, t in ipairs({ s.base, s.calm, s.bright, s.soon }) do
      t:SetTexture(tex)
      t:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
    s.glow:SetSize(size * 1.9, size * 1.9)
    for _, sh in ipairs(s.shines) do sh:SetHeight(size * 0.6) end
    s:Show()
    s.brightReady:Show()
    s.soonReady:Show()
  end
  for i = n + 1, #H.slots do
    H.slots[i].entry = nil
    H.slots[i]:Hide()
    H.slots[i].brightReady:Hide()
    H.slots[i].soonReady:Hide()
  end
  H.entries = entries

  -- bar under (or over) the icons; the text outside it, on the side away from the icons
  bar:SetSize(len, thick)
  H.barLen, H.barThick = len, thick
  bar:ClearAllPoints()
  H.textBox:ClearAllPoints()
  H.text:ClearAllPoints()
  H.label:ClearAllPoints()
  -- the row keeps its height when no icon is there: the bar never jumps when icons come or go
  local iconsH = size
  if above then
    bar:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
    H.row:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, -6)
    H.textBox:SetPoint("BOTTOM", bar, "TOP", 0, 3)
    H.text:SetPoint("BOTTOM", H.textBox, "BOTTOM", 0, 0)
    H.label:SetPoint("BOTTOM", H.textBox, "TOP", 0, 6)
  else
    H.row:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
    bar:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -(iconsH > 0 and iconsH + 6 or 0))
    H.textBox:SetPoint("TOP", bar, "BOTTOM", 0, -3)
    H.text:SetPoint("TOP", H.textBox, "TOP", 0, 0)
    H.label:SetPoint("BOTTOM", f, "TOP", 0, 8)
  end
  H.textBox:SetScale(db.textScale or 1)
  for _, s in ipairs({ H.incoming, H.absorb }) do s:SetSize(len, thick) end
  H.incoming:ClearAllPoints()
  H.incoming:SetPoint("TOPLEFT", H.health:GetStatusBarTexture(), "TOPRIGHT")
  H.absorb:ClearAllPoints()
  H.absorb:SetPoint("TOPLEFT", H.incoming:GetStatusBarTexture(), "TOPRIGHT")
  bar.gloss:SetHeight(math.max(1, thick * 0.45))
  local edged = db.barBorder ~= false
  bar.drop:SetShown(edged)
  for _, e in ipairs(bar.border) do e:SetShown(edged) end
  PaintBar(db)
  H.threat:SetSize(thick + 4, thick + 4)
  H.threat:ClearAllPoints()
  H.threat:SetPoint("RIGHT", bar, "LEFT", -4, 0)

  f:SetSize(math.max(len, rowW, 1), thick + (iconsH > 0 and iconsH + 6 or 0))
  f:SetScale(db.scale or 1)
  -- above unit frames of other addons on request
  local strata = db.onTop and "HIGH" or "MEDIUM"
  f:SetFrameStrata(strata)
end

-- ring of old health values (secret): drawn as the shadow
local ring, ringPos, ringMax = {}, 1, 20

local function Fmt(fs, fmt, ...)
  local ok, s = pcall(string.format, fmt, ...)
  if not ok or not pcall(fs.SetText, fs, s) then pcall(fs.SetText, fs, "") end
end

-- the game eases the fill to the new value where it can
local function SetEased(sb, v)
  local ease = Enum and Enum.StatusBarInterpolation and Enum.StatusBarInterpolation.ExponentialEaseOut
  if not (ease and pcall(sb.SetValue, sb, v, ease)) then pcall(sb.SetValue, sb, v) end
end

-- per tick: bar values, danger, readiness. st = { line, inCombat, now, hold, mobOnMe, tankLost,
-- inGroup, role, unlocked }
function H.Update(db, st)
  local p = "player"
  local max = E.Call(UnitHealthMax, p)
  if type(max) ~= "number" or E.IsSecret(max) or max <= 0 then max = 1 end
  local hp = E.Call(UnitHealth, p)
  for _, s in ipairs({ H.health, H.shadow, H.incoming, H.absorb }) do pcall(s.SetMinMaxValues, s, 0, max) end
  if type(hp) ~= "nil" then SetEased(H.health, hp) end
  -- shadow: the value of shadowSec seconds ago (ticks of 0.1 s); 0 = off
  local sec = db.shadowSec or 0
  local want = math.max(1, math.floor(sec * 10 + 0.5))
  if want ~= ringMax then ring, ringPos, ringMax = {}, 1, want end
  local old = ring[ringPos]
  ring[ringPos] = hp
  ringPos = ringPos % ringMax + 1
  if sec > 0 and type(old) ~= "nil" then
    pcall(H.shadow.SetValue, H.shadow, old)
    H.shadow:Show()
  else
    H.shadow:Hide()
  end
  -- no answer: nothing on the way (an old value never stays on the bar)
  local inc = E.Call(UnitGetIncomingHeals, p)
  if type(inc) == "nil" or not pcall(H.incoming.SetValue, H.incoming, inc) then H.incoming:SetValue(0) end
  local abs = E.Call(UnitGetTotalAbsorbs, p)
  if type(abs) == "nil" or not pcall(H.absorb.SetValue, H.absorb, abs) then H.absorb:SetValue(0) end
  local s100 = CurveConstants and CurveConstants.ScaleTo100
  -- as the mana numbers: "2932 / 3731", "79%", "79%   2932 / 3731"
  if db.healthText == "percent" and s100 then
    Fmt(H.text, "%.0f%%", E.Call(UnitHealthPercent, p, false, s100))
  elseif db.healthText == "value" then
    Fmt(H.text, "%d / %d", hp, max)
  elseif db.healthText == "both" and s100 then
    Fmt(H.text, "%.0f%%   %d / %d", E.Call(UnitHealthPercent, p, false, s100), hp, max)
  else
    H.text:SetText("")
  end

  H.UpdateMarks(db, st)
  H.UpdateFade(db, st, max)

  -- unlocked out of combat: everything that is switched on shows lit (a fight locks the frame)
  local preview = st.unlocked and not st.inCombat

  -- aggro: someone else's mob on me (party / raid, not tank), or a tank whose target is loose
  local showThreat = false
  if db.threatIcon and (st.inCombat or preview) then
    if st.role == "tank" then
      showThreat = preview or st.tankLost
      H.threat.label:SetText(L.lostLabel)
    else
      showThreat = preview or (st.inGroup and st.mobOnMe)
      H.threat.label:SetText(L.aggroLabel)
    end
  end
  H.threat:SetShown(showThreat and true or false)

  -- danger
  local okDanger = E.ApplyDanger(H.dangerA, H.dangerB, st.line)
  H.dangerOk = okDanger
  if preview then
    H.dangerA:SetAlpha(1)
    H.dangerB:SetAlpha(1)
  end
  H.dangerA:SetShown(not st.hold or preview)
  H.hold:SetShown((st.hold and not preview) and true or false)

  for _, s in ipairs(H.slots) do
    local e = s.entry
    if e then
      local ready
      if e.kind == "placeholder" then
        -- unlocked, nothing of this group there: grey, lit only in the preview
        ready = false
        SetCount(s, "")
      elseif e.kind == "item" then
        ready = E.ItemReady(e.id, st.now)
        if ready and e.group == "bandage" then
          ready = not st.mobOnMe and not (st.bandagedUntil and st.bandagedUntil > st.now)
        end
        local n = E.Count(e.id)
        SetCount(s, n > 1 and tostring(n) or "")
        s.calmGame:SetAlpha(1)
        s.brightGame:SetAlpha(1)
      else
        ready = E.SpellReady(e.name, e.id, st.now)
        SetCount(s, "")
        if st.inCombat then
          E.ApplySpellCooldown(s.brightGame, e.id)
          E.ApplySpellCooldown(s.calmGame, e.id)
        else
          s.brightGame:SetAlpha(1)
          s.calmGame:SetAlpha(1)
        end
      end
      s.ready = ready
      -- nearly ready: its own cooldown ends within cdShow seconds
      local soonS, soonD
      local x = db.cdShow or 0
      if not ready and x > 0 and e.kind ~= "placeholder" then
        if e.kind == "item" then
          soonS, soonD = E.ItemCooldownRunning(e.id, st.now)
          if e.group == "bandage" then
            local bu = st.bandagedUntil
            if bu and bu > st.now and (not soonS or bu > soonS + soonD) then
              soonS, soonD = bu - ns.BANDAGE_LOCK, ns.BANDAGE_LOCK
            end
            if st.mobOnMe then soonS = nil end
          end
        else
          soonS, soonD = E.SpellCooldownRunning(e.name, st.now)
        end
        if soonS and soonS + soonD - st.now > x then soonS = nil end
      end
      local soon = soonS ~= nil and (st.inCombat or e.group == "bandage")
      -- out of combat only a bandage may light up: after a fight you eat, a potion, a
      -- healthstone or a defensive would be wasted
      local mayLight = ready and (st.inCombat or e.group == "bandage")
      -- grey only with "dimmed" on (not ready yet) or on the unlocked frame
      s.baseFrame:SetShown((db.calmIcons or st.unlocked) and true or false)
      if soon and not preview then
        if s.cd and (s.cdStart ~= soonS or s.cdDur ~= soonD) then
          s.cdStart, s.cdDur = soonS, soonD
          pcall(s.cd.SetCooldown, s.cd, soonS, soonD)
        end
        s.soonReady:SetAlpha(1)
      else
        s.soonReady:SetAlpha(0)
      end
      if preview then
        s.brightGame:SetAlpha(1)
        s.brightReady:SetAlpha(1)
        s.calmReady:SetAlpha(0)
      else
        s.brightReady:SetAlpha(mayLight and 1 or 0)
        s.calmReady:SetAlpha((ready and db.calmIcons) and 1 or 0)
      end
    end
  end
end

-- one mark at a share of the bar (0..1); it is only moved when its place changes
local function PlaceMark(m, at, long)
  local len, thick = H.barLen or 0, H.barThick or 0
  if m.at ~= at or m.len ~= len or m.thick ~= thick or m.long ~= long then
    m.at, m.len, m.thick, m.long = at, len, thick, long
    m.front:ClearAllPoints()
    m.front:SetSize(long and 3 or 2, thick)
    m.front:SetPoint("CENTER", H.bar, "LEFT", len * at, 0)
    m.front:SetAlpha(long and 1 or 0.65)
  end
  m.front:Show(); m.back:Show()
end
local function HideMark(m) m.front:Hide(); m.back:Hide() end

-- the lines of the role: the one in use now first; marks "all" adds the other one
function H.UpdateMarks(db, st)
  local marks = H.bar.marks
  local used = 0
  if db.barMarks ~= "none" and st.line then
    used = 1
    PlaceMark(marks[1], st.line, true)
    if db.barMarks ~= "main" and st.role ~= "tank" then
      local other = st.mobOnMe and db.thrNoAggro or db.thrAggro
      if other ~= st.line then
        used = 2
        PlaceMark(marks[2], other, false)
      end
    end
  end
  for i = used + 1, #marks do HideMark(marks[i]) end
end

-- the bar and its text can fade (as the mana bar): to fadeAlpha, and with fadeFull only while
-- the health is full, so they come back as soon as health is lost. "Full" is decided by the
-- game (a step curve, like the icons). Fully shown in combat (unless "also in combat"), while
-- the frame is unlocked; back at once, fading out smoothly some time after the last reason
local FADE_TIME, FADE_WAIT = 1.5, 2.5
local holdAt, quietFrom = -math.huge, nil
-- health changed: the fade waits again (the value is never read)
function H.HealthChanged(now, db)
  if quietFrom and now >= quietFrom and db and db.fadeFull ~= false then holdAt = now end
end
local function SetFade(a)
  for _, r in ipairs({ H.bar, H.textBox }) do r:SetAlpha(a) end
end
function H.UpdateFade(db, st, max)
  local now = st.now or 0
  if not quietFrom then quietFrom = now + 2 end
  local a = tonumber(db.fadeAlpha) or 1
  if a < 0 then a = 0 end
  local combatOff = st.inCombat and not (db.fadeCombat and db.fadeFull ~= false)
  local off = a >= 1 or st.unlocked or combatOff or false
  if off then holdAt = now end
  local p = (now - holdAt - FADE_WAIT) / FADE_TIME
  if p > 1 then p = 1 elseif p < 0 then p = 0 end
  local v = math.floor((1 - (1 - a) * (1 - (1 - p) * (1 - p))) * 50 + 0.5) / 50
  if v < a then v = a end
  if off or db.fadeFull == false or v >= 1 then return SetFade(v) end
  local curve = E.FadeCurve(max, v)
  local col = curve and E.Call(UnitHealthPercent, "player", false, curve)
  if not E.ApplyColor(H.bar, col, 1) then return SetFade(1) end
  E.ApplyColor(H.textBox, col, 1)
end

-- fail closed: something went wrong, nothing may light up
function H.Dark()
  if not H.frame then return end
  H.dangerA:SetAlpha(0)
  for _, s in ipairs(H.slots) do s.brightReady:SetAlpha(0); s.soonReady:SetAlpha(0) end
end

function H.SetUnlocked(on)
  H.Build()
  on = on and true or false
  H.frame:EnableMouse(on)
  for _, r in ipairs({ H.unlockBg, H.unlockEdge, H.label, H.lockBtn, H.cfgBtn }) do r:SetShown(on) end
end

-- texts made once, in the language picked now
function H.OnLanguageChanged()
  if not H.frame then return end
  H.label:SetText(L.addonName)
  H.hold:SetText(L.holdLabel)
  for _, b in ipairs({ { H.lockBtn, L.btnLock, L.tipBtnLock }, { H.cfgBtn, L.btnSettings, L.tipBtnSettings } }) do
    b[1]:SetText(b[2])
    local fs = b[1]:GetFontString()
    b[1]:SetWidth(math.max(60, math.ceil((fs and fs:GetStringWidth() or 0) + 16)))
    Tip(b[1], b[2], b[3])
  end
  Tip(H.frame, L.addonName, L.dragTip)
end

-- a fresh shadow after the frame was hidden (old values would draw a false gap)
function H.ResetShadow() ring, ringPos = {}, 1 end
