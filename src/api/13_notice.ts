import apiClient from './client';
import type { AuditEntry } from '../components/shared/rbac';
import type {
  NoticeTemplate,
  NoticeDocument,
  NoticeDraftInput,
  NoticeSend,
  SendStatusUpdate,
  DocDesign,
  NoticeFollowup,
} from '../types/notice';

/**
 * 채권·통지 자동화센터 API 모듈.
 *
 * - 백엔드 경로 컨벤션은 타 모듈과 동일하게 '/v1/notice/...' (apiClient의 baseURL이 '/api').
 * - 응답 래퍼({ result, message, content, totalElements })는 client.ts 인터셉터가 언래핑하므로
 *   페이지에서는 res.data 만 사용한다.
 * - 백엔드 미가동 시 호출이 reject 되므로 호출측에서 .catch 로 빈 결과를 처리한다.
 * - 승인(전자결재) 워크플로 자체는 groupware 결재엔진(useApproval)을 재사용하고,
 *   noticeApi 는 통지 고유 데이터(본문·수신/발신·발송·후속관리)만 담당한다.
 */
export const noticeApi = {
  // ──────────── 템플릿 ────────────

  /** 통지 템플릿 목록 */
  getTemplates: (params?: { type?: string }) =>
    apiClient.get<NoticeTemplate[]>('/v1/notice/templates', { params }),

  /** 통지 템플릿 저장(신규/수정) */
  saveTemplate: (data: Omit<NoticeTemplate, 'updatedAt'> & { id?: string }) =>
    apiClient.post<NoticeTemplate>('/v1/notice/templates', data),

  // ──────────── 문서(내용증명) ────────────

  /** 통지 문서 목록 */
  getDocuments: (params?: {
    keyword?: string;
    templateType?: string;
    status?: string;
    startDate?: string;
    endDate?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<NoticeDocument[]>('/v1/notice/documents', { params }),

  /** 통지 문서 상세 */
  getDocument: (id: string) =>
    apiClient.get<NoticeDocument>(`/v1/notice/documents/${id}`),

  /** 통지 문서 생성(임시저장/통지 데이터 저장) */
  createDocument: (data: NoticeDraftInput) =>
    apiClient.post<NoticeDocument>('/v1/notice/documents', data),

  // ──────────── 발송관리 ────────────

  /** 발송 목록 */
  getSendList: (params?: {
    keyword?: string;
    sendStatus?: string;
    sendMethod?: string;
    startDate?: string;
    endDate?: string;
  }) => apiClient.get<NoticeSend[]>('/v1/notice/sends', { params }),

  /** 발송 상태 수정(상태·등기번호·수취·이행·발송비용) */
  updateSendStatus: (id: string, data: SendStatusUpdate) =>
    apiClient.put<NoticeSend>(`/v1/notice/sends/${id}`, data),

  // ──────────── 공문 디자인 ────────────

  /** 공문 디자인 조회 */
  getDesign: () => apiClient.get<DocDesign>('/v1/notice/design'),

  /** 공문 디자인 저장 */
  saveDesign: (data: DocDesign) =>
    apiClient.post<DocDesign>('/v1/notice/design', data),

  // ──────────── 후속관리 ────────────

  /** 후속관리(반송·미이행·보증청구·법적조치) 목록 */
  getFollowups: (params?: { type?: string; keyword?: string }) =>
    apiClient.get<NoticeFollowup[]>('/v1/notice/followups', { params }),

  // ──────────── 감사로그 ────────────

  /**
   * 감사로그 조회 (관리자 전용 — 결재함 '감사로그' 서브탭에서 사용).
   * 조회/결재/발송/수정 등 행위 이력. 백엔드 미가동 시 호출측에서 빈배열로 폴백한다.
   */
  getAuditLogs: (params?: {
    documentId?: string;
    actor?: string;
    action?: string;
    startDate?: string;
    endDate?: string;
  }) => apiClient.get<AuditEntry[]>('/v1/notice/audit-logs', { params }),
};
