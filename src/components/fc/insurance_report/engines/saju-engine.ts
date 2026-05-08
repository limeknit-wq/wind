/**
 * 사주풀이 + 보장 인사이트 산출 — Gemini API.
 *
 * 입력: 고객 정보 + 건강 데이터 + 진단/가족력 + 위험도 상위 + 보장 갭
 * 출력: 5개 운세(종합/건강/사업/금전/연애) + 건강 기반 보장 인사이트 2~4개
 *
 * 폴백 전략:
 *  1. gemini-2.5-flash (즉시)
 *  2. gemini-2.5-flash (1.5초 후 재시도)
 *  3. gemini-2.5-pro (최종 fallback)
 *
 * 클라이언트 직접 호출 — 운영 단계에선 백엔드 프록시로 이전 예정.
 */

import type {
  InsuranceReport,
  SajuResult,
  SajuCoverageInsight,
  RiskGrade5,
  RiskGrade8,
} from '../../../../types/insurance_report';
import { summarizeHistory } from '../family-history';
import { computeRecommendations } from '../coverage-recommend';
import { COVERAGE_MATRIX, computeJoinedAmounts } from '../coverage-matrix';

const FLASH_MODEL = 'gemini-2.5-flash';
const PRO_MODEL = 'gemini-2.5-pro';
const RETRY_DELAY_MS = 1500;
const API_BASE = 'https://generativelanguage.googleapis.com/v1beta/models';

export async function computeSaju(report: InsuranceReport): Promise<SajuResult | undefined> {
  const apiKey = import.meta.env.VITE_GEMINI_API_KEY;
  if (!apiKey) {
    console.warn('[saju] VITE_GEMINI_API_KEY 미설정 — 사주풀이 스킵');
    return undefined;
  }

  const prompt = buildPrompt(report);

  // 1차 시도: flash 즉시
  const first = await tryCall(apiKey, FLASH_MODEL, prompt);
  if (first) return first;

  // 2차 시도: flash 1.5초 후 재시도
  await delay(RETRY_DELAY_MS);
  const second = await tryCall(apiKey, FLASH_MODEL, prompt);
  if (second) return second;

  // 3차 시도: pro fallback
  const third = await tryCall(apiKey, PRO_MODEL, prompt);
  if (third) return third;

  console.error('[saju] 모든 시도 실패 — placeholder 사용');
  return undefined;
}

// ───────────── Gemini 호출 ─────────────

async function tryCall(
  apiKey: string,
  model: string,
  prompt: string,
): Promise<SajuResult | undefined> {
  try {
    const res = await fetch(`${API_BASE}/${model}:generateContent?key=${apiKey}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        contents: [{ role: 'user', parts: [{ text: prompt }] }],
        generationConfig: {
          responseMimeType: 'application/json',
          temperature: 0.7,
        },
      }),
    });
    if (!res.ok) {
      const errText = await res.text().catch(() => '');
      console.warn(`[saju] ${model} HTTP ${res.status}: ${errText.slice(0, 200)}`);
      return undefined;
    }
    const json = await res.json();
    const text: string | undefined =
      json?.candidates?.[0]?.content?.parts?.[0]?.text;
    if (!text) {
      console.warn(`[saju] ${model} empty response`);
      return undefined;
    }
    const parsed = JSON.parse(text);
    if (!parsed?.saju || !parsed?.coverageInsights) {
      console.warn(`[saju] ${model} 응답 스키마 오류`);
      return undefined;
    }
    // 모델이 한자를 섞어 보내면 PDF 폰트(Pretendard)가 글리프 폴백으로 깨짐.
    // 프롬프트로 금지하지만 안전장치로 한자/괄호 한자 제거 후처리.
    return {
      saju: {
        general: stripHanja(parsed.saju.general),
        health: stripHanja(parsed.saju.health),
        business: stripHanja(parsed.saju.business),
        finance: stripHanja(parsed.saju.finance),
        love: stripHanja(parsed.saju.love),
      },
      coverageInsights: parsed.coverageInsights.map((it: SajuCoverageInsight) => ({
        ...it,
        concern: stripHanja(it.concern),
        recommendation: stripHanja(it.recommendation),
      })),
      generatedAt: new Date().toISOString(),
      modelUsed: model,
    } satisfies SajuResult;
  } catch (e) {
    console.warn(`[saju] ${model} 예외:`, e);
    return undefined;
  }
}

function delay(ms: number): Promise<void> {
  return new Promise((r) => setTimeout(r, ms));
}

/**
 * 한자/CJK 통합한자 제거 — Pretendard 폰트 글리프 폴백으로 인한 깨짐 방지.
 * `갑(甲)`, `수기(水)`, `木` 같은 형태를 제거하고 괄호 안이 비면 괄호도 정리.
 */
function stripHanja(s: string): string {
  if (!s) return s;
  return s
    // CJK 통합 한자 영역 + 호환 한자 모두 제거
    .replace(/[\u4E00-\u9FFF\u3400-\u4DBF\uF900-\uFAFF]/g, '')
    // 빈 괄호 제거 (예: `()`, `(  )`)
    .replace(/\(\s*\)/g, '')
    // 연속 공백 정리
    .replace(/[ \t]{2,}/g, ' ')
    .trim();
}

// ───────────── 프롬프트 빌더 ─────────────

function buildPrompt(report: InsuranceReport): string {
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
      topDiseases.push(`${diseaseKo(key)}: ${gradeKo(item.grade)} (동년배 대비 +${(item.relativeRisk * 100).toFixed(0)}%)`);
    }
  }
  const topCancers: string[] = [];
  for (const [key, item] of Object.entries(estimates.cancerRisks ?? {})) {
    if (item && isHighRisk(item.grade)) {
      topCancers.push(`${cancerKo(key)}: ${gradeKo(item.grade)} (동년배 대비 +${(item.relativeRisk * 100).toFixed(0)}%)`);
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

  return `당신은 한국 사주명리학에 통달한 명리학자입니다. 아래 [백그라운드 컨텍스트]는 이 사람의 현재 상태를 이해하기 위한 참고 정보일 뿐, 사주풀이 결과에는 절대 직접 언급하지 않습니다. 사주풀이는 오로지 전통 사주명리학의 언어와 운기로만 표현되어야 합니다.

[고객]
- 이름: ${customer.name}
- 성별: ${customer.gender ?? '-'}
- 생년월일: ${customer.birthDate ?? '-'}

[백그라운드 컨텍스트 — 결과에 절대 직접 노출 금지, 톤·강조점 결정에만 활용]
- 생체나이: ${estimates.bioAge ? `${estimates.bioAge.biologicalAge.toFixed(1)}세 (실제와 ${estimates.bioAge.difference >= 0 ? '+' : ''}${estimates.bioAge.difference.toFixed(1)}년 차이)` : '미산출'}
- 흡연: ${smokingDesc}
- 핵심 수치: ${metrics.length > 0 ? metrics.join(', ') : '-'}
- 본인 진단/약물치료: ${ownDiseases.length > 0 ? ownDiseases.join(', ') : '없음'}
- 가족력: ${familyHistory.length > 0 ? familyHistory.join(', ') : '없음'}
- 위험도 상위(경고 이상): 질병 ${topDiseases.length > 0 ? topDiseases.join(' / ') : '없음'} | 암 ${topCancers.length > 0 ? topCancers.join(' / ') : '없음'}
- 부족 보장 TOP: ${topGaps.length > 0 ? topGaps.join(' / ') : '없음'}

응답 형식 (반드시 유효한 JSON, 다른 텍스트 없이):
{
  "saju": {
    "general": "타고난 기운 + 앞으로의 큰 흐름 + (특히 올해는 ~) 5~7줄",
    "health": "타고난 건강 흐름 + 앞으로 살펴야 할 부분 + (올해 강조점) 5~7줄",
    "business": "타고난 사업적 자질 + 앞으로의 직업 흐름 + (올해 포인트) 5~7줄",
    "finance": "타고난 재물 흐름 + 앞으로의 자산 운영 + (올해 포인트) 5~7줄",
    "love": "타고난 인연 흐름 + 앞으로의 관계 운 + (올해 포인트) 5~7줄"
  },
  "coverageInsights": [
    { "concern": "...", "recommendation": "...", "severity": "high" }
  ]
}

[saju 5항목 작성 규칙 — 매우 중요]
0. **시점 톤 — 하이브리드**:
   - 메인은 **타고난 기운과 앞으로의 큰 흐름** (장기 톤). "타고난 사주는 ~", "본래 ~한 기운이 강합니다", "앞으로도 ~ 흐름이 따라오니 ~" 같은 표현을 기본으로.
   - 포인트로 **"특히 올해는 ~"** 같이 한 해 강조점을 1~2번 자연스럽게 섞어주세요.
   - "여생", "평생" 같이 무거운 표현은 피하고 "앞으로의 흐름", "타고난 기운", "긴 흐름 안에서" 같이 부드럽게.
1. **백그라운드 컨텍스트 절대 직접 언급 금지**: "검진 결과", "진단받은", "BMI", "혈압", "콜레스테롤", "흡연", "음주", "가족력", "위험도", "+OO%", "동년배 대비", "산출 결과" 등 데이터 분석가의 어휘를 절대 쓰지 마세요. 의학 용어/병명도 가능한 회피.
2. **한자 절대 출력 금지**: 한국어로만 작성. "甲", "水", "木", "金", "土", "(水)", "(木)" 같은 한자 또는 괄호 안 한자 표기를 출력하지 마세요. 오행은 "목(木)" 대신 그냥 "목 기운", "수 기운"처럼 한글로만 표현. 천간/지지도 "갑(甲)" 대신 "갑목" 같은 한글 표기로.
3. **사주명리학의 언어로만**: 오행(목/화/토/금/수)의 기운, 천간(갑을병정...) · 지지(자축인묘...), 음양, 운기, 흐름 등 전통 사주의 표현 사용. 예) "수의 기운이 다소 약해 신장과 방광 계통의 흐름을 길게 살피는 것이 좋습니다" "본래 토 기운이 들어와 안정된 흐름이 따라옵니다".
4. **결과에 명리학적 근거를 자연스럽게 깔기**: 마치 사주를 직접 본 명리학자가 말하듯. 백그라운드의 현실을 사주의 흐름으로 '재해석'해서 표현.
5. **건강 항목**: 백그라운드의 건강 약점을 사주의 기운(화가 과해 심장, 수가 약해 신장 등)으로 풀어 쓰되, 의학 진단 형식("∼병이 우려됩니다") 금지. "타고난 흐름상 ∼을 길게 살피는 것이 좋으며, 특히 올해는 ∼" 같은 장기 + 시점 강조 톤.
6. **금전 항목**: 보장 부족을 직접 말하지 말고 "재물의 흐름에 빈 곳이 있어 긴 호흡으로 보호막을 갖추는 것이 좋다"는 식의 사주적 은유로 표현.
7. **톤**: 따뜻하고 긍정적, 단정·경고 표현 자제. 각 항목 5~7줄(약 200~300자) 한국어.
8. **이름은 자연스럽게 한 번씩 호명** ("${customer.name}님의 사주는..." 식, "올해 사주" 같은 1년 한정 표현은 피함).

[coverageInsights 작성 규칙 — 중요]
- saju 5항목과 분리된 별도 섹션이라 직접적 표현 OK이지만, **concern은 부족함을 알리는 표현 절대 금지**. 신뢰감을 떨어뜨립니다.
- **금지 예**: "상해입원의료비 부족", "암 보장 부족", "심혈관 진단비 부족", "보장 갭 OO만원" 등.
- **권장 예**: "건강 흐름과 의료비 대비 점검", "심뇌혈관 보장 강화 시기", "암 진단·치료 보장 균형", "갑작스런 사고 대비", "노후 의료비 흐름 정비" 같이 12~18자 사이의 **포괄적·테마형 타이틀**로 작성.
- recommendation은 한두 문장으로 구체적인 권고 (어떤 보장 점검 권장, 왜인지 자연스럽게 — 단, "OO만원 부족" 같은 수치 노출 금지).
- severity: high(즉시 점검 필요) / medium(권장) / low(참고).
- 백그라운드의 가족력·진단·위험도가 있으면 그것을 우선 반영해 2~4개.

응답은 JSON만. 다른 설명·머리말·코드블록 마크 금지.
`;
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
