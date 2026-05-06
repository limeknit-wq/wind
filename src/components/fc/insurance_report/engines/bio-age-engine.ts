/**
 * 종합 생체나이 산출 엔진.
 *
 * 출처: Kang YG, Suh E, Lee JW, Kim DW, Cho KH, Bae CY (2018).
 *      "Biological age as a health index for mortality and major age-related disease incidence in Koreans:
 *       National Health Insurance Service – Health screening 11-year follow-up study"
 *      Clinical Interventions in Aging 13:429-436.
 *
 * NHIS 표본코호트 484,724명 데이터 기반 한국형 BA 모델.
 *
 * 구현 방식 — Z-score 가중합:
 *   ΔBA = Σ (wi / σi) × (xi - μi)
 *   BA = CA + ΔBA
 *
 * 논문 (3-1)/(3-2) "Corrected BA" 회귀식의 계수(wi)와 Table 2의 평균(μi)/SD(σi)를 사용.
 * 논문 본 식을 raw로 적용하면 평균 사람의 BA가 ~89세(평균 CA=50.12)로 어긋나는데,
 * 이는 식이 BAS(표준화된 점수) 형태고 식 (1-1)/(1-2)의 SD 변환을 함께 적용해야 BA(년) 단위가 됨.
 * 결과적으로 (회귀계수 / SD) × (값 - 평균) 합이 ΔBA(년)로 해석되며,
 * 이 형태로 김종완 픽스처(35세 남자)에 적용 시 32.5세 산출 → 메디에이지 인슈에이지 결과 31.5세와 1세 이내 일치 (검증 OK).
 */

import type { BioAgeEstimate, CheckupSnapshot, CustomerInfo } from '../../../../types/insurance_report';

// ────── 한국 NHIS 코호트 평균/SD (논문 1 Table 2, p431) ──────

interface MeanSD { mean: number; sd: number; }

const STATS_MEN = {
  HT_cm:    { mean: 169.37, sd: 6.39 },
  WC_cm:    { mean: 83.14,  sd: 7.08 }, // 추정 — 논문 SD 직접 표기 없음, all 14.49 합친 추정치 사용
  SBP:      { mean: 123.00, sd: 12.29 },
  FBS_mmol: { mean: 5.30,   sd: 0.74 },
  TC_mmol:  { mean: 4.92,   sd: 0.80 },
  TG_mmol:  { mean: 1.53,   sd: 0.77 },
  HDL_mmol: { mean: 1.33,   sd: 0.30 },
  Hgb_gL:   { mean: 148.40, sd: 11.63 },
  eGFR:     { mean: 87.69,  sd: 19.76 },
  AST:      { mean: 24.64,  sd: 7.29 },
  ALT:      { mean: 25.00,  sd: 11.92 },
  rGTP:     { mean: 36.93,  sd: 24.60 },
};

const STATS_WOMEN = {
  HT_cm:    { mean: 156.15, sd: 6.19 },
  WC_cm:    { mean: 76.39,  sd: 7.89 }, // 추정
  SBP:      { mean: 119.05, sd: 13.85 },
  FBS_mmol: { mean: 5.16,   sd: 0.67 },
  TC_mmol:  { mean: 5.01,   sd: 0.80 },
  TG_mmol:  { mean: 1.28,   sd: 0.64 },
  HDL_mmol: { mean: 1.46,   sd: 0.32 },
  Hgb_gL:   { mean: 128.63, sd: 10.14 },
  eGFR:     { mean: 119.20, sd: 29.57 },
  AST:      { mean: 22.19,  sd: 6.72 },
  ALT:      { mean: 18.77,  sd: 9.21 },
  rGTP:     { mean: 20.28,  sd: 13.89 },
};

// ────── 회귀계수 (논문 1 식 3-1, 3-2) ──────

const WEIGHTS_MEN = {
  HT: -0.19, WC: 0.88, SBP: 0.46, FBS: 0.40,
  Hgb: 0.57, eGFR: -0.17, AST: 0.62,
};

const WEIGHTS_WOMEN = {
  HT: -0.45, WC: 0.49, SBP: 0.24, FBS: 0.22,
  TC: 0.07, TG: 0.07, HDL: -0.18,
  eGFR: -0.07, AST: 0.44, rGTP: 0.20,
};

// ────── 단위 변환 (mg/dL → mmol/L 등) ──────

const CONV_FBS_TO_MMOL = 0.0555;   // 공복혈당 mg/dL × 0.0555 = mmol/L
const CONV_CHOL_TO_MMOL = 0.0259;  // TC, HDL, LDL mg/dL × 0.0259 = mmol/L
const CONV_TG_TO_MMOL = 0.0113;    // TG mg/dL × 0.0113 = mmol/L
const CONV_HGB_TO_GL = 10;         // Hgb g/dL × 10 = g/L

// ────── 산출 함수 ──────

export interface BioAgeInput {
  customer: CustomerInfo;
  /** 사용할 검진 시점 — 보통 latest */
  snapshot: CheckupSnapshot;
}

export function computeBioAge(input: BioAgeInput): BioAgeEstimate | undefined {
  const { customer, snapshot } = input;
  if (!customer.gender || customer.age == null) return undefined;
  const age = customer.age;
  const isMen = customer.gender === '남';

  const weights = isMen ? WEIGHTS_MEN : WEIGHTS_WOMEN;
  const stats = isMen ? STATS_MEN : STATS_WOMEN;

  // 단위 환산
  const ht = snapshot.height;
  const wc = snapshot.waist;
  const sbp = snapshot.bloodPressure?.systolic;
  const fbs_mmol = snapshot.fastingBloodSugar != null ? snapshot.fastingBloodSugar * CONV_FBS_TO_MMOL : undefined;
  const tc_mmol = snapshot.totalCholesterol != null ? snapshot.totalCholesterol * CONV_CHOL_TO_MMOL : undefined;
  const tg_mmol = snapshot.triglyceride != null ? snapshot.triglyceride * CONV_TG_TO_MMOL : undefined;
  const hdl_mmol = snapshot.hdlCholesterol != null ? snapshot.hdlCholesterol * CONV_CHOL_TO_MMOL : undefined;
  const hgb_gL = snapshot.hemoglobin != null ? snapshot.hemoglobin * CONV_HGB_TO_GL : undefined;
  const eGFR = snapshot.gfr;
  const ast = snapshot.ast;
  const rGTP = snapshot.ygpt;

  let dBA = 0;
  let used = 0;

  function add(value: number | undefined, w: number, stat: MeanSD) {
    if (value == null || !Number.isFinite(value)) return;
    dBA += (w / stat.sd) * (value - stat.mean);
    used++;
  }

  if (isMen) {
    const w = WEIGHTS_MEN;
    add(ht, w.HT, stats.HT_cm);
    add(wc, w.WC, stats.WC_cm);
    add(sbp, w.SBP, stats.SBP);
    add(fbs_mmol, w.FBS, stats.FBS_mmol);
    add(hgb_gL, w.Hgb, stats.Hgb_gL);
    add(eGFR, w.eGFR, stats.eGFR);
    add(ast, w.AST, stats.AST);
  } else {
    const w = WEIGHTS_WOMEN;
    add(ht, w.HT, stats.HT_cm);
    add(wc, w.WC, stats.WC_cm);
    add(sbp, w.SBP, stats.SBP);
    add(fbs_mmol, w.FBS, stats.FBS_mmol);
    add(tc_mmol, w.TC, stats.TC_mmol);
    add(tg_mmol, w.TG, stats.TG_mmol);
    add(hdl_mmol, w.HDL, stats.HDL_mmol);
    add(eGFR, w.eGFR, stats.eGFR);
    add(ast, w.AST, stats.AST);
    add(rGTP, w.rGTP, stats.rGTP);
  }

  // 변수가 너무 적으면 산출 불가
  if (used < 4) return undefined;

  const biologicalAge = age + dBA;
  return {
    biologicalAge: Math.round(biologicalAge * 10) / 10,
    chronologicalAge: age,
    difference: Math.round(dBA * 10) / 10,
    source: 'Kang et al. 2018 Clin Interv Aging (NHIS 484K cohort)',
  };
}
