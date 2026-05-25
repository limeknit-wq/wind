/**
 * CODEF API 클라이언트 — 백엔드 프록시 경유.
 * 모든 키/시크릿/RSA 암호화는 module-100-fc 에서 처리됨.
 *
 * 백엔드 응답은 axios 인터셉터가 `{result, message, content}` 래퍼를 자동 언래핑하므로
 * 여기서는 content (= CODEF 원본 응답: `{result, data}`) 만 다룬다.
 */

import apiClient from './client';

const HEALTH_START_PATH = '/v1/fc/codef/health/start';
const HEALTH_RESUME_PATH = '/v1/fc/codef/health/resume';
const CONTRACT_START_PATH = '/v1/fc/codef/contract/start';
const CONTRACT_RESUME_PATH = '/v1/fc/codef/contract/resume';
const NHIS_BUNDLE_PROCESS_PATH = '/v1/fc/codef/nhis-bundle/process';

async function callBackend<T>(path: string, body: unknown, config?: { timeout?: number }): Promise<T> {
  // axios 인터셉터가 {result, content} 를 언래핑해서 content 만 data 에 담음.
  // CODEF 원본 응답은 content == { result: {...}, data: {...} } 형태.
  const res = await apiClient.post<T>(path, body, config);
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

// ──────────────────────────────────────────────────────────────────────────
// NHIS 다건요청 — 한 번의 PASS 인증으로 진료/투약 + 건강검진 동시 조회
// 백엔드: module-100-fc/CodefNhisBundleService (CODEF 다건요청 패턴 sequential 처리)
// 한 endpoint(/process) 호출로 두 API 의 1차/2차 모두 처리하여 결과 반환.
// 사용자 PASS 인증 대기 포함 응답 시간 대략 30~120초.
// ──────────────────────────────────────────────────────────────────────────

/** NHIS 다건요청 입력 — 공통 본인정보 + 각 API 옵션. */
export interface NhisBundleAuthInput {
  userName: string;
  /** YYYYMMDD */
  birthDate: string;
  phoneNo: string;
  telecom: Telecom;
  loginTypeLevel: SimpleAuthProvider;
  /** 진료/투약 조회 시작일 yyyyMMdd. 미입력 시 1년 전 (백엔드 default) */
  treatmentStartDate?: string;
  /** 진료/투약 조회 종료일 yyyyMMdd. 미입력 시 당일 (백엔드 default) */
  treatmentEndDate?: string;
  /** 건강검진 조회 시작연도 YYYY. 미입력 시 최근 10년 (백엔드 default) */
  healthSearchStartYear?: string;
  /** 건강검진 조회 종료연도 YYYY */
  healthSearchEndYear?: string;
}

/**
 * 다건요청 결과 — 2개 API 의 2차 응답(데이터) 묶음.
 * CODEF 원본 응답({result, data}) 그대로. 한쪽 실패해도 다른 쪽은 응답 가능.
 * (treatment 응답 정밀 타입은 보고서 매핑 단계에서 정의 예정 — 일단 unknown)
 */
export interface NhisBundleResponse {
  id: string;
  treatment: CodefResponse | null;
  healthCheckup: CodefResponse<HealthCheckupData> | null;
  errors?: Record<string, string> | null;
}

/**
 * 한 번 호출로 두 API 처리.
 * 가이드 흐름: A 1차 송신 → 0.5초 → B 1차 송신 → 사용자 PASS 인증 → A 1차 응답 → A 2차 → B 1차 응답 → B 2차 → 결과.
 * 사용자 PASS 인증 대기 시간 포함 응답 30~120초.
 *
 * timeout 옵션: client.ts 의 axios 기본(180초) 보다 길게 잡음.
 * 가이드의 추가인증 timeout 270초 < axios timeout 300초.
 */
export function processNhisBundle(input: NhisBundleAuthInput): Promise<NhisBundleResponse> {
  return callBackend<NhisBundleResponse>(NHIS_BUNDLE_PROCESS_PATH, input, { timeout: 300_000 });
}
