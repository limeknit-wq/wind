/**
 * CODEF 응답 → 인슈에이지 보고서 도메인 모델 변환.
 * 보고서 컴포넌트는 도메인 모델만 보면 되도록 여기서 정규화/평탄화/숫자변환을 끝냄.
 *
 * 주요 정규화:
 *  - URL-decode 잔재인 '+' → 공백
 *  - 빈 문자열 → undefined
 *  - 숫자 변환 가능한 값은 number로
 *  - "118/75" 형태 혈압 분해
 *  - resReferenceList의 resType으로 단위/정상A/정상B/이상 분기
 *  - 질환력 33행을 질환별 11개 DiseaseFlag로 묶음
 *  - 계약 5개 리스트 평탄화 + type 라벨 부여
 *  - 정상계약 합/카운트 집계
 */

import type {
  HealthCheckupData,
  ContractInfoData,
  ResPreview,
  ResResultItem,
  ResQuestionInfo,
  ResDiseaseHistoryItem,
  ResSmokingItem,
  ResPhysicalActivityItem,
  ResAlcoholItem,
  ContractItem,
  ContractCoverageItem,
  ContractPaymentItem,
  ContractStatItem,
} from '../../../api/codef';
import type {
  CheckupSnapshot,
  Coverage,
  CoverageAmountStat,
  ActualLossStat,
  CustomerInfo,
  DiseaseFlag,
  HealthData,
  InsuranceContract,
  InsuranceData,
  InsuranceTotals,
  InsuranceEstimates,
  InsuranceReport,
  PaymentDetail,
  PaymentRecord,
  QuestionInfo,
  ReferenceLevels,
  SmokingItem,
  PhysicalActivityItem,
  AlcoholItem,
  ContractType,
  BloodPressure,
  TreatmentMedication,
  TreatmentVisit,
} from '../../../types/insurance_report';
import { calculateAge, calculateInsuredAgeDate, formatYmdKor, joinYmd, todayKor } from './utils';
import { computeBioAge } from './engines/bio-age-engine';
import { computeHeartAge } from './engines/heart-age-engine';
import { computeOrganAges } from './engines/organ-age-engine';
import { computeDiseaseRisks } from './engines/disease-risk-engine';
import { computeCancerRisks } from './engines/cancer-risk-engine';
import { computeMedicalCosts } from './engines/medical-cost-engine';
import { computeLifespan } from './engines/lifespan-engine';

// ───────────── 공통 정규화 ─────────────

/** URL-decode 잔재 '+' → 공백 */
function clean(s?: string): string | undefined {
  if (s == null) return undefined;
  const trimmed = s.replace(/\+/g, ' ').trim();
  return trimmed === '' ? undefined : trimmed;
}

function num(s?: string): number | undefined {
  if (s == null) return undefined;
  const t = s.replace(/,/g, '').trim();
  if (t === '') return undefined;
  const n = Number(t);
  return Number.isFinite(n) ? n : undefined;
}

function parseBP(raw?: string): BloodPressure | undefined {
  if (!raw) return undefined;
  const m = raw.match(/^\s*(\d+)\s*\/\s*(\d+)\s*$/);
  if (!m) return undefined;
  return { systolic: Number(m[1]), diastolic: Number(m[2]), raw };
}

// ───────────── 검진 ─────────────

function mapSnapshot(p: ResPreview): CheckupSnapshot {
  return {
    year: p.resCheckupYear ?? '',
    date: p.resCheckupDate ?? '',
    ymd: joinYmd(p.resCheckupYear, p.resCheckupDate),
    organization: clean(p.resOrganizationName),
    judgement: clean(p.resJudgement),
    opinion: clean(p.resOpinion),
    height: num(p.resHeight),
    weight: num(p.resWeight),
    waist: num(p.resWaist),
    bmi: num(p.resBMI),
    sight: clean(p.resSight),
    hearing: clean(p.resHearing),
    bloodPressure: parseBP(p.resBloodPressure),
    urinaryProtein: clean(p.resUrinaryProtein),
    hemoglobin: num(p.resHemoglobin),
    fastingBloodSugar: num(p.resFastingBloodSuger),
    totalCholesterol: num(p.resTotalCholesterol),
    hdlCholesterol: num(p.resHDLCholesterol),
    ldlCholesterol: num(p.resLDLCholesterol),
    triglyceride: num(p.resTriglyceride),
    serumCreatinine: num(p.resSerumCreatinine),
    gfr: num(p.resGFR),
    ast: num(p.resAST),
    alt: num(p.resALT),
    ygpt: num(p.resyGPT),
    tbChestDisease: clean(p.resTBChestDisease),
    osteoporosis: clean(p.resOsteoporosis),
  };
}

function mapReferences(list?: unknown[]): ReferenceLevels {
  const empty = (): Record<string, string> => ({});
  const refs: ReferenceLevels = { units: empty(), normalA: empty(), normalB: empty(), abnormal: empty() };
  if (!list) return refs;

  for (const raw of list) {
    if (!raw || typeof raw !== 'object') continue;
    const r = raw as Record<string, string | undefined>;
    const type = r.resType;
    let bucket: Record<string, string> | null = null;
    if (type === '단위') bucket = refs.units;
    else if (type?.includes('정상(A)') || type === '정상A') bucket = refs.normalA;
    else if (type?.includes('정상(B)') || type === '정상B') bucket = refs.normalB;
    else if (type?.includes('질환의심') || type === '질환의심' || type?.includes('이상')) bucket = refs.abnormal;
    if (!bucket) continue;
    for (const [k, v] of Object.entries(r)) {
      if (k === 'resType') continue;
      const cleaned = clean(v ?? undefined);
      if (cleaned) bucket[k] = cleaned;
    }
  }
  return refs;
}

const DISEASE_NAMES = [
  '뇌졸중(중풍)',
  '심장병(심근경색/협심증)',
  '고혈압',
  '당뇨병',
  '이상지질혈증',
  '폐결핵',
  '우울증',
  '조기정신증',
  'C형간염',
  '만성폐쇄성폐질환',
  '기타(암포함)',
];

function mapDiseases(list?: ResDiseaseHistoryItem[]): DiseaseFlag[] {
  const map = new Map<string, DiseaseFlag>();
  for (const name of DISEASE_NAMES) {
    map.set(name, { disease: name, diagnosed: false, medicated: false, familyHistory: false });
  }
  if (!list) return [...map.values()];

  for (const row of list) {
    const name = row.resDisease;
    if (!name) continue;
    if (!map.has(name)) {
      map.set(name, { disease: name, diagnosed: false, medicated: false, familyHistory: false });
    }
    const flag = map.get(name)!;
    const checked = row.resApplicableYN === '1';
    if (!checked) continue;
    if (row.resType === '0') flag.diagnosed = true;
    else if (row.resType === '1') flag.medicated = true;
    else if (row.resType === '2') flag.familyHistory = true;
  }
  return [...map.values()];
}

function mapSmoking(list?: ResSmokingItem[]): SmokingItem[] {
  return (list ?? []).map((s) => ({
    type: clean(s.resType),
    tense: clean(s.resTense),
    periodYears: num(s.resPeriod),
    amount: num(s.resSmokingAmount),
    quitYears: num(s.resPeriod1),
  }));
}

function mapPhysicalActivity(list?: ResPhysicalActivityItem[]): PhysicalActivityItem[] {
  return (list ?? []).map((p) => {
    let durationMinutes: number | undefined;
    if (p.resTime && /^\d{3,4}$/.test(p.resTime)) {
      const t = p.resTime.padStart(4, '0');
      durationMinutes = Number(t.slice(0, 2)) * 60 + Number(t.slice(2));
    } else {
      durationMinutes = num(p.resTime);
    }
    return {
      type: clean(p.resType),
      daysPerWeek: num(p.resDays),
      durationMinutes,
    };
  });
}

function mapAlcohol(list?: ResAlcoholItem[]): AlcoholItem[] {
  return (list ?? []).map((a) => ({
    scope: clean(a.resType),
    beverage: clean(a.resType1),
    unit: clean(a.resUnit),
    number: num(a.resNumber),
  }));
}

function mapQuestion(q?: ResQuestionInfo): QuestionInfo | undefined {
  if (!q) return undefined;
  return {
    smokingStatus: clean(q.resSmokingStatus),
    alcoholPeriod: clean(q.resPeriod),
    alcoholCount: clean(q.resCount),
    hepatitisBCarrier: clean(q.resApplicableYN),
    ecigaretteEverUsed: clean(q.resApplicableYN1),
    ecigaretteRecentDays: clean(q.resDays),
    diseases: mapDiseases(q.resDiseaseHistoryList),
    smoking: mapSmoking(q.resSmokingList),
    physicalActivity: mapPhysicalActivity(q.resPhysicalActivityList),
    alcoholAmounts: mapAlcohol(q.resAlcoholAmtList),
  };
}

/** 가장 최근 검진의 문진(resQuestionInfoList[0]) 추출 */
function pickLatestQuestion(resultList?: ResResultItem[]): ResQuestionInfo | undefined {
  if (!resultList || resultList.length === 0) return undefined;
  const sorted = [...resultList].sort((a, b) => {
    const da = (a.resCheckupYear ?? '') + (a.resCheckupDate ?? '');
    const db = (b.resCheckupYear ?? '') + (b.resCheckupDate ?? '');
    return db.localeCompare(da);
  });
  for (const r of sorted) {
    const q = r.resQuestionInfoList?.[0];
    if (q) return q;
  }
  return undefined;
}

export function mapHealth(src: HealthCheckupData): HealthData {
  const previews = src.resPreviewList ?? [];
  const series = previews
    .map(mapSnapshot)
    .sort((a, b) => a.ymd.localeCompare(b.ymd));
  const latest = series[series.length - 1];
  return {
    series,
    latest,
    references: mapReferences(src.resReferenceList),
    questions: mapQuestion(pickLatestQuestion(src.resResultList)),
  };
}

// ───────────── 계약 ─────────────

/**
 * Codef 보장금액의 무한 sentinel 감지.
 * 해외여행보험 등 한도 없는 보장은 9가 8자리 이상 반복되는 값으로 들어옴 (예: '999999999999').
 */
function normalizeAmount(raw?: string): number | string | undefined {
  const cleaned = clean(raw);
  if (cleaned == null) return undefined;
  if (/^9{8,}$/.test(cleaned)) return '무한';
  const n = num(cleaned);
  return n != null ? n : cleaned;
}

function mapCoverage(src: ContractCoverageItem): Coverage {
  return {
    number: clean(src.resNumber),
    name: clean(src.resCoverageName),
    amount: normalizeAmount(src.resCoverageAmount),
    status: clean(src.resCoverageStatus),
    contractStatus: clean(src.resContractStatus),
    insuredPerson: clean(src.resInsuredPerson),
    agreementType: clean(src.resAgreementType),
    coverageCode: clean(src.resCoverageCode),
    type: clean(src.resType),
    startDate: clean(src.commStartDate),
    endDate: clean(src.commEndDate),
  };
}

/**
 * 매월납 계약의 납입횟수 산출 — (asOf - startDate) 월수.
 * 일자가 시작일보다 이전이면 한 달 빼기 (아직 결제일 안 옴).
 */
function calcPaymentCount(startYmd?: string, asOf: Date = new Date()): number | undefined {
  if (!startYmd || !/^\d{8}$/.test(startYmd)) return undefined;
  const sy = +startYmd.slice(0, 4);
  const sm = +startYmd.slice(4, 6);
  const sd = +startYmd.slice(6, 8);
  let months = (asOf.getFullYear() - sy) * 12 + (asOf.getMonth() + 1 - sm);
  if (asOf.getDate() < sd) months -= 1;
  return Math.max(0, months);
}

function mapContract(type: ContractType, src: ContractItem, asOf: Date): InsuranceContract {
  const startDate = clean(src.commStartDate);
  const cycle = clean(src.resPaymentCycle);
  const premium = num(src.resPremium);
  const isMonthly = cycle === '매월납' || cycle === '월납';

  let paymentCount: number | undefined;
  let paidPremiumSum: number | undefined;
  if (isMonthly) {
    paymentCount = calcPaymentCount(startDate, asOf);
    if (premium != null && paymentCount != null) {
      paidPremiumSum = premium * paymentCount;
    }
  }

  return {
    type,
    number: clean(src.resNumber),
    company: clean(src.resCompanyNm),
    companyCode: clean(src.resCompanyNmCode),
    insuranceName: clean(src.resInsuranceName),
    policyNumber: clean(src.resPolicyNumber),
    policyNumberHid: clean(src.resPolicyNumberHid),
    status: clean(src.resContractStatus),
    contractor: clean(src.resContractor),
    insuredPerson: clean(src.resInsuredPerson),
    premium,
    paymentCycle: cycle,
    paymentPeriod: clean(src.resPaymentPeriod),
    startDate,
    endDate: clean(src.commEndDate),
    phoneNo: clean(src.resPhoneNo),
    homePage: clean(src.resHomePage),
    carName: clean(src.commCarName),
    carNo: clean(src.resCarNo),
    contractDate: clean(src.resDateOfContract),
    paymentCount,
    paidPremiumSum,
    coverages: (src.resCoverageLists ?? []).map(mapCoverage),
  };
}

/**
 * 인슈에이지 "정상계약" 표시 룰 — 보험계약 현황·보유계약 리스트·계약별 상세에 노출되는 기준.
 * status='정상' AND (paymentCycle='매월납' OR '일시납').
 *
 * 단독 실손과 자동차는 보장분석 대상에서 제외:
 *  - 단독 실손: 납입 정보 미제공 + 정액 보험에 포함된 경우가 많아 통계용으로만 사용
 *  - 자동차: 의무보험이라 추천·과부족 분석 의미 없음. 본인 건강·생애 위험 보장이 아닌
 *    제3자 배상 위주. 운전자 특약은 별도 운전자보험에서 인덱싱됨.
 */
export function isHoldingDisplayed(c: InsuranceContract): boolean {
  if (c.status !== '정상') return false;
  if (c.type === 'actualLoss') return false;
  if (c.type === 'car') return false;
  return c.paymentCycle === '매월납' || c.paymentCycle === '월납' || c.paymentCycle === '일시납';
}

/**
 * 본인(고객) 명의의 계약인지 판단.
 * 자녀/타인 피보험자 계약을 보고서에서 제외하기 위한 필터.
 *
 * 룰:
 *  1) 보장 레벨에 피보험자가 명시되어 있으면 — 본인이 한 명이라도 포함되면 본인 계약
 *  2) 보장 레벨에 피보험자가 전혀 없으면 (e.g., 화재특종) — 계약 레벨 피보험자/계약자로 판단
 *
 * 빈 customerName이면 항상 true (필터 미적용).
 */
export function isContractForCustomer(c: InsuranceContract, customerName?: string): boolean {
  if (!customerName) return true;

  const coverageInsured = c.coverages.map((cv) => cv.insuredPerson).filter(Boolean) as string[];
  if (coverageInsured.length > 0) {
    return coverageInsured.includes(customerName);
  }
  // 보장 레벨에 피보험자 정보 없음 — 계약 레벨로 폴백
  return c.insuredPerson === customerName || c.contractor === customerName;
}

function mapPayment(src: ContractPaymentItem): PaymentRecord {
  const details: PaymentDetail[] = (src.resDetailList ?? []).map((d) => ({
    number: clean(d.resNumber),
    paymentDate: clean(d.resPaymentDate),
    type: clean(d.resType),
    reason: clean(d.resReasonForPayment),
    judgeResult: clean(d.resJudgeResult),
    paidAmount: num(d.resPaidAmount),
  }));
  return {
    number: clean(src.resNumber),
    occurDateTime: clean(src.resOccurDateTime),
    company: clean(src.resCompanyNm),
    companyCode: clean(src.resCompanyNmCode),
    insuranceName: clean(src.resInsuranceName),
    policyNumber: clean(src.resPolicyNumber),
    policyNumberHid: clean(src.resPolicyNumberHid),
    totalAmount: num(src.resTotalAmount),
    details,
  };
}

function mapFlatRateStat(src: ContractStatItem): CoverageAmountStat {
  return {
    coverageName: clean(src.resCoverageName) ?? '',
    coverageCode: clean(src.resCoverageCode),
    selfAmount: num(src.resSelfCoverageAmt),
    avgGroupAmount: num(src.resAvgGroupCoverageAmt),
  };
}

function mapActualLossStat(src: ContractStatItem): ActualLossStat {
  return {
    coverageName: clean(src.resCoverageName) ?? '',
    coverageCode: clean(src.resCoverageCode),
    selfRegLevel: num(src.resSelfRegYN),
    avgGroupRegRate: num(src.resAvgGroupRegRate),
  };
}

function totalize(contracts: InsuranceContract[]): InsuranceTotals {
  const byType: Record<ContractType, number> = {
    flatRate: 0, actualLoss: 0, car: 0, property: 0, savings: 0,
  };
  let activeContractCount = 0;
  let monthlyPremiumSum = 0;
  let paidPremiumSum = 0;
  for (const c of contracts) {
    if (c.status === '정상') {
      byType[c.type]++;
    }
    if (isHoldingDisplayed(c)) {
      activeContractCount++;
      if (c.paymentCycle === '매월납' || c.paymentCycle === '월납') {
        if (typeof c.premium === 'number') monthlyPremiumSum += c.premium;
        if (typeof c.paidPremiumSum === 'number') paidPremiumSum += c.paidPremiumSum;
      }
    }
  }
  return { activeContractCount, monthlyPremiumSum, paidPremiumSum, byType };
}

export function mapContracts(src: ContractInfoData, asOf: Date = new Date()): InsuranceData {
  const contracts: InsuranceContract[] = [
    ...(src.resFlatRateContractList ?? []).map((c) => mapContract('flatRate', c, asOf)),
    ...(src.resActualLossContractList ?? []).map((c) => mapContract('actualLoss', c, asOf)),
    ...(src.resCarContractList ?? []).map((c) => mapContract('car', c, asOf)),
    ...(src.resPropertyContractList ?? []).map((c) => mapContract('property', c, asOf)),
    ...(src.resSavingsContractList ?? []).map((c) => mapContract('savings', c, asOf)),
  ];

  return {
    contracts,
    payments: (src.resActualLossPaymentList ?? []).map(mapPayment),
    flatRateStats: (src.resFlatRateStatisticsList ?? []).map(mapFlatRateStat),
    actualLossStats: (src.resActualLossStatisticsList ?? []).map(mapActualLossStat),
    totals: totalize(contracts),
  };
}

// ───────────── 통합 ─────────────

export interface BuildReportInput {
  health: HealthCheckupData;
  contract?: ContractInfoData;
  /** NHIS 진료/투약 응답 (top-level 배열). 안전한 unknown 으로 받아 mapTreatment 에서 정규화 */
  treatment?: unknown;
  /** 고급 분석 — 사전 설문 응답 봉투. 미지정 시 자동 'basic' 모드. */
  survey?: import('../../../types/insurance_report').SurveyEnvelope;
  /** 'advanced' 면 신규 6개 INDEX 활성. */
  analysisLevel?: 'basic' | 'advanced';
  customer: {
    name?: string;
    gender?: '남' | '여';
    birthDate?: string;
    managerName?: string;
    branchName?: string;
    /** 사주풀이용 — "양력"/"음력"/null. */
    calendarType?: string;
    /** 사주풀이 시주용. 0~23. */
    birthHour?: number | null;
    /** 보조 (분). */
    birthMinute?: number | null;
  };
}

// ───────────── 진료/투약 ─────────────
// NHIS /nhis-treatment/information 응답 구조 (top-level 배열):
//   [ { resHospitalName, resTreatStartDate, resTreatType, resVisitDays,
//       resPrescribeCnt, resMedicationCnt, resType,
//       resMediDetailList: [ { resTreatDate, resTreatTypeDet,
//         resPrescribeDrugName, resPrescribeDrugEffect, resPrescribeDays,
//         resBrand, resFormula, resCategorize, resMedicationDirection }, ... ] }, ... ]
interface RawMed {
  resTreatDate?: string;
  resTreatTypeDet?: string;
  resPrescribeDrugName?: string;
  resPrescribeDrugEffect?: string;
  resPrescribeDays?: string;
  resBrand?: string;
  resFormula?: string;
  resCategorize?: string;
  resMedicationDirection?: string;
}
interface RawVisit {
  resHospitalName?: string;
  resTreatStartDate?: string;
  resTreatType?: string;
  resVisitDays?: string;
  resPrescribeCnt?: string;
  resMedicationCnt?: string;
  resType?: string;
  resMediDetailList?: RawMed[];
}

function mapMedication(m: RawMed): TreatmentMedication {
  return {
    treatDate: clean(m.resTreatDate),
    treatTypeDet: clean(m.resTreatTypeDet),
    drugName: clean(m.resPrescribeDrugName),
    drugEffect: clean(m.resPrescribeDrugEffect),
    prescribeDays: num(m.resPrescribeDays),
    brand: clean(m.resBrand),
    formula: clean(m.resFormula),
    categorize: clean(m.resCategorize),
    medicationDirection: clean(m.resMedicationDirection),
  };
}

export function mapTreatment(src: unknown): TreatmentVisit[] {
  if (!Array.isArray(src)) return [];
  const visits: TreatmentVisit[] = (src as RawVisit[]).map((v) => ({
    hospitalName: clean(v.resHospitalName),
    treatStartDate: clean(v.resTreatStartDate),
    treatType: clean(v.resTreatType),
    visitDays: num(v.resVisitDays),
    prescribeCnt: num(v.resPrescribeCnt),
    medicationCnt: num(v.resMedicationCnt),
    ownerType: clean(v.resType),
    medications: Array.isArray(v.resMediDetailList) ? v.resMediDetailList.map(mapMedication) : [],
  }));
  // 최신 진료가 위로
  return visits.sort((a, b) => (b.treatStartDate ?? '').localeCompare(a.treatStartDate ?? ''));
}

export function buildReport({ health, contract, treatment, customer, survey, analysisLevel }: BuildReportInput): InsuranceReport {
  const asOf = new Date();
  const healthDomain = mapHealth(health);
  const insurance = contract
    ? mapContracts(contract, asOf)
    : {
        contracts: [],
        payments: [],
        flatRateStats: [],
        actualLossStats: [],
        totals: {
          activeContractCount: 0,
          monthlyPremiumSum: 0,
          paidPremiumSum: 0,
          byType: { flatRate: 0, actualLoss: 0, car: 0, property: 0, savings: 0 },
        },
      };

  const validBirth = customer.birthDate && /^\d{8}$/.test(customer.birthDate)
    ? customer.birthDate
    : undefined;

  const customerInfo: CustomerInfo = {
    name: customer.name || health.resCheckupTarget || '-',
    gender: customer.gender,
    birthDate: validBirth,
    age: validBirth ? calculateAge(validBirth) : undefined,
    insuredAgeDate: validBirth ? calculateInsuredAgeDate(validBirth) : undefined,
    managerName: customer.managerName,
    branchName: customer.branchName,
    analysisDate: todayKor(),
    examDate: healthDomain.latest?.ymd ? formatYmdKor(healthDomain.latest.ymd) : undefined,
    calendarType: customer.calendarType,
    birthHour: customer.birthHour,
    birthMinute: customer.birthMinute,
  };

  const estimates: InsuranceEstimates = {};
  if (healthDomain.latest && healthDomain.series.length > 0) {
    estimates.bioAge = computeBioAge({ customer: customerInfo, snapshot: healthDomain.latest });
    const heart = computeHeartAge({
      customer: customerInfo,
      series: healthDomain.series,
      questions: healthDomain.questions,
    });
    const otherOrgans = computeOrganAges({
      customer: customerInfo,
      series: healthDomain.series,
      questions: healthDomain.questions,
    });
    estimates.organAges = { ...otherOrgans, heart };
    estimates.diseaseRisks = computeDiseaseRisks({
      customer: customerInfo,
      series: healthDomain.series,
      bioAge: estimates.bioAge,
      questions: healthDomain.questions,
    });
    estimates.cancerRisks = computeCancerRisks({
      customer: customerInfo,
      series: healthDomain.series,
      bioAge: estimates.bioAge,
      questions: healthDomain.questions,
    });
    estimates.medicalCosts = computeMedicalCosts({ customer: customerInfo, bioAge: estimates.bioAge });
    estimates.lifespan = computeLifespan({ customer: customerInfo, bioAge: estimates.bioAge });
  }

  const treatments = treatment != null ? mapTreatment(treatment) : undefined;

  return {
    customer: customerInfo,
    health: healthDomain,
    insurance,
    treatments,
    estimates,
    survey,
    analysisLevel: analysisLevel ?? 'basic',
  };
}
