local M, test, eq, ok = T.M, T.test, T.eq, T.ok

local function setup()
  M.reset()
  M.S.items[858] = { count = 2, spell = 440 }
  local ns = M.login()
  return ns
end

-- every frame that reacts to a click (OnClick, or a drag handle) needs a tooltip (owner rule)
test("every clickable control in the settings, the game's panel and the drag handle has a tooltip", function()
  local ns = setup()
  ns.ToggleOptions(true)
  local clickable, missing = 0, {}
  for _, o in ipairs(M.all) do
    if o.scripts.OnClick or o.scripts.OnDragStart then
      clickable = clickable + 1
      if not o.scripts.OnEnter then missing[#missing + 1] = tostring(o.kind) .. ":" .. tostring(o.text) end
    end
  end
  ok(clickable > 30, "found the controls (" .. clickable .. ")")
  eq(#missing, 0, "without tooltip: " .. table.concat(missing, ", "))
  ok(M.category and M.category.name == "Full Health Forever", "entry in the game's settings")
end)

test("the window changes the profile: check, stepper, dropdown, reset asks first", function()
  local ns = setup()
  local win = ns.OptionsWindow()
  ns.ToggleOptions(true)
  eq(win:IsShown(), true)
  eq(ns.HUD.frame:IsShown(), true, "the frame shows while the settings are open")
  local function find(pred) for _, o in ipairs(M.all) do if pred(o) then return o end end end
  -- the "Bandage" checkbox
  local cb = find(function(o) return o.kind == "CheckButton" and o.label and o.label.text == "Bandage" end)
  ok(cb, "bandage checkbox")
  cb:SetChecked(false)
  cb.scripts.OnClick(cb)
  eq(ns.DB().groups.bandage, false, "switched off")
  -- the + of the first line stepper (mob on you)
  local label = find(function(o) return o.kind == "FontString" and o.text == "Line, mob on you:" end)
  ok(label, "stepper label")
  local plus
  for _, o in ipairs(M.all) do
    if o.kind == "Button" and o.text == "+" and o.points and o.points[1] and o.points[1][2] == label then plus = o end
  end
  ok(plus, "plus button")
  plus.scripts.OnClick(plus)
  eq(ns.DB().thrAggro, 0.4, "35 % + 5 %")
  -- the role dropdown
  for _, w in ipairs(ns.OptionsWidgets()) do
    if w.Select and w.rows and #w.rows == 4 and w.rows[2].text == "Tank" then w.Select("tank") end
  end
  eq(ns.DB().role, "tank", "role picked")
  eq(ns.state.role, "tank", "applied at once")
  -- reset size asks first: "No" changes nothing, "Yes" resets
  ns.DB().iconSize = 80
  win.resetSize.scripts.OnClick(win.resetSize)
  eq(win.ask:IsShown(), true, "the question")
  eq(ns.DB().iconSize, 80, "not yet")
  win.askYes.scripts.OnClick(win.askYes)
  eq(ns.DB().iconSize, 48, "reset")
  eq(win.ask:IsShown(), false)
  -- the profile reset lives in the profiles window, behind a question
  local pw = ns.ProfilesWindow()
  ns.ToggleProfiles(true)
  eq(win.shade:IsShown(), true, "settings dimmed under the profiles window")
  pw.reset.scripts.OnClick(pw.reset)
  eq(ns.DB().role, "tank", "not yet")
  pw.yes.scripts.OnClick(pw.yes)
  eq(ns.DB().role, "auto", "reset")
  pw:Hide()
  win:Hide()
  eq(ns.optionsOpen, false)
end)

test("the series look: with the game's textures the window and the icons use them", function()
  M.reset({ skin = true })
  M.S.items[858] = { count = 2, spell = 440 }
  local ns = M.login()
  local win = ns.OptionsWindow()
  ns.ToggleOptions(true)
  ok(win.skinMetal and win.skinMetal.layout == "PortraitFrameTemplate", "the game's window frame with the logo")
  ok(win.skinPortrait and win.skinPortrait.texture == "Interface\\AddOns\\FullHealthForever\\icon", "our logo")
  local slot = ns.HUD.slots[1]
  eq(slot.border.atlas, "UI-HUD-ActionBar-IconFrame", "action button frame around the icon")
  local arrows, red = 0, 0
  for _, o in ipairs(M.all) do
    if o.atlas == "common-dropdown-icon-next" then arrows = arrows + 1 end
    if o.skinParts then red = red + 1 end
  end
  ok(arrows >= 7, "steppers with arrows")
  ok(red >= 3, "red buttons")
  -- the colour of the addon only under the title, in the HUD: no red tint on the controls
  for _, o in ipairs(M.all) do
    ok(not (o.kind == "Texture" and o.color and o.color[1] == 0.24 and o.color[2] == 0.12), "no old red buttons")
  end
end)
