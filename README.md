# Universal File Converter Commands

This package installs terminal commands that find convertible files, group them by creation date, show an interactive selection list, convert the selected files, and verify the converted output without opening or playing it.

Current commands:

- `videos-to-mp4`
- `images-to-png`
- `audio-to-mp3`
- `files-to-format`

Included video kit:

- Remotion scaffold for how-to videos, marketing videos, and ads
- Storyboards and narration drafts in `video/storyboards/`
- FFmpeg fallback renderer when Remotion dependencies are unavailable

The design goal is safety first:

- Originals are kept by default.
- Converted files are written next to the original.
- Outputs are verified with metadata/probe tools before being accepted.
- Failed outputs are removed.
- `--replace` is opt-in and backs up originals under `.conversion-backups`.

## Quick Start

```bash
videos-to-mp4 ~/Downloads
images-to-png ~/Downloads --recursive
audio-to-mp3 ~/Music/imports --all
```

The command lists eligible files grouped by creation date:

```text
Eligible files for video:mp4 in /Users/me/Downloads

Friday, 2026-05-01 (today)
    1. [244M] /Users/me/Downloads/sample.mov
    2. [918M] /Users/me/Downloads/camera-export.mkv

Monday, 2026-04-27 (last 1 weeks)
    3. [52M] /Users/me/Downloads/clip.webm

Convert all, selected, or quit? [a / 1,3,5-8 / q]:
```

Selection options:

- `a` converts every listed file.
- `1,3,5-8` converts only those file numbers.
- `q` quits without changing anything.

## Install

Install to `~/.local/bin`, which is already loaded by the optimized shell config:

```bash
./install.sh
```

Manual install:

```bash
chmod u+x universal-file-converter.sh
ln -sf "$PWD/universal-file-converter.sh" "$HOME/.local/bin/videos-to-mp4"
ln -sf "$PWD/universal-file-converter.sh" "$HOME/.local/bin/images-to-png"
ln -sf "$PWD/universal-file-converter.sh" "$HOME/.local/bin/audio-to-mp3"
ln -sf "$PWD/universal-file-converter.sh" "$HOME/.local/bin/files-to-format"
```

Reload your shell:

```bash
source ~/.bashrc
# or
source ~/.zshrc
```

Verify:

```bash
videos-to-mp4 --help
images-to-png --help
audio-to-mp3 --help
```

## Create How-To, Marketing, and Ad Videos

This repo includes a `video/` kit for generating product videos about the converter itself.

Use it when you need:

- A how-to walkthrough for `videos-to-mp4`, `images-to-png`, or `audio-to-mp3`
- A marketing explainer for the converter workflow
- A short square ad for social/product launch use

### Remotion Workflow

```bash
cd video
npm install
npm run preview
npm run render:howto
npm run render:marketing
npm run render:ad
```

Rendered MP4 files are saved in:

```text
video/out/
```

### FFmpeg Fallback

If Remotion dependencies are not installed or you just need a quick MP4:

```bash
cd video
bash scripts/render-ffmpeg-fallback.sh all
```

The fallback creates valid MP4 files for:

- `howto`
- `marketing`
- `ad`

### Video Integrity Check

Verify rendered videos without playing them:

```bash
ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 video/out/universal-file-converter-howto.mp4
```

More details:

```bash
cat video/README.md
```

## Download and Install From Anywhere

If this directory is copied or downloaded to another machine:

```bash
cd universal-file-converter
chmod u+x universal-file-converter.sh
mkdir -p "$HOME/.local/bin"
ln -sf "$PWD/universal-file-converter.sh" "$HOME/.local/bin/videos-to-mp4"
ln -sf "$PWD/universal-file-converter.sh" "$HOME/.local/bin/images-to-png"
ln -sf "$PWD/universal-file-converter.sh" "$HOME/.local/bin/audio-to-mp3"
ln -sf "$PWD/universal-file-converter.sh" "$HOME/.local/bin/files-to-format"
```

Make sure `~/.local/bin` is in your shell PATH:

```bash
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc ;;
esac
```

For Zsh users:

```bash
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc ;;
esac
```

## Commands

### `videos-to-mp4`

Finds non-MP4 video files and converts selected items to `.mp4`.

Supported input extensions:

```text
mov mkv avi webm m4v flv wmv mpg mpeg mts m2ts 3gp ogv ts
```

Example:

```bash
videos-to-mp4 ~/Downloads
```

Recursive:

```bash
videos-to-mp4 ~/Downloads --recursive
```

Convert everything without prompting:

```bash
videos-to-mp4 ~/Downloads --all
```

### `images-to-png`

Finds non-PNG image files and converts selected items to `.png`.

Supported input extensions:

```text
jpg jpeg heic heif webp gif bmp tiff tif svg avif ico
```

Example:

```bash
images-to-png ~/Pictures/imports
```

### `audio-to-mp3`

Finds non-MP3 audio files and converts selected items to `.mp3`.

Supported input extensions:

```text
wav aiff aif flac m4a ogg opus wma aac caf
```

Example:

```bash
audio-to-mp3 ~/Downloads/audio --recursive
```

### `files-to-format`

Generic entry point for the same converter engine.

Examples:

```bash
files-to-format --type video --target mp4 ~/Downloads
files-to-format --type image --target png ~/Pictures
files-to-format --type audio --target mp3 ~/Music
```

## Options

```text
--recursive, -r   Scan subdirectories too.
--all, -a         Convert all eligible files without interactive selection.
--yes, -y         Same as --all.
--replace         Move originals into .conversion-backups after verified conversion.
--dry-run         Show what would be converted without writing files.
--help, -h        Show command help.
```

## Safety and Revert Behavior

By default, the converter does not delete or move originals.

For example:

```text
clip.mov  ->  clip.mp4
```

Both files remain.

If a conversion fails:

- The incomplete temp output is removed.
- The original file remains untouched.
- The command reports the failure.

When using `--replace`, the converter still verifies the new output first. Only after verification succeeds does it move the original into:

```text
.conversion-backups/
```

If verification fails, replacement never happens.

This means the original format is always available for recovery.

## Integrity Verification

The command verifies output without playing media.

### Video Verification

Uses `ffprobe` to confirm:

- The output file can be parsed.
- Duration is greater than zero.
- At least one video stream exists.

This catches many broken downloads, corrupt transcodes, and empty outputs.

### Image Verification

Uses ImageMagick `magick identify` when available, otherwise macOS `sips`, to confirm:

- The output file can be parsed.
- Width is greater than zero.
- Height is greater than zero.

### Audio Verification

Uses `ffprobe` to confirm:

- The output file can be parsed.
- Duration is greater than zero.
- At least one audio stream exists.

## Requirements

Recommended:

```bash
brew install ffmpeg imagemagick
```

Required by command:

- `videos-to-mp4`: `ffmpeg` and `ffprobe`
- `audio-to-mp3`: `ffmpeg` and `ffprobe`
- `images-to-png`: ImageMagick `magick` or macOS `sips`

macOS includes `sips` by default.

## Date Grouping

Files are grouped by creation date where the system exposes it. On filesystems that do not expose creation time, the command falls back to modification time.

Each group includes:

- Day name
- Date
- Relative period, such as `today`, `yesterday`, `last 3 days`, `last 2 weeks`, `last 4 months`, or `older than 1 year`

This makes it easier to handle newly downloaded files first.

## Examples

Convert recent non-MP4 videos in Downloads:

```bash
videos-to-mp4 ~/Downloads
```

Scan all nested folders under Downloads:

```bash
videos-to-mp4 ~/Downloads --recursive
```

Preview eligible image conversions:

```bash
images-to-png ~/Downloads --dry-run
```

Convert all eligible audio files:

```bash
audio-to-mp3 ~/Downloads --recursive --all
```

Convert videos and move originals to backup after verification:

```bash
videos-to-mp4 ~/Downloads --replace
```

## Recommended Shell Helpers

The command works well with:

```bash
shx ./some-script.sh
```

`shx` is provided by `~/.ai-shell-common.sh` as a safe wrapper for shell scripts:

- Confirms the script exists.
- Confirms it is readable.
- Runs with `bash` if it is not executable.
- Suggests `chmod u+x script.sh` when needed.

## Troubleshooting

### `command not found: videos-to-mp4`

Check:

```bash
echo "$PATH"
ls -la ~/.local/bin/videos-to-mp4
```

Fix:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

Add permanently to `~/.bashrc` or `~/.zshrc`.

### `ffmpeg is required`

Install:

```bash
brew install ffmpeg
```

### `Output failed video integrity check`

The input may be corrupt, incomplete, DRM-protected, or unsupported by your installed `ffmpeg`.

The original file remains untouched unless you explicitly used `--replace`, and even then replacement does not happen unless verification succeeds.

### Output filename already exists

The converter never overwrites existing converted files. It creates a unique name:

```text
video.mp4
video.converted-1.mp4
video.converted-2.mp4
```

## Extending the Command

The script has a generic mode:

```bash
files-to-format --type video --target mp4
```

To add another class, edit:

```bash
universal-file-converter.sh
```

Add:

- Extension list
- Eligibility rule
- Conversion command
- Verification function

Keep the same safety model:

1. Convert to a temp file.
2. Verify the temp file.
3. Move temp file into final output path.
4. Only then consider replacing/moving the original.
