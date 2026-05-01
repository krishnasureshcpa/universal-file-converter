import React from 'react';
import {Composition} from 'remotion';
import {ConverterVideo} from './UniversalFileConverterVideo';

export const RemotionRoot: React.FC = () => {
  return (
    <>
      <Composition
        id="HowTo"
        component={ConverterVideo}
        durationInFrames={900}
        fps={30}
        width={1920}
        height={1080}
        defaultProps={{kind: 'howto'}}
      />
      <Composition
        id="Marketing"
        component={ConverterVideo}
        durationInFrames={720}
        fps={30}
        width={1920}
        height={1080}
        defaultProps={{kind: 'marketing'}}
      />
      <Composition
        id="Ad"
        component={ConverterVideo}
        durationInFrames={450}
        fps={30}
        width={1080}
        height={1080}
        defaultProps={{kind: 'ad'}}
      />
    </>
  );
};
