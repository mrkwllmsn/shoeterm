#!/bin/sh
# Install the locally-built foot (as `shoe`) plus the shoe tools to /usr/local/bin.
# Run from anywhere: sh shoescripts/install_local_shoe.sh
set -e
dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)   # this script's dir (shoescripts/)
root=$(CDPATH= cd -- "$dir/.." && pwd)             # repo root

cp "$root/${SHOE_BUILD:-bld/debug}/foot" /usr/local/bin/shoe   # SHOE_BUILD=bld/release for build-pi.sh builds
for tool in shoelace shoestring shoetable shoetree shoebling shoom shuggy shoehop shoexp shoemac shoeshine shoestat shoeclock; do
  cp "$dir/$tool" "/usr/local/bin/$tool"
done
# shoexp imports these helper modules; they must sit next to it on PATH.
for mod in shoexp_ui shoexp_minesweeper shoexp_notepad shoexp_paint shoexp_ie shoexp_imgview shoexp_music; do
  cp "$dir/$mod.py" "/usr/local/bin/$mod.py"
done
# shoemac imports these helper modules; they must sit next to it on PATH.
for mod in shoemac_ui shoemac_finder shoemac_calc shoemac_about shoemac_safari shoemac_terminal shoemac_imgview shoemac_music; do
  cp "$dir/$mod.py" "/usr/local/bin/$mod.py"
done
echo "Installed to /usr/local/bin/shoe"
