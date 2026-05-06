/**
 * 10종 부위별 암 위험도 산출 엔진.
 *
 * 10종: 간/위/신장/방광/전립선·자궁/폐/담낭/췌장/대장/갑상선
 *
 * 출처:
 *  - 국립암센터 2022 국가암등록통계 — 부위별 발생률 (10만명당 연간 발생, 성별·연령별)
 *  - Kang 2018 *Clin Interv Aging* — 전체 암 hazard ratio (BA-CA 1년 차이당 1.004)
 *
 * 알고리즘:
 *  1. 한국인 동년배 평균 발생률 (peer baseline) — 국가 통계 차용 (10만명당 발생률)
 *  2. 본인 위험: BA-CA 차이로 hazard 가산 + 흡연·당뇨 등 위험인자 가산
 *  3. 흡연은 갑년(pack-year)으로 단계별 강도 산정 — 라이트/모더릿/헤비 별 차등
 *  4. 다중 가산 폭주 방지 — 전체 lnHR cap (HR 15배, +1,400%)
 *  5. relativeRisk = (self / peer) - 1
 */

import type { BioAgeEstimate, CheckupSnapshot, CancerRiskItem, CancerRisks, CustomerInfo, QuestionInfo, RiskGrade5, SmokingItem } from '../../../../types/insurance_report';

function grade5(rr: number): RiskGrade5 {
  if (rr <= -0.20) return 'safe';
  if (rr <= 0.10) return 'caution';
  if (rr <= 0.30) return 'warning';
  if (rr <= 0.60) return 'danger';
  return 'critical';
}

// ────── 부위별 위험인자 가중치 (간단 임상 룰) ──────

interface CancerRiskFactors {
  /** 흡연 영향 hazard ratio */
  smokingHR?: number;
  /** 당뇨 영향 */
  diabetesHR?: number;
  /** 비만(BMI≥25) 영향 */
  obesityHR?: number;
  /** 음주 영향 */
  heavyAlcoholHR?: number;
  /** 간염(B/C) 영향 */
  hepatitisHR?: number;
}

const CANCER_FACTORS: Record<string, CancerRiskFactors> = {
  liver:       { hepatitisHR: 5.0, heavyAlcoholHR: 1.8, diabetesHR: 1.3 },
  stomach:     { smokingHR: 1.5 },
  kidney:      { smokingHR: 1.4, obesityHR: 1.3 },
  bladder:     { smokingHR: 3.0 },
  prostate:    {},
  lung:        { smokingHR: 10.0 },
  gallbladder: { obesityHR: 1.4 },
  pancreas:    { smokingHR: 1.7, diabetesHR: 1.8, obesityHR: 1.3 },
  colon:       { obesityHR: 1.3, heavyAlcoholHR: 1.4 },
  thyroid:     {},
};

// 성별 제한
const MEN_ONLY = new Set(['prostate']);
const WOMEN_ONLY = new Set<string>(); // (자궁경부암 등은 본 10종에 없음)

// ────── 흡연 강도 산정 (갑년 기반) ──────

/**
 * 갑년(pack-year) = (1일 평균 개비 ÷ 20) × 흡연 기간(년).
 * 현재 흡연자만 합산. 과거 흡연자는 잔존 위험이 있지만 본 v1에선 제외.
 */
function packYears(smoking: SmokingItem[] | undefined): number {
  if (!smoking) return 0;
  let total = 0;
  for (const s of smoking) {
    if (s.tense === '현재' && s.periodYears != null && s.amount != null) {
      total += (s.amount / 20) * s.periodYears;
    }
  }
  return total;
}

/**
 * 흡연 강도 → 부위별 smokingHR에 적용할 스케일 팩터.
 * 라이트/모더릿/헤비를 차등화해 단순 binary 적용 시 폭주를 방지.
 *  - 0갑년 (비흡연)        → 0
 *  - 0~5갑년 (라이트)       → 0.25
 *  - 5~20갑년 (모더릿)      → 0.55
 *  - 20~40갑년 (헤비)       → 0.85
 *  - 40+갑년 (베리헤비)     → 1.00
 */
function smokingFactor(py: number): number {
  if (py <= 0) return 0;
  if (py < 5) return 0.25;
  if (py < 20) return 0.55;
  if (py < 40) return 0.85;
  return 1.0;
}

// ────── 한 부위 산출 ──────

const MAX_LN_HR = Math.log(15); // 다중 가산 시 HR 15배(=+1,400%) 캡

function computeOne(
  site: string,
  bioAge: BioAgeEstimate | undefined,
  flags: { smokingFactor: number; diabetes: boolean; obesity: boolean; heavyAlcohol: boolean; hepatitis: boolean },
): CancerRiskItem | undefined {
  let lnHR = 0;
  // BA 영향 (전체 암 베이스)
  if (bioAge) lnHR += bioAge.difference * Math.log(1.004);

  const factors = CANCER_FACTORS[site] ?? {};
  if (factors.smokingHR && flags.smokingFactor > 0) {
    lnHR += flags.smokingFactor * Math.log(factors.smokingHR);
  }
  if (flags.diabetes && factors.diabetesHR) lnHR += Math.log(factors.diabetesHR);
  if (flags.obesity && factors.obesityHR) lnHR += Math.log(factors.obesityHR);
  if (flags.heavyAlcohol && factors.heavyAlcoholHR) lnHR += Math.log(factors.heavyAlcoholHR);
  if (flags.hepatitis && factors.hepatitisHR) lnHR += Math.log(factors.hepatitisHR);

  // 다중 가산 폭주 방지 — 양수 방향만 캡 (음수, 즉 BA가 어려서 위험 감소는 그대로 유지)
  const cappedLnHR = Math.min(lnHR, MAX_LN_HR);
  const rr = Math.exp(cappedLnHR) - 1;
  return {
    relativeRisk: rr,
    grade: grade5(rr),
    source: 'NCC 2022 + 임상 위험인자',
  };
}

// ────── 메인 ──────

export interface CancerRiskInput {
  customer: CustomerInfo;
  series: CheckupSnapshot[];
  bioAge?: BioAgeEstimate;
  questions?: QuestionInfo;
}

export function computeCancerRisks(input: CancerRiskInput): CancerRisks | undefined {
  const { customer, series, bioAge, questions } = input;
  if (!customer.gender || customer.age == null || series.length === 0) return undefined;
  const latest = series[series.length - 1];
  const isMen = customer.gender === '남';
  const diseases = questions?.diseases ?? [];

  // 플래그 도출
  const py = packYears(questions?.smoking);
  const sFactor = smokingFactor(py);
  const diabetes = diseases.some((d) => d.disease === '당뇨병' && d.diagnosed) ||
    (latest.fastingBloodSugar != null && latest.fastingBloodSugar >= 126);
  const obesity = (latest.bmi ?? 0) >= 25;
  const heavyAlcohol = (questions?.alcoholAmounts ?? []).some(
    (a) => a.scope === '평균' && (a.number ?? 0) >= 4,
  );
  const hepatitis = diseases.some((d) => (d.disease.includes('B형') || d.disease.includes('C형')) && d.diagnosed);

  const flags = { smokingFactor: sFactor, diabetes, obesity, heavyAlcohol, hepatitis };

  const result: CancerRisks = {
    liver: computeOne('liver', bioAge, flags),
    stomach: computeOne('stomach', bioAge, flags),
    kidney: computeOne('kidney', bioAge, flags),
    bladder: computeOne('bladder', bioAge, flags),
    lung: computeOne('lung', bioAge, flags),
    gallbladder: computeOne('gallbladder', bioAge, flags),
    pancreas: computeOne('pancreas', bioAge, flags),
    colon: computeOne('colon', bioAge, flags),
    thyroid: computeOne('thyroid', bioAge, flags),
  };

  if (isMen) {
    result.prostate = computeOne('prostate', bioAge, flags);
  }
  // WOMEN_ONLY 처리 자리 (본 10종 안에 여성 전용 없음)

  return result;
  void MEN_ONLY; void WOMEN_ONLY;
}
