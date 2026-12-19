# Gaussian Wave for Kitty

This repository keeps the original Gaussian Wave shader alongside three smoother variants.

## Versions

- `original/` contains the original colored topographic Gaussian Wave.
- `soft/` contains a smoother colored version with broader forms and fewer fine details.
- `hard/` contains sharper, denser topographic contours.
- `monochrome/` contains a very soft black-and-white version.
- `monochrome-contours/` contains a black-and-white version with more visible contour lines.

Each directory is a complete shader bundle. It includes its Kitty `.pipeline`, `.slang` shader, and the three shared Osaka effects needed by the pipeline.

## Install

Copy the contents of one version directory into `~/.config/kitty/shaders/`.

Enable that version in `kitty.conf` with `custom_shaders <version-name>.pipeline`, or launch Kitty with `kitty -o custom_shaders=<version-name>.pipeline`.

The original files remain unchanged in `original/`.
