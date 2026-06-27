/**
 * 개인정보 마스킹 유틸.
 *
 * 발송완료 등 외부로 나간 통지 문서는 화면에서 수신인 개인정보를 마스킹해 노출한다.
 * (발송완료 문서 삭제불가 정책과 함께 감사·컴플라이언스 요구사항)
 */

/** 이름 마스킹: 홍길동 → 홍*동, 김철 → 김*  */
export function maskName(name: string | undefined | null): string {
  const v = (name || '').trim();
  if (!v) return '';
  if (v.length <= 1) return v;
  if (v.length === 2) return v[0] + '*';
  return v[0] + '*'.repeat(v.length - 2) + v[v.length - 1];
}

/** 주소 마스킹: 행정구역(시/도·시군구·읍면동)까지만 남기고 상세주소를 가린다. */
export function maskAddress(address: string | undefined | null): string {
  const v = (address || '').trim();
  if (!v) return '';
  const tokens = v.split(/\s+/);
  if (tokens.length <= 3) return tokens.join(' ');
  return tokens.slice(0, 3).join(' ') + ' ****';
}

/** 전화번호 마스킹: 010-1234-5678 → 010-****-5678 */
export function maskPhone(phone: string | undefined | null): string {
  const v = (phone || '').trim();
  if (!v) return '';
  const digits = v.replace(/[^0-9]/g, '');
  if (digits.length < 7) return v;
  const head = digits.slice(0, 3);
  const tail = digits.slice(-4);
  return `${head}-****-${tail}`;
}
