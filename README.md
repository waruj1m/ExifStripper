# ExifStripper

ExifStripper creates metadata-stripped copies of photos while leaving the original files untouched.

Author: Polyphasic Devs  
Website: https://polyphasicdevs.com

## Versions

- `strip-photo-metadata.macos.zsh`: original macOS zsh version.
- `strip-photo-metadata.linux.bash`: Linux Bash version adapted for this machine.

Both versions use ImageMagick's `magick` command to remove image metadata.

## Usage

macOS:

```sh
./strip-photo-metadata.macos.zsh -o ~/Desktop/metadata-stripped ~/Pictures/ToPost
```

Linux:

```sh
./strip-photo-metadata.linux.bash -o ~/Downloads/metadata-stripped ~/Downloads
```

If `-o` is omitted, the macOS version writes to `~/Desktop/metadata-stripped` and the Linux version writes to `~/Downloads/metadata-stripped`.

Supported formats: JPG, JPEG, PNG, HEIC, HEIF, TIFF, and WEBP.
