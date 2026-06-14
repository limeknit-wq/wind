import { Font } from '@react-pdf/renderer';

/**
 * react-pdf 폰트 등록.
 *
 * <p>NanumGothic 사용 — KS X 1001 한자 풀세트 포함 (60갑자/오행/명리학 한자 안전).
 * Pretendard 는 한자 글리프 미포함이라 사주풀이 페이지에서 한자가 깨짐 → NanumGothic 으로 통일.
 *
 * <p>로컬 OTF (public/fonts/nanum/) — CDN 의존성 제거.
 *
 * <h3>weight 매핑 (Pretendard 5단계 → NanumGothic 4단계)</h3>
 * <ul>
 *   <li>300 / 400 / 500 → NanumGothic Regular</li>
 *   <li>600 / 700      → NanumGothic Bold</li>
 *   <li>800            → NanumGothic ExtraBold</li>
 * </ul>
 * Light 도 등록은 해두지만(300) 거의 사용 안 함.
 */

const BASE = '/fonts/nanum';

let registered = false;

export function registerFonts() {
  if (registered) return;
  Font.register({
    family: 'NanumGothic',
    fonts: [
      { src: `${BASE}/NanumGothicLight.otf`,      fontWeight: 300 },
      { src: `${BASE}/NanumGothic.otf`,           fontWeight: 400 },
      { src: `${BASE}/NanumGothic.otf`,           fontWeight: 500 }, // Medium 없음 — Regular 재사용
      { src: `${BASE}/NanumGothicBold.otf`,       fontWeight: 600 }, // SemiBold 없음 — Bold 재사용
      { src: `${BASE}/NanumGothicBold.otf`,       fontWeight: 700 },
      { src: `${BASE}/NanumGothicExtraBold.otf`,  fontWeight: 800 },
    ],
  });
  // 한글이 글자 단위로 줄바꿈되지 않게 (단어 통째로 유지)
  Font.registerHyphenationCallback((word) => [word]);
  registered = true;
}
