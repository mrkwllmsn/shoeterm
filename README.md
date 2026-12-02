# Shoe

**Vector graphics for your terminal.** Draw lines, shapes, curves and text
straight from the shell with one escape sequence, plus a set of tools that use
it for charts, banners, tables, dashboards, desktops and games.

### 👉 [**See it in action: mrkwllmsn.github.io/shoeterm**](https://mrkwllmsn.github.io/shoeterm/)

The showcase site has screenshots, copy-and-paste examples, the primitives at a
glance, and a page where you can try drawing in the browser.

[![vector-graphics](doc/vector-graphics.png "Vector graphics screenshot. Click for the showcase")](https://mrkwllmsn.github.io/shoeterm/)

> **Shoe is an unofficial fork of [foot](https://codeberg.org/dnkl/foot)**,
> the fast, lightweight Wayland terminal emulator by Daniel Eklöf and its
> contributors. The terminal itself (rendering, fonts, Wayland support,
> configuration, shortcuts, server mode, and so on) is entirely their work.
> Shoe only adds the vector-graphics extension and the tools in
> [`shoescripts/`](shoescripts/).
>
> Shoe is **not affiliated with or endorsed by the foot project**. Please
> don't report Shoe problems to foot. For anything about the terminal
> itself, see foot's [README](https://codeberg.org/dnkl/foot#readme),
> [wiki](https://codeberg.org/dnkl/foot/wiki) and
> [issue tracker](https://codeberg.org/dnkl/foot/issues).


## Index

1. [Quick start](#quick-start)
1. [The drawing protocol](#the-drawing-protocol)
1. [The tools](#the-tools)
1. [Building and installing](#building-and-installing)
1. [Configuration](#configuration)
1. [Credits and license](#credits-and-license)


## Quick start

Inside Shoe, paste this:

```sh
printf '\033P>g\nsize 20 6\nbg #101028\npen #ff5050\nrrectf 10 10 130 50 12\npen #50d0ff\ncirc 220 35 28\npen #ffffff\ntext 12 90 hello\n\033\\'
```

You get a rounded red card, a blue ring and the word "hello" at the cursor.
The image scrolls with your text like any other output.

For a guided tour of every drawing command:

```sh
./bld/debug/foot sh shoescripts/draw-demo.sh
```


## The drawing protocol

A drawing is one DCS escape sequence:

```
ESC P > g  <commands>  ESC \
```

Separate commands with newlines or commas, so a whole drawing fits in a
single `printf`. Coordinates are pixels with the origin at the top left, and
the canvas is sized in terminal cells (`size <cols> <rows>`). Colors are
`#rrggbb`, `#rrggbbaa` or `none`.

```
size 40 8
bg #101028
pen #50d0ff
thickness 3
line 10 10 300 10
rrectf 10 20 130 50 12
circ 220 45 28
bezier 10 120 80 60 160 128 300 100
text 12 100 hello world
```

Commands: `size`, `bg`, `pen`, `thickness`, `textmode`, `clip`/`noclip`,
`clear`, `pixel`, `line`, `rect`/`rectf`, `rrect`/`rrectf`, `circ`/`circf`,
`arc`, `tri`/`trif`, `poly`/`polyf`, `bezier` and `text`.

Mouse reports in SGR-pixel mode line up one-to-one with canvas pixels, so
interactive programs can map clicks straight onto what they drew.

Full reference: **[doc/vector-graphics.md](doc/vector-graphics.md)**, plus the
Vector graphics section of `man 7 foot-ctlseqs`. For worked examples, see the
**[showcase site](https://mrkwllmsn.github.io/shoeterm/)**.


## The tools

All of these live in [`shoescripts/`](shoescripts/). Each one falls back to
plain text when it isn't running in a graphics-capable terminal, so they are
safe to pipe or run elsewhere.

### Output

| Tool | What it does |
|------|--------------|
| `shoelace` | `… \| shoelace bar\|line\|pie "Title"`: a chart from CSV or JSON |
| `shoetree` | `… \| shoetree "Title"`: a themed table from whitespace, CSV, TSV or JSON, with a process-tree mode for `ps` output |
| `shoetable` | the simpler shell/awk table that came before `shoetree` |
| `shoestring` | `echo "text" \| shoestring`: a gradient banner |
| `shoebling` | `echo "text" \| shoebling`: an ornate vintage frame around text |
| `shoeshine` | an animated rainbow banner in a chunky bitmap font |
| `welcome.sh`, `prompt-banner.sh` | a shell-startup banner and a graphical prompt |

![vector-graphics-chart](doc/vector-graphics-chart.png "shoelace chart")

![vector-graphics-banners](doc/vector-graphics-banners.png "shoebling and shoestring banners")

### Dashboards

| Tool | What it does |
|------|--------------|
| `shoestat` | a full-window system dashboard: CPU gauge, RAM/swap/disk bars, Docker containers (`shoestat live` to keep it updating) |
| `memtop.sh` | a live memory gauge with a history graph |
| `shoeclock` | an analogue wristwatch with themes (`shoeclock live` to keep it ticking) |

![vector-graphics-memtop](doc/memtop.png "memtop live memory dashboard")

### Interactive

| Tool | What it does |
|------|--------------|
| `slippers` | a two-pane file explorer, driven by keyboard and mouse |
| `shoexp` | a playful XP-style desktop: windows, a Start menu, calculator, file explorer, Minesweeper, Notepad and Paint |
| `shoemac` | a playful classic-Mac-style desktop: a dock, Finder, Terminal, an image viewer and a music player |

### Games

| Tool | What it does |
|------|--------------|
| `shoom` | a raycasting first-person shooter |
| `shuggy` | a pseudo-3D off-road racer |
| `shoehop` | a side-scrolling platformer |
| `frogger.sh` | a road-crossing game in pure bash |

Most tools take a theme through an environment variable (for example
`SHOELACE_THEME=3`). Set `SHOE*_PLAIN=1` to force plain text or
`SHOE*_FORCE=1` to force graphics.


## Building and installing

Shoe builds exactly like foot. For dependencies and build options, see
[INSTALL.md](INSTALL.md), which comes from foot.

```sh
./build.sh                    # meson setup bld/debug && ninja -C bld/debug
ninja -C bld/debug test       # foot's test suite plus the graphics tests
./bld/debug/foot              # run it
```

To install the built terminal as `shoe`, along with the tools, into
`/usr/local/bin`:

```sh
sudo sh shoescripts/install_local_shoe.sh
```


## Configuration

Shoe reads foot's normal configuration (`~/.config/foot/foot.ini`); see
`man 5 foot.ini` or
[foot's documentation](https://codeberg.org/dnkl/foot#configuration).

Vector graphics are on by default. To turn them off:

```ini
[tweak]
graphics=no
```


## Credits and license

The terminal emulator is **[foot](https://codeberg.org/dnkl/foot)** by
[Daniel Eklöf](https://codeberg.org/dnkl) and contributors. All the terminal
work belongs to them. If you like the terminal, use and support foot directly.

Shoe's vector-graphics extension and tools are by Mark W.

Released under the [MIT license](LICENSE), the same license as foot (copyright
notice retained).
