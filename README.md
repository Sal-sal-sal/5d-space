# 5D Space

A collection of animated topographic backgrounds for Kitty.
The signature preset folds blue and green contour lines into shifting, angular shapes.
All five original Gaussian Wave presets still work under their existing names.

## Try it

Copy the contents of one preset folder into your Kitty shader directory.
For example, run these commands from the repository root to try 5D Space in a new window.

```sh
mkdir -p ~/.config/kitty/shaders
cp -R soft/. ~/.config/kitty/shaders/
kitty -o custom_shaders=5d-space
```

To keep it enabled, add `custom_shaders 5d-space` to `kitty.conf`.

| Folder | Preset | Appearance |
| --- | --- | --- |
| [soft](soft/) | `5d-space` or `gaussian-wave-soft` | Folded blue and green contours |
| [original](original/) | `gaussian-wave` | Original topographic map |
| [hard](hard/) | `gaussian-wave-hard` | Dense, sharp contours |
| [monochrome](monochrome/) | `gaussian-wave-mono` | Silvery folds |
| [monochrome-contours](monochrome-contours/) | `gaussian-wave-mono-contours` | Silvery folds with more contour lines |

Each folder includes the shader, its pipeline and the supporting `osaka-effects` files.
