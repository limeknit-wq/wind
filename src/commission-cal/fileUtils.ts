import { ALL_CONFIGS } from './configs';
import type { InsuranceConfig } from './types';

/**
 * 파일명에서 보험사 config를 자동 매칭
 * 파일명 패턴: 시책_생보_01_202602_삼성생명_작업_정혜원.xlsx
 */
export function identifyInsurance(filename: string): InsuranceConfig | null {
  // macOS 파일 시스템은 NFD(분해형) 유니코드를 사용하므로
  // NFC(조합형)로 정규화해야 한글 키워드 매칭이 동작한다
  const nfc = filename.normalize('NFC');

  // 정확한 보험사명 매칭 (긴 키워드 우선)
  const sorted = ALL_CONFIGS.flatMap(c =>
    c.fileKeywords.map(kw => ({ kw, config: c })),
  ).sort((a, b) => b.kw.length - a.kw.length);

  for (const { kw, config } of sorted) {
    if (nfc.includes(kw)) return config;
  }
  return null;
}

/** Worker 결과 ArrayBuffer → File 객체 변환 (서버 업로드용) */
export function arrayBufferToFile(
  buffer: ArrayBuffer,
  filename: string,
): File {
  const blob = new Blob([buffer], {
    type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  });
  return new File([blob], filename, { type: blob.type });
}
