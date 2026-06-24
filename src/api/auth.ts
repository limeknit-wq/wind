import axios from 'axios';

// 프론트 포트 ↔ 백엔드 포트 자동 매핑 (5173↔8080, 5174↔8081, ... 5178↔8085).
// client.ts 와 동일 패턴 — auth 도 같은 백엔드를 가리켜야 5178 등 비기본 포트에서 로그인 가능.
function resolveBaseURL(): string {
  const envUrl = import.meta.env.VITE_API_BASE_URL;
  if (typeof window !== 'undefined' && window.location.port) {
    const frontPort = parseInt(window.location.port, 10);
    if (frontPort >= 5173 && frontPort <= 5178) {
      const backPort = frontPort - 5173 + 8080;
      return `http://localhost:${backPort}/api`;
    }
  }
  return envUrl || '/api';
}

/** auth API는 인터셉터 없이 raw axios 사용 (토큰 없이 호출) */
const authClient = axios.create({
  baseURL: resolveBaseURL(),
  timeout: 10000,
  headers: { 'Content-Type': 'application/json' },
});

export interface LoginResponse {
  result: boolean;
  message: string;
  token: string;
  idUser: string;
  noEmp: string;
  name: string;
  authority: string;
  admin: boolean;
  position: string;
}

export const authApi = {
  login: (idUser: string, password: string) =>
    authClient.post<LoginResponse>('/v1/auth/login', { idUser, password }),

  /** 인증번호 요청 */
  requestVerification: (name: string, phone: string) =>
    authClient.post<{ result: boolean; message: string }>('/v1/auth/request-verification', { name, phone }),

  /** 아이디 찾기 */
  findId: (name: string, phone: string, verificationCode: string) =>
    authClient.post<{ result: boolean; idUser: string }>('/v1/auth/find-id', { name, phone, verificationCode }),

  /** 비밀번호 재설정 */
  resetPassword: (idUser: string, newPassword: string) =>
    authClient.post<{ result: boolean; message: string }>('/v1/auth/reset-password', { idUser, newPassword }),

  /**
   * 회원가입 (FC 전용).
   * 신규 필드(birthDate/recruitCode/약관·서약·서명)는 모두 문자열로 전송한다.
   * 복합 값(안전조치 체크)은 JSON 문자열로 직렬화해 보낸다.
   */
  signUp: (data: {
    name: string;
    idUser: string;
    email: string;
    password: string;
    role: string;
    phone: string;
    zipcode: string;
    mainAddress: string;
    detailAddress?: string;
    /** 생년월일 YYYYMMDD */
    birthDate?: string;
    /** 위촉코드 */
    recruitCode?: string;
    /** 약관 버전 (예: v2.0) */
    termsVersion?: string;
    /** 약관 동의 'Y'/'N' */
    agreeService?: string;
    agreePrivacy?: string;
    agreeMarketing?: string;
    /** FC 서약/약정 동의 'Y'/'N' */
    agreePledge?: string;
    agreeMarketingInfo?: string;
    /** 안전조치 6항목 체크 결과 JSON (예: {"admin":true,...}) */
    safetyChecks?: string;
    /** 개인정보보호 서약서 전자서명 (base64 PNG dataURL) */
    signaturePledge?: string;
    /** 마케팅 동의 정보 이용·제공 약정서 전자서명 (base64 PNG dataURL) */
    signatureMarketing?: string;
    /** 개인정보보호 서약서 완성본 PDF (base64 dataURL) — 전문+식별+체크+서명 */
    signaturePledgePdf?: string;
    /** 마케팅 약정서 완성본 PDF (base64 dataURL) */
    signatureMarketingPdf?: string;
  }) =>
    authClient.post<{ result: boolean; message: string; noEmp?: string }>('/v1/auth/sign-up', data),

  /** 아이디 중복 확인 */
  checkIdDuplicate: (idUser: string) =>
    authClient.get<{ result: boolean; duplicate: boolean }>('/v1/auth/check-duplicate', { params: { idUser } }),

  /** SMS 인증번호 발송 (NCP SENS) */
  sendSms: (phoneNo: string) =>
    authClient.post<{ result: boolean; message: string }>('/v1/auth/sms/send', { phoneNo }),

  /** SMS 인증번호 검증 */
  verifySms: (phoneNo: string, code: string) =>
    authClient.post<{ result: boolean; message: string }>('/v1/auth/sms/verify', { phoneNo, code }),
};
