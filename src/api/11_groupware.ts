import apiClient from './client';
import type {
  ApprovalBoxType,
  ApprovalDocument,
  ApprovalDraftInput,
  ApprovalActionType,
  ApprovalLineTemplate,
  DelegationRule,
  NotificationItem,
} from '../components/shared/approval/types';

/**
 * 그룹웨어(전자결재 + 알림센터) API 모듈.
 *
 * - 백엔드 경로 컨벤션은 타 모듈과 동일하게 '/v1/groupware/...' (apiClient의 baseURL이 '/api').
 * - 응답 래퍼({ result, message, content, totalElements })는 client.ts 인터셉터가 언래핑하므로
 *   페이지에서는 res.data 만 사용한다.
 * - 백엔드 미가동 상태에서는 호출이 reject 되므로 호출측에서 .catch 로 빈 결과 처리한다.
 */
export const groupwareApi = {
  // ──────────── 전자결재: 문서 ────────────

  /** 결재 문서 목록 (boxType: 상신함/수신함/진행중/완료함) */
  getDocuments: (params: {
    boxType: ApprovalBoxType;
    keyword?: string;
    docType?: string;
    status?: string;
    startDate?: string;
    endDate?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<ApprovalDocument[]>('/v1/groupware/approvals', { params }),

  /** 결재 문서 상세 */
  getDocument: (id: string) =>
    apiClient.get<ApprovalDocument>(`/v1/groupware/approvals/${id}`),

  /** 기안 작성 (임시저장/상신) */
  createDocument: (data: ApprovalDraftInput) =>
    apiClient.post<ApprovalDocument>('/v1/groupware/approvals', data),

  /** 기안 수정 (임시저장 문서) */
  updateDocument: (id: string, data: ApprovalDraftInput) =>
    apiClient.put<ApprovalDocument>(`/v1/groupware/approvals/${id}`, data),

  /** 결재 처리 (승인/반려/보완) */
  processDocument: (id: string, data: { action: ApprovalActionType; comment?: string }) =>
    apiClient.post(`/v1/groupware/approvals/${id}/actions`, data),

  /** 승인 (편의 래퍼) */
  approveDocument: (id: string, comment?: string) =>
    apiClient.post(`/v1/groupware/approvals/${id}/actions`, { action: 'approve', comment }),

  /** 반려 (편의 래퍼) */
  rejectDocument: (id: string, comment?: string) =>
    apiClient.post(`/v1/groupware/approvals/${id}/actions`, { action: 'reject', comment }),

  /** 보완요청 (편의 래퍼) */
  returnDocument: (id: string, comment?: string) =>
    apiClient.post(`/v1/groupware/approvals/${id}/actions`, { action: 'return', comment }),

  /** 결재 문서 삭제 (임시저장 등) */
  deleteDocument: (id: string) =>
    apiClient.delete(`/v1/groupware/approvals/${id}`),

  // ──────────── 결재선 템플릿 ────────────

  /** 결재선 템플릿 목록 */
  getLineTemplates: (params?: { docType?: string }) =>
    apiClient.get<ApprovalLineTemplate[]>('/v1/groupware/approval-lines/templates', { params }),

  /** 결재선 템플릿 저장 */
  saveLineTemplate: (data: Omit<ApprovalLineTemplate, 'id' | 'createdAt'> & { id?: string }) =>
    apiClient.post<ApprovalLineTemplate>('/v1/groupware/approval-lines/templates', data),

  /** 결재선 템플릿 삭제 */
  deleteLineTemplate: (id: string) =>
    apiClient.delete(`/v1/groupware/approval-lines/templates/${id}`),

  // ──────────── 전결규정 ────────────

  /** 전결규정 목록 조회 */
  getDelegationRules: (params?: { docType?: string }) =>
    apiClient.get<DelegationRule[]>('/v1/groupware/approval-lines/delegation-rules', { params }),

  /** 전결규정 저장 */
  saveDelegationRule: (data: Omit<DelegationRule, 'id'> & { id?: string }) =>
    apiClient.post<DelegationRule>('/v1/groupware/approval-lines/delegation-rules', data),

  /** 전결규정 삭제 */
  deleteDelegationRule: (id: string) =>
    apiClient.delete(`/v1/groupware/approval-lines/delegation-rules/${id}`),

  // ──────────── 알림 ────────────

  /** 알림 목록 */
  getNotifications: (params?: {
    category?: string;
    unreadOnly?: boolean;
    page?: number;
    size?: number;
  }) => apiClient.get<NotificationItem[]>('/v1/groupware/notifications', { params }),

  /** 알림 읽음 처리 (단건) */
  markNotificationRead: (id: string) =>
    apiClient.post(`/v1/groupware/notifications/${id}/read`),

  /** 알림 전체 읽음 처리 */
  markAllNotificationsRead: () =>
    apiClient.post('/v1/groupware/notifications/read-all'),

  /** 미읽음 알림 개수 */
  getUnreadCount: () =>
    apiClient.get<{ count: number }>('/v1/groupware/notifications/unread-count'),

  // ──────────── 휴가·연차 ────────────

  /** 휴가/연차 신청 현황 목록 */
  getLeaveRequests: (params?: {
    storeCode?: string;
    employeeName?: string;
    leaveType?: string;
    status?: string;
    startDate?: string;
    endDate?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<LeaveRequest[]>('/v1/groupware/leaves', { params }),

  /** 잔여 연차 조회 (사원 기준, 미지정 시 로그인 사용자) */
  getLeaveBalance: (params?: { employeeCode?: string; year?: string }) =>
    apiClient.get<LeaveBalance>('/v1/groupware/leaves/balance', { params }),

  // ──────────── 근태(출퇴근) ────────────

  /** 출퇴근 기록 목록 (월 단위) */
  getAttendance: (params?: {
    storeCode?: string;
    employeeName?: string;
    month?: string;
    status?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<AttendanceRecord[]>('/v1/groupware/attendance', { params }),

  // ──────────── 지출결의 ────────────

  /** 지출결의 현황 목록 */
  getExpenses: (params?: {
    storeCode?: string;
    employeeName?: string;
    expenseType?: string;
    status?: string;
    startDate?: string;
    endDate?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<ExpenseRequest[]>('/v1/groupware/expenses', { params }),

  // ──────────── 업무보고 ────────────

  /** 업무보고 목록 (일/주간) */
  getWorkReports: (params?: {
    storeCode?: string;
    employeeName?: string;
    reportType?: string;
    startDate?: string;
    endDate?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<WorkReport[]>('/v1/groupware/work-reports', { params }),

  /** 업무보고 작성/수정 */
  saveWorkReport: (data: Partial<WorkReport>) =>
    apiClient.post<WorkReport>('/v1/groupware/work-reports', data),

  // ──────────── 할일(To-Do) ────────────

  /** 할일 목록 */
  getTodos: (params?: { status?: string; keyword?: string }) =>
    apiClient.get<TodoItem[]>('/v1/groupware/todos', { params }),

  /** 할일 추가 */
  addTodo: (data: { title: string; dueDate?: string; priority?: string }) =>
    apiClient.post<TodoItem>('/v1/groupware/todos', data),

  /** 할일 수정 (완료 토글 포함) */
  updateTodo: (id: string, data: Partial<TodoItem>) =>
    apiClient.put<TodoItem>(`/v1/groupware/todos/${id}`, data),

  /** 할일 삭제 */
  deleteTodo: (id: string) =>
    apiClient.delete(`/v1/groupware/todos/${id}`),

  // ──────────── 회의실·자원 예약 ────────────

  /** 예약 가능 자원 목록 (회의실/차량/장비 등) */
  getResources: (params?: { resourceType?: string }) =>
    apiClient.get<Resource[]>('/v1/groupware/resources', { params }),

  /** 자원 예약 현황 목록 */
  getReservations: (params?: {
    resourceId?: string;
    resourceType?: string;
    date?: string;
    startDate?: string;
    endDate?: string;
  }) => apiClient.get<Reservation[]>('/v1/groupware/reservations', { params }),

  /** 자원 예약 등록 */
  addReservation: (data: {
    resourceId: string;
    date: string;
    startTime: string;
    endTime: string;
    purpose?: string;
  }) => apiClient.post<Reservation>('/v1/groupware/reservations', data),

  /** 자원 예약 취소 */
  cancelReservation: (id: string) =>
    apiClient.delete(`/v1/groupware/reservations/${id}`),

  // ──────────── 사내 설문 ────────────

  /** 설문 목록 */
  getSurveys: (params?: { status?: string; keyword?: string }) =>
    apiClient.get<Survey[]>('/v1/groupware/surveys', { params }),

  /** 설문 상세 (문항 포함) */
  getSurvey: (id: string) =>
    apiClient.get<Survey>(`/v1/groupware/surveys/${id}`),

  /** 설문 응답 제출 */
  submitSurveyResponse: (id: string, data: { answers: Record<string, string> }) =>
    apiClient.post(`/v1/groupware/surveys/${id}/responses`, data),
};

/* ===== 그룹웨어 확장 도메인 타입 =====
 * 백엔드 스키마 확정 전이라 식별자는 string으로 통일하고, 화면에서 안 쓰는 필드는 optional. */

export interface LeaveRequest {
  id: string;
  docNumber?: string;
  employeeCode?: string;
  employeeName?: string;
  orgName?: string;
  leaveType?: string;
  startDate?: string;
  endDate?: string;
  days?: number;
  reason?: string;
  status?: string;
  createdAt?: string;
}

export interface LeaveBalance {
  year?: string;
  totalDays?: number;
  usedDays?: number;
  remainingDays?: number;
  pendingDays?: number;
}

export interface AttendanceRecord {
  id: string;
  workDate?: string;
  employeeCode?: string;
  employeeName?: string;
  orgName?: string;
  checkIn?: string;
  checkOut?: string;
  workHours?: number;
  status?: string;
  remarks?: string;
}

export interface ExpenseRequest {
  id: string;
  docNumber?: string;
  employeeCode?: string;
  employeeName?: string;
  orgName?: string;
  expenseType?: string;
  amount?: number;
  useDate?: string;
  title?: string;
  status?: string;
  createdAt?: string;
}

export interface WorkReport {
  id: string;
  reportType?: string;
  employeeCode?: string;
  employeeName?: string;
  orgName?: string;
  reportDate?: string;
  title?: string;
  content?: string;
  plan?: string;
  createdAt?: string;
}

export interface TodoItem {
  id: string;
  title: string;
  dueDate?: string;
  priority?: string;
  completed?: boolean;
  createdAt?: string;
}

export interface Resource {
  id: string;
  name: string;
  resourceType?: string;
  location?: string;
  capacity?: number;
  useYn?: string;
}

export interface Reservation {
  id: string;
  resourceId?: string;
  resourceName?: string;
  resourceType?: string;
  date?: string;
  startTime?: string;
  endTime?: string;
  purpose?: string;
  reserverName?: string;
  status?: string;
}

export interface SurveyQuestion {
  id: string;
  question: string;
  type?: 'single' | 'multiple' | 'text' | 'scale';
  options?: string[];
  required?: boolean;
}

export interface Survey {
  id: string;
  title: string;
  description?: string;
  startDate?: string;
  endDate?: string;
  status?: string;
  responded?: boolean;
  responseCount?: number;
  questions?: SurveyQuestion[];
}
