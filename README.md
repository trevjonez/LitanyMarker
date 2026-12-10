# LitanyMarker

<img src="media/litanymarker-thumb.png" width="128" alt="LitanyMarker icon">

A World of Warcraft: Forever addon for Holy priests. Litany of Light refunds part of a heal's mana
when it differs from the heal before it. LitanyMarker draws a gold outline on every action button
holding the heal you cast last, so the outlined button is the one not to press next.

![LitanyMarker on the stock main bar: the outline moves to each heal as it finishes casting](media/litany-main-row.gif)

- Works on EllesmereUI's action bars and on the stock Blizzard bars, including mouseover macros.
  Bartender and Dominos aren't supported.
- Marks nothing unless the active spec has Litany of Light, so Shadow stays clean.
- All ranks of a heal count as one spell, as Litany itself treats them (checked in game).
- `/litany` prints whether the talent was found and which heal it is tracking.

## Install

With WoWForge: `wowforge-cli install gh:trevjonez/LitanyMarker --flavor forever`. By hand: unzip
the release zip into `_forever_/Interface/AddOns/`. For development, symlink the clone itself
there as `LitanyMarker`.

## Releasing

Push a `v*` tag. The workflow runs BigWigs' packager, which attaches `LitanyMarker-<tag>.zip`
and `release.json` to a GitHub release.

## Test

`lua5.1 test.lua` runs a self-check against a stubbed WoW API.

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).

## Status

Tested in game on EllesmereUI bars and on the stock Blizzard bars.
