/**
 * 다음(카카오) 우편번호 서비스를 이용한 주소 검색
 * https://postcode.map.daum.net/guide
 *
 * 사용법:
 *   import { openAddressSearch } from '../../utils/addressSearch';
 *   openAddressSearch((addr) => setAddress(addr));
 */

declare global {
  interface Window {
    daum: {
      Postcode: new (opts: {
        oncomplete: (data: DaumPostcodeResult) => void;
      }) => { open: () => void };
    };
  }
}

interface DaumPostcodeResult {
  zonecode: string;      // 우편번호
  address: string;       // 기본 주소 (도로명/지번)
  roadAddress: string;   // 도로명 주소
  jibunAddress: string;  // 지번 주소
  buildingName: string;  // 건물명
  apartment: string;     // 아파트 여부 (Y/N)
}

export interface AddressResult {
  zipCode: string;
  address: string;
  roadAddress: string;
  jibunAddress: string;
  buildingName: string;
}

const SCRIPT_URL = 'https://t1.daumcdn.net/mapjsapi/bundle/postcode/prod/postcode.v2.js';

let scriptLoaded = false;

function loadScript(): Promise<void> {
  if (scriptLoaded && window.daum?.Postcode) return Promise.resolve();
  return new Promise((resolve, reject) => {
    const existing = document.querySelector(`script[src="${SCRIPT_URL}"]`);
    if (existing) {
      existing.addEventListener('load', () => {
        scriptLoaded = true;
        resolve();
      });
      return;
    }
    const script = document.createElement('script');
    script.src = SCRIPT_URL;
    script.onload = () => {
      scriptLoaded = true;
      resolve();
    };
    script.onerror = () => reject(new Error('다음 우편번호 스크립트 로드 실패'));
    document.head.appendChild(script);
  });
}

/**
 * 다음 주소 검색 팝업을 열고 선택 결과를 콜백으로 반환합니다.
 */
export async function openAddressSearch(
  onComplete: (result: AddressResult) => void,
): Promise<void> {
  await loadScript();
  new window.daum.Postcode({
    oncomplete(data: DaumPostcodeResult) {
      onComplete({
        zipCode: data.zonecode,
        address: data.address,
        roadAddress: data.roadAddress,
        jibunAddress: data.jibunAddress,
        buildingName: data.buildingName,
      });
    },
  }).open();
}
