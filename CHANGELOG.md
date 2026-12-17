# Changelog

**Full Health Forever 0.1.8**

- Also loads on the WoW Forever 1.60.2 test server (PTR) without being marked out of date
- The name *Full Health Forever* in the addon list and the addon menu is now red, like the FHF in the chat

**Full Health Forever 0.1.7**

The rest of the mana bar's look and options:
- **Health numbers under the bar** ("2932 / 3731") by default, as the mana numbers; *Percent* and
  *Both* ("79%   2932 / 3731") as there. Who had the percentage by default gets the numbers once.
- **Bar color**: health green, light green, gold or purple.
- **Fade the bar** out of combat to the opacity you pick: *at full health* (back as soon as you
  lose health), *at full health, also in combat*, or *after a fight*. The icons never fade.
- **Show icons before ready**: in danger an icon already shows in the last seconds of its
  cooldown (5 s by default), grey and counting down like the action bar.
- **What's new** window: the switch *Show what's new after an update* is in the window too
  (untick it: no more windows after updates; `/fhf news` still shows the news).

**Full Health Forever 0.1.6**

The same look as Full Mana Forever, also when nothing is wrong:
- **An icon shows only when it lights up**, as the mana icons do: while you are safe only the
  bar is there, no grey row, no frames, no counts. *Show ready icons dimmed* (Icons) brings the
  dimmed icons back; it is switched off once for everyone with this update.
- **Markers on the bar**, as on the mana bar: a thick one at the line where the icons light up
  now, a thin one at the other line (with or without a mob on you; tanks have one line). New
  setting *Markers on the bar*: all, only the one in use, none.

**Full Health Forever 0.1.5**

Fixes and the same commands as Full Mana Forever:
- **A potion or healthstone above your level is no longer shown**: the strongest one you can use
  lights up instead.
- **A defensive still on cooldown after a /reload or login** no longer shows as ready.
- **No role in a group**: the settings say "Automatic (no role: Damage)" and one chat line tells
  you once; tanks and healers, pick your role in the group or in the settings.
- **The bar keeps its place** when every icon goes away and comes back (also the default place
  now grows to the right and down from the first icon).
- **A /reload during a fight** shows the frame at once, also with *Show only in combat*.
- **A fight that starts while you drag the frame** locks it where it is.
- **A profile picked during a fight** never unlocks the frame; a profile picked during
  `/fhf selftest` ends the test first and both profiles keep their settings.
- `/fhf selftest` works as in Full Mana Forever: it lists only this addon's errors, not those of
  other addons.
- Heals and shields no longer stay on the bar after they end.
- **What's new** is not lost by a quick /reload right after an update.
- **Commands as Full Mana Forever**: `/fhf` opens the settings (`/fhf help` lists the commands),
  a second `/fhf hold` brings the hints back at once, chat lines start with "FHF:".
- The tank's aggro label reads **LOST** (it said LOOSE), the language tooltip says it changes at
  once, greyed-out settings are easier to read, the minimap menu says "Lock the frame" while the
  frame is unlocked.

**Full Health Forever 0.1.4**

The look and the tools of the Forever family (as Full Mana Forever):
- **Health bar like the mana bar**: a glassy green fill, a light empty part so the end is always
  visible, a dark outline and shadow, smooth movement. It sits **under the icons** (or above them)
  and its **length follows the icons** (or set it yourself). The text sits outside the bar.
- **Icons like the mana icons**: bigger by default (48), a soft light from the top, the action
  button frame, and the red glow pulses calmly.
- **Unlocked frame shows everything lit**, so you see how it looks while you place it.
- **The bar shows out of combat too** (as Full Mana Forever); potions, healthstones and defensives
  still light up only in a fight. *Show only in combat* brings the old way back.
- **Settings window like Full Mana Forever's**: opens at the right edge (it no longer covers the
  frame), two columns, typed values (click a number), the lines your role does not use are
  greyed out, the role shows what the group gave you ("Automatic (Tank)"), the language changes
  at once.
- New settings: *Above other frames*, *Icon spacing*, bar *Style* (with or without border),
  *Bar length*, *Text size*; *Shadow* is one list (off, 1, 2, 3 or 5 seconds).
- **Profiles...**: copy another character's settings, reset or delete with a question first, undo.
- **Reset position** and **Reset size** ask first.
- **What's new** window after an update (switch at the bottom of the settings; `/fhf news`).
- `/fhf selftest`: tries every setting for a moment and lists errors, for bug reports.
- `/fhf reset size`, `/fhf scale 50-200` (the whole frame).
- The login line shows the build (`v0.1.4 (abc1234)`), so a bug report says which file you use.

Removed: the *Hold* button in the settings (`/fhf hold` stays, best in a macro) and the *Size*
stepper (now `/fhf scale`).

**Full Health Forever 0.1.3**

- New icon in the addon list: the red flask in the same style as Full Mana Forever and Last
  Breath Forever.

**Full Health Forever 0.1.2**

Like Full Mana Forever:
- **Unlocked frame**: a thin edge, the name above it and two buttons, **Lock** and **Settings**;
  drag the frame itself. Groups with nothing in your bags show a grey placeholder, so you see
  where their icon goes. The frame keeps its top left corner where you dropped it.
- **Settings window**: the version in the title, the profile at the top, the language and the
  buttons in a row at the bottom; *Unlock frame (test mode)* instead of *Lock frame*.

Fixed:
- Out of combat only a bandage may light up; a potion, healthstone or defensive no longer lights
  up after a fight (with *Show only in combat* switched off).
- A bandage someone else put on you also counts for the 60 seconds.

**Full Health Forever 0.1.1**

- In the addon menu at the minimap: left-click opens the settings, right-click lets you move
  the frame (a second right-click locks it again).

**Full Health Forever 0.1.0**

The first version.

- **Health bar** with your heals in flight and shields drawn after the health, and a dark red
  **shadow** of your health a moment ago: the gap shows how fast you are losing health

- **Icons that light up only in real danger:** healthstone, healing potion, bandage and your
  own defensive spells light up when your health is below the line **and the heals being cast
  on you will not lift it above**.
- **The line follows the fight:** 35 % while a mob is on you, 25 % while none is, 30 % for
  tanks (all three adjustable).
- **Roles from the group** (tank, healer, damage; solo counts as damage) or set by hand. Tanks:
  own defensives first, no Divine Shield / Divine Protection for paladin tanks. Healers:
  healthstone first, potion last.
- **Aggro warning:** in a group an icon when a mob is on you; tanks see when their target is
  not on them.
- **Bandage** only while no mob is on you and not within 60 s of your last one.
- **`/fhf hold`:** no lit icons until the end of the next fight.
- Ready icons can show dimmed; grey ones are not ready. Shown only in combat by default; solo,
  party and raid switches.
- Settings window (`/fhf config`, also in the game's AddOns settings) in the style of the game's
  own windows, like Full Mana Forever: the metal frame with the logo, gold labels, red buttons,
  values with arrows ◄ 35 % ►; icons in the frame of the game's action buttons.
- Shared and own profiles, 9 languages.

**Full Health Forever 0.0.1 - 0.0.4**

- Test builds before the first release.
