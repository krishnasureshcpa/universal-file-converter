# Video Kit

This folder contains a Remotion video scaffold for creating:

- How-to videos
- Marketing videos
- Short ads

It is designed specifically for Universal File Converter and its commands:

- `videos-to-mp4`
- `images-to-png`
- `audio-to-mp3`
- `files-to-format`

## Render With Remotion

Install dependencies:

```bash
cd video
npm install
```

Preview:

```bash
npm run preview
```

Render:

```bash
npm run render:howto
npm run render:marketing
npm run render:ad
npm run render:all
```

Outputs are written to:

```text
video/out/
```

## Render Without Remotion

If Remotion dependencies are unavailable, use the FFmpeg fallback:

```bash
cd video
npm run render:fallback
```

Or directly:

```bash
bash scripts/render-ffmpeg-fallback.sh all
```

This creates simple but valid MP4 videos with product text, command examples, and call-to-action messaging.

## Storyboards

Storyboards and narration drafts are in:

```text
video/storyboards/
```

Files:

- `HOWTO.md`
- `MARKETING.md`
- `AD.md`

## Quality Check

Verify a rendered MP4 without playing it:

```bash
ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 video/out/universal-file-converter-howto.mp4
```

If `ffprobe` returns a positive duration, the file container is parseable and has a valid duration.

