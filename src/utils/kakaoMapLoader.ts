/**
 * 카카오 지도 JavaScript SDK 로더.
 * 처음 호출 시 <script> 한 번만 삽입, 이후 호출은 동일 Promise 재사용.
 *
 * 환경변수: VITE_KAKAO_JS_KEY (.env.local) — 클라이언트 노출 OK (도메인 제한 키)
 * 도메인 제한은 developers.kakao.com 앱 설정에서 등록 필요.
 *
 * services 라이브러리는 keyword/카테고리 검색·길찾기 시 필요. 일단 미사용이지만 로드 비용 작아 포함.
 */

declare global {
  interface Window {
    kakao: any;
  }
}

let loaderPromise: Promise<typeof window.kakao> | null = null;

export function loadKakaoMaps(): Promise<typeof window.kakao> {
  if (loaderPromise) return loaderPromise;

  loaderPromise = new Promise((resolve, reject) => {
    if (typeof window === 'undefined') {
      reject(new Error('window 없음'));
      return;
    }
    if (window.kakao && window.kakao.maps) {
      resolve(window.kakao);
      return;
    }
    const apiKey = import.meta.env.VITE_KAKAO_JS_KEY;
    if (!apiKey) {
      reject(new Error('VITE_KAKAO_JS_KEY 미설정 (.env.local 확인)'));
      return;
    }
    const script = document.createElement('script');
    script.src = `https://dapi.kakao.com/v2/maps/sdk.js?appkey=${apiKey}&autoload=false&libraries=services`;
    script.async = true;
    script.onerror = () => reject(new Error('카카오 지도 SDK 로드 실패'));
    script.onload = () => {
      window.kakao.maps.load(() => resolve(window.kakao));
    };
    document.head.appendChild(script);
  });

  return loaderPromise;
}
