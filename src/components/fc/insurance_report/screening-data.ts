/**
 * 정밀 검진 추천 룰 — 국가암검진사업/대한심장학회 등 한국 표준 가이드라인 기반.
 *
 * 위험도(risk grade)에 따라 자동으로 권장도가 결정됨:
 *  - 암(5단계): safe→일반 검진, caution→권장, warning/danger/critical→강력 권장
 *  - 질병(8단계): safe~interest→일반 검진, caution/watch→권장, warning~critical→강력 권장
 *
 * 룰의 검사 주기는 일반인 기준이고, 위험도가 높으면 더 짧은 주기를 권장 (페이지에서 별도 표기).
 */

import type {
  CancerRisks,
  DiseaseRisks,
  RiskGrade5,
  RiskGrade8,
} from '../../../types/insurance_report';

export type ScreeningPriority = '강력 권장' | '권장' | '일반 검진';

export interface ScreeningRule {
  /** 분류 — '암' | '심뇌혈관' | '치매' */
  category: '암' | '심뇌혈관' | '치매';
  /** 대상 질환 라벨 */
  target: string;
  /** 권장 검사 */
  test: string;
  /** 권장 주기 (일반인 기준) */
  cycle: string;
  /** 위험도 산출 키 — undefined면 가이드라인 권장만 표시 */
  riskKey?: keyof CancerRisks | keyof DiseaseRisks;
  /** 위험도 출처 */
  riskFrom?: 'cancer' | 'disease';
  /** 성별 제한 ('남' | '여') — undefined면 무관 */
  gender?: '남' | '여';
  /** 권장 시작 나이 */
  minAge?: number;
  /** 흡연자에게만 권장 (폐암 CT 등) */
  smokerOnly?: boolean;
  /** 비고 — 표 하단 footnote 또는 셀 하단에 작게 표기 */
  note?: string;
}

export const SCREENING_RULES: ScreeningRule[] = [
  // ── 암 검진 (10종, CancerRisks와 매칭) ──
  {
    category: '암', target: '위암',
    test: '위내시경', cycle: '2년에 1회',
    riskKey: 'stomach', riskFrom: 'cancer', minAge: 40,
  },
  {
    category: '암', target: '대장암',
    test: '대장내시경', cycle: '5년에 1회',
    riskKey: 'colon', riskFrom: 'cancer', minAge: 50,
  },
  {
    category: '암', target: '간암',
    test: '간 초음파 + AFP', cycle: '6개월에 1회',
    riskKey: 'liver', riskFrom: 'cancer', minAge: 40,
  },
  {
    category: '암', target: '폐암',
    test: '저선량 흉부 CT', cycle: '2년에 1회',
    riskKey: 'lung', riskFrom: 'cancer', minAge: 50, smokerOnly: true,
    note: '30갑년 이상 흡연자 권장',
  },
  {
    category: '암', target: '신장암',
    test: '복부 초음파 / CT', cycle: '3~5년에 1회',
    riskKey: 'kidney', riskFrom: 'cancer', minAge: 40,
  },
  {
    category: '암', target: '방광암',
    test: '소변검사 + 방광경', cycle: '증상 시',
    riskKey: 'bladder', riskFrom: 'cancer', minAge: 50,
  },
  {
    category: '암', target: '전립선암',
    test: 'PSA 혈액검사', cycle: '1년에 1회',
    riskKey: 'prostate', riskFrom: 'cancer', gender: '남', minAge: 50,
  },
  {
    category: '암', target: '갑상선암',
    test: '갑상선 초음파', cycle: '증상 시 / 3~5년',
    riskKey: 'thyroid', riskFrom: 'cancer',
  },
  {
    category: '암', target: '담낭암',
    test: '복부 초음파', cycle: '1~2년에 1회',
    riskKey: 'gallbladder', riskFrom: 'cancer', minAge: 50,
  },
  {
    category: '암', target: '췌장암',
    test: '복부 CT / MRI', cycle: '가족력 시 1년에 1회',
    riskKey: 'pancreas', riskFrom: 'cancer', minAge: 50,
  },

  // ── 심뇌혈관 (DiseaseRisks와 매칭) ──
  {
    category: '심뇌혈관', target: '허혈성 심장질환',
    test: '관상동맥 CT 조영술', cycle: '5년에 1회',
    riskKey: 'ischemicHeart', riskFrom: 'disease', minAge: 40,
  },
  {
    category: '심뇌혈관', target: '급성 심근경색',
    test: '심전도 + 심초음파', cycle: '1~2년에 1회',
    riskKey: 'acuteMI', riskFrom: 'disease', minAge: 40,
  },
  {
    category: '심뇌혈관', target: '뇌혈관 질환',
    test: '뇌 MRI / MRA', cycle: '5년에 1회',
    riskKey: 'cerebrovascular', riskFrom: 'disease', minAge: 40,
  },
  {
    category: '심뇌혈관', target: '뇌졸중',
    test: '경동맥 초음파', cycle: '3~5년에 1회',
    riskKey: 'stroke', riskFrom: 'disease', minAge: 40,
  },

  // ── 치매 ──
  {
    category: '치매', target: '치매·인지기능',
    test: '인지선별검사 (CIST)', cycle: '2년에 1회',
    riskKey: 'dementia', riskFrom: 'disease', minAge: 60,
  },
];

/** 위험도 등급 → 권장도 매핑 */
export function priorityFromGrade(
  grade: RiskGrade5 | RiskGrade8 | undefined,
): ScreeningPriority {
  if (!grade) return '일반 검진';
  switch (grade) {
    case 'safe':
    case 'normal':
    case 'interest':
      return '일반 검진';
    case 'caution':
    case 'watch':
      return '권장';
    case 'warning':
    case 'danger':
    case 'critical':
      return '강력 권장';
    default:
      return '일반 검진';
  }
}

/** 한글 위험도 라벨 (8/5단계 통합) */
export function gradeKo(grade: RiskGrade5 | RiskGrade8 | undefined): string {
  if (!grade) return '-';
  const map: Record<string, string> = {
    safe: '양호',
    normal: '보통',
    interest: '관심',
    caution: '주의',
    watch: '경계',
    warning: '경고',
    danger: '위험',
    critical: '고위험',
  };
  return map[grade] ?? '-';
}
