/**
 * 한국 전화번호 포맷팅 유틸.
 *
 * 입력: 임의 문자열 (숫자/하이픈/공백 등 혼합 가능)
 * 출력: 패턴에 맞는 경우 표준 dash 포맷, 아니면 입력 그대로
 *
 * 지원 패턴:
 * - 휴대폰 11자리: 010/011/016/017/018/019 → 010-XXXX-XXXX
 * - 서울 10자리 (02 + 8자리) → 02-XXXX-XXXX
 * - 서울 9자리 (02 + 7자리) → 02-XXX-XXXX
 * - 지역번호 3자리 11자리 (031~064 등) → 0XX-XXXX-XXXX
 * - 지역번호 3자리 10자리 → 0XX-XXX-XXXX
 * - 대표번호 8자리 (1588/1577 등) → 1XXX-XXXX
 *
 * 출처: Flutter 프로젝트 formatPhoneNumber 함수 TS 포팅
 */
export function formatPhoneNumber(phoneNumber: string): string {
  const digits = phoneNumber.replace(/\D/g, '');

  // 휴대폰 11자리 (010/011/016/017/018/019)
  if (/^01[016789]\d{8}$/.test(digits)) {
    return `${digits.slice(0, 3)}-${digits.slice(3, 7)}-${digits.slice(7)}`;
  }
  // 02 + 8자리 (서울 10자리)
  if (/^02\d{8}$/.test(digits)) {
    return `${digits.slice(0, 2)}-${digits.slice(2, 6)}-${digits.slice(6)}`;
  }
  // 02 + 7자리 (서울 9자리)
  if (/^02\d{7}$/.test(digits)) {
    return `${digits.slice(0, 2)}-${digits.slice(2, 5)}-${digits.slice(5)}`;
  }
  // 지역번호 3자리 + 8자리 (031~064 계열, 11자리)
  if (/^0[3-6][1-5]\d{8}$/.test(digits)) {
    return `${digits.slice(0, 3)}-${digits.slice(3, 7)}-${digits.slice(7)}`;
  }
  // 지역번호 3자리 + 7자리 (10자리)
  if (/^0[3-6][1-5]\d{7}$/.test(digits)) {
    return `${digits.slice(0, 3)}-${digits.slice(3, 6)}-${digits.slice(6)}`;
  }
  // 대표번호 8자리 (1588/1577/1544 등)
  if (/^1\d{3}\d{4}$/.test(digits)) {
    return `${digits.slice(0, 4)}-${digits.slice(4)}`;
  }
  return phoneNumber;
}

/** 임의 입력에서 숫자만 추출. 백엔드 저장/CODEF 호출용. */
export function stripPhoneNumber(phoneNumber: string): string {
  return (phoneNumber ?? '').replace(/\D/g, '');
}

/**
 * input onChange 핸들러 헬퍼 — 사용자가 입력하는 즉시 숫자만 남기고 자동 포맷.
 * 형식에 안 맞으면 digits 그대로 (사용자가 입력 중일 수 있음).
 */
export function handlePhoneInput(value: string): string {
  const digits = value.replace(/\D/g, '');
  if (!digits) return '';
  const formatted = formatPhoneNumber(digits);
  // 패턴 안 맞으면 (입력 중간 단계) digits 만 반환
  return formatted === digits ? digits : formatted;
}
