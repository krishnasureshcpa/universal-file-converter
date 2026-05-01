import React from 'react';
import {AbsoluteFill, interpolate, spring, useCurrentFrame, useVideoConfig} from 'remotion';

type VideoKind = 'howto' | 'marketing' | 'ad';

const scripts: Record<VideoKind, {title: string; subtitle: string; beats: string[]; cta: string}> = {
  howto: {
    title: 'Universal File Converter',
    subtitle: 'Convert existing files from your terminal, with verification before anything is replaced.',
    beats: [
      'Run videos-to-mp4 ~/Downloads',
      'Review files grouped by creation date',
      'Select all files or choose exact numbers',
      'Convert, verify, and keep originals by default',
      'Use --replace only when you want backup-and-replace behavior',
    ],
    cta: 'Install once. Convert safely whenever files arrive.',
  },
  marketing: {
    title: 'One command for messy downloads',
    subtitle: 'Videos, images, and audio normalized without guessing or opening every file.',
    beats: [
      'Finds eligible files automatically',
      'Groups by day, week, month, and age',
      'Uses ffprobe, ImageMagick, and sips for integrity checks',
      'Keeps originals unless you explicitly replace',
      'Ships as simple shell commands in ~/.local/bin',
    ],
    cta: 'A safer conversion workflow for real file libraries.',
  },
  ad: {
    title: 'Downloads folder chaos?',
    subtitle: 'Turn existing videos into MP4 with a verified terminal workflow.',
    beats: [
      'Scan',
      'Select',
      'Convert',
      'Verify',
      'Backup',
    ],
    cta: 'Run videos-to-mp4 today.',
  },
};

const palette = {
  bg: '#101418',
  panel: '#172026',
  text: '#eef4f8',
  muted: '#aebbc4',
  accent: '#42d392',
  blue: '#56a8ff',
  warn: '#ffce5c',
};

export const ConverterVideo: React.FC<{kind: VideoKind}> = ({kind}) => {
  const frame = useCurrentFrame();
  const {fps, durationInFrames, width, height} = useVideoConfig();
  const data = scripts[kind];
  const intro = spring({frame, fps, config: {damping: 18, stiffness: 80}});
  const progress = Math.min(1, frame / Math.max(1, durationInFrames - 90));
  const beatIndex = Math.min(data.beats.length - 1, Math.floor(progress * data.beats.length));
  const cursorOpacity = interpolate(frame % 40, [0, 20, 39], [1, 1, 0], {extrapolateRight: 'clamp'});
  const terminalScale = kind === 'ad' ? 0.92 : 1;

  return (
    <AbsoluteFill style={{background: palette.bg, color: palette.text, fontFamily: 'Inter, SF Pro Display, Arial, sans-serif'}}>
      <div style={{position: 'absolute', inset: 0, background: `linear-gradient(135deg, ${palette.bg}, #13251f 55%, #0f1823)`}} />
      <div style={{position: 'absolute', left: 80, right: 80, top: 70, display: 'flex', justifyContent: 'space-between', alignItems: 'center'}}>
        <div style={{fontSize: 26, color: palette.muted}}>universal-file-converter</div>
        <div style={{fontSize: 22, color: palette.accent}}>verified terminal conversions</div>
      </div>
      <div style={{position: 'absolute', left: 90, right: 90, top: kind === 'ad' ? 160 : 150}}>
        <h1 style={{fontSize: kind === 'ad' ? 76 : 88, lineHeight: 1.02, margin: 0, opacity: intro, transform: `translateY(${(1 - intro) * 30}px)`}}>
          {data.title}
        </h1>
        <p style={{fontSize: kind === 'ad' ? 34 : 38, lineHeight: 1.25, color: palette.muted, maxWidth: kind === 'ad' ? 820 : 1120}}>
          {data.subtitle}
        </p>
      </div>
      <div
        style={{
          position: 'absolute',
          left: kind === 'ad' ? 70 : 110,
          right: kind === 'ad' ? 70 : 110,
          bottom: kind === 'ad' ? 190 : 170,
          minHeight: kind === 'ad' ? 390 : 430,
          background: palette.panel,
          border: '1px solid rgba(255,255,255,0.12)',
          borderRadius: 8,
          overflow: 'hidden',
          transform: `scale(${terminalScale})`,
          transformOrigin: 'center bottom',
          boxShadow: '0 30px 90px rgba(0,0,0,0.35)',
        }}
      >
        <div style={{height: 56, display: 'flex', alignItems: 'center', gap: 12, padding: '0 22px', background: 'rgba(255,255,255,0.05)'}}>
          <span style={{width: 14, height: 14, borderRadius: 99, background: '#ff5f57'}} />
          <span style={{width: 14, height: 14, borderRadius: 99, background: '#ffbd2e'}} />
          <span style={{width: 14, height: 14, borderRadius: 99, background: '#28c840'}} />
          <span style={{marginLeft: 18, color: palette.muted, fontSize: 20}}>~/Downloads</span>
        </div>
        <div style={{padding: kind === 'ad' ? 28 : 34, fontFamily: 'SFMono-Regular, Menlo, Consolas, monospace', fontSize: kind === 'ad' ? 30 : 32, lineHeight: 1.55}}>
          <div><span style={{color: palette.accent}}>$</span> videos-to-mp4 ~/Downloads</div>
          <div style={{color: palette.blue, marginTop: 14}}>Eligible files grouped by creation date</div>
          <div style={{color: palette.muted}}>1. camera-export.mov</div>
          <div style={{color: palette.muted}}>2. screen-recording.webm</div>
          <div style={{color: palette.warn, marginTop: 14}}>Convert all, selected, or quit? [a / 1,3,5-8 / q]</div>
          <div style={{marginTop: 18}}>
            <span style={{color: palette.accent}}>{data.beats[beatIndex]}</span>
            <span style={{opacity: cursorOpacity}}>_</span>
          </div>
        </div>
      </div>
      <div style={{position: 'absolute', left: 90, right: 90, bottom: 70, display: 'flex', alignItems: 'center', justifyContent: 'space-between'}}>
        <div style={{width: width > height ? 760 : 520, height: 10, borderRadius: 99, background: 'rgba(255,255,255,0.15)', overflow: 'hidden'}}>
          <div style={{width: `${progress * 100}%`, height: '100%', background: palette.accent}} />
        </div>
        <div style={{fontSize: kind === 'ad' ? 28 : 30, color: palette.text}}>{data.cta}</div>
      </div>
    </AbsoluteFill>
  );
};
