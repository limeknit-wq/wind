/**
 * 의료비 예측 엔진.
 *
 * 출처: Bae CY et al. 2023 *PLOS ONE* "10-year follow-up study on medical expenses
 *      and medical care use according to biological age" (NHIS-HealS 2002~2019, 276,723명).
 *
 * 핵심: BA-CA 차이가 1년 증가할 때 의료비 약 6.9% 증가 (회귀 분석 결과).
 *      외래 일수·입원 일수도 동일 비율 적용.
 *
 * 평균 의료비 베이스: HIRA 의료보장통계 기반 한국인 연령대별 평균.
 *      정확한 수치는 보건의료빅데이터 직접 차용 필요. 현재는 공개된 평균값 추정.
 */

import type { BioAgeEstimate, CustomerInfo, MedicalCostEstimate } from '../../../../types/insurance_report';

const COST_INCREASE_PER_BA_YEAR = 1.069;
const ANNUAL_INFLATION = 1.03;

/** 한국인 연령대별 평균 연간 의료비 (원). HIRA 통계 기반 추정. */
function peerAnnualCost(age: number): number {
  if (age < 20) return 800_000;
  if (age < 30) return 1_000_000;
  if (age < 40) return 1_300_000;
  if (age < 50) return 1_700_000;
  if (age < 60) return 2_500_000;
  if (age < 70) return 4_000_000;
  if (age < 80) return 6_000_000;
  return 9_000_000;
}

/** 연령대별 평균 외래 일수. */
function peerAnnualOutpatientDays(age: number): number {
  if (age < 30) return 12;
  if (age < 50) return 16;
  if (age < 65) return 22;
  if (age < 80) return 30;
  return 40;
}

/** 연령대별 평균 입원 일수. */
function peerAnnualInpatientDays(age: number): number {
  if (age < 30) return 5;
  if (age < 50) return 8;
  if (age < 65) return 14;
  if (age < 80) return 25;
  return 40;
}

/** 기대수명 추정 (KOSIS 2024 완전생명표 근사값) */
function expectedLifespan(age: number, gender: string): number {
  // 0세 기준 남 80.8, 여 86.6. 35세 남 기대여명 약 47년 → 82세.
  if (gender === '남') {
    if (age < 30) return 81;
    if (age < 45) return 82;
    if (age < 60) return 83;
    if (age < 75) return 85;
    return Math.min(95, age + 8);
  }
  if (age < 30) return 87;
  if (age < 45) return 87;
  if (age < 60) return 88;
  if (age < 75) return 89;
  return Math.min(98, age + 10);
}

export interface MedicalCostInput {
  customer: CustomerInfo;
  bioAge?: BioAgeEstimate;
}

export function computeMedicalCosts(input: MedicalCostInput): MedicalCostEstimate | undefined {
  const { customer, bioAge } = input;
  if (!customer.gender || customer.age == null) return undefined;
  const age = customer.age;
  const baFactor = bioAge ? Math.pow(COST_INCREASE_PER_BA_YEAR, bioAge.difference) : 1;
  const expected = expectedLifespan(age, customer.gender);
  const remainingYears = Math.max(0, Math.floor(expected - age));

  const nextPeer = peerAnnualCost(age);
  const nextYear = { self: Math.round(nextPeer * baFactor), peerAverage: nextPeer };

  let selfTen = 0, peerTen = 0;
  let selfLife = 0, peerLife = 0;
  let selfOutTen = 0, peerOutTen = 0;
  let selfOutLife = 0, peerOutLife = 0;
  let selfInTen = 0, peerInTen = 0;
  let selfInLife = 0, peerInLife = 0;

  for (let i = 0; i < remainingYears; i++) {
    const a = age + i;
    const inflation = Math.pow(ANNUAL_INFLATION, i);
    const p = peerAnnualCost(a) * inflation;
    const op = peerAnnualOutpatientDays(a);
    const ip = peerAnnualInpatientDays(a);

    if (i < 10) {
      selfTen += p * baFactor;
      peerTen += p;
      selfOutTen += op * baFactor;
      peerOutTen += op;
      selfInTen += ip * baFactor;
      peerInTen += ip;
    }
    selfLife += p * baFactor;
    peerLife += p;
    selfOutLife += op * baFactor;
    peerOutLife += op;
    selfInLife += ip * baFactor;
    peerInLife += ip;
  }

  return {
    nextYear,
    tenYear: { self: Math.round(selfTen), peerAverage: Math.round(peerTen) },
    lifetime: { self: Math.round(selfLife), peerAverage: Math.round(peerLife) },
    outpatientDays: {
      nextYear: Math.round(peerAnnualOutpatientDays(age) * baFactor),
      tenYear: Math.round(selfOutTen),
      lifetime: Math.round(selfOutLife),
      peerLifetime: Math.round(peerOutLife),
    },
    inpatientDays: {
      nextYear: Math.round(peerAnnualInpatientDays(age) * baFactor),
      tenYear: Math.round(selfInTen),
      lifetime: Math.round(selfInLife),
      peerLifetime: Math.round(peerInLife),
    },
  };
}
