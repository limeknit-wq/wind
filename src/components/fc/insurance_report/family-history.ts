/**
 * NHIS 문진 기반 본인 이력·가족력 추출 유틸.
 *
 * NHIS 11종 (뇌졸중·심장병·고혈압·당뇨병·이상지질혈증·폐결핵·우울증·조기정신증·
 * C형간염·만성폐쇄성폐질환·기타(암포함))을 보고서 도메인 키와 매핑.
 */

import type { HealthData } from '../../../types/insurance_report';

export interface HistorySummary {
  /** 본인 진단(diagnosed) 또는 약물치료(medicated) 중인 NHIS 질환명 목록 */
  ownDiseases: string[];
  /** 가족력(familyHistory) 있는 NHIS 질환명 목록 */
  familyHistory: string[];
}

export function summarizeHistory(health: HealthData): HistorySummary {
  const own: string[] = [];
  const family: string[] = [];
  for (const d of health.questions?.diseases ?? []) {
    if (d.diagnosed || d.medicated) own.push(d.disease);
    if (d.familyHistory) family.push(d.disease);
  }
  return { ownDiseases: own, familyHistory: family };
}

/** DiseaseRisks key → NHIS 가족력 질환명 (NHIS에 없는 경우 undefined) */
const DISEASE_KEY_TO_NHIS: Record<string, string | undefined> = {
  hypertension: '고혈압',
  diabetes: '당뇨병',
  hyperlipidemia: '이상지질혈증',
  ischemicHeart: '심장병(심근경색/협심증)',
  acuteMI: '심장병(심근경색/협심증)',
  cerebrovascular: '뇌졸중(중풍)',
  stroke: '뇌졸중(중풍)',
  // dementia, obesity → NHIS 11종에 직접 매핑 없음
};

/**
 * 특정 질병/암 위험 항목에 대해 가족력 여부 확인.
 * 암(cancer)은 NHIS에 세부 분류가 없어 '기타(암포함)' 한 항목으로 통합 판정.
 */
export function hasFamilyHistoryFor(
  riskKey: string,
  type: 'disease' | 'cancer',
  health: HealthData,
): boolean {
  const target = type === 'cancer' ? '기타(암포함)' : DISEASE_KEY_TO_NHIS[riskKey];
  if (!target) return false;
  return !!health.questions?.diseases?.find(
    (d) => d.disease === target && d.familyHistory,
  );
}
