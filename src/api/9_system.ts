import apiClient from './client';
import type { Popup } from '../types';

/* ──────────────────────────────────────────────────────────────
 * 시스템 관리 — 메뉴/권한·서식·공통코드·엑셀이력 (작업자 E 전용 — 인라인 타입)
 * 경로: /v1/system/...
 * ────────────────────────────────────────────────────────────── */

/** 역할별 메뉴 권한 매트릭스 한 행 (roles: 역할코드 → 허용여부) */
export interface MenuAuthRow {
  menuId: string;
  menuName: string;
  parentName: string;    // 상위 메뉴(대분류)명
  roles: Record<string, boolean>;
}

/** 서식(양식) */
export interface SystemForm {
  id: number;
  formCode: string;      // 서식코드
  formName: string;      // 서식명
  category: string;      // 분류
  version: string;       // 버전
  fileName: string;      // 파일명
  fileSize: number;      // 파일크기(byte)
  uploadedBy: string;    // 등록자
  uploadedDate: string;  // 등록일
  useYn: string;         // 사용여부 (Y/N)
  remarks: string;       // 비고
}

/** 공통 코드 (코드그룹 + 코드) */
export interface CommonCode {
  id: number;
  groupCode: string;     // 코드그룹
  groupName: string;     // 코드그룹명
  code: string;          // 코드
  codeName: string;      // 코드명
  sortOrder: number;     // 정렬순서
  useYn: string;         // 사용여부 (Y/N)
  remarks: string;       // 비고
}

/** 엑셀 업로드/다운로드 이력 */
export interface ExcelLog {
  id: number;
  jobType: string;       // 작업구분 (업로드/다운로드)
  menuName: string;      // 메뉴/기능명
  fileName: string;      // 파일명
  rowCount: number;      // 처리건수
  status: string;        // 상태 (성공/실패/처리중)
  userName: string;      // 사용자
  storeName: string;     // 소속
  jobDate: string;       // 작업일시
  message: string;       // 결과메시지
}

export const systemApi = {
  // ── Menu / Authority endpoints (/api/v1/system/menu-auth) ──

  /** 역할별 메뉴 권한 매트릭스 조회 */
  getMenuAuth: (params?: { role?: string; keyword?: string }) =>
    apiClient.get<MenuAuthRow[]>('/v1/system/menu-auth', { params }),

  /** 역할별 메뉴 권한 매트릭스 저장 */
  saveMenuAuth: (data: MenuAuthRow[]) =>
    apiClient.put<void>('/v1/system/menu-auth', data),

  // ── Form endpoints (/api/v1/system/forms) ──

  /** 서식(양식) 목록 조회 */
  getForms: (params?: {
    category?: string;
    useYn?: string;
    keyword?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<SystemForm[]>('/v1/system/forms', { params }),

  /** 서식(양식) 등록/저장 */
  saveForm: (data: Partial<SystemForm>) =>
    apiClient.post<SystemForm>('/v1/system/forms', data),

  // ── Common Code endpoints (/api/v1/system/codes) ──

  /** 공통 코드 목록 조회 (groupCode 미지정 시 코드그룹 목록 성격) */
  getCodes: (params?: {
    groupCode?: string;
    useYn?: string;
    keyword?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<CommonCode[]>('/v1/system/codes', { params }),

  /** 공통 코드 등록/저장 */
  saveCode: (data: Partial<CommonCode>) =>
    apiClient.post<CommonCode>('/v1/system/codes', data),

  // ── Excel Log endpoints (/api/v1/system/excel-logs) ──

  /** 엑셀 업로드/다운로드 이력 조회 */
  getExcelLogs: (params?: {
    jobType?: string;
    status?: string;
    keyword?: string;
    startDate?: string;
    endDate?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<ExcelLog[]>('/v1/system/excel-logs', { params }),

  // ── Popup endpoints (/api/v1/system/popups) ──

  /** 팝업 목록 조회 */
  getPopups: (params?: {
    businessUnit?: string;
    title?: string;
    useYn?: string;
    dateFrom?: string;
    dateTo?: string;
  }) => apiClient.get<Popup[]>('/v1/system/popups', { params }),

  /** 사용중인 팝업 목록 조회 */
  getActivePopups: () => apiClient.get<Popup[]>('/v1/system/popups/active'),

  /** 팝업 등록 */
  createPopup: (data: Partial<Popup>) => apiClient.post<Popup>('/v1/system/popups', data),

  /** 팝업 수정 */
  updatePopup: (id: number, data: Partial<Popup>) =>
    apiClient.put<Popup>(`/v1/system/popups/${id}`, data),

  /** 팝업 삭제 */
  deletePopup: (id: number) => apiClient.delete<void>(`/v1/system/popups/${id}`),

  // ── HRCODE endpoints ──

  /** SY_HRCODE 코드 목록 조회 (예: IS10=직책코드, IS01=보험사) */
  getHrCodes: (clCode: string) =>
    apiClient.get<{ code: string; name: string }[]>('/v1/system/generic/hrcode', { params: { clCode } }),

  // ── Income Close endpoints ──

  /** 소득정산대장 (소득마감) 조회 */
  getIncomeClose: (params?: {
    accyymm?: string;
    cdCompany?: string;
  }) => apiClient.get('/v1/system/income-close', { params }),
};
