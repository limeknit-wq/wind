/**
 * 인슈에이지 보고서 도메인 모델.
 * CODEF 응답(`HealthCheckupData`/`ContractInfoData`)을 mapper로 변환한 결과.
 * 보고서 컴포넌트는 이 타입에만 의존해야 함 (CODEF 응답 직접 의존 X).
 */

// ───────────── 보고서 루트 ─────────────

export interface InsuranceReport {
  customer: CustomerInfo;
  health: HealthData;
  insurance: InsuranceData;
  /** NHIS 진료/투약 내역 — 병원 방문 단위로 묶음, 각 항목 안에 처방약 리스트 */
  treatments?: TreatmentVisit[];
  /** 산출 엔진 결과 (생체나이 / 위험도 / 의료비 / 노후 등) */
  estimates: InsuranceEstimates;
  /** 고급 분석: AI 사전 설문지 응답 봉투. 없으면 기본 분석 모드로 간주 (6개 신규 INDEX 자동 제외). */
  survey?: SurveyEnvelope;
  /** 'advanced' 일 때 신규 6개 INDEX 활성. 기본 'basic'. */
  analysisLevel?: 'basic' | 'advanced';
}

// ───────────── 고급 분석 — 사전 설문 응답 봉투 ─────────────

export interface SurveyAnswerOptions {
  options?: string[];
  custom?: string;
}
export interface SurveyAnswerPriorities {
  priorities?: string[];
  custom?: string;
}
export interface SurveyEnvelope {
  customer?: { name?: string; birthDate?: string; phone?: string };
  answers?: {
    q1_job?: SurveyAnswerOptions;
    q2_personality?: SurveyAnswerOptions;
    q3_income?: SurveyAnswerOptions;
    q4_savings?: SurveyAnswerOptions;
    q5_assets?: SurveyAnswerOptions;
    q6_family?: SurveyAnswerOptions;
    q7_concern?: SurveyAnswerPriorities;
    q8_interests?: { options?: string[] };
    q9_lifeStage?: SurveyAnswerOptions;
    q10_recentMind?: SurveyAnswerOptions;
  };
  consents?: { mydataAuth?: boolean; credit4uAuth?: boolean; privacy?: boolean };
  submittedAt?: string;
}

// ───────────── 산출 엔진 결과 ─────────────

export interface InsuranceEstimates {
  bioAge?: BioAgeEstimate;
  organAges?: OrganAges;
  diseaseRisks?: DiseaseRisks;
  cancerRisks?: CancerRisks;
  medicalCosts?: MedicalCostEstimate;
  lifespan?: LifespanEstimate;
  /** NHIS 공식 건강나이 (자체 BA와 별개의 보조 데이터, 있을 때만) */
  nhisHealthAge?: NhisHealthAge;
  /** Gemini로 산출한 사주풀이 + 보장 인사이트 (있을 때만) */
  saju?: SajuResult;
  /** 고급 분석 — Gemini Pro 3-way 결과 (advanced + survey 일 때만) */
  advanced?: AdvancedReportData;
}

// ───────────── 고급 분석 결과 (Gemini 3-way 합성) ─────────────

/** 백엔드 응답 — POST /api/v1/fc/ai/advanced-report */
export interface AdvancedReportData {
  surveySummary?: AdvancedSurveySummary;
  personality?: AdvancedPersonality;
  finance?: AdvancedFinance;
  career?: AdvancedCareer;
  family?: AdvancedFamily;
  coreConcern?: AdvancedCoreConcern;
}

export interface AdvancedSurveySummary {
  intro?: string;
  rows?: Array<{ no: string; category: string; selectedPills: string[]; customNote?: string }>;
}

export interface AdvancedPersonality {
  keywords?: string[];
  axes?: Record<string, { value: number; label: string; interpretation: string }>;
  effectiveApproach?: string[];
  avoidApproach?: string[];
  toneGuide?: string;
}

export interface AdvancedFinance {
  estimated?: boolean;
  asOfMonth?: string;
  householdIncomeWon?: number | null;
  savingRate?: number | null;
  debtRatio?: number | null;
  cashflow?: Array<{ category: string; amountWon: number | null; ratio: number | null; diagnosis: string }>;
  cashflowVerdict?: { headline: string; body: string };
  balanceSheet?: Array<{ category: string; amountWon: number | null; ratio: number | null; note: string }>;
  keyRatios?: Array<{ title: string; body: string }>;
  rebalance3y?: Array<{ category: string; current: string; target: string; action: string }>;
  retirement?: {
    neededWon?: number | null;
    expectedWon?: number | null;
    shortageWon?: number | null;
    assumptions?: Array<{ category: string; current: string; at65: string; basis: string }>;
  };
  shortageScenarios?: Array<{ title: string; body: string; outcome: string }>;
  recommendation?: string;
  coreMessage?: string;
}

export interface AdvancedCareer {
  estimated?: boolean;
  position?: { company?: string; role?: string; workType?: string };
  riskProfile?: Array<{ area: string; intensity: string; interpretation: string }>;
  incomeCurve?: Array<{ age: string; annualWon: number | null; monthlyNetWon: number | null; basis: string }>;
  scenarios?: Array<{ name: string; probability: number; flow: string; insuranceImplication: string }>;
  coachingCore?: string;
}

export interface AdvancedFamily {
  members?: Array<{ role: string; status: string; insuranceImplication: string; detail: string }>;
  sandwichTimeline?: Array<{ period: string; childStage: string; parentStage: string; situation: string }>;
  coverageConclusions?: Array<{ priority: number; title: string; body: string }>;
}

export interface AdvancedCoreConcern {
  q10Quote?: string;
  q10QuoteEstimated?: boolean;
  fourTasks?: Array<{ colorTone: string; title: string; deadline: string; gap: string }>;
  decisionFatigue?: string;
  resolutionPrinciple?: string;
  threeStageRoadmap?: Array<{ stage: number; period: string; action: string; monthlyBurden: string }>;
  lifeCoachingMessage?: string;
  lifeTimeline?: Array<{ period: string; label: string; detail: string }>;
  finalMessage?: string;
}

/**
 * Phase A (페이지 ① 종합운세) — 4기둥 + 세운 + 종합/4구역/월별주의.
 * 기존 saju 5항목은 backward compat 으로 optional 유지 (Phase A 에서 미사용).
 */
export interface SajuResult {
  /** 4기둥 + 세운 (백엔드 deterministic 계산값). Phase A 신규. */
  pillars?: SajuPillars;
  /** 종합운세 본문 한 단락. Phase A 신규. */
  overall?: string;
  /** 4구역 운세. Phase A 신규. */
  fortunes?: SajuFortunes;
  /** 월별 주의 시기 5행. Phase A 신규. */
  monthlyAlerts?: SajuMonthlyAlert[];
  /** 5오행 100분위 + 해석 (Phase B 신규). */
  fiveElements?: SajuFiveElements;
  /** 음양 분위 + 해석 (Phase B 신규). */
  yinYang?: SajuYinYang;
  /** 오행 코칭 — 헤드라인/본문/권고 3행 (Phase B 신규). */
  fiveElementCoaching?: SajuFiveElementCoaching;
  /** 토정비결 — 본괘 + 풀이 + 12개월 + 종합 코멘트 (Phase C 신규). */
  tojeong?: SajuTojeong;
  /** 사자성어 7 + 음양오행 3-card 요약 (Phase D 신규). */
  idiomsAndYinyang?: SajuIdiomsAndYinyang;
  /** 기존 5항목 — Phase A 에서는 채워지지 않을 수 있음. */
  saju?: {
    general: string;
    health: string;
    business: string;
    finance: string;
    love: string;
  };
  /** 건강 데이터 기반 보장 인사이트 (Phase A 미사용) */
  coverageInsights?: SajuCoverageInsight[];
  /** 산출 시점 (캐싱 비교용 ISO) */
  generatedAt: string;
  /** 사용된 모델 */
  modelUsed: string;
}

export interface SajuPillars {
  yearGanji: string;        // "辛未"
  monthGanji: string;       // "癸巳"
  dayGanji: string;         // "甲子"
  hourGanji: string | null; // 시간 미입력 시 null
  seunYear: string;         // "2026"
  seunGanji: string;        // "丙午"
  seunElementDesc: string;  // "火 旺"
}

export interface SajuFortunes {
  health: string;   // 건강 운 2~3문장
  wealth: string;   // 금전 운 2~3문장
  family: string;   // 가족 운 2~3문장
  career: string;   // 커리어 운 2~3문장
  love?: string;    // 연애/결혼 운 (편의기능 단독 사주풀이)
}

export interface SajuMonthlyAlert {
  month: string;    // "2026.06"
  element: string;  // "火 旺", "水 始" 등
  point: string;    // 한 문장 주의 포인트
}

// Phase B — 오행/음양 100분위
export interface SajuFiveElement {
  /** 0~100 분위 (deterministic). */
  percentile: number;
  /** AI 해석 1~2문장. */
  interpretation: string | null;
}

export interface SajuFiveElements {
  wood: SajuFiveElement;   // 목
  fire: SajuFiveElement;   // 화
  earth: SajuFiveElement;  // 토
  metal: SajuFiveElement;  // 금
  water: SajuFiveElement;  // 수
}

export interface SajuYinYang {
  yangPercentile: number;  // 0~100
  yinPercentile: number;
  yang: string | null;     // AI 해석 1문장
  yin: string | null;
}

export interface SajuFiveElementCoaching {
  headline: string | null;
  body: string | null;
  recommendations: string[];  // 정확히 3개
}

// Phase C — 토정비결
export interface SajuTojeongMainGwa {
  number: number;                    // 본괘 번호 (예: 351, deterministic)
  hanja: string | null;              // 한자 (예: 水雷屯)
  hangul: string | null;             // 한글 (예: 수뢰둔)
  oneLineSummary: string | null;
  fortuneSummary: string | null;
}

export interface SajuMonthlyTojeong {
  month: number;                     // 1~12
  idiomHanja: string | null;
  idiomHangul: string | null;
  interpretation: string | null;
  fortune: string | null;            // 평길/길/주의/긴급
}

export interface SajuTojeong {
  mainGwa: SajuTojeongMainGwa | null;
  mainGwaInterpretation: string | null;
  monthlyTojeong: SajuMonthlyTojeong[];
  overallComment: string | null;
}

// Phase D — 사자성어 7 + 음양오행 3-card 요약
export interface SajuIdiom {
  number: number;
  hanja: string | null;
  hangul: string | null;
  meaning: string | null;
  application: string | null;
}

export interface SajuSummaryCard {
  headline: string | null;     // 한자 표기 (예: 甲木 / 水 旺 / 土 弱 / 土 · 火)
  subtitle: string | null;     // 부제 (5~10자, 일간 카드만)
  description: string | null;  // 한 줄 설명
}

export interface SajuIdiomsAndYinyang {
  idioms: SajuIdiom[];          // 정확히 7개
  ilgan: SajuSummaryCard | null;
  balance: SajuSummaryCard | null;
  heesin: SajuSummaryCard | null;
}

export interface SajuCoverageInsight {
  /** 우려 사항 — 예: "고혈압 + 가족력 심혈관" */
  concern: string;
  /** 권장 사항 — 한두 줄 자연어 */
  recommendation: string;
  /** 우선순위 */
  severity: 'high' | 'medium' | 'low';
}

/**
 * NHIS(국민건강보험공단) 공식 건강나이 — 자체 KDM BA와 별개의 보조 정보.
 * 자체 KDM은 검진값 종합(메디에이지 방식),
 * NHIS는 위험요인 가산형이라 결과가 다를 수 있음.
 * 보고서에서는 자체 BA를 메인으로, NHIS는 신뢰성 보강용으로 작은 박스에 표시.
 */
export interface NhisHealthAge {
  age: number;
  chronologicalAge: number;
  difference: number;
  note?: string;
  changeAfter?: string;
  riskFactors: NhisRiskFactor[];
}

export interface NhisRiskFactor {
  /** 위험요인명 ("허리둘레", "혈압(수축기)" 등) */
  factor: string;
  /** 현재 상태 ("74", "124" 등) */
  state: string;
  /** 권장 행동 ("적절한 허리둘레를 유지하면" 등) */
  type: string;
  /** 권장값 ("남: 90 미만" 등) */
  recommendValue: string;
}

/**
 * 등급 분류 — 메디에이지 인슈에이지 4단계.
 * 좋음 / 보통 / 나쁨 / 매우나쁨.
 */
export type AgeGrade = 'good' | 'normal' | 'bad' | 'veryBad';

export interface BioAgeEstimate {
  /** 산출된 생체나이 */
  biologicalAge: number;
  /** 주민등록 나이 */
  chronologicalAge: number;
  /** 차이 (BA - CA). 음수면 동년배보다 젊음 */
  difference: number;
  /** 산출 모델명 (출처 표기용) */
  source: string;
}

export interface OrganAges {
  /** 심장 나이 (NHIMC 2016 한국형 모델) */
  heart?: OrganAgeItem;
  /** 신장 나이 (eGFR/Cr 기반 자체 분해) */
  kidney?: OrganAgeItem;
  /** 간 나이 (AST/ALT/r-GTP 기반 자체 분해) */
  liver?: OrganAgeItem;
  /** 췌장 나이 (FBS 기반 자체 분해) */
  pancreas?: OrganAgeItem;
  /** 비만체형 나이 (BMI/허리 기반) */
  body?: OrganAgeItem;
}

export interface OrganAgeItem {
  age: number;
  difference: number;
  grade: AgeGrade;
  /** 약물 복용 표시 (메디에이지 카드의 약 아이콘) */
  medicated?: boolean;
}

/**
 * 9종 질병 위험도 (INDEX4).
 * 위험도는 동년배 대비 상대 위험 (% 표기, 양수면 위험 ↑).
 */
export interface DiseaseRisks {
  obesity?: DiseaseRiskItem;
  hyperlipidemia?: DiseaseRiskItem;
  hypertension?: DiseaseRiskItem;
  diabetes?: DiseaseRiskItem;
  ischemicHeart?: DiseaseRiskItem;
  acuteMI?: DiseaseRiskItem;
  cerebrovascular?: DiseaseRiskItem;
  stroke?: DiseaseRiskItem;
  dementia?: DiseaseRiskItem;
}

export interface DiseaseRiskItem {
  /** 동년배 대비 상대 위험도 (-1~+inf, 0이면 평균. 0.54 = +54% = 고위험) */
  relativeRisk: number;
  /** 8등급 분류 */
  grade: RiskGrade8;
  /** 출처 */
  source: string;
}

/** 8등급 (질병) */
export type RiskGrade8 =
  | 'safe' | 'normal' | 'interest' | 'caution'
  | 'watch' | 'warning' | 'danger' | 'critical';

/** 5등급 (암) */
export type RiskGrade5 = 'safe' | 'caution' | 'warning' | 'danger' | 'critical';

export interface CancerRisks {
  liver?: CancerRiskItem;
  stomach?: CancerRiskItem;
  kidney?: CancerRiskItem;
  bladder?: CancerRiskItem;
  prostate?: CancerRiskItem;
  lung?: CancerRiskItem;
  gallbladder?: CancerRiskItem;
  pancreas?: CancerRiskItem;
  colon?: CancerRiskItem;
  thyroid?: CancerRiskItem;
}

export interface CancerRiskItem {
  relativeRisk: number;
  grade: RiskGrade5;
  source: string;
}

export interface MedicalCostEstimate {
  /** 내년도 본인 / 동년배 평균 (원) */
  nextYear: { self: number; peerAverage: number };
  /** 10년 누적 */
  tenYear: { self: number; peerAverage: number };
  /** 생애 누적 (현재 ~ 기대수명) */
  lifetime: { self: number; peerAverage: number };
  /** 외래 일수 — 내년/10년/생애 */
  outpatientDays?: { nextYear: number; tenYear: number; lifetime: number; peerLifetime: number };
  /** 입원 일수 */
  inpatientDays?: { nextYear: number; tenYear: number; lifetime: number; peerLifetime: number };
}

export interface LifespanEstimate {
  /** 기대수명 (살 것으로 예측되는 총 나이) */
  expectedAge: number;
  /** 동년배 평균 기대수명 */
  peerExpectedAge: number;
  /** 노화등수 (1~100, 낮을수록 좋음) */
  agingRank?: number;
  /** 노화 속도 (1.0이 표준) */
  agingPace?: number;
  /** 은퇴까지 남은 기간 (년) */
  yearsToRetirement?: number;
  /** 은퇴~기대수명 생활 기간 (년) */
  retirementYears?: number;
  /** 노후 자금 총액 (원) */
  retirementFund?: number;
  /** 추천 사망보험금 (원) */
  recommendedDeathBenefit?: number;
}

export interface CustomerInfo {
  name: string;
  gender?: '남' | '여';
  birthDate?: string;       // YYYYMMDD
  age?: number;
  insuredAgeDate?: string;  // 상령일 표기 (YYYY-MM-DD)
  managerName?: string;
  branchName?: string;
  analysisDate?: string;    // 분석일 (YYYY년 M월 D일)
  examDate?: string;        // 가장 최근 검진일 (YYYY년 M월 D일)
  /** 사주풀이용 — "양력" / "음력" / null. Phase A 백엔드는 양력 가정. */
  calendarType?: string;
  /** 사주풀이 시주 산출용. 0~23. null 가능(시주 미상). */
  birthHour?: number | null;
  /** 보조 (분 단위). 0~59. */
  birthMinute?: number | null;
}

// ───────────── 검진 ─────────────

export interface HealthData {
  /** 시계열 — 오래된 → 최신 순 */
  series: CheckupSnapshot[];
  /** 가장 최근 검진 */
  latest?: CheckupSnapshot;
  /** 정상A / 정상B / 질환의심 기준치 */
  references: ReferenceLevels;
  /** 가장 최근 문진 (없을 수 있음) */
  questions?: QuestionInfo;
}

export interface CheckupSnapshot {
  /** YYYY */
  year: string;
  /** MMDD 또는 YYYYMMDD */
  date: string;
  /** YYYYMMDD 정규화 */
  ymd: string;
  organization?: string;
  judgement?: string;
  opinion?: string;

  // 측정값 — 숫자 변환 가능한 건 number, 그 외 문자열 그대로
  height?: number;          // cm
  weight?: number;          // kg
  waist?: number;           // cm
  bmi?: number;             // kg/m²
  sight?: string;           // "1.2/1.2"
  hearing?: string;         // "정상/정상"
  bloodPressure?: BloodPressure;
  urinaryProtein?: string;  // "음성"/"약양성"/...
  hemoglobin?: number;      // g/dL
  fastingBloodSugar?: number; // mg/dL
  totalCholesterol?: number;
  hdlCholesterol?: number;
  ldlCholesterol?: number;
  triglyceride?: number;
  serumCreatinine?: number;
  gfr?: number;             // mL/min/1.73m²
  ast?: number;             // U/L
  alt?: number;
  ygpt?: number;
  tbChestDisease?: string;
  osteoporosis?: string;
}

export interface BloodPressure {
  systolic: number;
  diastolic: number;
  /** "118/75" 원본 */
  raw: string;
}

export interface ReferenceLevels {
  /** 측정 항목별 단위 ("cm", "mg/dL", ...) */
  units: Record<string, string>;
  /** 정상A 기준 */
  normalA: Record<string, string>;
  /** 정상B 기준 (경계) */
  normalB: Record<string, string>;
  /** 질환의심 기준 */
  abnormal: Record<string, string>;
}

export interface QuestionInfo {
  smokingStatus?: string;
  alcoholPeriod?: string;
  alcoholCount?: string;
  hepatitisBCarrier?: string;
  ecigaretteEverUsed?: string;
  ecigaretteRecentDays?: string;

  /** 질환력/약물치료/가족력을 질환별로 합쳐둠 */
  diseases: DiseaseFlag[];
  smoking: SmokingItem[];
  physicalActivity: PhysicalActivityItem[];
  alcoholAmounts: AlcoholItem[];
}

export interface DiseaseFlag {
  /** "고혈압" / "당뇨병" / "뇌졸중(중풍)" / ... */
  disease: string;
  /** 본인 진단 (resType=0 & applicableYN=1) */
  diagnosed: boolean;
  /** 약물치료 중 (resType=1 & applicableYN=1) */
  medicated: boolean;
  /** 가족력 (resType=2 & applicableYN=1) */
  familyHistory: boolean;
}

export interface SmokingItem {
  type?: string;            // "일반담배(궐련)" | "궐련형 전자담배"
  tense?: string;           // "과거" | "현재"
  periodYears?: number;
  amount?: number;          // 개비
  quitYears?: number;
}

export interface PhysicalActivityItem {
  type?: string;            // "고강도" | "중강도" | "근력운동" | "저강도"
  daysPerWeek?: number;
  durationMinutes?: number;
}

export interface AlcoholItem {
  scope?: string;           // "평균" | "최대"
  beverage?: string;        // "소주" | "맥주" | ...
  unit?: string;            // "잔" | "병" | "캔" | "cc"
  number?: number;
}

// ───────────── 계약 ─────────────

export interface InsuranceData {
  contracts: InsuranceContract[];
  payments: PaymentRecord[];
  /** 정액형 본인 vs 평균그룹 보장금액 */
  flatRateStats: CoverageAmountStat[];
  /** 실손형 가입여부 vs 평균 가입율 */
  actualLossStats: ActualLossStat[];
  /** 정상계약 합계 */
  totals: InsuranceTotals;
}

export type ContractType = 'flatRate' | 'actualLoss' | 'car' | 'property' | 'savings';

export interface InsuranceContract {
  type: ContractType;
  number?: string;
  company?: string;
  companyCode?: string;
  insuranceName?: string;
  policyNumber?: string;
  policyNumberHid?: string;
  status?: string;          // "정상" / "실효" / ...
  contractor?: string;
  insuredPerson?: string;
  /** 1회 납입 보험료 (응답값 그대로) */
  premium?: number;
  paymentCycle?: string;    // "매월납" / "연납" / "일시납"
  paymentPeriod?: string;
  startDate?: string;       // YYYYMMDD
  endDate?: string;
  phoneNo?: string;
  homePage?: string;
  /** 자동차 전용 */
  carName?: string;
  carNo?: string;
  /** 화재특종 전용 */
  contractDate?: string;
  /** 매월납 계약 한정 — 시작일~분석일 사이 경과 월수 (납입횟수) */
  paymentCount?: number;
  /** 매월납 계약 한정 — premium × paymentCount (누적 납입 보험료) */
  paidPremiumSum?: number;
  coverages: Coverage[];
}

export interface Coverage {
  number?: string;
  name?: string;
  /** 숫자로 변환 가능하면 number, "무한" 등은 문자열 그대로 */
  amount?: number | string;
  status?: string;
  contractStatus?: string;
  insuredPerson?: string;
  agreementType?: string;
  coverageCode?: string;
  /** 실손 카테고리 ("기본실손"/"기타실손"/...) 또는 자동차 분류 */
  type?: string;
  startDate?: string;
  endDate?: string;
}

export interface PaymentRecord {
  number?: string;
  /** YYYYMMDDHHmm */
  occurDateTime?: string;
  company?: string;
  companyCode?: string;
  insuranceName?: string;
  policyNumber?: string;
  policyNumberHid?: string;
  totalAmount?: number;
  details: PaymentDetail[];
}

export interface PaymentDetail {
  number?: string;
  paymentDate?: string;     // YYYYMMDD
  type?: string;            // "인보험" / "물보험"
  reason?: string;          // "질병통원의료비(실손)" 등
  judgeResult?: string;     // "지급" / ...
  paidAmount?: number;
}

// ───────────── NHIS 진료/투약 (CODEF /nhis-treatment/information) ─────────────

/**
 * 처방약 1건 — 진료 1회차 안에 0개 이상 포함됨.
 */
export interface TreatmentMedication {
  treatDate?: string;          // YYYYMMDD (약 처방일)
  treatTypeDet?: string;       // 입원 / 외래
  drugName?: string;
  drugEffect?: string;
  prescribeDays?: number;
  brand?: string;
  formula?: string;            // 정제 / 주사제 ...
  categorize?: string;
  medicationDirection?: string;
}

/**
 * 진료 1회차 (병원 방문) — top-level 1행에 대응.
 * 같은 진료일·병원에서 처방받은 약은 medications 에 묶여 들어옴.
 */
export interface TreatmentVisit {
  hospitalName?: string;
  treatStartDate?: string;     // YYYYMMDD
  treatType?: string;          // 일반입원 / 외래 ...
  visitDays?: number;
  prescribeCnt?: number;
  medicationCnt?: number;
  ownerType?: string;          // 본인 / 가족
  medications: TreatmentMedication[];
}

export interface CoverageAmountStat {
  coverageName: string;
  coverageCode?: string;
  /** 본인 보장금액 (만원 단위로 들어옴 — 매퍼에서 그대로 number) */
  selfAmount?: number;
  /** 평균그룹 보장금액 (만원 단위) */
  avgGroupAmount?: number;
}

export interface ActualLossStat {
  coverageName: string;
  coverageCode?: string;
  /** 본인 가입 여부 — 0:미가입, 1:1건, 2:2건이상 (그대로 보존) */
  selfRegLevel?: number;
  /** 평균그룹 가입율 (%) */
  avgGroupRegRate?: number;
}

export interface InsuranceTotals {
  /**
   * 인슈에이지 표시 룰("정상계약")로 카운트한 계약 수.
   * status='정상' AND (paymentCycle='매월납' OR '일시납').
   * 자동차/실손은 별도 카테고리라 여기서 빠짐.
   */
  activeContractCount: number;
  /** 인슈에이지 룰 — 매월납만 합산한 월 보험료 */
  monthlyPremiumSum: number;
  /** 인슈에이지 룰 — 매월납 누적 납입 보험료 합 (기납보험료) */
  paidPremiumSum: number;
  /** 카테고리별 정상 계약 수 (모든 status='정상') */
  byType: Record<ContractType, number>;
}
