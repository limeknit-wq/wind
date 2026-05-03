// 보고서 공통 유틸: 나이/날짜 계산, 포맷팅.

/** YYYYMMDD → 만 나이 (소수점 1자리) */
export function calculateAge(birthDateYmd: string, today = new Date()): number {
  if (!/^\d{8}$/.test(birthDateYmd)) return 0;
  const y = +birthDateYmd.slice(0, 4);
  const m = +birthDateYmd.slice(4, 6);
  const d = +birthDateYmd.slice(6, 8);
  const birth = new Date(y, m - 1, d);
  const diffMs = today.getTime() - birth.getTime();
  const ageYears = diffMs / (365.25 * 24 * 60 * 60 * 1000);
  return Math.round(ageYears * 10) / 10;
}

/**
 * 보험 상령일 — 만 나이 + 6개월 경과 시점부터 보험나이가 1살 올라감.
 * 즉 birth + (만나이*1년) + 6개월. 다음 상령일은 그 이후 첫 상령일.
 */
export function calculateInsuredAgeDate(birthDateYmd: string, today = new Date()): string {
  if (!/^\d{8}$/.test(birthDateYmd)) return '';
  const y = +birthDateYmd.slice(0, 4);
  const m = +birthDateYmd.slice(4, 6);
  const d = +birthDateYmd.slice(6, 8);
  const birth = new Date(y, m - 1, d);

  // 만 나이
  let fullAge = today.getFullYear() - birth.getFullYear();
  const m0 = today.getMonth() - birth.getMonth();
  if (m0 < 0 || (m0 === 0 && today.getDate() < birth.getDate())) fullAge--;

  // 다가오는 상령일: birth + (fullAge*1년 + 6개월)
  const candidate = new Date(birth);
  candidate.setFullYear(birth.getFullYear() + fullAge);
  candidate.setMonth(candidate.getMonth() + 6);

  // 그게 이미 지났으면 +1년
  if (candidate.getTime() < today.getTime()) {
    candidate.setFullYear(candidate.getFullYear() + 1);
  }

  return formatDateKor(candidate);
}

/** Date → "2026년 11월 07일" */
export function formatDateKor(d: Date): string {
  return `${d.getFullYear()}년 ${pad2(d.getMonth() + 1)}월 ${pad2(d.getDate())}일`;
}

/** "YYYYMMDD" → "2026년 03월 27일" */
export function formatYmdKor(ymd: string): string {
  if (!/^\d{8}$/.test(ymd)) return ymd ?? '';
  return `${ymd.slice(0, 4)}년 ${ymd.slice(4, 6)}월 ${ymd.slice(6, 8)}일`;
}

/** "YYYY" + "MMDD" 또는 "YYYYMMDD" 등을 8자리 YMD 문자열로 합쳐줌 */
export function joinYmd(year?: string, mmddOrFull?: string): string {
  if (!year) return '';
  if (!mmddOrFull) return year;
  if (mmddOrFull.length === 8) return mmddOrFull;
  if (mmddOrFull.length === 4) return year + mmddOrFull;
  return year + mmddOrFull;
}

function pad2(n: number): string {
  return String(n).padStart(2, '0');
}

/** 오늘 날짜 한글 표기 */
export function todayKor(): string {
  return formatDateKor(new Date());
}
