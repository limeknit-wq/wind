/* FC(설계사/플래너) 모듈 타입 정의.
 * 백엔드 module-100-fc의 응답 DTO와 1:1 매핑.
 */

// ── 공지사항 ──

export type PlannerNoticeBadge = 'urgent' | 'system' | null;

export interface PlannerNoticeListItem {
  id: number;
  badge: PlannerNoticeBadge;
  category: string;          // '공지사항' / '보도자료' / '영업자료' / '이벤트'
  title: string;
  author: string;            // 부서명 (백엔드 작성자부서)
  date: string;              // YYYY-MM-DD
  views: number;
  hasFile: boolean;
  isNew: boolean;
}

export interface PlannerNoticeNav {
  id: number;
  title: string;
}

export interface PlannerNoticeFile {
  id: number;
  name: string;
  size: number | null;
}

/**
 * 공지 작성/수정 요청 metadata 부분 (FormData의 'metadata' part로 JSON 직렬화).
 * 실제 파일은 FormData의 'files' part로 별도 전송.
 */
export interface PlannerNoticeWriteRequest {
  category: string;                 // '공지사항' / '보도자료' / '영업자료' / '이벤트'
  importance?: string | null;       // '중요' / null
  title: string;
  content: string;                  // HTML
  existingFileIds?: number[];       // 수정 시 유지할 기존 첨부 ID. create 시 무시
}

/** 개별 첨부 다운로드 응답 (사전서명 URL). */
export interface PlannerNoticeFileDownload {
  fileId: number;
  fileName: string;
  fileSize: number | null;
  url: string;
}

// ── 1:1 문의 ──

export type PlannerInquiryStatus = '답변대기' | '답변완료';

export interface PlannerInquiryListItem {
  id: number;
  category: string;       // '서비스' / '계정 관리' / 'DB' / '주문/결제' / '기타'
  title: string;
  author: string;         // 작성자 사원코드 (관리자는 평문, 일반 FC는 본인 글만 보므로 본인)
  date: string;           // YYYY-MM-DD
  status: PlannerInquiryStatus;
  isMine: boolean;        // 본인 글 (수정/삭제 버튼 노출 분기)
  replyCount: number;     // 0 or 1
}

export interface PlannerInquiryReply {
  id: number;
  content: string;
  replier: string;
  date: string;
}

export interface PlannerInquiryImage {
  id: number;
  name: string;
  size: number | null;
  url: string | null;          // inline 표시용 presigned URL
}

export interface PlannerInquiryNav {
  id: number;
  title: string;
}

export interface PlannerInquiryDetail {
  id: number;
  category: string;
  title: string;
  content: string;
  author: string;
  date: string;
  views: number;
  isMine: boolean;
  images: PlannerInquiryImage[];
  reply: PlannerInquiryReply | null;
  prev: PlannerInquiryNav | null;  // admin은 전체, 일반 FC는 본인 글 범위
  next: PlannerInquiryNav | null;
}

/** 작성/수정 metadata. 이미지 파일은 multipart의 'images' part로 별도 전송. */
export interface PlannerInquiryWriteRequest {
  category: string;
  title: string;
  content: string;
  existingImageIds?: number[];  // 수정 시 유지할 기존 이미지 ID
}

export interface PlannerInquiryReplyWriteRequest {
  content: string;
}

export interface PlannerNoticeDetail {
  id: number;
  badge: PlannerNoticeBadge;
  badgeLabel: string | null;  // '중요' / '점검' / null
  category: string;
  title: string;
  content: string;
  author: string;
  department: string;
  date: string;
  views: number;
  files: PlannerNoticeFile[];
  prev: PlannerNoticeNav | null;
  next: PlannerNoticeNav | null;
}

// ── 결제 (토스페이먼츠 위젯 v2 + Core API v1) ──

export type PlannerPaymentPurpose = 'POINT_CHARGE' | 'PURCHASE';
export type PlannerPaymentMethod =
  | 'CARD' | 'VIRTUAL_ACCOUNT' | 'TRANSFER' | 'EASY_PAY' | 'MOBILE_PHONE' | 'GIFT_CERTIFICATE' | 'FOREIGN_EASY_PAY' | 'UNKNOWN';
export type PlannerPaymentStatus =
  | 'READY' | 'IN_PROGRESS' | 'WAITING_FOR_DEPOSIT' | 'DONE'
  | 'CANCELED' | 'PARTIAL_CANCELED' | 'ABORTED' | 'EXPIRED' | 'FAILED';

export interface PlannerPaymentPrepareRequest {
  purpose: PlannerPaymentPurpose;
  amount: number;        // 원 단위 정수, 최소 100원
  orderName: string;     // ≤100자
}

export interface PlannerPaymentPrepareResponse {
  orderId: string;
  customerKey: string;
  amount: number;
  orderName: string;
}

export interface PlannerPaymentConfirmRequest {
  paymentKey: string;
  orderId: string;
  amount: number;
}

export interface PlannerPaymentVirtualAccount {
  bankCode: string | null;
  accountNumber: string | null;
  depositorName: string | null;
  dueDate: string | null;       // yyyy-MM-dd HH:mm:ss
}

export interface PlannerPaymentDetail {
  id: number;
  orderId: string;
  paymentKey: string | null;
  purpose: PlannerPaymentPurpose | null;
  method: PlannerPaymentMethod | null;
  orderName: string;
  requestedAmount: number;
  approvedAmount: number | null;
  balanceAmount: number | null;
  status: PlannerPaymentStatus;
  requestedAt: string;
  approvedAt: string | null;
  failureCode: string | null;
  failureMessage: string | null;
  virtualAccount: PlannerPaymentVirtualAccount | null;
}

export interface PlannerPaymentListItem {
  id: number;
  orderId: string;
  purpose: PlannerPaymentPurpose | null;
  method: PlannerPaymentMethod | null;
  orderName: string;
  requestedAmount: number;
  approvedAmount: number | null;
  status: PlannerPaymentStatus;
  requestedAt: string;
  approvedAt: string | null;
}

export interface PlannerPaymentCancelRequest {
  cancelReason: string;
  cancelAmount?: number;
  refundReceiveAccount?: {
    bank: string;
    accountNumber: string;
    holderName: string;
  };
}

// ── 포인트 ──

export interface PlannerPointBalance {
  employeeCode: string;
  balance: number;
}

export type PlannerPointLedgerType = 'CHARGE' | 'USE' | 'REFUND' | 'EXPIRE' | 'ADJUST';

export interface PlannerPointLedgerItem {
  id: number;
  type: PlannerPointLedgerType;
  amount: number;
  balanceAfter: number;
  paymentId: number | null;
  memo: string | null;
  registeredAt: string;
}

// ── 뉴스 (root-common-back proxy) ──

export interface PlannerNewsListItem {
  id: number;
  title: string;
  source: string | null;
  keyword: string;
  externalUrl: string | null;
  thumbnailUrl: string | null;
  publishedAt: string | null;
  registeredAt: string;
}

/** GET /v1/fc/me — 본인 프로필 (1차). 사원마스터$$ + SY_HRCODE 매핑. */
export interface PlannerProfile {
  employeeCode: string;
  name: string;
  email: string;
  phone: string;
  birthDate: string;       // YYYYMMDD 또는 빈문자
  position: string;        // 직책명 (없으면 "-")
  joinDate: string;        // YYYYMMDD
  employeeType: string;    // "영업사원"/"내근"/"-"
  employmentType: string;  // "위촉"/"재직"/.../"-"
  zipcode: string;
  address: string;
}

/** PUT /v1/fc/me/profile — 본인 프로필 수정 (1차 범위). */
export interface PlannerProfileUpdateRequest {
  name: string;
  email: string;
  phone: string;
  birthDate?: string;      // 비워서 지우기 허용
}
