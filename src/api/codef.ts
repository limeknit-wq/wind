/**
 * CODEF API 클라이언트 — 건강검진결과 (NHIS).
 * dev 환경에서는 vite proxy(/codef-oauth, /codef-api)를 거쳐 호출됨.
 * client_secret은 vite.config의 proxy configure에서 헤더로 주입되므로 브라우저에 노출되지 않음.
 */

import JSEncrypt from 'jsencrypt';

const OAUTH_PATH = '/codef-oauth/oauth/token';
const HEALTH_CHECKUP_PATH = '/codef-api/v1/kr/public/pp/nhis-health-checkup/result';
const HEALTH_AGE_PATH = '/codef-api/v1/kr/public/pp/hi-nhis-list/review-health-age';
const CONTRACT_INFO_PATH = '/codef-api/v1/kr/insurance/0001/credit4u/contract-info';

// ───────────── RSA 암호화 (credit4u password 등) ─────────────

let rsaEncryptor: JSEncrypt | null = null;

function getRsaEncryptor(): JSEncrypt {
  if (rsaEncryptor) return rsaEncryptor;
  const pub = import.meta.env.VITE_CODEF_PUBLIC_KEY;
  if (!pub) throw new Error('VITE_CODEF_PUBLIC_KEY 환경변수가 없습니다');
  const pem = pub.includes('BEGIN PUBLIC KEY')
    ? pub
    : `-----BEGIN PUBLIC KEY-----\n${pub}\n-----END PUBLIC KEY-----`;
  rsaEncryptor = new JSEncrypt();
  rsaEncryptor.setPublicKey(pem);
  return rsaEncryptor;
}

export function rsaEncrypt(plain: string): string {
  const encrypted = getRsaEncryptor().encrypt(plain);
  if (!encrypted) throw new Error('RSA 암호화 실패 — publicKey 확인 필요');
  return encrypted;
}

let cachedToken: { value: string; expiresAt: number } | null = null;

/** CODEF 응답은 URL-encoded JSON으로 내려옴. 안전하게 디코드 후 파싱. */
function parseCodefBody(text: string): unknown {
  if (!text) return null;
  let decoded = text;
  try { decoded = decodeURIComponent(text); } catch { /* 이미 디코드된 상태면 무시 */ }
  try { return JSON.parse(decoded); } catch { return JSON.parse(text); }
}

async function fetchAccessToken(): Promise<string> {
  const now = Date.now();
  if (cachedToken && cachedToken.expiresAt > now + 60_000) return cachedToken.value;

  const res = await fetch(OAUTH_PATH, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: 'grant_type=client_credentials&scope=read',
  });
  if (!res.ok) throw new Error(`CODEF 토큰 발급 실패 (${res.status})`);
  const body = parseCodefBody(await res.text()) as {
    access_token?: string; expires_in?: number; error?: string;
  };
  if (!body?.access_token) throw new Error(`CODEF 토큰 응답 비정상: ${JSON.stringify(body)}`);

  cachedToken = {
    value: body.access_token,
    expiresAt: now + (body.expires_in ?? 86400) * 1000,
  };
  return body.access_token;
}

async function callCodef<D>(path: string, payload: Record<string, unknown>): Promise<CodefResponse<D>> {
  const token = await fetchAccessToken();
  const res = await fetch(path, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify(payload),
  });
  const text = await res.text();
  return parseCodefBody(text) as CodefResponse<D>;
}

// ───────────── Types ─────────────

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
  /** 생년월일 YYYYMMDD 8자리 (간편인증에서는 identity 필드로 사용됨) */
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
  resType?: string;        // "일반담배(궐련)" | "궐련형 전자담배"
  resTense?: string;       // "과거" | "현재"
  resPeriod?: string;      // 기간(년)
  resSmokingAmount?: string; // 흡연량(개비)
  resPeriod1?: string;     // 금연기간(년)
}

/** 신체활동 항목 (문진) */
export interface ResPhysicalActivityItem {
  resType?: string;        // "고강도" | "중강도" | "근력운동" | "저강도"
  resDays?: string;        // 0~7
  resTime?: string;        // hhmm
}

/** 음주량 항목 (문진) */
export interface ResAlcoholItem {
  resType?: string;        // "평균" | "최대"
  resType1?: string;       // "소주" | "맥주" | "양주" | "막걸리" | "와인"
  resUnit?: string;        // "잔" | "병" | "캔" | "cc"
  resNumber?: string;
}

/** 질환력 항목 (문진) */
export interface ResDiseaseHistoryItem {
  resType?: string;        // "0":진단여부 "1":약물치료여부 "2":가족력
  resDisease?: string;     // "뇌졸중", "심장병", "고혈압", "당뇨병", "이상지질혈증", "폐결핵", "기타(암포함)"
  resApplicableYN?: string;// "0":미체크 "1":체크
}

/** 문진 정보 */
export interface ResQuestionInfo {
  resApplicableYN?: string;     // B형 간염 바이러스 보유여부
  resSmokingStatus?: string;    // 흡연여부
  resApplicableYN1?: string;    // 액상형 전자담배 경험
  resDays?: string;             // 액상형 최근한달경험
  resPeriod?: string;           // 음주(지난 1년간) 기간
  resCount?: string;            // 음주 건수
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
  resOriGinalData?: string;     // PDF base64 (inquiryType 1,3,5)
  resQuestionInfo?: string;     // html (inquiryType 2,3)
  resQuestionInfoList?: ResQuestionInfo[]; // json (inquiryType 4,5)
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

// ───────────── API ─────────────

function basePayload(input: HealthCheckupAuthInput) {
  // 간편인증: identity = YYYYMMDD 8자리, birthDate = yymmdd 6자리
  const identity = input.birthDate;
  const birthDate = input.birthDate.length >= 6 ? input.birthDate.slice(-6) : input.birthDate;

  // inquiryType > 0 일 때는 searchStartYear/searchEndYear 필수 (문서: 입력부 특이사항)
  const inquiryType = input.inquiryType ?? '5';
  const needsRange = inquiryType !== '0';
  const thisYear = new Date().getFullYear();
  const startYear = input.searchStartYear ?? (needsRange ? String(thisYear - 10) : undefined);
  const endYear = input.searchEndYear ?? (needsRange ? String(thisYear) : undefined);

  return {
    organization: '0002',
    loginType: '5',
    loginTypeLevel: input.loginTypeLevel,
    userName: input.userName,
    birthDate,
    identity,
    phoneNo: input.phoneNo,
    telecom: input.telecom,
    identityEncYn: 'N',
    inquiryType,
    type: input.type ?? '1',
    ...(input.id ? { id: input.id } : {}),
    ...(startYear ? { searchStartYear: startYear } : {}),
    ...(endYear ? { searchEndYear: endYear } : {}),
  };
}

/** 1차 요청 — 간편인증 시작 */
export function requestHealthCheckup(input: HealthCheckupAuthInput): Promise<HealthCheckupResponse> {
  return callCodef<HealthCheckupData>(HEALTH_CHECKUP_PATH, basePayload(input));
}

/** 2차 요청 — 사용자가 모바일에서 인증 완료한 뒤 호출 */
export function resumeHealthCheckup(
  input: HealthCheckupAuthInput,
  twoWay: TwoWayContext,
): Promise<HealthCheckupResponse> {
  return callCodef<HealthCheckupData>(HEALTH_CHECKUP_PATH, {
    ...basePayload(input),
    simpleAuth: '1',
    is2Way: true,
    twoWayInfo: {
      jobIndex: twoWay.jobIndex,
      threadIndex: twoWay.threadIndex,
      jti: twoWay.jti,
      twoWayTimestamp: twoWay.twoWayTimestamp,
    },
  });
}

/** 응답 result.code 분류 헬퍼 */
export function isContinue2Way(res: CodefResponse<{ continue2Way?: boolean }>): boolean {
  return res?.result?.code === 'CF-03002' || res?.data?.continue2Way === true;
}

export function isSuccess(res: CodefResponse): boolean {
  return res?.result?.code === 'CF-00000';
}

// ════════════════════════════════════════════════════════════════════
// 건강iN 건강나이 알아보기 API (NHIS 공식 건강나이)
// ════════════════════════════════════════════════════════════════════

export interface HealthAgeAuthInput {
  userName: string;
  /** YYYYMMDD */
  birthDate: string;
  phoneNo: string;
  telecom: Telecom;
  loginTypeLevel: SimpleAuthProvider;
  /** 0:신규사용자, 1:기존사용자 (기존이면 userId/userPassword 필요) */
  userType?: '0' | '1';
  userId?: string;
  userPassword?: string;
  /** 검진일자 YYYYMMDD (미입력 시 최근) */
  date?: string;
  /** 식별 ID (다건 처리용) */
  id?: string;
}

export interface HealthAgeRiskDetail {
  /** "담배를 끊으면" 등 */
  resType?: string;
  /** "비흡연" 등 현재 상태 */
  resState?: string;
  /** "흡연" 등 위험요인 */
  resRiskFactor?: string;
  /** "금연" 등 권장값 */
  resRecommendValue?: string;
}

export interface HealthAgeData {
  /** 건강나이 ("40", "??" 가능) */
  resAge?: string;
  /** 실제나이 */
  resChronologicalAge?: string;
  /** 권장 변경 후 결과 ("위험요인을 조절하면 건강연령보다 5세 젊어집니다.") */
  resChangeAfter?: string;
  resDetailList?: HealthAgeRiskDetail[];
  /** 종합 비고 */
  resNote1?: string;
  resNote?: string;
  resWeight?: string;
  resHeight?: string;
  resCheckupDate?: string;
  resGender?: string;
  commBirthDate?: string;
  resUserNm?: string;

  // 추가인증(2-way) 응답 필드 — HealthCheckupData와 동일 구조
  continue2Way?: boolean;
  method?: string;
  jobIndex?: number;
  threadIndex?: number;
  jti?: string;
  twoWayTimestamp?: number;
  extraInfo?: { commSimpleAuth?: string; [k: string]: unknown };
}

export type HealthAgeResponse = CodefResponse<HealthAgeData | HealthAgeData[]>;

function healthAgeBasePayload(input: HealthAgeAuthInput) {
  // 간편인증: identity = YYYYMMDD
  const identity = input.birthDate;
  const birthDate = input.birthDate.length >= 6 ? input.birthDate.slice(-6) : input.birthDate;
  return {
    organization: '0002',
    loginType: '5',
    loginTypeLevel: input.loginTypeLevel,
    userName: input.userName,
    birthDate,
    identity,
    identityEncYn: 'N',
    phoneNo: input.phoneNo,
    telecom: input.telecom,
    type: input.userType ?? '0',
    ...(input.userId ? { userId: input.userId } : {}),
    ...(input.userPassword ? { userPassword: rsaEncrypt(input.userPassword) } : {}),
    ...(input.date ? { date: input.date } : {}),
    ...(input.id ? { id: input.id } : {}),
  };
}

/** 1차 요청 — NHIS 건강나이 조회 시작 (간편인증) */
export function requestHealthAge(input: HealthAgeAuthInput): Promise<HealthAgeResponse> {
  return callCodef<HealthAgeData | HealthAgeData[]>(HEALTH_AGE_PATH, healthAgeBasePayload(input));
}

/** 2차 요청 — 추가인증 완료 후 */
export function resumeHealthAge(
  input: HealthAgeAuthInput,
  twoWay: TwoWayContext,
): Promise<HealthAgeResponse> {
  return callCodef<HealthAgeData | HealthAgeData[]>(HEALTH_AGE_PATH, {
    ...healthAgeBasePayload(input),
    simpleAuth: '1',
    is2Way: true,
    twoWayInfo: {
      jobIndex: twoWay.jobIndex,
      threadIndex: twoWay.threadIndex,
      jti: twoWay.jti,
      twoWayTimestamp: twoWay.twoWayTimestamp,
    },
  });
}

// ════════════════════════════════════════════════════════════════════
// credit4u (계약정보) API
// ════════════════════════════════════════════════════════════════════

/** 통신사 (credit4u는 알뜰폰까지 6종) */
export type ContractTelecom = '0' | '1' | '2' | '3' | '4' | '5';
// 0:SKT, 1:KT, 2:LGU+, 3:알뜰SKT, 4:알뜰KT, 5:알뜰LGU+

export type ContractAuthMethod = '0' | '1'; // 0:SMS, 1:PASS

export interface ContractInfoAuthInput {
  /** 크레딧포유 사이트 자체 ID (6~12자) */
  id: string;
  /** 크레딧포유 사이트 비번 — 평문, 내부에서 RSA 암호화 */
  password: string;
  userName: string;
  /** YYYYMMDD */
  birthDate: string;
  phoneNo: string;
  telecom: ContractTelecom;
  /** 본인인증 방식 — 기본 SMS */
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
  // 자동차 전용
  commCarName?: string;
  resCarNo?: string;
  resCarNo1?: string;
  // 화재특종 전용
  resDateOfContract?: string;
}

export interface ContractStatItem {
  resCoverageName?: string;
  resCoverageCode?: string;
  resSelfRegYN?: string;          // 0:미가입, 1:1건가입, 2:2건이상가입
  resAvgGroupRegRate?: string;    // 평균그룹 가입율 (%)
  resSelfCoverageAmt?: string;    // 본인 보장금액
  resAvgGroupCoverageAmt?: string; // 평균그룹 보장금액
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
  resActualLossContractList?: ContractItem[];     // 실손형 계약
  resFlatRateContractList?: ContractItem[];       // 정액형 계약
  resCarContractList?: ContractItem[];            // 자동차
  resPropertyContractList?: ContractItem[];       // 화재특종
  resSavingsContractList?: ContractItem[];        // 저축성
  resActualLossPaymentList?: ContractPaymentItem[]; // 실손지급내역
  resActualLossStatisticsList?: ContractStatItem[]; // 실손형 분석통계
  resFlatRateStatisticsList?: ContractStatItem[];   // 정액형 분석통계

  // 추가인증 응답 필드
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

function contractBasePayload(input: ContractInfoAuthInput) {
  return {
    organization: '0001',
    id: input.id,
    password: rsaEncrypt(input.password),
    type: '0', // 0:전체
    userName: input.userName,
    birthDate: input.birthDate,
    identityEncYn: 'N',
    phoneNo: input.phoneNo,
    telecom: input.telecom,
    timeOut: '170',
    authMethod: input.authMethod ?? '0',
    applicationType: '0',
  };
}

/** 1차 요청 — credit4u 본인인증 시작 (SMS 또는 PASS 발송) */
export function requestContractInfo(input: ContractInfoAuthInput): Promise<ContractInfoResponse> {
  return callCodef<ContractInfoData>(CONTRACT_INFO_PATH, contractBasePayload(input));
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
  const authPayload = verify.kind === 'sms'
    ? { smsAuthNo: verify.smsAuthNo, simpleAuth: '' }
    : { smsAuthNo: '', simpleAuth: verify.ok ? '1' : '0' };
  return callCodef<ContractInfoData>(CONTRACT_INFO_PATH, {
    ...contractBasePayload(input),
    ...authPayload,
    is2Way: true,
    twoWayInfo: {
      jobIndex: twoWay.jobIndex,
      threadIndex: twoWay.threadIndex,
      jti: twoWay.jti,
      twoWayTimestamp: twoWay.twoWayTimestamp,
    },
  });
}
