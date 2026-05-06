/**
 * 4장기 나이 자체 분해 산출 — 신장/간/췌장/비만체형.
 * (심장나이는 NHIMC 2016 별도 모델 — heart-age-engine.ts)
 *
 * 출처: 메디에이지 Bae 2013 *Maturitas* "5장기 BA"는 paywall로 미확보.
 *      자체 룰 기반 단순 추정 — 임상 가이드(eGFR/CKD-EPI, 한국 비만 가이드라인,
 *      간기능 정상범위, FBS 분류)와 논문 1 한국 NHIS 평균/SD 베이스.
 *
 * 검증 기준: 김종완 픽스처 → 메디에이지 결과 (신장 30.9 / 간 35.7 / 췌장 41.8 / 비만체형 30.2)
 *           와 ±3세 이내 일치 목표.
 */

import type { CheckupSnapshot, CustomerInfo, OrganAgeItem, OrganAges, AgeGrade, QuestionInfo } from '../../../../types/insurance_report';

function gradeFromDiff(diff: number): AgeGrade {
  if (diff <= -3) return 'good';
  if (diff <= 3) return 'normal';
  if (diff <= 7) return 'bad';
  return 'veryBad';
}

// ────── 신장 ──────
// eGFR (mL/min/1.73m²) + 혈청 크레아티닌 기반 (KDIGO CKD 분류)
function computeKidneyAge(latest: CheckupSnapshot, age: number, medicated: boolean): OrganAgeItem | undefined {
  const egfr = latest.gfr;
  const cr = latest.serumCreatinine;
  if (egfr == null) return undefined;

  let delta: number;
  if (egfr >= 105 && (cr == null || cr <= 0.9)) delta = -4;
  else if (egfr >= 90) delta = -1;
  else if (egfr >= 60) delta = +2;
  else if (egfr >= 45) delta = +8;
  else if (egfr >= 30) delta = +15;
  else delta = +25;

  const kidneyAge = Math.round((age + delta) * 10) / 10;
  return {
    age: kidneyAge,
    difference: Math.round(delta * 10) / 10,
    grade: gradeFromDiff(delta),
    medicated,
  };
}

// ────── 간 ──────
// AST / ALT / γ-GTP — 정상 cutoff 기반 누적 점수
function computeLiverAge(latest: CheckupSnapshot, age: number, gender: string, medicated: boolean): OrganAgeItem | undefined {
  const ast = latest.ast;
  const alt = latest.alt;
  const ygpt = latest.ygpt;
  if (ast == null && alt == null && ygpt == null) return undefined;

  let score = 0;
  if (ast != null) {
    if (ast > 50) score += 8;
    else if (ast > 40) score += 5;
    else if (ast > 30) score += 2;
    else if (ast > 20) score += 0;
    else score -= 1;
  }
  if (alt != null) {
    if (alt > 50) score += 8;
    else if (alt > 40) score += 5;
    else if (alt > 35) score += 2;
    else if (alt > 25) score += 0;
    else score -= 1;
  }
  if (ygpt != null) {
    const limit = gender === '남' ? 63 : 35;
    if (ygpt > limit * 2) score += 6;
    else if (ygpt > limit) score += 3;
    else if (ygpt > limit * 0.6) score += 0;
    else score -= 1;
  }

  // 누적이 너무 커지지 않게 cap
  const delta = Math.max(-3, Math.min(15, Math.round(score / 1.5)));
  const liverAge = Math.round((age + delta) * 10) / 10;
  return {
    age: liverAge,
    difference: Math.round(delta * 10) / 10,
    grade: gradeFromDiff(delta),
    medicated,
  };
}

// ────── 췌장 ──────
// 공복혈당 (FBS, mg/dL) — ADA/한국당뇨병학회 분류
function computePancreasAge(latest: CheckupSnapshot, age: number, medicated: boolean): OrganAgeItem | undefined {
  const fbs = latest.fastingBloodSugar;
  if (fbs == null) return undefined;

  let delta: number;
  if (fbs < 90) delta = -2;
  else if (fbs < 100) delta = 0;
  else if (fbs < 110) delta = +5;
  else if (fbs < 126) delta = +9;
  else if (fbs < 140) delta = +14;
  else delta = +18;

  const pancreasAge = Math.round((age + delta) * 10) / 10;
  return {
    age: pancreasAge,
    difference: Math.round(delta * 10) / 10,
    grade: gradeFromDiff(delta),
    medicated,
  };
}

// ────── 비만체형 ──────
// BMI (한국 기준) + 허리둘레 — 대한비만학회 가이드
function computeBodyAge(latest: CheckupSnapshot, age: number, gender: string): OrganAgeItem | undefined {
  const bmi = latest.bmi;
  const wc = latest.waist;
  if (bmi == null && wc == null) return undefined;

  let score = 0;
  if (bmi != null) {
    if (bmi < 18.5) score += 1;
    else if (bmi < 23) score -= 3;
    else if (bmi < 25) score += 0;
    else if (bmi < 30) score += 4;
    else if (bmi < 35) score += 8;
    else score += 12;
  }
  if (wc != null) {
    const wcLimit = gender === '남' ? 90 : 85;
    if (wc > wcLimit + 5) score += 4;
    else if (wc > wcLimit) score += 2;
    else if (wc > wcLimit - 10) score += 0;
    else score -= 2;
  }

  const delta = Math.max(-5, Math.min(15, score));
  const bodyAge = Math.round((age + delta) * 10) / 10;
  return {
    age: bodyAge,
    difference: Math.round(delta * 10) / 10,
    grade: gradeFromDiff(delta),
  };
}

// ────── 메인 ──────

export interface OrganAgeInput {
  customer: CustomerInfo;
  series: CheckupSnapshot[];
  questions?: QuestionInfo;
}

export function computeOrganAges(input: OrganAgeInput): Omit<OrganAges, 'heart'> | undefined {
  const { customer, series, questions } = input;
  if (!customer.gender || customer.age == null || series.length === 0) return undefined;
  const age = customer.age;
  const latest = series[series.length - 1];

  const diseases = questions?.diseases ?? [];
  const kidneyMed = diseases.some((d) => d.disease.includes('신') && d.medicated);
  const liverMed = diseases.some((d) => (d.disease.includes('간') || d.disease.includes('B형') || d.disease.includes('C형')) && d.medicated);
  const pancreasMed = diseases.some((d) => d.disease === '당뇨병' && d.medicated);

  return {
    kidney: computeKidneyAge(latest, age, kidneyMed),
    liver: computeLiverAge(latest, age, customer.gender, liverMed),
    pancreas: computePancreasAge(latest, age, pancreasMed),
    body: computeBodyAge(latest, age, customer.gender),
  };
}
