import { Font } from '@react-pdf/renderer';

// Pretendard OTF (CDN) — 한글 풀세트
const BASE = 'https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/packages/pretendard/dist/public/static';

let registered = false;

export function registerFonts() {
  if (registered) return;
  Font.register({
    family: 'Pretendard',
    fonts: [
      { src: `${BASE}/Pretendard-Regular.otf`, fontWeight: 400 },
      { src: `${BASE}/Pretendard-Medium.otf`, fontWeight: 500 },
      { src: `${BASE}/Pretendard-SemiBold.otf`, fontWeight: 600 },
      { src: `${BASE}/Pretendard-Bold.otf`, fontWeight: 700 },
      { src: `${BASE}/Pretendard-ExtraBold.otf`, fontWeight: 800 },
    ],
  });
  // 한글이 글자 단위로 줄바꿈되지 않게 (단어 통째로 유지)
  Font.registerHyphenationCallback((word) => [word]);
  registered = true;
}
