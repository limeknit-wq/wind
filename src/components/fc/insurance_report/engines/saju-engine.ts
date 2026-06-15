/**
 * 사주풀이 + 보장 인사이트 산출.
 *
 * 프롬프트 텍스트 조립 / 한자 후처리 / 모델 폴백 / API 키는 백엔드 (module-100-fc) 가 담당.
 * 프론트는 InsuranceReport 에서 buildPrompt 가 사용하던 부분만 컨텍스트로 추출해 백엔드 호출.
 */

import type {
  InsuranceReport,
  SajuResult,
  RiskGrade5,
  RiskGrade8,
} from '../../../../types/insurance_report';
import { summarizeHistory } from '../family-history';
import { computeRecommendations } from '../coverage-recommend';
import { COVERAGE_MATRIX, computeJoinedAmounts } from '../coverage-matrix';
import apiClient from '../../../../api/client';

const SAJU_PATH = '/v1/fc/ai/saju';

interface SajuPromptContext {
  customer: {
    name?: string;
    gender?: string;
    birthDate?: string;
    /** 음력 입력 시 "음력" — Phase A 에서는 백엔드 양력 가정. */
    calendarType?: string;
    /** 0~23, 시주 산출용. null 가능. */
    birthHour?: number | null;
    /** 0~59, 보조. */
    birthMinute?: number | null;
  };
  metrics: string[];
  smokingDesc: string;
  ownDiseases: string[];
  familyHistory: string[];
  topDiseases: string[];
  topCancers: string[];
  topGaps: string[];
  bioAgeDesc: string;
}

export async function computeSaju(report: InsuranceReport): Promise<SajuResult | undefined> {
  const ctx = buildPromptContext(report);
  try {
    const res = await apiClient.post<SajuResult | null>(SAJU_PATH, ctx);
    return res.data ?? undefined;
  } catch (e) {
    console.warn('[saju] 백엔드 호출 실패:', e);
    return undefined;
  }
}

// ───────────── 컨텍스트 추출 (기존 buildPrompt 의 데이터 부분만) ─────────────

function buildPromptContext(report: InsuranceReport): SajuPromptContext {
  const { customer, health, estimates, insurance } = report;
  const { ownDiseases, familyHistory } = summarizeHistory(health);
  const recommendations = computeRecommendations(report);
  const joined = computeJoinedAmounts(insurance.contracts, customer.name);

  // 부족한 보장 TOP 5
  const gaps: string[] = [];
  for (const row of COVERAGE_MATRIX) {
    const key = `${row.category}::${row.name}`;
    const rec = recommendations.get(key);
    if (!rec) continue;
    const j = (joined.get(key) ?? 0) / 10000;
    const shortage = Math.max(0, Math.round(rec.recommended) - Math.floor(j));
    if (shortage > 0) gaps.push(`${row.name}: 부족 ${shortage.toLocaleString()}만원`);
  }
  gaps.sort();
  const topGaps = gaps.slice(0, 5);

  // 위험도 상위 (warning 이상)
  const topDiseases: string[] = [];
  for (const [key, item] of Object.entries(estimates.diseaseRisks ?? {})) {
    if (item && isHighRisk(item.grade)) {
      topDiseases.push(
        `${diseaseKo(key)}: ${gradeKo(item.grade)} (동년배 대비 +${(item.relativeRisk * 100).toFixed(0)}%)`,
      );
    }
  }
  const topCancers: string[] = [];
  for (const [key, item] of Object.entries(estimates.cancerRisks ?? {})) {
    if (item && isHighRisk(item.grade)) {
      topCancers.push(
        `${cancerKo(key)}: ${gradeKo(item.grade)} (동년배 대비 +${(item.relativeRisk * 100).toFixed(0)}%)`,
      );
    }
  }

  // 검진 핵심 수치
  const latest = health.latest;
  const metrics: string[] = [];
  if (latest?.bmi != null) metrics.push(`BMI ${latest.bmi}`);
  if (latest?.bloodPressure) metrics.push(`혈압 ${latest.bloodPressure.raw}`);
  if (latest?.fastingBloodSugar != null) metrics.push(`공복혈당 ${latest.fastingBloodSugar}mg/dL`);
  if (latest?.totalCholesterol != null) metrics.push(`총콜레스테롤 ${latest.totalCholesterol}mg/dL`);
  if (latest?.gfr != null) metrics.push(`사구체여과율 ${latest.gfr}`);

  // 흡연·음주
  const isSmoker = health.questions?.smoking?.some((s) => s.tense === '현재') ?? false;
  const packYears = (health.questions?.smoking ?? [])
    .filter((s) => s.tense === '현재')
    .reduce((acc, s) => acc + ((s.amount ?? 0) / 20) * (s.periodYears ?? 0), 0);
  const smokingDesc = isSmoker ? `현재 흡연자 (${packYears.toFixed(1)}갑년)` : '비흡연자';

  const bioAgeDesc = estimates.bioAge
    ? `${estimates.bioAge.biologicalAge.toFixed(1)}세 (실제와 ${estimates.bioAge.difference >= 0 ? '+' : ''}${estimates.bioAge.difference.toFixed(1)}년 차이)`
    : '미산출';

  return {
    customer: {
      name: customer.name,
      gender: customer.gender,
      birthDate: customer.birthDate,
      // Phase A: 사주 4기둥/시주 산출용. 미입력 시 백엔드가 양력+시주미상 처리
      calendarType: customer.calendarType,
      birthHour: customer.birthHour,
      birthMinute: customer.birthMinute,
    },
    metrics,
    smokingDesc,
    ownDiseases,
    familyHistory,
    topDiseases,
    topCancers,
    topGaps,
    bioAgeDesc,
  };
}

// ───────────── 보조 매핑 ─────────────

const DISEASE_KO: Record<string, string> = {
  obesity: '비만', hyperlipidemia: '고지혈증', hypertension: '고혈압', diabetes: '당뇨병',
  ischemicHeart: '허혈성심장질환', acuteMI: '급성심근경색', cerebrovascular: '뇌혈관질환',
  stroke: '뇌졸중', dementia: '치매',
};
const CANCER_KO: Record<string, string> = {
  liver: '간암', stomach: '위암', kidney: '신장암', bladder: '방광암',
  prostate: '전립선암', lung: '폐암', gallbladder: '담낭암',
  pancreas: '췌장암', colon: '대장암', thyroid: '갑상선암',
};
const GRADE_KO: Record<string, string> = {
  safe: '양호', normal: '보통', interest: '관심', caution: '주의',
  watch: '경계', warning: '경고', danger: '위험', critical: '고위험',
};

function diseaseKo(key: string): string { return DISEASE_KO[key] ?? key; }
function cancerKo(key: string): string { return CANCER_KO[key] ?? key; }
function gradeKo(g: RiskGrade5 | RiskGrade8): string { return GRADE_KO[g] ?? String(g); }
function isHighRisk(g: RiskGrade5 | RiskGrade8): boolean {
  return g === 'warning' || g === 'danger' || g === 'critical';
}
