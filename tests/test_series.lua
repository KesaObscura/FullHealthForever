-- 0.1.4: the series' look and tools (Full Mana Forever): bar, icons, settings window, self-test,
-- what's new, migration of older settings
local M, test, eq, ok = T.M, T.test, T.eq, T.ok

local function setup(opts)
  M.reset(opts)
  local S = M.S
  S.items[858] = { count = 3, spell = 440 }
  S.items[5509] = { count = 1, spell = 6262 }
  S.items[2581] = { count = 5, spell = 1159 }
  S.book = { { id = 13908, name = "Desperate Prayer" } }
  if opts and opts.before then opts.before(S) end
  return M.login(), S
end

local function chatHas(pattern)
  for _, line in ipairs(M.chat) do if line:find(pattern, 1, true) then return true end end
  return false
end

test("the bar looks like the mana bar: flat fill, light empty part, gloss, outline and shadow", function()
  local ns = setup()
  local H = ns.HUD
  eq(H.health.statusTex, "Interface\\Buttons\\WHITE8X8", "flat fill (with a gradient)")
  eq(H.bar.bg.color[1], 0.26, "the empty part lighter than the world")
  eq(H.bar.gloss.color[4], 0.10, "glass highlight")
  ok(H.bar.drop:IsShown() and H.bar.border[1]:IsShown(), "outline and shadow")
  ns.DB().barBorder = false
  ns.Relayout()
  ok(not H.bar.drop:IsShown() and not H.bar.border[1]:IsShown(), "no border style")
end)

test("bar length auto: room for every icon that can appear, at least 3; the bar under the icons", function()
  local ns = setup()
  local H, db = ns.HUD, ns.DB()
  -- stone, potion, bandage + one defensive = 4 icons of 48 with 6 between
  eq(H.bar:GetWidth(), 4 * 48 + 3 * 6, "auto length")
  eq(H.bar:GetHeight(), 16, "thickness")
  db.groups.stone, db.groups.potion = false, false
  ns.Relayout()
  eq(H.bar:GetWidth(), 3 * 48 + 2 * 6, "at least 3 icons")
  db.barLength = 250
  ns.Relayout()
  eq(H.bar:GetWidth(), 250, "a fixed length")
  -- below the icons by default, the text under the bar; above: the other way round
  local p = H.bar.points[1]
  eq(p[2], H.frame); eq(p[5], -(48 + 6), "under the icons")
  eq(H.textBox.points[1][1], "TOP", "text under the bar")
  db.barPosition = "above"
  ns.Relayout()
  eq(H.row.points[1][2], H.bar, "icons under the bar")
  eq(H.textBox.points[1][1], "BOTTOM", "text over the bar")
end)

test("texts with letters keep the game's font family (no font file set by hand)", function()
  local ns = setup()
  local H = ns.HUD
  for _, fs in ipairs({ H.threat.label, H.hold, H.label }) do
    eq(fs.fontFile, nil, "no single font file on a text with letters")
  end
end)

test("older settings move over: shadow switch, bar width and height, old default sizes", function()
  M.reset()
  M.S.items[858] = { count = 1, spell = 440 }
  local ns = M.load()
  FullHealthForeverDB = { profiles = { Shared = { shadow = false, shadowSec = 2, barWidth = 260, barHeight = 20,
    iconSize = 40, onlyCombat = true, thrAggro = 0.4 } } }
  M.fire("ADDON_LOADED", "FullHealthForever")
  M.fire("PLAYER_LOGIN")
  local db = ns.DB()
  eq(db.shadowSec, 0, "shadow off")
  eq(db.barLength, 260); eq(db.barThickness, 20)
  eq(db.iconSize, 48, "old default size to the new one")
  eq(db.onlyCombat, false)
  eq(db.thrAggro, 0.4, "own values stay")
  eq(db.shadow, nil); eq(db.barWidth, nil); eq(db.barHeight, nil)
end)

test("/fhf selftest covers every setting: a new one goes into its steps or, with a reason, into its skip list", function()
  local ns = setup()
  local keys = ns.SelfTestKeys()
  for k in pairs(ns.DEFAULTS) do
    ok(keys[k] or ns.SELFTEST_SKIP[k], "setting not in /fhf selftest (add it to its steps or SELFTEST_SKIP): " .. k)
  end
end)

test("/fhf selftest walks the settings, reports errors and puts every setting back", function()
  local ns = setup()
  ns.DB().iconSize, ns.DB().role = 60, "healer"
  SlashCmdList.FULLHEALTHFOREVER("selftest")
  ok(type(ns.DB().selftestBackup) == "table", "backup kept while it runs")
  M.runTimers()
  ok(chatHas("self-test done"), "finished")
  ok(chatHas("No errors."), "no errors")
  eq(ns.DB().iconSize, 60); eq(ns.DB().role, "healer"); eq(ns.DB().groups.stone, true)
  eq(ns.DB().selftestBackup, nil, "backup gone")
  -- an error in a step is listed
  M.chat = {}
  local orig = ns.HUD.Layout
  ns.HUD.Layout = function(db, ...) if db.barPosition == "above" then error("boom") end return orig(db, ...) end
  SlashCmdList.FULLHEALTHFOREVER("selftest")
  M.runTimers()
  ns.HUD.Layout = orig
  ok(chatHas("error(s)"), "errors counted")
  ok(chatHas("barPosition=above"), "the step is named")
  -- cut off by a reload: the settings come back at the next login
  ns.DB().selftestBackup = { iconSize = 52, barPosition = "__nil" }
  ns.DB().iconSize = 24
  ns.SelfTestRecover()
  eq(ns.DB().iconSize, 52); eq(ns.DB().barPosition, nil)
end)

test("new version: one line with the build, the what's-new window a moment later; switch off", function()
  M.reset()
  local ns = M.load()
  FullHealthForeverDB = { seenVersion = "0.1.3" }
  M.fire("ADDON_LOADED", "FullHealthForever")
  M.fire("PLAYER_LOGIN")
  ok(chatHas("v" .. ns.VERSION .. " loaded"), "version line")
  M.runTimers()
  local nw = ns.NewsWindow()
  ok(nw and nw:IsShown(), "what's new shown")
  eq(#nw.lines, 3)
  nw:Hide()
  -- the same version again: nothing
  M.reset()
  ns = M.load()
  FullHealthForeverDB = { seenVersion = ns.VERSION }
  M.fire("ADDON_LOADED", "FullHealthForever")
  M.fire("PLAYER_LOGIN")
  eq(#M.timers, 0, "no window")
  ns.DB().showNews = false
  eq(ns.ShowNews("0.1.4"), false, "switched off")
  SlashCmdList.FULLHEALTHFOREVER("news")
  ok(ns.NewsWindow():IsShown(), "/fhf news shows it anyway")
end)

test("settings window: typed values, lines greyed for the role, role named, columns, sizes", function()
  local ns = setup()
  local win = ns.OptionsWindow()
  ns.ToggleOptions(true)
  local stepper
  for _, w in ipairs(ns.OptionsWidgets()) do
    if w.label and w.label.text == "Icon size:" then stepper = w end
  end
  ok(stepper, "icon size stepper")
  stepper.valueBtn.scripts.OnClick(stepper.valueBtn)
  stepper.edit:SetText("64")
  stepper.edit.scripts.OnEnterPressed(stepper.edit)
  eq(ns.DB().iconSize, 64, "typed")
  eq(ns.HUD.slots[1]:GetWidth(), 64, "applied")
  local role, tankLine, aggroLine
  for _, w in ipairs(ns.OptionsWidgets()) do
    if w.rows and w.rows[2] and w.rows[2].text == "Tank" then role = w end
    if w.label and w.label.text == "Line, tank:" then tankLine = w end
    if w.label and w.label.text == "Line, mob on you:" then aggroLine = w end
  end
  ns.RefreshOptions()
  eq(role.text, "Automatic (Damage / solo)", "the role the group gives")
  ok(tankLine.valueBtn.enabled == false, "tank line greyed for a damage dealer")
  ok(aggroLine.valueBtn.enabled ~= false, "the line in use")
  role.Select("tank")
  ns.RefreshOptions()
  ok(aggroLine.valueBtn.enabled == false, "tank: other lines greyed")
  eq(win:GetWidth(), 880, "two columns of 440")
  ok(win:GetHeight() > 300, "height from the content")
end)

test("the language changes at once: the window is built anew in the new language", function()
  local ns = setup()
  ns.ToggleOptions(true)
  local lang
  for _, w in ipairs(ns.OptionsWidgets()) do
    if w.rows and w.rows[3] and w.rows[3].text == "Deutsch" then lang = w end
  end
  ok(lang, "language dropdown")
  lang.Select("deDE")
  eq(ns.Acct().language, "deDE")
  local found = false
  for _, w in ipairs(ns.OptionsWidgets()) do
    if w.label and w.label.text == "Symbolgröße:" then found = true end
  end
  ok(found, "German labels without a reload")
  eq(ns.HUD.lockBtn.text, "Sperren", "the frame's buttons too")
  ok(ns.OptionsWindow():IsShown(), "still open")
end)

test("/fhf reset size and /fhf scale", function()
  local ns = setup()
  ns.DB().iconSize, ns.DB().barThickness = 80, 30
  SlashCmdList.FULLHEALTHFOREVER("reset size")
  eq(ns.DB().iconSize, 48); eq(ns.DB().barThickness, 16)
  SlashCmdList.FULLHEALTHFOREVER("scale 120")
  eq(ns.DB().scale, 1.2)
  eq(ns.HUD.frame.scale, 1.2)
  SlashCmdList.FULLHEALTHFOREVER("scale 999")
  eq(ns.DB().scale, 1.2, "out of range: unchanged")
  ok(chatHas("120 %"), "says the size")
end)
