/**
 * 청구금액 한글금액 변환 유틸.
 *
 * 내용증명/채권 청구 공문은 위변조 방지를 위해 금액을 한글로 병기한다.
 * 이 도메인 표기 관례상 백/천/만 단위의 '일'을 생략하지 않는다.
 *   예) 1,250,000 → 일백이십오만  (백이십오만 아님)
 */

const DIGITS = ['영', '일', '이', '삼', '사', '오', '육', '칠', '팔', '구'];
const SMALL_UNITS = ['', '십', '백', '천'];
const BIG_UNITS = ['', '만', '억', '조', '경'];

/** 4자리 이하 묶음을 한글로 변환 */
function convertGroup(num: number): string {
  let result = '';
  const s = String(num);
  const len = s.length;
  for (let i = 0; i < len; i++) {
    const digit = Number(s[i]);
    if (digit === 0) continue;
    const unitPos = len - 1 - i; // 0=일, 1=십, 2=백, 3=천
    result += DIGITS[digit] + SMALL_UNITS[unitPos];
  }
  return result;
}

/**
 * 숫자를 한글 금액으로 변환 (단위 '원' 미포함).
 * @example numberToKorean(1250000) // '일백이십오만'
 */
export function numberToKorean(amount: number): string {
  if (!Number.isFinite(amount)) return '';
  if (amount === 0) return '영';
  const negative = amount < 0;
  let n = Math.floor(Math.abs(amount));

  const groups: number[] = [];
  while (n > 0) {
    groups.push(n % 10000);
    n = Math.floor(n / 10000);
  }

  let result = '';
  for (let i = groups.length - 1; i >= 0; i--) {
    if (groups[i] === 0) continue;
    result += convertGroup(groups[i]) + BIG_UNITS[i];
  }
  return (negative ? '마이너스 ' : '') + result;
}

/** 입력 문자열에서 숫자만 추출 (콤마/공백/문자 제거) */
export function parseAmount(input: string | number | undefined | null): number {
  if (input == null) return 0;
  if (typeof input === 'number') return Math.floor(input);
  const digits = input.replace(/[^0-9]/g, '');
  return digits ? parseInt(digits, 10) : 0;
}

/** 천단위 콤마 표기 */
export function withComma(amount: number): string {
  if (!Number.isFinite(amount)) return '';
  return amount.toLocaleString('ko-KR');
}

/**
 * 공문용 청구금액 표기 문자열을 만든다.
 * @example formatClaimAmount(1250000) // '금 1,250,000원 정 (일백이십오만원)'
 */
export function formatClaimAmount(amount: number): string {
  if (!amount || amount <= 0) return '';
  return `금 ${withComma(amount)}원 정 (${numberToKorean(amount)}원)`;
}
