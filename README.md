# 5D Space

Animated topographic backgrounds for Kitty.
Choose the folded 5D Space pattern or one of six smooth Gaussian Noise presets.
All presets leave syntax colors intact and soften the background behind text.

## Install

Use a version of Kitty with Slang custom shaders.
These commands install both collections and the optional Python 3 helper.
If you have customized any pipeline files, save a copy before reinstalling.

```sh
git clone https://github.com/Sal-sal-sal/5d-space.git
cd 5d-space
mkdir -p ~/.config/kitty/shaders ~/.local/bin
for folder in gaussian-noise original soft hard monochrome monochrome-contours; do
    cp -R "$folder/." ~/.config/kitty/shaders/
done
install -m 755 bin/kitty-spread ~/.local/bin/kitty-spread
kitty -o custom_shaders=gaussian-noise-silk
```

To enable a preset at startup, put `custom_shaders gaussian-noise-silk` in `kitty.conf`.
Replace the name with any preset below.

## Adjust wave spread

Try `2.0` to bring the waves into the upper part of the window.
Larger values widen the ridges and move the upper wave toward the top edge.
The lower wave stays in view.
The animation speed stays the same.

```sh
kitty-spread gaussian-noise 2.0 --open
```

The helper saves the value for that preset only.
`--open` launches a new Kitty window with the updated shader.
Existing windows keep their current rendering until the shader is reloaded.
If `~/.local/bin` is outside your PATH, run `~/.local/bin/kitty-spread` instead.

| Value | Layout |
| --- | --- |
| `0.5` | Narrowest band |
| `1.0` | Original layout and default |
| `1.5` | More room between the waves |
| `2.0` | Wide coverage toward the top and sides |
| `2.5` | Widest spread |

![Gaussian Noise rendered in Kitty at 0.5, 1.0, 2.0 and 2.5](docs/spread.png)

Any decimal value from 0.5 through 2.5 works.
Use the exact preset name, including any suffix.

```sh
# Read the current value
kitty-spread gaussian-noise

# Change a single preset without opening a window
kitty-spread gaussian-noise-mono-soft 1.75

# Restore the original spread and try it
kitty-spread gaussian-noise 1.0 --open
```

### Manual setup

You can also edit the first setting in the preset's pipeline file, for example [gaussian-noise.pipeline](gaussian-noise/gaussian-noise.pipeline).
The default installed path is `~/.config/kitty/shaders/gaussian-noise.pipeline`.
Change the existing line to the desired value.

```text
var float SPREAD = 2.0
```

Save the file and run `kitty -o custom_shaders=gaussian-noise`.
Each pipeline has its own setting, including the two names for 5D Space.

## Gaussian Noise

[Gaussian Noise](gaussian-noise/) uses a continuous, Gaussian-filtered wave field with an 80-second loop.
The monochrome versions desaturate the background while preserving terminal colors.

| Surface | Blue and mint | Black and white |
| --- | --- | --- |
| Smooth contour lines | `gaussian-noise` | `gaussian-noise-mono` |
| Broad ribbons of light | `gaussian-noise-silk` | `gaussian-noise-mono-silk` |
| Soft glow without lines | `gaussian-noise-soft` | `gaussian-noise-mono-soft` |

![All six Gaussian Noise presets in Kitty](docs/variants.png)

## 5D Space and Gaussian Wave

The earlier presets still work under their original names.

| Folder | Preset | Appearance |
| --- | --- | --- |
| [soft](soft/) | `5d-space` or `gaussian-wave-soft` | Folded blue and green contours |
| [original](original/) | `gaussian-wave` | Original topographic map |
| [hard](hard/) | `gaussian-wave-hard` | Dense, sharp contours |
| [monochrome](monochrome/) | `gaussian-wave-mono` | Silvery folds |
| [monochrome-contours](monochrome-contours/) | `gaussian-wave-mono-contours` | Silvery folds with more contour lines |
