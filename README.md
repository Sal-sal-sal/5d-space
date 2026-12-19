# 5D Gaussian (5D Space)

The original 5D Space project with angular, folded contours and five earlier Gaussian Wave presets.

[Project page](https://saladin-fun-staff.vercel.app/fun_staff/5d-gaussian/) · [Download shader ZIP](https://saladin-fun-staff.vercel.app/fun_staff/5d-gaussian.zip)

![5D Gaussian running in Kitty](preview.webp)

## Requirements

- Kitty 0.51.1 is the tested baseline on macOS. Other builds need Kitty’s Slang custom shader support.
- Use a shell and Git for the clone commands, or a ZIP extractor for the downloadable bundle.
- Kitty compiles the included shader files when it loads the pipeline. No external shader compiler is required.

[Kitty custom shader documentation](https://sw.kovidgoyal.net/kitty/custom-shaders/)

## Try in a new window

```sh
git clone https://github.com/Sal-sal-sal/5d-space.git
cd 5d-space
kitty -o "custom_shaders=$PWD/soft/5d-space.pipeline"
```

The absolute path loads the pipeline from the checkout and leaves `kitty.conf` as it is.
For a ZIP download, extract it into an empty directory and run `kitty -o "custom_shaders=$PWD/5d-space.pipeline"` from the extracted folder.

## Install by preset name

From the repository root, copy the pipeline and its support files into the active Kitty shader directory.
If a file already exists, `cp -Ri` asks before replacing it.
Review differences before replacing a customized file.

```sh
kitty_dir="${KITTY_CONFIG_DIRECTORY:-${XDG_CONFIG_HOME:-$HOME/.config}/kitty}"
mkdir -p "$kitty_dir/shaders"
cp -Ri soft/. "$kitty_dir/shaders/"
kitty -o custom_shaders=5d-space
```

For an extracted ZIP, copy the contents of the extracted folder instead of `soft/.`.
Install alternate presets from their folders if this project lists them below.

## Enable at startup

Set the following line in `kitty.conf` inside the active Kitty configuration directory.

```text
custom_shaders 5d-space
```

Replace an existing `custom_shaders` setting if you want this preset to take its place.
The change takes effect in a new Kitty process.
To disable it, remove the line or restore your previous setting and open Kitty again.

## Presets

| Source folder | Preset | Style |
| --- | --- | --- |
| [soft](soft/) | `5d-space` | Signature blue and green folds |
| [soft](soft/) | `gaussian-wave-soft` | Signature pattern with its original name |
| [original](original/) | `gaussian-wave` | Original topographic map |
| [hard](hard/) | `gaussian-wave-hard` | Dense contours |
| [monochrome](monochrome/) | `gaussian-wave-mono` | Silvery folds |
| [monochrome-contours](monochrome-contours/) | `gaussian-wave-mono-contours` | Silvery folds with denser contours |

Each directory is a complete bundle.
To try another one directly, substitute its source folder and preset in the launch command.
The newer Gaussian Noise project lives in [its own repository](https://github.com/Sal-sal-sal/gaussian-noise).

## Configure

Open the installed `5d-space.pipeline` and edit `var float SPREAD = 1.0`.
Start a new Kitty process to see the change.
Alternatively, run the included helper with Python 3 available.

```sh
./bin/kitty-spread 5d-space 2.0 --open
./bin/kitty-spread 5d-space
./bin/kitty-spread 5d-space 1.0 --open
```

The first command sets a wide spread and opens a new window.
The second reads the setting and the last restores the default.
The helper saves the value per preset.
See [spread examples](docs/spread.png).

| Setting | Values | Effect |
| --- | --- | --- |
| `SPREAD` | 0.5–2.5 | 1.0 keeps the default framing. Try 2.0 for more coverage toward the top and sides. |

## Verify and troubleshoot

Try the launch command with debug output.

```sh
kitty --debug-rendering -o "custom_shaders=$PWD/soft/5d-space.pipeline"
```

Confirm that the pipeline loads and the background appears behind normal terminal text.

- **No effect.** Check kitty --version, then try the absolute pipeline command. A relative preset name only works after installation in the active Kitty shader directory.
- **Missing shader.** Keep the dependency folders beside the pipeline. Open a fresh Kitty process with --debug-rendering to inspect shader errors.
- **Config change appears ignored.** Start a new Kitty process after editing a pipeline or kitty.conf. Check for duplicate custom_shaders settings and config includes.
- **Background is faint.** Try setting background_opacity to 1 for a quick comparison. Terminal opacity and theme colors affect how the shader looks.

## Agent skill

Use the [Kitty shader installation skill](https://saladin-fun-staff.vercel.app/fun_staff/skill/) for project selection, prerequisite checks, installation and verification.

## Contributing

Pull requests and issues are welcome.
See [CONTRIBUTING.md](CONTRIBUTING.md) for what to include.
