/**
 * 한국형 심장나이 산출 엔진.
 *
 * 출처: 국민건강보험 일산병원 연구소 (2016).
 *      "표본 코호트를 이용한 한국형 심장나이 모델 생성" (연구보고서 2016-20-004)
 *      신상훈·전동운·오성진·윤세정·박종관·이한철·육태미·임현선
 *
 * NHIS 표본코호트 약 35만 명 데이터로 5년 심혈관질환(MACE) 발생 Cox PH 모델 학습.
 * Table 3-4의 회귀계수 (남/여 × statin 복용±) 4개 모델 사용.
 *
 * 알고리즘 (p39):
 *   λ(t) = λ₀(t) × exp{β'x}
 *   riskscore = 1 - S₀(5)^exp{β'x_self - β'optimal}
 *   심장나이(HA): optimal 비-age 변수 + age=HA 일 때 같은 riskscore를 갖는 age
 *
 *   유도:
 *     1 - S₀(5)^exp{β_age × ln(HA) - β_age × ln(age_self)} = riskscore
 *     → HA = age_self × (ln(1-RS) / ln(S₀(5)))^(1/β_age)
 */

import type { CheckupSnapshot, CustomerInfo, OrganAgeItem, AgeGrade, QuestionInfo } from '../../../../types/insurance_report';

// ────── NHIMC 2016 Table 3-4 회귀계수 ──────

interface HeartAgeModel {
  log_age: number;
  log_bmi: number;
  log_sbp: number;
  DM: number;
  HTN_DIAG: number;
  current_ascvd: number;
  smoking: number;
  log_hdl: number;
  log_ldl: number;
  S0_5: number;
}

const MODEL_MEN_NO_STATIN: HeartAgeModel = {
  log_age: 4.50594, log_bmi: -0.64872, log_sbp: 0.63962,
  DM: 0.46181, HTN_DIAG: 0.48029, current_ascvd: 0.73843,
  smoking: 0.42915, log_hdl: -0.42857, log_ldl: 0.2605,
  S0_5: 0.988363,
};
const MODEL_MEN_STATIN: HeartAgeModel = {
  log_age: 4.06118, log_bmi: -1.30747, log_sbp: 0.49182,
  DM: 0.36349, HTN_DIAG: 0.59989, current_ascvd: 0.39743,
  smoking: 0.4734, log_hdl: -0.27432, log_ldl: 0.24932,
  S0_5: 0.980641,
};
const MODEL_WOMEN_NO_STATIN: HeartAgeModel = {
  log_age: 5.24817, log_bmi: -0.1671, log_sbp: 0.88183,
  DM: 0.38102, HTN_DIAG: 0.46369, current_ascvd: 0.72888,
  smoking: 0.30334, log_hdl: -0.15688, log_ldl: 0.02519,
  S0_5: 0.990911,
};
const MODEL_WOMEN_STATIN: HeartAgeModel = {
  log_age: 5.27075, log_bmi: -0.8, log_sbp: 0.81422,
  DM: 0.54188, HTN_DIAG: 0.74323, current_ascvd: 0.77866,
  smoking: 0.66132, log_hdl: -0.32105, log_ldl: 0.41701,
  S0_5: 0.990518,
};

// 적절한 상태 (논문 p39)
const OPTIMAL_BMI = 22.5;
const OPTIMAL_SBP = 125;
const OPTIMAL_HDL = 45;
const OPTIMAL_LDL = 120;

// ────── 유틸 ──────

/**
 * 시계열에서 가장 최근의 non-null 값을 찾음 — latest 검진에 빠진 항목(예: 지질) 보완용.
 */
function getLatestNonNull<T>(snapshots: T[], get: (s: T) => number | undefined): number | undefined {
  for (let i = snapshots.length - 1; i >= 0; i--) {
    const v = get(snapshots[i]);
    if (v != null && Number.isFinite(v)) return v;
  }
  return undefined;
}

function gradeFromDiff(diff: number): AgeGrade {
  if (diff <= -3) return 'good';
  if (diff <= 3) return 'normal';
  if (diff <= 7) return 'bad';
  return 'veryBad';
}

// ────── 메인 산출 ──────

export interface HeartAgeInput {
  customer: CustomerInfo;
  series: CheckupSnapshot[];
  questions?: QuestionInfo;
}

export function computeHeartAge(input: HeartAgeInput): OrganAgeItem | undefined {
  const { customer, series, questions } = input;
  if (!customer.gender || customer.age == null || series.length === 0) return undefined;
  const age = customer.age;
  const isMen = customer.gender === '남';

  const latest = series[series.length - 1];

  // BMI: latest에 있어야
  const bmi = latest.bmi;
  const sbp = latest.bloodPressure?.systolic;
  // HDL/LDL은 지질 패널 검진에만 있어 latest에 없을 수 있음 → 시계열에서 가장 최근 값
  const hdl = getLatestNonNull(series, (s) => s.hdlCholesterol);
  const ldl = getLatestNonNull(series, (s) => s.ldlCholesterol);
  const fbs = latest.fastingBloodSugar;

  if (bmi == null || sbp == null) return undefined;
  // HDL/LDL은 default optimal로 fallback (없으면 평균 사람 가정)
  const hdl_use = hdl ?? OPTIMAL_HDL;
  const ldl_use = ldl ?? OPTIMAL_LDL;

  // 질환 플래그 (질환력에서 도출)
  const diseases = questions?.diseases ?? [];
  const isDiabetic = (fbs != null && fbs >= 126) || diseases.some((d) => d.disease === '당뇨병' && d.diagnosed);
  const isHypertensive = (sbp >= 140) || diseases.some((d) => d.disease === '고혈압' && d.diagnosed);
  const isASCVD = diseases.some(
    (d) => (d.disease.includes('심장') || d.disease.includes('뇌졸중')) && d.diagnosed,
  );
  const isSmoking = (questions?.smoking ?? []).some((s) => s.tense === '현재');
  const isStatin = diseases.some((d) => d.disease === '이상지질혈증' && d.medicated);

  const dm = isDiabetic ? 1 : 0;
  const htn = isHypertensive ? 1 : 0;
  const ascvd = isASCVD ? 1 : 0;
  const smk = isSmoking ? 1 : 0;

  const model = isMen
    ? (isStatin ? MODEL_MEN_STATIN : MODEL_MEN_NO_STATIN)
    : (isStatin ? MODEL_WOMEN_STATIN : MODEL_WOMEN_NO_STATIN);

  // β'x_self - β'optimal (age 항은 같이 빠짐)
  const linearDiff =
    model.log_bmi * (Math.log(bmi) - Math.log(OPTIMAL_BMI)) +
    model.log_sbp * (Math.log(sbp) - Math.log(OPTIMAL_SBP)) +
    model.DM * dm +
    model.HTN_DIAG * htn +
    model.current_ascvd * ascvd +
    model.smoking * smk +
    model.log_hdl * (Math.log(hdl_use) - Math.log(OPTIMAL_HDL)) +
    model.log_ldl * (Math.log(ldl_use) - Math.log(OPTIMAL_LDL));

  // riskscore (5년 MACE 발생 확률)
  const RS = 1 - Math.pow(model.S0_5, Math.exp(linearDiff));
  if (!Number.isFinite(RS) || RS <= 0 || RS >= 1) return undefined;

  // 심장나이: optimal 비-age 사람이 같은 RS를 가지려면 age = HA
  // ln(1 - RS) = exp{β_age × ln(HA) - β_age × ln(age_self)} × ln(S₀(5))
  // ln(1 - RS) / ln(S₀(5)) = exp{β_age × ln(HA / age_self)}
  // HA = age_self × (ln(1-RS) / ln(S0))^(1/β_age)
  const ratio = Math.log(1 - RS) / Math.log(model.S0_5);
  const heartAge = age * Math.pow(ratio, 1 / model.log_age);

  if (!Number.isFinite(heartAge) || heartAge < 1 || heartAge > 200) return undefined;

  const rounded = Math.round(heartAge * 10) / 10;
  const diff = Math.round((rounded - age) * 10) / 10;

  return {
    age: rounded,
    difference: diff,
    grade: gradeFromDiff(diff),
    medicated: isStatin,
  };
}
