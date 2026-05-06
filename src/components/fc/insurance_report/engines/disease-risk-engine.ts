/**
 * 9종 질병 위험도 산출 엔진.
 *
 * 9종: 비만 / 고지혈증 / 고혈압 / 당뇨병 / 허혈심장질환 / 급성심근경색 / 뇌혈관질환 / 뇌졸중 / 치매
 *
 * 출처:
 *  - 고혈압/당뇨/심장/뇌졸중: Kang 2018 *Clin Interv Aging* Table 7 (BA-CA 1년차이당 hazard ratio)
 *  - 치매: Chun 2024 *Alzheimer's Res Ther* Fig 2 (위험요인별 hazard ratio)
 *  - 비만/고지혈증/급성심근경색: 임상 cutoff 기반 단순 등급 룰
 *
 * 위험도 표현:
 *  - relativeRisk: 동년배 대비 상대 위험. 0이면 평균. 0.54 = +54% (인슈에이지 표기와 동일).
 *  - 음수면 동년배보다 낮음 (예: -0.27 = -27% 양호).
 */

import type { BioAgeEstimate, CheckupSnapshot, CustomerInfo, DiseaseRiskItem, DiseaseRisks, RiskGrade8, QuestionInfo } from '../../../../types/insurance_report';

// ────── 등급 분류 ──────

function grade8(rr: number): RiskGrade8 {
  // 인슈에이지 8등급 cutoff (대략)
  if (rr <= -0.30) return 'safe';
  if (rr <= -0.15) return 'normal';
  if (rr <= -0.05) return 'interest';
  if (rr <= 0.10) return 'caution';
  if (rr <= 0.25) return 'watch';
  if (rr <= 0.40) return 'warning';
  if (rr <= 0.60) return 'danger';
  return 'critical';
}

// ────── BA hazard 베이스 (논문 1 Table 7) ──────
// "BA-CA 1년 차이당 hazard ratio". 즉 본인 BA-CA 차이 × log(HR) → exp 한 게 본인 risk.

const HAZARD_PER_YEAR = {
  hypertension: { men: 1.024, women: 1.031 },
  diabetes:     { men: 1.040, women: 1.050 },
  heart:        { men: 1.012, women: 1.017 }, // 허혈심장
  stroke:       { men: 1.015, women: 1.019 },
  cancer:       { men: 1.004, women: 1.004 }, // 전체 암 (참고용)
};

/** BA-CA 차이 × log(HR) → 동년배 대비 상대 위험 (HR^diff - 1) */
function relativeRiskFromBA(diffYears: number, hr: number): number {
  return Math.pow(hr, diffYears) - 1;
}

// ────── 비만 (BMI/WC 단순 룰) ──────

function computeObesity(latest: CheckupSnapshot, gender: string): DiseaseRiskItem | undefined {
  const bmi = latest.bmi;
  if (bmi == null) return undefined;
  let rr: number;
  if (bmi < 18.5) rr = 0.10;
  else if (bmi < 23) rr = -0.30;
  else if (bmi < 25) rr = -0.10;
  else if (bmi < 30) rr = 0.20;
  else rr = 0.50;
  return {
    relativeRisk: rr,
    grade: grade8(rr),
    source: 'WHO Asia-Pacific BMI cutoff (대한비만학회)',
  };
  void gender;
}

// ────── 고지혈증 (지질 패널 cutoff) ──────

function computeHyperlipidemia(latest: CheckupSnapshot, series: CheckupSnapshot[]): DiseaseRiskItem | undefined {
  const tc = latest.totalCholesterol ?? series.findLast?.((s) => s.totalCholesterol != null)?.totalCholesterol;
  const tg = latest.triglyceride ?? series.findLast?.((s) => s.triglyceride != null)?.triglyceride;
  const hdl = latest.hdlCholesterol ?? series.findLast?.((s) => s.hdlCholesterol != null)?.hdlCholesterol;
  const ldl = latest.ldlCholesterol ?? series.findLast?.((s) => s.ldlCholesterol != null)?.ldlCholesterol;
  if (tc == null && tg == null && ldl == null) return undefined;

  let score = 0;
  if (tc != null) {
    if (tc >= 240) score += 3;
    else if (tc >= 200) score += 1;
    else score -= 1;
  }
  if (ldl != null) {
    if (ldl >= 160) score += 3;
    else if (ldl >= 130) score += 1;
    else score -= 1;
  }
  if (tg != null) {
    if (tg >= 200) score += 2;
    else if (tg >= 150) score += 1;
  }
  if (hdl != null) {
    if (hdl < 40) score += 2;
    else if (hdl >= 60) score -= 1;
  }
  // score → relative risk
  const rr = score * 0.10;
  return {
    relativeRisk: rr,
    grade: grade8(rr),
    source: 'NCEP ATP III + 한국지질·동맥경화학회 cutoff',
  };
}

// ────── BA 기반 위험도 (고혈압/당뇨/심장/뇌졸중) ──────

function computeBABased(
  bioAge: BioAgeEstimate | undefined,
  gender: string,
  hr: { men: number; women: number },
): DiseaseRiskItem | undefined {
  if (!bioAge) return undefined;
  const _hr = gender === '남' ? hr.men : hr.women;
  const rr = relativeRiskFromBA(bioAge.difference, _hr);
  return {
    relativeRisk: rr,
    grade: grade8(rr),
    source: 'Kang 2018 NHIS (BA-CA hazard ratio)',
  };
}

// ────── 급성심근경색 (NHIMC 2016 심혈관 RS에서 흡수) ──────

function computeAcuteMI(
  bioAge: BioAgeEstimate | undefined,
  gender: string,
): DiseaseRiskItem | undefined {
  if (!bioAge) return undefined;
  // 허혈심장과 거의 같은 모델. 약간 더 큰 hazard.
  const hr = gender === '남' ? 1.018 : 1.022;
  const rr = relativeRiskFromBA(bioAge.difference, hr);
  return {
    relativeRisk: rr,
    grade: grade8(rr),
    source: 'NHIMC 2016 ASCVD 모델 (간접 추정)',
  };
}

// ────── 뇌혈관질환 (뇌졸중과 같은 모델로 흡수) ──────

// ────── 치매 (논문 6 Chun 2024 — 위험인자 hazard) ──────

function computeDementia(
  customer: CustomerInfo,
  bioAge: BioAgeEstimate | undefined,
  questions?: QuestionInfo,
  latest?: CheckupSnapshot,
): DiseaseRiskItem | undefined {
  if (customer.age == null) return undefined;
  const isYounger = customer.age < 65;
  const diseases = questions?.diseases ?? [];

  // 위험요인 hazard ratio (Fig 2)
  let lnHR = 0;
  // 고혈압
  const hypertensionDiag = diseases.some((d) => d.disease === '고혈압' && d.diagnosed) ||
    (latest?.bloodPressure != null && latest.bloodPressure.systolic >= 140);
  if (hypertensionDiag) lnHR += Math.log(isYounger ? 1.147 : 0.993);
  // 당뇨
  const dmDiag = diseases.some((d) => d.disease === '당뇨병' && d.diagnosed) ||
    (latest?.fastingBloodSugar != null && latest.fastingBloodSugar >= 126);
  if (dmDiag) lnHR += Math.log(isYounger ? 1.680 : 1.208);
  // 고지혈증 (보호효과 Older)
  const hldDiag = diseases.some((d) => d.disease === '이상지질혈증' && d.diagnosed);
  if (hldDiag) lnHR += Math.log(isYounger ? 0.953 : 0.923);

  // BA 기반 가산 (간접) — BA 빠르면 치매 ↑
  if (bioAge && bioAge.difference > 0) {
    lnHR += bioAge.difference * Math.log(1.025);
  }

  const rr = Math.exp(lnHR) - 1;
  return {
    relativeRisk: rr,
    grade: grade8(rr),
    source: 'Chun 2024 Alzheimer\'s Res Ther (NHIS 11yr cohort)',
  };
}

// ────── 메인 ──────

export interface DiseaseRiskInput {
  customer: CustomerInfo;
  series: CheckupSnapshot[];
  bioAge?: BioAgeEstimate;
  questions?: QuestionInfo;
}

export function computeDiseaseRisks(input: DiseaseRiskInput): DiseaseRisks | undefined {
  const { customer, series, bioAge, questions } = input;
  if (!customer.gender || customer.age == null || series.length === 0) return undefined;
  const latest = series[series.length - 1];

  return {
    obesity: computeObesity(latest, customer.gender),
    hyperlipidemia: computeHyperlipidemia(latest, series),
    hypertension: computeBABased(bioAge, customer.gender, HAZARD_PER_YEAR.hypertension),
    diabetes: computeBABased(bioAge, customer.gender, HAZARD_PER_YEAR.diabetes),
    ischemicHeart: computeBABased(bioAge, customer.gender, HAZARD_PER_YEAR.heart),
    acuteMI: computeAcuteMI(bioAge, customer.gender),
    cerebrovascular: computeBABased(bioAge, customer.gender, HAZARD_PER_YEAR.stroke),
    stroke: computeBABased(bioAge, customer.gender, HAZARD_PER_YEAR.stroke),
    dementia: computeDementia(customer, bioAge, questions, latest),
  };
}
