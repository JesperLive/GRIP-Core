# GRIP - Core

GRIP is a family of World of Warcraft addons, such as GRIP - Enhanced Macro Sequencer and GRIP - Guild Recruitment. GRIP - Core holds the interface colours that they share, as a library for addon code: `LibGRIPPalette-1.0`, sixteen colours in three presets, for Retail and for WoW Forever.

If you play the game and write no addons, you need nothing from this page. A GRIP addon that uses the library has it inside its own download.

If you write addons, yours may call the library: [here is how](#use-it-from-your-addon).

GRIP - Core is source available, under the [GRIP licence](LICENSE): you may read the code, install it and run it. You may not publish copies of it or changed versions, and parts of it may go into another addon only on the [conditions below](#use-it-from-your-addon).

## The palette

- `Palette:GetPresetNames()` gives the names of the presets: `Default`, `HighContrast` and `DeuteranopiaSafe`.
- `Palette:GetPreset(name)` gives the colours of one preset, each as red, green, blue and alpha from 0 to 1. Every call makes new tables, so a colour that you change for your own addon stays as it is for every other addon. For an unknown name you get nil and a table with a `code` and a `message`.
- `Palette:ResolveAuto()` gives the name of the preset for a player who lets the game decide: `DeuteranopiaSafe` while the colourblind mode of the game is on, otherwise `Default`.
- `Palette.LIB_VERSION` says which version of the library is loaded, for example `LibGRIPPalette-1.0-r1`. Several addons can bring one, and the newest is used.

| Colours | Where they belong |
| --- | --- |
| `bgMain`, `bgPanel`, `bgInput`, `bgButton` | The ground of a window, a panel, an edit box and a button |
| `bgRowHover`, `bgRowSelected` | A row under the cursor and a selected row |
| `textPrimary`, `textWarning`, `textError`, `textSuccess` | Text |
| `gold`, `gripGreen`, `accent` | Headings and marks. `accent` is no ground for text |
| `borderStrong`, `borderFocus` | The edge of a frame or a control, and of the one in use |
| `border` | A hairline inside a frame that has an edge already |

In every preset, the four text colours have a contrast of at least 5.4 to 1 on every ground but one. On `bgRowSelected` it is at least 4.1 to 1. A test reads these numbers here and holds the colours to them.

Within 1.0 these functions stay, and a colour that was released once does not change.

## Use it from your addon

Your addon may call the library whenever a copy is installed. The zip of a [release](https://github.com/JesperLive/GRIP-Core/releases) installs one. Let the game load the addons that can hold a copy before yours, with this line in your `.toc`. `GRIPCore` is the folder of GRIP - Core, `GRIP-EMS` that of GRIP - Enhanced Macro Sequencer and `GRIP` that of GRIP - Guild Recruitment:

```text
## OptionalDeps: GRIPCore, GRIP-EMS, GRIP
```

Then ask LibStub for the library, and keep colours of your own for a player who has no copy. In this sample `title` is a font string, and `frame` is a frame with the `BackdropTemplate` that has its backdrop already, because the game ignores the colours of a backdrop that is not set:

```lua
local Palette = LibStub and LibStub("LibGRIPPalette-1.0", true)
if Palette then
    local colours = Palette:GetPreset(Palette:ResolveAuto())
    frame:SetBackdropColor(unpack(colours.bgPanel))
    frame:SetBackdropBorderColor(unpack(colours.borderStrong))
    title:SetTextColor(unpack(colours.textPrimary))
end
```

You may copy this sample. Do not put the library itself into your own download. Section 2A of the [licence](LICENSE) allows parts of its code in an addon of yours, on four conditions: the addon needs an installed copy of the library to work, it is free of charge, its description names GRIP - Core and Sataana as the source, and it does not hold the whole library or so much of it that it could take its place. For anything else, ask first: contact@griphub.dev.

## Tests

`lua Test/test_core.lua`, from the root of the repository and with Lua 5.1, runs the tests outside the game. For every push, GitHub builds the addon as a release would and runs them on the result, and a release goes out only after they have passed. LibStub belongs to other authors and is not in this repository: `.pkgmeta` names it, and the [BigWigs packager](https://github.com/BigWigsMods/packager) fetches it. Where it is missing, the tests bring a stand-in.

Found a fault, or have a question? Write in the [issues](https://github.com/JesperLive/GRIP-Core/issues) or on [Discord](https://griphub.dev/discord). Please send no pull request, because the licence allows no changed copies of this repository.

## Licence

All Rights Reserved. See [LICENSE](LICENSE). LibStub, which comes with a release, is in the public domain. [THIRD-PARTY-NOTICES.txt](THIRD-PARTY-NOTICES.txt) names its authors.
