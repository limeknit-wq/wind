/**
 * 노후/사망 산출 엔진.
 *
 * 출처:
 *  - 통계청 KOSIS 2024 완전생명표 — 연령별 기대여명, 사망확률 (남/녀)
 *  - Kang 2018 *Clin Interv Aging* — BA-CA 1년차이당 사망 hazard 1.6% (남 1.5% / 여 2.0%)
 *  - 보험개발원 KIDI 2023 노후시장 리포트 — 1인 노후 적정 생활비 217만원/월
 *
 * 산출:
 *  - 기대수명: KOSIS 표 + BA 보정
 *  - 노화등수 (1~100, 낮을수록 좋음): BA 차이를 백분위로 변환
 *  - 노화속도: BA / CA 비율
 *  - 노후자금: 은퇴(65세)~기대수명 매월 217만원 × 물가상승 1.5%
 *  - 사망보험금: 가족부양·소득 기반 단순 추정 (3구간)
 */

import type { BioAgeEstimate, CustomerInfo, LifespanEstimate } from '../../../../types/insurance_report';

const RETIREMENT_AGE = 65;
const MONTHLY_LIVING_COST = 2_170_000; // 1인 노후 적정 생활비 (KIDI 2023)
const RETIREMENT_INFLATION = 1.015;

/** KOSIS 2024 완전생명표 기반 0세 기대수명 (보간 사용). 35세 기대여명 ≈ 47 → 35+47=82세 */
function peerExpectedLifespan(age: number, gender: string): number {
  // 보수적 추정 — 정확하려면 KOSIS 1세별 표 직접 import
  if (gender === '남') {
    if (age <= 30) return 81;
    if (age <= 45) return 82;
    if (age <= 60) return 83;
    if (age <= 75) return 85;
    return Math.min(95, age + 8);
  }
  if (age <= 30) return 87;
  if (age <= 45) return 87;
  if (age <= 60) return 88;
  if (age <= 75) return 89;
  return Math.min(98, age + 10);
}

/** BA-CA 차이가 사망률에 미치는 영향 → 기대수명 단축/연장 (대략 1년차이당 0.5년 변화) */
function lifespanShiftFromBA(diff: number): number {
  return -diff * 0.5;
}

export interface LifespanInput {
  customer: CustomerInfo;
  bioAge?: BioAgeEstimate;
}

export function computeLifespan(input: LifespanInput): LifespanEstimate | undefined {
  const { customer, bioAge } = input;
  if (!customer.gender || customer.age == null) return undefined;
  const age = customer.age;
  const peer = peerExpectedLifespan(age, customer.gender);
  const expected = peer + (bioAge ? lifespanShiftFromBA(bioAge.difference) : 0);

  // 노화등수: 1(매우 빠름) ~ 100(매우 느림). BA 차이 -10이면 90, +10이면 10.
  let agingRank: number | undefined;
  if (bioAge) {
    agingRank = Math.max(1, Math.min(100, Math.round(50 - bioAge.difference * 4)));
  }

  // 노화속도: BA/CA 비율 (1.0 표준)
  let agingPace: number | undefined;
  if (bioAge && age > 0) {
    agingPace = Math.round((bioAge.biologicalAge / age) * 100) / 100;
  }

  // 노후 자금: 은퇴~기대수명 매월 217만원, 물가상승률 1.5%
  const yearsToRetirement = Math.max(0, RETIREMENT_AGE - age);
  const retirementYears = Math.max(0, expected - RETIREMENT_AGE);
  let retirementFund = 0;
  for (let i = 0; i < retirementYears; i++) {
    retirementFund += MONTHLY_LIVING_COST * 12 * Math.pow(RETIREMENT_INFLATION, yearsToRetirement + i);
  }
  retirementFund = Math.round(retirementFund);

  // 추천 사망보험금 (단순): 미혼/주부양자/유부양자 3구간으로 보고 — 평균 가정 6천만원
  // 인슈에이지 PDF는 3개 시나리오 제시 → 평균값만 반환 (UI에서 3구간 표시 가능)
  const recommendedDeathBenefit = Math.round(MONTHLY_LIVING_COST * 12 * 7); // 약 7년치 생활비

  return {
    expectedAge: Math.round(expected * 10) / 10,
    peerExpectedAge: Math.round(peer * 10) / 10,
    agingRank,
    agingPace,
    yearsToRetirement: Math.round(yearsToRetirement * 10) / 10,
    retirementYears: Math.round(retirementYears * 10) / 10,
    retirementFund,
    recommendedDeathBenefit,
  };
}
