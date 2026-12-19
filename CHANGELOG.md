# LitanyMarker

## Unreleased

- Fix: macros that cast a spell (such as `/cast [@mouseover,help][] Renew`) were never outlined. The game
  reports their spell ID directly, and it was being looked up as a macro number.

## v0.1.1

- First release on CurseForge. No code changes.

## v0.1.0

First release, for WoW: Forever.

- Outlines every action button holding your last heal, so you can see which heal not to cast
  next for the Litany of Light refund. Mouseover macros count.
- EllesmereUI and stock Blizzard action bars.
- Only active when your spec has Litany of Light. All ranks of a heal count as one spell.
- `/litany` shows the talent state and the heal being tracked.
