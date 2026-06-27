/* 1200% 산입 기준표 (붙임2 「GA 비용분류 및 처리기준」 반영)
   - ruleIn: 1200% 룰 산입 여부.  '○'=산입 / '×'=미산입 / '예외'=감독규정 예외(미산입)
   - 같은 항목도 초년도(1~12회차)와 13회차~ 는 산입 여부가 다름.
   - isIncluded()는 '○' 인 경우에만 한도 계산에 반영. */

export type RuleIn = '○' | '×' | '예외';

export interface FeeRule {
  category: string;  // 비용구분
  item: string;      // 수수료항목(조회키)
  payee: string;     // 지급대상
  period: string;    // 유지회차
  ruleIn: RuleIn;    // 1200% 산입
  note?: string;     // 설명/비고
}

export const FEE_RULES: FeeRule[] = [
  { category: '교육비', item: '신인·보수 교육비(법령/위탁 근거)', payee: '교육대상자', period: '-', ruleIn: '×', note: '수수료등에서 예외' },
  { category: '광고선전비', item: '광고비용(비모집종사자)', payee: '비모집종사자', period: '-', ruleIn: '×', note: '수수료등에서 예외' },
  { category: '정착지원비', item: '신인 정착지원비(1~12차월)', payee: '신인설계사', period: '1~12차월', ruleIn: '예외', note: '감독규정 제4-32조 예외 → 미산입' },
  { category: '정착지원비', item: '신인 정착지원비(13차월~·초년도계약)', payee: '신인설계사', period: '1~12회차', ruleIn: '○' },
  { category: '정착지원비', item: '신인 정착지원비(13차월~·13회차~계약)', payee: '신인설계사', period: '13회차~', ruleIn: '×', note: '초년도 외 → 미산입' },
  { category: '정착지원비', item: '경력설계사 정착지원비(초년도)', payee: '경력설계사', period: '1~12회차', ruleIn: '○' },
  { category: '정착지원비', item: '경력설계사 정착지원비(13회차~)', payee: '경력설계사', period: '13회차~', ruleIn: '×', note: '초년도 외 → 미산입' },
  { category: '비례수수료', item: '모집수수료(초년도 1~12회차)', payee: '모집인', period: '1~12회차', ruleIn: '○' },
  { category: '비례수수료', item: '모집수수료(13회차~)', payee: '모집인', period: '13회차~', ruleIn: '×', note: '초년도 외 → 미산입' },
  { category: '성과수수료', item: '모집인 성과수수료', payee: '모집인', period: '-', ruleIn: '○' },
  { category: '비모집인력', item: '영업관리자 초기정착(실적비례)', payee: '영업관리자', period: '-', ruleIn: '○' },
  { category: '비모집인력', item: '영업관리자 초기정착(정액·보장급)', payee: '영업관리자', period: '-', ruleIn: '○' },
  { category: '비모집인력', item: '영업관리자 성과수수료·O/R(실적비례)', payee: '영업관리자', period: '-', ruleIn: '○' },
  { category: '비모집인력', item: '영업관리자 성과·O/R(조직구축·가동)', payee: '영업관리자', period: '-', ruleIn: '○' },
  { category: '비모집인력', item: '교육담당자·설계매니저 수수료(실적비례)', payee: '교육담당자', period: '-', ruleIn: '○' },
  { category: '비모집인력', item: '교육담당자·설계매니저(고정급/기본급)', payee: '교육담당자', period: '-', ruleIn: '○' },
  { category: '행사비', item: '연도상 등 운영', payee: '-', period: '-', ruleIn: '○' },
  { category: '행사비', item: '연도상 등 시상(모집인)', payee: '모집인', period: '-', ruleIn: '○' },
  { category: '복리후생', item: '경조·검진·학자금·장기근속·축하금(실적비례)', payee: '모집인', period: '-', ruleIn: '○' },
  { category: '복리후생', item: '복리후생(기타)', payee: '모집인', period: '-', ruleIn: '○' },
  { category: '시책', item: '현금/물품/여행 시책(실적비례·초년도)', payee: '모집인/점포/관리자', period: '1~12회차', ruleIn: '○' },
  { category: '시책', item: '현금/물품/여행 시책(실적비례·13회차~)', payee: '모집인/점포/관리자', period: '13회차~', ruleIn: '×', note: '초년도 외 → 미산입' },
  { category: '시책', item: '시책(실적구간·초년도)', payee: '-', period: '1~12회차', ruleIn: '○' },
  { category: '시책', item: '시책(실적구간·13회차~)', payee: '-', period: '13회차~', ruleIn: '×', note: '초년도 외 → 미산입' },
  { category: '시책', item: '시책(자격달성·초년도)', payee: '-', period: '1~12회차', ruleIn: '○' },
  { category: '시책', item: '시책(자격달성·13회차~)', payee: '-', period: '13회차~', ruleIn: '×', note: '초년도 외 → 미산입' },
  { category: '도입수수료', item: '도입수수료·도입시책(실적비례)', payee: '신인유치자', period: '-', ruleIn: '○' },
  { category: '도입수수료', item: '도입수수료·도입시책(조직비례)', payee: '신인유치자', period: '-', ruleIn: '○' },
  { category: '도입수수료', item: '도입수수료·도입시책(기타)', payee: '신인유치자', period: '-', ruleIn: '○' },
  { category: 'Spin off', item: '지점/팀분할·Spin off(실적비례)', payee: '영업관리자', period: '-', ruleIn: '○' },
  { category: 'Spin off', item: '지점/팀분할·Spin off(기타·축하금)', payee: '영업관리자', period: '-', ruleIn: '○' },
  { category: '기타지원', item: '특정설계사 지원비·자격지원비(실적비례)', payee: '모집인', period: '-', ruleIn: '○', note: '사무공간 지원비 등' },
  { category: '기타지원', item: '기타지원(고정급)', payee: '모집인', period: '-', ruleIn: '○' },
  { category: '점포운영비', item: '점포운영비(실적비례)', payee: '본부/지점/지사', period: '-', ruleIn: '○' },
  { category: '점포운영비', item: '점포운영비(고정/정액)', payee: '본부/지점/지사', period: '-', ruleIn: '○' },
  { category: '임차료', item: '본점·지점 임차료', payee: '경비지출', period: '-', ruleIn: '×', note: '본점 부담·관리' },
  { category: '일반관리비', item: '통신·렌탈·수선 등 관리비', payee: '경비지출', period: '-', ruleIn: '×', note: '본점 부담·관리' },
  { category: '세금과공과', item: '산재·고용보험 회사부담분', payee: '경비지출', period: '-', ruleIn: '×' },
  { category: '세금과공과', item: '세금·금감원분담금 등', payee: '경비지출', period: '-', ruleIn: '×' },
  { category: '협회비', item: '생명보험협회비', payee: '경비지출', period: '-', ruleIn: '×' },
  { category: '인건비', item: '내근직 급여·상여·퇴직·교통·복리', payee: '경비지출', period: '-', ruleIn: '×' },
  { category: '광고선전비', item: '채용광고·브랜드사용료 등', payee: '경비지출', period: '-', ruleIn: '×' },
  { category: '전산시스템', item: 'ERP/보안 유지보수비', payee: '경비지출', period: '-', ruleIn: '×' },
  { category: '인쇄비', item: '인쇄비', payee: '경비지출', period: '-', ruleIn: '×' },
  { category: '회의비', item: '회의비', payee: '경비지출', period: '-', ruleIn: '×' },
  { category: '준법감시', item: '내부통제·현장점검 비용', payee: '-', period: '-', ruleIn: '×', note: '관련 비용계정 편입' },
];

const RULE_MAP: Record<string, FeeRule> = Object.fromEntries(FEE_RULES.map((r) => [r.item, r]));

/** 해당 수수료항목이 1200% 한도에 산입되는가 ('○'만 true) */
export function isIncluded(item: string): boolean {
  return RULE_MAP[item]?.ruleIn === '○';
}

/** 수수료이벤트 항목 선택 옵션 */
export const ITEM_OPTIONS = FEE_RULES.map((r) => ({ label: r.item, value: r.item }));
