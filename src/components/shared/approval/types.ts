/**
 * 전자결재 공용 도메인 타입.
 *
 * - 의존성이 없는 leaf 모듈이라 api 모듈(11_groupware.ts)·공용 컴포넌트·페이지 어디서든
 *   순환참조 없이 가져다 쓸 수 있다.
 * - 백엔드 응답 스키마가 확정되기 전이므로 모든 식별자는 string으로 통일한다.
 */

/** 결재 단계(개별 결재자) 진행 상태 */
export type ApprovalStepStatus =
  | 'pending'   // 대기 (앞 단계 미완료)
  | 'current'   // 현재 내 차례
  | 'approved'  // 승인
  | 'rejected'  // 반려
  | 'returned'; // 보완요청

/** 문서 전체 진행 상태 */
export type ApprovalDocStatus =
  | 'draft'     // 임시저장
  | 'pending'   // 대기 (상신 직후, 첫 결재 전)
  | 'progress'  // 진행중
  | 'approved'  // 최종 승인(완료)
  | 'rejected'  // 반려
  | 'returned'; // 보완

/** 결재 액션 */
export type ApprovalActionType = 'approve' | 'reject' | 'return';

/** 결재선의 한 단계 = 결재자 1명 */
export interface ApprovalLineStep {
  /** 프론트 로컬 식별자(드래그/삭제용). 서버 저장 후엔 서버 id로 대체될 수 있음 */
  id: string;
  /** 결재 순서 (1부터). 미지정 시 배열 index 사용 */
  order?: number;
  employeeCode: string;
  employeeName: string;
  rankName?: string;
  orgName?: string;
  /** 결재 방식: 결재 / 합의(협조) / 참조 */
  kind?: 'approval' | 'agreement' | 'reference';
  status?: ApprovalStepStatus;
  /** 결재 의견 */
  comment?: string;
  /** 처리 일시 (서버 응답) */
  processedAt?: string;
}

/** 첨부파일 */
export interface ApprovalAttachment {
  id: string;
  fileName: string;
  fileSize?: number;
  url?: string;
}

/** 결재 문서 */
export interface ApprovalDocument {
  id: string;
  /** 문서번호 (서버 채번) */
  docNumber?: string;
  title: string;
  /** 문서종류 코드/명 */
  docType: string;
  content?: string;
  drafterCode?: string;
  drafterName?: string;
  drafterOrgName?: string;
  status: ApprovalDocStatus;
  /** 현재 진행 단계 index (0-base). 결재선의 어느 step이 current인지 */
  currentStep?: number;
  /** 결재선 */
  line: ApprovalLineStep[];
  attachments?: ApprovalAttachment[];
  createdAt?: string;
  updatedAt?: string;
}

/** 기안 작성/임시저장 입력 페이로드 */
export interface ApprovalDraftInput {
  id?: string;
  title: string;
  docType: string;
  content?: string;
  line: ApprovalLineStep[];
  attachments?: ApprovalAttachment[];
  /** 'draft' = 임시저장, 'submit' = 상신 */
  action: 'draft' | 'submit';
}

/** 결재선 템플릿 */
export interface ApprovalLineTemplate {
  id: string;
  name: string;
  docType?: string;
  line: ApprovalLineStep[];
  createdAt?: string;
}

/** 전결규정 (특정 문서종류/금액구간을 특정 직급이 전결) */
export interface DelegationRule {
  id: string;
  docType: string;
  /** 전결권자 직급 */
  delegateRank: string;
  /** 적용 조건 설명 (예: 100만원 이하) */
  condition?: string;
  description?: string;
  useYn?: 'Y' | 'N';
}

/** 결재함 구분 */
export type ApprovalBoxType =
  | 'sent'       // 상신함 (내가 기안)
  | 'received'   // 수신함 (내가 결재할/한 문서)
  | 'progress'   // 진행중
  | 'completed'; // 완료함

/* ===== 알림 ===== */

export type NotificationCategory = 'approval' | 'notice' | 'system' | 'mention';

export interface NotificationItem {
  id: string;
  category: NotificationCategory;
  title: string;
  message?: string;
  /** 클릭 시 이동 경로 (예: '/groupware/approval/box') */
  link?: string;
  read: boolean;
  createdAt: string;
}
