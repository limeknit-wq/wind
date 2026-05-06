/**
 * 담보 권장금액 계산기 — `보장금액 계산기.py` 포팅.
 *
 * 수식:
 *   권장금액 = 기준금액 × 나이배율 × 성별배율 × (1 + 질병가산) × (1 + 가족력가산)
 *
 * NHIS 문진(`health.questions`)에서 과거질병/가족력/흡연을 추출해 Profile을 만들고,
 * 38담보 매트릭스 중 Python 카탈로그와 1:1 매칭되는 항목만 권장금액을 산출.
 * 단위가 다른(원/일) 항목과 매핑이 모호한 항목은 의도적으로 빈 채로 둠.
 */

import type {
  CustomerInfo,
  HealthData,
  InsuranceReport,
} from '../../../types/insurance_report';
import { matrixKey, type MatrixRow } from './coverage-matrix';

// ───────────── 타입 ─────────────

export type DiseaseFactor = '고혈압' | '당뇨' | '암' | '심장질환' | '뇌혈관질환' | '흡연';
export type FamilyFactor = '암' | '심장질환' | '뇌혈관질환' | '치매' | '당뇨' | '고혈압';

export interface Profile {
  /** 20/30/40/50/60 — 가장 가까운 연령대로 분류 */
  ageBucket: 20 | 30 | 40 | 50 | 60;
  gender: 'M' | 'F';
  diseases: DiseaseFactor[];
  familyHistory: FamilyFactor[];
}

export interface CoverageItem {
  /** Python catalog 식별자 */
  name: string;
  /** 기준금액 (단위에 따라 만원 또는 원/일) */
  base: number;
  ageWeights: Record<number, number>;
  genderWeights: { M: number; F: number };
  diseaseAddons: Partial<Record<DiseaseFactor, number>>;
  familyAddons: Partial<Record<FamilyFactor, number>>;
  unit: '만원' | '원/일';
}

export interface RecommendResult {
  recommended: number;
  unit: '만원' | '원/일';
  ageMult: number;
  genderMult: number;
  diseaseAddon: number;
  familyAddon: number;
}

// ───────────── 카탈로그 (Python 포팅) ─────────────

export const RECOMMEND_CATALOG: Record<string, CoverageItem> = {
  // ── 사망 ──
  '상해사망': {
    name: '상해사망', base: 15000, unit: '만원',
    ageWeights: { 20: 0.7, 30: 1.0, 40: 1.1, 50: 1.2, 60: 1.3 },
    genderWeights: { M: 1.0, F: 1.0 },
    diseaseAddons: { 흡연: 0.10 },
    familyAddons: {},
  },
  '질병사망': {
    name: '질병사망', base: 10000, unit: '만원',
    ageWeights: { 20: 0.7, 30: 1.0, 40: 1.2, 50: 1.4, 60: 1.5 },
    genderWeights: { M: 1.1, F: 1.0 },
    diseaseAddons: { 고혈압: 0.10, 당뇨: 0.10, 암: 0.20, 심장질환: 0.20, 뇌혈관질환: 0.10, 흡연: 0.15 },
    familyAddons: { 암: 0.10, 심장질환: 0.10, 뇌혈관질환: 0.10, 당뇨: 0.05, 고혈압: 0.05 },
  },

  // ── 후유장해 ──
  '상해 후유장해': {
    name: '상해 후유장해', base: 10000, unit: '만원',
    ageWeights: { 20: 0.8, 30: 1.0, 40: 1.1, 50: 1.2, 60: 1.3 },
    genderWeights: { M: 1.0, F: 1.0 },
    diseaseAddons: { 뇌혈관질환: 0.10 },
    familyAddons: { 뇌혈관질환: 0.10 },
  },
  '질병 후유장해': {
    name: '질병 후유장해', base: 5000, unit: '만원',
    ageWeights: { 20: 0.7, 30: 1.0, 40: 1.2, 50: 1.4, 60: 1.5 },
    genderWeights: { M: 1.0, F: 1.0 },
    diseaseAddons: { 고혈압: 0.15, 당뇨: 0.15, 암: 0.10, 심장질환: 0.20, 뇌혈관질환: 0.25, 흡연: 0.10 },
    familyAddons: { 암: 0.05, 심장질환: 0.10, 뇌혈관질환: 0.15, 당뇨: 0.05, 고혈압: 0.05 },
  },

  // ── 간병 / 입원 (원/일 단위, 매핑 보류) ──
  '간병일당': {
    name: '간병일당', base: 50000, unit: '원/일',
    ageWeights: { 20: 0.5, 30: 0.7, 40: 1.0, 50: 1.3, 60: 1.6 },
    genderWeights: { M: 1.0, F: 1.1 },
    diseaseAddons: { 고혈압: 0.10, 당뇨: 0.10, 암: 0.20, 심장질환: 0.20, 뇌혈관질환: 0.30, 흡연: 0.10 },
    familyAddons: { 암: 0.05, 심장질환: 0.10, 뇌혈관질환: 0.15, 치매: 0.20, 당뇨: 0.05, 고혈압: 0.05 },
  },
  '질병 입원 일당': {
    name: '질병 입원 일당', base: 30000, unit: '원/일',
    ageWeights: { 20: 0.7, 30: 1.0, 40: 1.2, 50: 1.4, 60: 1.5 },
    genderWeights: { M: 1.0, F: 1.0 },
    diseaseAddons: { 고혈압: 0.10, 당뇨: 0.10, 암: 0.20, 심장질환: 0.20, 뇌혈관질환: 0.20, 흡연: 0.10 },
    familyAddons: { 암: 0.05, 심장질환: 0.05, 뇌혈관질환: 0.05, 당뇨: 0.05, 고혈압: 0.05 },
  },
  '중환자실 입원 일당': {
    name: '중환자실 입원 일당', base: 100000, unit: '원/일',
    ageWeights: { 20: 0.6, 30: 0.8, 40: 1.1, 50: 1.4, 60: 1.6 },
    genderWeights: { M: 1.1, F: 1.0 },
    diseaseAddons: { 고혈압: 0.15, 당뇨: 0.15, 암: 0.20, 심장질환: 0.30, 뇌혈관질환: 0.30, 흡연: 0.10 },
    familyAddons: { 암: 0.05, 심장질환: 0.15, 뇌혈관질환: 0.15, 당뇨: 0.05, 고혈압: 0.10 },
  },
  '치매(노치원)': {
    name: '치매(노치원)', base: 50000, unit: '원/일',
    ageWeights: { 20: 0.2, 30: 0.3, 40: 0.6, 50: 1.1, 60: 1.8 },
    genderWeights: { M: 1.0, F: 1.2 },
    diseaseAddons: { 고혈압: 0.10, 당뇨: 0.10, 심장질환: 0.10, 뇌혈관질환: 0.20, 흡연: 0.10 },
    familyAddons: { 심장질환: 0.05, 뇌혈관질환: 0.10, 치매: 0.40, 당뇨: 0.05, 고혈압: 0.05 },
  },

  // ── 실비 ──
  '상해 입원 의료비': {
    name: '상해 입원 의료비', base: 5000, unit: '만원',
    ageWeights: { 20: 0.8, 30: 1.0, 40: 1.1, 50: 1.2, 60: 1.3 },
    genderWeights: { M: 1.0, F: 1.0 },
    diseaseAddons: { 고혈압: 0.10, 당뇨: 0.10, 암: 0.15, 심장질환: 0.20, 뇌혈관질환: 0.20, 흡연: 0.10 },
    familyAddons: { 암: 0.05, 심장질환: 0.10, 뇌혈관질환: 0.10, 당뇨: 0.05, 고혈압: 0.05 },
  },
  '질병 입원 의료비': {
    name: '질병 입원 의료비', base: 5000, unit: '만원',
    ageWeights: { 20: 0.8, 30: 1.0, 40: 1.2, 50: 1.4, 60: 1.5 },
    genderWeights: { M: 1.0, F: 1.0 },
    diseaseAddons: { 고혈압: 0.15, 당뇨: 0.15, 암: 0.20, 심장질환: 0.20, 뇌혈관질환: 0.20, 흡연: 0.10 },
    familyAddons: { 암: 0.10, 심장질환: 0.10, 뇌혈관질환: 0.10, 당뇨: 0.05, 고혈압: 0.05 },
  },

  // ── 수술 ──
  '상해 수술비': {
    name: '상해 수술비', base: 300, unit: '만원',
    ageWeights: { 20: 0.8, 30: 1.0, 40: 1.1, 50: 1.2, 60: 1.3 },
    genderWeights: { M: 1.0, F: 1.0 },
    diseaseAddons: { 당뇨: 0.10, 암: 0.10, 심장질환: 0.10, 뇌혈관질환: 0.10, 흡연: 0.05 },
    familyAddons: { 암: 0.05, 심장질환: 0.05, 뇌혈관질환: 0.05 },
  },
  '질병 수술비': {
    name: '질병 수술비', base: 200, unit: '만원',
    ageWeights: { 20: 0.8, 30: 1.0, 40: 1.2, 50: 1.4, 60: 1.5 },
    genderWeights: { M: 1.0, F: 1.0 },
    diseaseAddons: { 고혈압: 0.10, 당뇨: 0.15, 암: 0.20, 심장질환: 0.20, 뇌혈관질환: 0.15, 흡연: 0.10 },
    familyAddons: { 암: 0.10, 심장질환: 0.10, 뇌혈관질환: 0.10, 당뇨: 0.05, 고혈압: 0.05 },
  },

  // ── 암 ──
  '암 진단비': {
    name: '암 진단비', base: 3000, unit: '만원',
    ageWeights: { 20: 0.6, 30: 0.9, 40: 1.2, 50: 1.5, 60: 1.6 },
    genderWeights: { M: 1.0, F: 1.15 },
    diseaseAddons: { 고혈압: 0.05, 당뇨: 0.15, 암: 0.50, 흡연: 0.20 },
    familyAddons: { 암: 0.30, 당뇨: 0.10, 고혈압: 0.05 },
  },
  '유사암 진단비': {
    name: '유사암 진단비', base: 1500, unit: '만원',
    ageWeights: { 20: 0.6, 30: 0.9, 40: 1.2, 50: 1.4, 60: 1.5 },
    genderWeights: { M: 1.0, F: 1.20 },
    diseaseAddons: { 당뇨: 0.10, 암: 0.30, 흡연: 0.10 },
    familyAddons: { 암: 0.20, 당뇨: 0.05 },
  },
  '방사선·약물치료비': {
    name: '방사선·약물치료비', base: 200, unit: '만원',
    ageWeights: { 20: 0.6, 30: 0.9, 40: 1.2, 50: 1.5, 60: 1.6 },
    genderWeights: { M: 1.0, F: 1.10 },
    diseaseAddons: { 당뇨: 0.10, 암: 0.50, 흡연: 0.20 },
    familyAddons: { 암: 0.25, 당뇨: 0.05 },
  },
  '표적약물치료비': {
    name: '표적약물치료비', base: 5000, unit: '만원',
    ageWeights: { 20: 0.5, 30: 0.8, 40: 1.2, 50: 1.5, 60: 1.6 },
    genderWeights: { M: 1.0, F: 1.10 },
    diseaseAddons: { 당뇨: 0.10, 암: 0.50, 흡연: 0.20 },
    familyAddons: { 암: 0.30, 당뇨: 0.05 },
  },

  // ── 뇌혈관 ──
  '뇌출혈': {
    name: '뇌출혈', base: 2000, unit: '만원',
    ageWeights: { 20: 0.5, 30: 0.8, 40: 1.2, 50: 1.5, 60: 1.7 },
    genderWeights: { M: 1.2, F: 1.0 },
    diseaseAddons: { 고혈압: 0.30, 당뇨: 0.20, 심장질환: 0.10, 뇌혈관질환: 0.40, 흡연: 0.20 },
    familyAddons: { 심장질환: 0.10, 뇌혈관질환: 0.30, 치매: 0.10, 당뇨: 0.10, 고혈압: 0.15 },
  },
  '뇌졸중(뇌경색)': {
    name: '뇌졸중(뇌경색)', base: 2000, unit: '만원',
    ageWeights: { 20: 0.5, 30: 0.8, 40: 1.2, 50: 1.5, 60: 1.7 },
    genderWeights: { M: 1.2, F: 1.0 },
    diseaseAddons: { 고혈압: 0.30, 당뇨: 0.20, 심장질환: 0.10, 뇌혈관질환: 0.40, 흡연: 0.20 },
    familyAddons: { 심장질환: 0.10, 뇌혈관질환: 0.30, 치매: 0.10, 당뇨: 0.10, 고혈압: 0.15 },
  },

  // ── 심장 ──
  '급성심근경색': {
    name: '급성심근경색', base: 2000, unit: '만원',
    ageWeights: { 20: 0.4, 30: 0.8, 40: 1.2, 50: 1.5, 60: 1.8 },
    genderWeights: { M: 1.4, F: 1.0 },
    diseaseAddons: { 고혈압: 0.30, 당뇨: 0.20, 심장질환: 0.50, 뇌혈관질환: 0.10, 흡연: 0.25 },
    familyAddons: { 심장질환: 0.35, 뇌혈관질환: 0.10, 당뇨: 0.10, 고혈압: 0.15 },
  },
  '허혈성심질환': {
    name: '허혈성심질환', base: 500, unit: '만원',
    ageWeights: { 20: 0.4, 30: 0.8, 40: 1.2, 50: 1.5, 60: 1.8 },
    genderWeights: { M: 1.3, F: 1.0 },
    diseaseAddons: { 고혈압: 0.30, 당뇨: 0.20, 심장질환: 0.50, 뇌혈관질환: 0.10, 흡연: 0.25 },
    familyAddons: { 심장질환: 0.30, 뇌혈관질환: 0.10, 당뇨: 0.10, 고혈압: 0.15 },
  },

  // ── 상해 / 치아 (38매트릭스 미매핑) ──
  '골절진단비': {
    name: '골절진단비', base: 50, unit: '만원',
    ageWeights: { 20: 0.8, 30: 1.0, 40: 1.1, 50: 1.3, 60: 1.5 },
    genderWeights: { M: 1.0, F: 1.1 },
    diseaseAddons: { 당뇨: 0.10, 암: 0.05 },
    familyAddons: { 당뇨: 0.05 },
  },
  '보철치료(임플란트)': {
    name: '보철치료(임플란트)', base: 300, unit: '만원',
    ageWeights: { 20: 0.5, 30: 0.8, 40: 1.1, 50: 1.3, 60: 1.5 },
    genderWeights: { M: 1.0, F: 1.0 },
    diseaseAddons: { 당뇨: 0.15, 흡연: 0.10 },
    familyAddons: { 당뇨: 0.10 },
  },
};

// ───────────── 38매트릭스 ↔ 카탈로그 매핑 ─────────────

/**
 * 1:1 매핑이 명확하고 단위(만원)가 일치하는 항목만 등록.
 * 매핑이 모호하거나 단위(원/일)가 다른 항목은 의도적으로 비워둠.
 */
export const MATRIX_TO_CATALOG: Record<string, string> = {
  // 사망
  '사망::상해사망': '상해사망',
  '사망::질병사망': '질병사망',
  // 장해·간병
  '장해·간병::상해후유장해': '상해 후유장해',
  '장해·간병::질병후유장해': '질병 후유장해',
  // 암
  '암::소액암진단비': '유사암 진단비',
  '암::일반암진단비': '암 진단비',
  '암::고액(표적)항암치료비': '표적약물치료비',
  '암::항암방사선약물치료비': '방사선·약물치료비',
  // 뇌
  '뇌::뇌졸중진단비': '뇌졸중(뇌경색)',
  '뇌::뇌출혈진단비': '뇌출혈',
  // 심장
  '심장::허혈성심장질환진단비': '허혈성심질환',
  '심장::급성심근경색증진단비': '급성심근경색',
  // 의료비 (실손)
  '의료비::상해입원의료비': '상해 입원 의료비',
  '의료비::질병입원의료비': '질병 입원 의료비',
  // 수술비
  '수술비::상해수술': '상해 수술비',
  '수술비::질병수술': '질병 수술비',
};

// ───────────── NHIS → Python 요인 매핑 ─────────────

/** NHIS 11종 질환명 → Python 6요인 (매핑 없는 항목은 undefined) */
const NHIS_TO_FACTOR: Record<string, DiseaseFactor | undefined> = {
  '뇌졸중(중풍)': '뇌혈관질환',
  '심장병(심근경색/협심증)': '심장질환',
  '고혈압': '고혈압',
  '당뇨병': '당뇨',
  '기타(암포함)': '암',
  // 이상지질혈증/폐결핵/우울증/조기정신증/C형간염/만성폐쇄성폐질환 → 매핑 없음
};

/** NHIS 11종 → 가족력 요인 (치매는 NHIS에 없음 → 항상 0) */
const NHIS_TO_FAMILY: Record<string, FamilyFactor | undefined> = {
  '뇌졸중(중풍)': '뇌혈관질환',
  '심장병(심근경색/협심증)': '심장질환',
  '고혈압': '고혈압',
  '당뇨병': '당뇨',
  '기타(암포함)': '암',
};

// ───────────── Profile 빌더 ─────────────

const AGE_BUCKETS = [20, 30, 40, 50, 60] as const;

function nearestAgeBucket(age: number): 20 | 30 | 40 | 50 | 60 {
  let best: 20 | 30 | 40 | 50 | 60 = 20;
  let bestDist = Math.abs(age - 20);
  for (const b of AGE_BUCKETS.slice(1)) {
    const d = Math.abs(age - b);
    if (d < bestDist) {
      best = b;
      bestDist = d;
    }
  }
  return best;
}

function isCurrentSmoker(health: HealthData): boolean {
  const q = health.questions;
  if (!q) return false;
  if (q.smoking?.some((s) => s.tense === '현재')) return true;
  // smokingStatus 보조 — "흡연중" 등의 표현이 들어올 수 있음
  return q.smokingStatus === '흡연중' || q.smokingStatus === '현재흡연';
}

export function buildProfile(customer: CustomerInfo, health: HealthData): Profile | undefined {
  if (customer.age == null || !customer.gender) return undefined;

  const diseases = new Set<DiseaseFactor>();
  const family = new Set<FamilyFactor>();
  for (const d of health.questions?.diseases ?? []) {
    if (d.diagnosed || d.medicated) {
      const f = NHIS_TO_FACTOR[d.disease];
      if (f) diseases.add(f);
    }
    if (d.familyHistory) {
      const f = NHIS_TO_FAMILY[d.disease];
      if (f) family.add(f);
    }
  }
  if (isCurrentSmoker(health)) diseases.add('흡연');

  return {
    ageBucket: nearestAgeBucket(customer.age),
    gender: customer.gender === '남' ? 'M' : 'F',
    diseases: [...diseases],
    familyHistory: [...family],
  };
}

// ───────────── 계산 ─────────────

export function calculateRecommendation(
  item: CoverageItem,
  profile: Profile,
): RecommendResult {
  const ageMult = item.ageWeights[profile.ageBucket] ?? 1.0;
  const genderMult = item.genderWeights[profile.gender] ?? 1.0;
  const diseaseAddon = profile.diseases.reduce(
    (acc, d) => acc + (item.diseaseAddons[d] ?? 0),
    0,
  );
  const familyAddon = profile.familyHistory.reduce(
    (acc, f) => acc + (item.familyAddons[f] ?? 0),
    0,
  );
  const recommended = item.base * ageMult * genderMult * (1 + diseaseAddon) * (1 + familyAddon);
  return { recommended, unit: item.unit, ageMult, genderMult, diseaseAddon, familyAddon };
}

/**
 * 38매트릭스 각 행에 대해 권장금액을 계산.
 * 매핑되지 않은 행은 결과 맵에서 제외 (호출 측에서 "-"로 표시).
 */
export function computeRecommendations(report: InsuranceReport): Map<string, RecommendResult> {
  const result = new Map<string, RecommendResult>();
  const profile = buildProfile(report.customer, report.health);
  if (!profile) return result;

  for (const [mKey, catalogKey] of Object.entries(MATRIX_TO_CATALOG)) {
    const item = RECOMMEND_CATALOG[catalogKey];
    if (!item) continue;
    result.set(mKey, calculateRecommendation(item, profile));
  }
  return result;
}

/** 외부에서 매트릭스 행을 키로 직접 조회할 때 사용 */
export function recommendationFor(
  row: MatrixRow,
  recommendations: Map<string, RecommendResult>,
): RecommendResult | undefined {
  return recommendations.get(matrixKey(row));
}
