# Rental nickname editor overlay

This project now pins the upstream **Pokémon Stadium 2 Rental Editor v0.6.0** source
as a Git submodule at `vendor/stadium2-rental-editor`. The upstream editor adds an
`EDIT` option to the rental-Pokémon selection menu. It supports nicknames (up to ten
characters), moves, level, happiness, DVs and Stat Exp. It also supports editing a
rental after it has been placed on a team.

The existing debug Pokémon editor in this repository is left untouched. The rental
editor is a separate ROM overlay that hooks the normal entry-screen menus.

## Build a patch from this branch

This is a local build: a clean USA ROM is required and must not be uploaded to GitHub.

1. Clone this repository with its submodules, or initialize the pinned source:
   `git submodule update --init vendor/stadium2-rental-editor`
2. Put your own clean Pokémon Stadium 2 USA revision 0 `.z64` ROM at
   `baseroms/us/baserom.z64`. The required ROM SHA-1 is
   `d8343e69a7dc63b869cf6361d87cde64444281d3`.
3. In Linux or WSL, with the normal project build prerequisites installed, run:
   `bash tools/mod/build_rental_editor_overlay.sh`
4. The script builds the stock project from this branch, layers the pinned upstream
   overlay onto it, and copies only the BPS patch to
   `build/stadium2-rental-editor-us.bps`.

Apply that BPS patch to your own matching clean ROM with a BPS patcher. The output
should be a `.z64` test ROM. Do not apply it to a different region or revision.

## In-game use

On a screen where Pokémon are entered, select the rental tab, press A on a rental,
then choose **EDIT**. The nickname keyboard allows up to ten characters. A registered
team keeps its Pokémon edits.

## Compatibility and testing

The upstream v0.6.0 notes report tests on real Nintendo 64 hardware and in BizHawk
using its Ares64 core. M64Plus FZ is not listed as a tested emulator, so Android
compatibility still needs to be checked on the user's device.

This repository integration is a build path, not a claim that a ROM has already been
built or tested here. The build needs the user's local ROM and a Linux/WSL toolchain.
If the build fails, keep the terminal output so the failing step can be diagnosed.
