-- 0.1.6: icons as the series' (only when they light up) and the line marks on the bar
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

local function slot(ns, group)
  for _, s in ipairs(ns.HUD.slots) do
    if s.entry and s.entry.group == group then return s end
  end
end

-- everything of an icon the player could see: the picture of each layer, its frame and count
local function anything(s)
  for _, r in ipairs({ s.base, s.calm, s.bright }) do if M.seen(r) > 0 then return true end end
  for _, c in ipairs(s.counts) do if M.seen(c) > 0 and (c.text or "") ~= "" then return true end end
  return false
end

test("as Full Mana Forever: without danger nothing of an icon shows, not even its frame or count", function()
  local ns, S = setup()
  M.tick(0.2)
  for _, g in ipairs({ "stone", "potion", "bandage", "defensive" }) do
    ok(not anything(slot(ns, g)), g .. " hidden out of combat")
  end
  S.hpPct, S.threat = 0.6, 3
  M.combat(true)
  M.tick(0.2)
  ok(not anything(slot(ns, "potion")), "a fight without danger: hidden")
  S.hpPct = 0.2
  M.tick(0.2)
  ok(anything(slot(ns, "potion")), "danger: the potion shows")
  eq(M.seen(slot(ns, "potion").counts[3]), 1, "with its count")
  -- dimmed on: ready icons show, the grey row too
  ns.DB().calmIcons = true
  S.hpPct = 0.6
  M.tick(0.2)
  ok(anything(slot(ns, "potion")), "dimmed: shown")
end)

test("the unlocked frame still shows every icon and empty groups as grey places", function()
  local ns, S = setup({ before = function(S) S.items[2581] = nil end })
  SlashCmdList.FULLHEALTHFOREVER("unlock")
  M.tick(0.2)
  ok(anything(slot(ns, "potion")), "lit preview")
  ok(M.seen(slot(ns, "bandage").base) > 0, "grey place of the missing bandage")
end)

test("line marks: thick at the line in use, thin at the other one; tank one; switch", function()
  local ns, S = setup()
  local H = ns.HUD
  local len = H.barLen
  M.combat(true)
  S.threat, S.hpPct = 3, 0.8
  M.tick(0.2)
  local m1, m2 = H.bar.marks[1], H.bar.marks[2]
  ok(m1.front:IsShown() and m2.front:IsShown(), "two marks")
  eq(m1.front.points[1][4], len * 0.35, "thick: the line with a mob on you")
  eq(m1.front.w, 3)
  eq(m2.front.points[1][4], len * 0.25, "thin: the other line")
  eq(m2.front.w, 2)
  S.threat = 0
  M.tick(0.2)
  eq(m1.front.points[1][4], len * 0.25, "no mob: the lower line is the thick one")
  ns.DB().barMarks = "main"
  M.tick(0.2)
  ok(m1.front:IsShown() and not m2.front:IsShown(), "only the one in use")
  ns.DB().barMarks = "all"
  ns.DB().role = "tank"
  ns.Relayout()
  M.tick(0.2)
  eq(m1.front.points[1][4], len * 0.30, "tank line")
  ok(not m2.front:IsShown(), "tanks: one line")
  ns.DB().barMarks = "none"
  M.tick(0.2)
  ok(not m1.front:IsShown(), "none")
end)

test("older settings: dimmed icons off once, as the series", function()
  M.reset()
  FullHealthForeverDB = { seenVersion = "0.1.5", profiles = { Shared = { calmIcons = true, dbv = 2 } } }
  local ns = M.load()
  M.fire("ADDON_LOADED", "FullHealthForever")
  M.fire("PLAYER_LOGIN")
  eq(ns.DB().calmIcons, false, "moved to the series' way")
  eq(ns.DB().dbv, 3)
  ns.DB().calmIcons = true
  ns.ApplyProfile()
  eq(ns.DB().calmIcons, true, "a choice made afterwards stays")
end)
