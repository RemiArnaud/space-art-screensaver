# SpaceArt — a macOS screen saver

A screen saver that slowly pans and crossfades through classic painterly
space art: huge stations and ships hanging over planets, in the style of
John Berkey and Chris Foss.

Each image stays on screen for about 24 seconds with a slow Ken Burns zoom,
then crossfades into the next. Works full-screen and in the System Settings
preview pane.

## Install

On a Mac with Xcode Command Line Tools installed:

```sh
./install.sh
```

Then open **System Settings > Screen Saver** and pick **SpaceArt**.

Or build without installing:

```sh
./build.sh
```

then double-click the resulting `SpaceArt.saver`.

No Xcode project is needed — `build.sh` compiles the Swift source directly
with `swiftc`.

## Add your own images

1. Drop a `.jpg` into `Resources/`.
2. Add its file name (without extension) to the `imageNames` list in
   `Sources/SpaceArtView.swift`.
3. Rebuild with `./install.sh`.

## Artwork

The bundled images are paintings by John Berkey (five) and Chris Foss (one),
included here for personal use as a screen saver:

- `berkey-city-ship.jpg` — John Berkey, city-ship over a planet
- `berkey-flyover.jpg` — John Berkey, "Fly-Over"
- `berkey-station.jpg` — John Berkey, station complex over a cratered world
- `berkey-desert.jpg` — John Berkey, station over a desert landscape
- `berkey-tether.jpg` — John Berkey, tethered station
- `foss-ship.jpg` — Chris Foss, striped starship

## How it works

`Sources/SpaceArtView.swift` is a single `ScreenSaverView` subclass. Two
`CALayer`s alternate: the incoming layer gets the next image and a slow
scale animation, then a `CATransaction` crossfades the two layers.
