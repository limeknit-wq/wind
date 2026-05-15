/**
 * CODEF API 클라이언트 — 백엔드 프록시 경유.
 * 모든 키/시크릿/RSA 암호화는 module-100-fc 에서 처리됨.
 *
 * 백엔드 응답은 axios 인터셉터가 `{result, message, content}` 래퍼를 자동 언래핑하므로
 * 여기서는 content (= CODEF 원본 응답: `{result, data}`) 만 다룬다.
 */

import apiClient from './client';

const HEALTH_START_PATH = '/v1/planner/codef/health/start';
const HEALTH_RESUME_PATH = '/v1/planner/codef/health/resume';
const CONTRACT_START_PATH = '/v1/planner/codef/contract/start';
const CONTRACT_RESUME_PATH = '/v1/planner/codef/contract/resume';
const TREATMENT_START_PATH = '/v1/planner/codef/treatment/start';
const TREATMENT_RESUME_PATH = '/v1/planner/codef/treatment/resume';
const HEALTH_AGE_START_PATH = '/v1/planner/codef/health-age/start';
const HEALTH_AGE_RESUME_PATH = '/v1/planner/codef/health-age/resume';
const NHIS_BUNDLE_START_PATH = '/v1/planner/codef/nhis-bundle/start';
const NHIS_BUNDLE_RESUME_PATH = '/v1/planner/codef/nhis-bundle/resume';

async function callBackend<T>(path: string, body: unknown): Promise<T> {
  // axios 인터셉터가 {result, content} 를 언래핑해서 content 만 data 에 담음.
  // CODEF 원본 응답은 content == { result: {...}, data: {...} } 형태.
  const res = await apiClient.post<T>(path, body);
  return res.data;
}

// ───────────── Types (백엔드 DTO 와 1:1) ─────────────

export interface CodefResult {
  code: string;
  message: string;
  extraMessage?: string | null;
  transactionId?: string;
}

export interface CodefResponse<D = unknown> {
  result: CodefResult;
  data: D;
}

/** 간편인증 통신사 코드 */
export type Telecom = '0' | '1' | '2'; // 0:SKT, 1:KT, 2:LGU+

/** 간편인증 제공처 */
export type SimpleAuthProvider =
  | '1'   // 카카오톡
  | '3'   // 삼성패스
  | '4'   // KB모바일
  | '5'   // 통신사(PASS)
  | '6'   // 네이버
  | '7'   // 신한인증서
  | '8'   // toss
  | '10'; // NH인증서

export interface HealthCheckupAuthInput {
  userName: string;
  /** 생년월일 YYYYMMDD 8자리 */
  birthDate: string;
  phoneNo: string;
  telecom: Telecom;
  loginTypeLevel: SimpleAuthProvider;
  /** 식별 ID (다건 처리용). 미입력 시 단건 처리 */
  id?: string;
  searchStartYear?: string;   // YYYY
  searchEndYear?: string;     // YYYY
  /** 0:일반, 1:상세(PDF), 2:문진(html), 3:1+2, 4:문진(json), 5:1+4 */
  inquiryType?: '0' | '1' | '2' | '3' | '4' | '5';
  /** 0:전체, 1:본인검진, 2:영유아검진 */
  type?: '0' | '1' | '2';
}

/** 1차 응답에서 2차 호출에 그대로 전달해야 하는 값들 */
export interface TwoWayContext {
  jobIndex: number;
  threadIndex: number;
  jti: string;
  twoWayTimestamp: number;
}

/** 한눈에보기 — 인슈에이지 보고서에서 가장 중요한 데이터 */
export interface ResPreview {
  resCheckupYear?: string;
  resCheckupDate?: string;
  resCheckupPlace?: string;
  resHeight?: string;
  resWeight?: string;
  resWaist?: string;
  resBMI?: string;
  resSight?: string;
  resHearing?: string;
  resBloodPressure?: string;
  resUrinaryProtein?: string;
  resHemoglobin?: string;
  resFastingBloodSuger?: string;
  resTotalCholesterol?: string;
  resHDLCholesterol?: string;
  resLDLCholesterol?: string;
  resTriglyceride?: string;
  resSerumCreatinine?: string;
  resGFR?: string;
  resAST?: string;
  resALT?: string;
  resyGPT?: string;
  resTBChestDisease?: string;
  resOsteoporosis?: string;
  resJudgement?: string;
  resOrganizationName?: string;
  resOpinion?: string;
}

/** 흡연 항목 (문진) */
export interface ResSmokingItem {
  resType?: string;
  resTense?: string;
  resPeriod?: string;
  resSmokingAmount?: string;
  resPeriod1?: string;
}

/** 신체활동 항목 (문진) */
export interface ResPhysicalActivityItem {
  resType?: string;
  resDays?: string;
  resTime?: string;
}

/** 음주량 항목 (문진) */
export interface ResAlcoholItem {
  resType?: string;
  resType1?: string;
  resUnit?: string;
  resNumber?: string;
}

/** 질환력 항목 (문진) */
export interface ResDiseaseHistoryItem {
  resType?: string;
  resDisease?: string;
  resApplicableYN?: string;
}

/** 문진 정보 */
export interface ResQuestionInfo {
  resApplicableYN?: string;
  resSmokingStatus?: string;
  resApplicableYN1?: string;
  resDays?: string;
  resPeriod?: string;
  resCount?: string;
  resDiseaseHistoryList?: ResDiseaseHistoryItem[];
  resSmokingList?: ResSmokingItem[];
  resPhysicalActivityList?: ResPhysicalActivityItem[];
  resAlcoholAmtList?: ResAlcoholItem[];
}

export interface ResResultItem {
  resType?: string;
  resCheckupType?: string;
  resCheckupYear?: string;
  resCheckupDate?: string;
  resOrganizationName?: string;
  resOpinion?: string;
  resOriGinalData?: string;
  resQuestionInfo?: string;
  resQuestionInfoList?: ResQuestionInfo[];
}

export interface HealthCheckupData {
  resCheckupTarget?: string;
  resResultList?: ResResultItem[];
  resPreviewList?: ResPreview[];
  resReferenceList?: unknown[];

  // 추가인증(2-way) 응답 필드
  continue2Way?: boolean;
  method?: string;
  jobIndex?: number;
  threadIndex?: number;
  jti?: string;
  twoWayTimestamp?: number;
  extraInfo?: {
    commSimpleAuth?: string;
    reqSecureNo?: string;
    reqSecureNoRefresh?: string;
    [k: string]: unknown;
  };
}

export type HealthCheckupResponse = CodefResponse<HealthCheckupData>;

// ───────────── Health API ─────────────

/** 1차 요청 — 간편인증 시작 */
export function requestHealthCheckup(input: HealthCheckupAuthInput): Promise<HealthCheckupResponse> {
  return callBackend<HealthCheckupResponse>(HEALTH_START_PATH, input);
}

/** 2차 요청 — 사용자가 모바일에서 인증 완료한 뒤 호출 */
export function resumeHealthCheckup(
  input: HealthCheckupAuthInput,
  twoWay: TwoWayContext,
): Promise<HealthCheckupResponse> {
  return callBackend<HealthCheckupResponse>(HEALTH_RESUME_PATH, { input, twoWay });
}

/** 응답 result.code 분류 헬퍼 */
export function isContinue2Way(res: CodefResponse<{ continue2Way?: boolean }>): boolean {
  return res?.result?.code === 'CF-03002' || res?.data?.continue2Way === true;
}

export function isSuccess(res: CodefResponse): boolean {
  return res?.result?.code === 'CF-00000';
}

// ════════════════════════════════════════════════════════════════════
// 진료 및 투약정보 API (NHIS Treatment & Medication)
// ════════════════════════════════════════════════════════════════════

export interface TreatmentAuthInput {
  userName: string;
  /** YYYYMMDD 8자리 */
  birthDate: string;
  phoneNo: string;
  telecom: Telecom;
  loginTypeLevel: SimpleAuthProvider;
  id?: string;
  /** yyyyMMdd. 미입력 시 백엔드가 1년 전 기본값 */
  startDate?: string;
  endDate?: string;
  /** 0:전체, 1:본인, 2:영유아 (default 0) */
  type?: '0' | '1' | '2';
  /** "1":포함, "0":미포함 (default 0) */
  drugImageYN?: '0' | '1';
  medicationDirectionYN?: '0' | '1';
  detailYN?: '0' | '1';
}

/** 단일 처방약 상세 (resMediDetailList 원소). PDF p7-8 기준. */
export interface ResMediDetail {
  resMedicationDirection?: string;  // 복약지도
  resDrugImageLink?: string;        // 약품이미지 URL
  resPrescribeCntDet?: string;      // 처방횟수_상세
  resTreatTypeDet?: string;         // 진료형태_상세
  resDrugCode?: string;             // 약품코드
  resPrescribeDays?: string;        // 투약일수
  resPrescribeDrugEffect?: string;  // 처방약품효능 (예: "항히스타민제")
  resPrescribeDrugName?: string;    // 처방약품명 (예: "알비다정10mg")
  resTreatDate?: string;            // yyyyMMdd
  resBrand?: string;                // 제조회사 (detailYN=1)
  resATCCode?: string;              // ATC코드 (detailYN=1)
  resFormula?: string;              // 제형 (detailYN=1)
  resCategorize?: string;           // 복지부 분류 (detailYN=1)
}

/** 진료 1건 (외래/입원 1회분). 다건이면 array, 단건이면 객체로 옴 */
export interface TreatmentRecord {
  resType?: string;                 // 진료대상 ("본인" / "영유아")
  resMediDetailList?: ResMediDetail[];
  resMedicationCnt?: string;        // 투약(요양)횟수
  resPrescribeCnt?: string;         // 처방횟수
  resVisitDays?: string;            // 방문(입원)일수
  resTreatType?: string;            // 진료형태 (일반외래/치과외래/처방조제/일반입원 ...)
  resTreatStartDate?: string;       // yyyyMMdd
  resHospitalName?: string;         // 병의원(약국) 명칭 (주소 포함 가능)
}

/** 응답 data. 단건이면 객체, 다건이면 배열로 오므로 union. */
export type TreatmentData =
  | (TreatmentRecord & {
      continue2Way?: boolean;
      method?: string;
      jobIndex?: number;
      threadIndex?: number;
      jti?: string;
      twoWayTimestamp?: number;
      extraInfo?: Record<string, unknown>;
    })
  | TreatmentRecord[];

export type TreatmentResponse = CodefResponse<TreatmentData>;

/** 1차 — 간편인증 시작 */
export function requestTreatment(input: TreatmentAuthInput): Promise<TreatmentResponse> {
  return callBackend<TreatmentResponse>(TREATMENT_START_PATH, input);
}

/** 2차 — 사용자가 모바일에서 인증 완료한 뒤 호출 */
export function resumeTreatment(
  input: TreatmentAuthInput,
  twoWay: TwoWayContext,
): Promise<TreatmentResponse> {
  return callBackend<TreatmentResponse>(TREATMENT_RESUME_PATH, { input, twoWay });
}

// ════════════════════════════════════════════════════════════════════
// 건강나이 API (NHIS hi-nhis-list/review-health-age)
// ════════════════════════════════════════════════════════════════════

export interface HealthAgeAuthInput {
  userName: string;
  /** YYYYMMDD */
  birthDate: string;
  phoneNo: string;
  telecom: Telecom;
  loginTypeLevel: SimpleAuthProvider;
  /** 0:신규사용자(default), 1:기존사용자 */
  userType?: '0' | '1';
  userId?: string;
  /** userType=1 시 NHIS 회원 비번 (평문 — 백엔드에서 RSA 암호화) */
  userPassword?: string;
  /** 검진일자 YYYYMMDD (미입력 시 최근) */
  date?: string;
  id?: string;
}

export interface HealthAgeRiskDetail {
  resType?: string;
  resState?: string;
  resRiskFactor?: string;
  resRecommendValue?: string;
}

export interface HealthAgeData {
  resAge?: string;
  resChronologicalAge?: string;
  resChangeAfter?: string;
  resDetailList?: HealthAgeRiskDetail[];
  resNote?: string;
  resNote1?: string;
  resWeight?: string;
  resHeight?: string;
  resCheckupDate?: string;
  resGender?: string;
  commBirthDate?: string;
  resUserNm?: string;
  continue2Way?: boolean;
  method?: string;
  jobIndex?: number;
  threadIndex?: number;
  jti?: string;
  twoWayTimestamp?: number;
  extraInfo?: Record<string, unknown>;
}

export type HealthAgeResponse = CodefResponse<HealthAgeData | HealthAgeData[]>;

export function requestHealthAge(input: HealthAgeAuthInput): Promise<HealthAgeResponse> {
  return callBackend<HealthAgeResponse>(HEALTH_AGE_START_PATH, input);
}

export function resumeHealthAge(
  input: HealthAgeAuthInput,
  twoWay: TwoWayContext,
): Promise<HealthAgeResponse> {
  return callBackend<HealthAgeResponse>(HEALTH_AGE_RESUME_PATH, { input, twoWay });
}

// ════════════════════════════════════════════════════════════════════
// NHIS Bundle (진료/투약 + 건강검진 + 건강나이 — PASS 1번)
// ════════════════════════════════════════════════════════════════════

export interface NhisBundleAuthInput {
  userName: string;
  /** YYYYMMDD */
  birthDate: string;
  phoneNo: string;
  telecom: Telecom;
  loginTypeLevel: SimpleAuthProvider;
  treatmentStartDate?: string;
  treatmentEndDate?: string;
  healthSearchStartYear?: string;
  healthSearchEndYear?: string;
  healthAgeDate?: string;
}

/** start 응답 — 3개 API 의 1차 호출 결과 (각각 twoWay 컨텍스트 포함) */
export interface NhisBundleStartContent {
  id: string;
  treatmentFirst: CodefResponse | null;
  healthCheckupFirst: CodefResponse | null;
  healthAgeFirst: CodefResponse | null;
  errors: Record<string, string> | null;
}

export interface NhisBundleContent {
  id: string;
  treatment: CodefResponse<TreatmentData> | null;
  healthCheckup: CodefResponse<HealthCheckupData> | null;
  healthAge: CodefResponse<HealthAgeData | HealthAgeData[]> | null;
  errors: Record<string, string> | null;
}

/** 1차 — 묶음 id 발급 + 3개 API 1차 호출 일괄. 각 응답에서 twoWay 컨텍스트 추출. */
export function requestNhisBundle(input: NhisBundleAuthInput): Promise<NhisBundleStartContent> {
  return callBackend<NhisBundleStartContent>(NHIS_BUNDLE_START_PATH, input);
}

/** 2차 — PASS 1번 인증 후 3개 twoWay 로 일괄 2차 호출 → 3개 결과 묶음 */
export function resumeNhisBundle(
  input: NhisBundleAuthInput,
  id: string,
  twoWays: {
    treatmentTwoWay: TwoWayContext | null;
    healthCheckupTwoWay: TwoWayContext | null;
    healthAgeTwoWay: TwoWayContext | null;
  },
): Promise<NhisBundleContent> {
  return callBackend<NhisBundleContent>(NHIS_BUNDLE_RESUME_PATH, { input, id, ...twoWays });
}

// ════════════════════════════════════════════════════════════════════
// credit4u (계약정보) API
// ════════════════════════════════════════════════════════════════════

/** 통신사 (credit4u는 알뜰폰까지 6종) */
export type ContractTelecom = '0' | '1' | '2' | '3' | '4' | '5';

export type ContractAuthMethod = '0' | '1'; // 0:SMS, 1:PASS

export interface ContractInfoAuthInput {
  /** 크레딧포유 사이트 자체 ID (6~12자) */
  id: string;
  /** 크레딧포유 사이트 비번 — 평문 (백엔드에서 RSA 암호화) */
  password: string;
  userName: string;
  /** YYYYMMDD */
  birthDate: string;
  phoneNo: string;
  telecom: ContractTelecom;
  authMethod?: ContractAuthMethod;
}

export interface ContractCoverageItem {
  resNumber?: string;
  resInsuredPerson?: string;
  resCoverageName?: string;
  resCoverageAmount?: string;
  resAgreementType?: string;
  resCoverageStatus?: string;
  resCoverageCode?: string;
  resType?: string;
  resObject?: string;
  resZipCode?: string;
  commStartDate?: string;
  commEndDate?: string;
  resContractStatus?: string;
}

export interface ContractItem {
  resNumber?: string;
  resCompanyNm?: string;
  resCompanyNmCode?: string;
  resPolicyNumber?: string;
  resPolicyNumberHid?: string;
  resInsuranceName?: string;
  resContractStatus?: string;
  resContractor?: string;
  resInsuredPerson?: string;
  resPremium?: string;
  resPaymentCycle?: string;
  resPaymentPeriod?: string;
  resPhoneNo?: string;
  resHomePage?: string;
  commStartDate?: string;
  commEndDate?: string;
  resCoverageLists?: ContractCoverageItem[];
  commCarName?: string;
  resCarNo?: string;
  resCarNo1?: string;
  resDateOfContract?: string;
}

export interface ContractStatItem {
  resCoverageName?: string;
  resCoverageCode?: string;
  resSelfRegYN?: string;
  resAvgGroupRegRate?: string;
  resSelfCoverageAmt?: string;
  resAvgGroupCoverageAmt?: string;
}

export interface ContractPaymentDetail {
  resType?: string;
  resReasonForPayment?: string;
  resNumber?: string;
  resPaidAmount?: string;
  resPaymentDate?: string;
  resJudgeResult?: string;
}

export interface ContractPaymentItem {
  resCompanyNm?: string;
  resCompanyNmCode?: string;
  resTotalAmount?: string;
  resPolicyNumber?: string;
  resPolicyNumberHid?: string;
  resInsuranceName?: string;
  resNumber?: string;
  resOccurDateTime?: string;
  resDetailList?: ContractPaymentDetail[];
}

export interface ContractInfoData {
  resActualLossContractList?: ContractItem[];
  resFlatRateContractList?: ContractItem[];
  resCarContractList?: ContractItem[];
  resPropertyContractList?: ContractItem[];
  resSavingsContractList?: ContractItem[];
  resActualLossPaymentList?: ContractPaymentItem[];
  resActualLossStatisticsList?: ContractStatItem[];
  resFlatRateStatisticsList?: ContractStatItem[];

  continue2Way?: boolean;
  method?: string;
  jobIndex?: number;
  threadIndex?: number;
  jti?: string;
  twoWayTimestamp?: number;
  extraInfo?: {
    reqSecureNo?: string;
    reqSecureNoRefresh?: string;
    reqSMSAuthNo?: string;
    commSimpleAuth?: string;
    [k: string]: unknown;
  };
}

export type ContractInfoResponse = CodefResponse<ContractInfoData>;

/** 1차 요청 — credit4u 본인인증 시작 (SMS 또는 PASS 발송) */
export function requestContractInfo(input: ContractInfoAuthInput): Promise<ContractInfoResponse> {
  return callBackend<ContractInfoResponse>(CONTRACT_START_PATH, input);
}

/** 2차 요청 — SMS 인증번호 입력 후 또는 PASS 인증 완료 후 */
export type ContractVerifyValue =
  | { kind: 'sms'; smsAuthNo: string }
  | { kind: 'simple'; ok: boolean };

export function resumeContractInfo(
  input: ContractInfoAuthInput,
  twoWay: TwoWayContext,
  verify: ContractVerifyValue,
): Promise<ContractInfoResponse> {
  return callBackend<ContractInfoResponse>(CONTRACT_RESUME_PATH, { input, twoWay, verify });
}
