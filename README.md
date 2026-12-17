# Full Health Forever – health bar, incoming heals and danger warning addon for WoW Forever

<img src="docs/images/icon.png" alt="Full Health Forever: red flask with an infinity sign" width="96" align="right">

An addon for **World of Warcraft: Forever** (WoW Forever, "Classic+", client 1.60.1, also the 1.60.2 test server) for every
class: tanks, healers, damage dealers and solo players levelling 1-60. Sister of
[Full Mana Forever](https://github.com/KesaObscura/FullManaForever).

Your **healthstone, healing potion, bandage or defensive spell lights up only in real danger**:
your health is low **and the heals being cast on you will not fix it**. A tank at 60 % with a healer
casting is not in danger; a mage at 20 % with nobody healing is. Fewer hints, but right ones.

![Full Mana Forever and Full Health Forever: a blue and a red flask](docs/images/full-forever-family.png)

## What it does

- **Health bar with incoming heals and shields.** The heals being cast on you and your shields
  are drawn right after your health.
- **Shadow: your health a moment ago.** A dark red bar under your health shows where it was
  2 seconds ago (adjustable): the bigger the gap, the faster you are losing health.
- **Danger, not "it fits".** Each icon lights up when your health is below the line **and** the
  heals being cast on you will not lift it above. The line is **35 %** while a mob is on you, **25 %**
  while none is, **30 %** for tanks (all adjustable). Markers on the bar show the lines: thick
  where the icons light up now, thin at the other one.
- **Nothing to look at while you are safe**: as in Full Mana Forever, an icon shows only when it
  lights up (or turn on *Show ready icons dimmed* to see what you have).
- **Your role decides the order.** Tanks: own defensives first (Shield Wall, Last Stand, Lay on
  Hands ...), and paladin tanks never get Divine Shield or Divine Protection (they drop the
  aggro). Healers: healthstone first, potion last. The role comes from your group, or you set
  it.
- **Aggro warning.** In a group an icon shows when a mob is on you; tanks see when their target
  is not on them.
- **Bandage** only while no mob is on you (damage stops it) and not within 60 s of the last one.
- **`/fhf hold`** (handy in a macro): no lit icons until the end of the next fight; a second `/fhf hold` brings them back.
- **The look of the Forever family**: the bar and the icons look like Full Mana Forever's; unlock
  the frame to see everything lit while you place it.
- Solo / party / raid switches, *Show only in combat*, *Above other frames*; markers on the bar; bar
  color; fade the bar at full health or after a fight; icons shown grey and counting down in the
  last seconds of their cooldown; shared or own profile per character (copy, reset, undo); 9 languages.

## Commands

| Command | What it does |
| --- | --- |
| `/fhf` | Settings (also `/fhf config`, Esc > Options > AddOns and the addon menu at the minimap) |
| `/fhf help` | The commands |
| `/fhf unlock`, `/fhf lock` | Move the frame, then lock it (also with the button on the unlocked frame; a fight locks it too) |
| `/fhf hold` | No lit icons until the end of the next fight; again: hints back at once |
| `/fhf reset` | Frame back to its default place |
| `/fhf reset size` | Sizes back to the defaults |
| `/fhf scale 50-200` | Size of the whole frame in percent |
| `/fhf news` | What's new in this version |
| `/fhf selftest` | Tries every setting for a moment and lists any error of this addon (about 15 s; your settings come back at the end; `stop` ends it), for bug reports |
| `/fhf profile own` / `shared` | Own profile for this character, or the shared one |
| `/fhf status` | What the addon found (for bug reports) |

## Install

Unzip into `_forever_\Interface\AddOns` so that the folder is `FullHealthForever`.

## Languages

English, Deutsch, Русский, Español, Français, Português (Brasil), 한국어, 简体中文, 繁體中文.

## Tests

`lua5.1 tests/run.lua` (headless, with a WoW API mock). GitHub runs them
on every pull request.

## License

MIT
