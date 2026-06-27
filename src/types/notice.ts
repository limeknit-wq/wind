/**
 * 채권·통지 자동화센터 도메인 타입.
 *
 * - 승인(전자결재) 워크플로 자체는 components/shared/approval 의 결재엔진을 재사용한다.
 *   이 모듈의 타입은 "통지 고유 데이터"(내용증명 본문·수신/발신·청구금액·발송/후속관리)만 다룬다.
 * - 백엔드 스키마 확정 전이므로 식별자는 모두 string 으로 통일한다.
 */

/** 통지 템플릿 종류 (10종) */
export type NoticeTemplateType =
  | 'clawback'      // 환수금
  | 'settlement'    // 정착지원금
  | 'loan'          // 대여금
  | 'goodsReturn'   // 물품반환
  | 'guarantee'     // 보증보험
  | 'customerInfo'  // 고객정보
  | 'termination'   // 해촉
  | 'receivable'    // 미수금
  | 'contractDoc'   // 계약자료
  | 'systemId';     // 전산ID

/** 통지 템플릿 */
export interface NoticeTemplate {
  id: string;
  type: NoticeTemplateType;
  /** 템플릿명 (예: 환수금 청구 내용증명) */
  name: string;
  /** 공문 제목/건명 */
  title: string;
  /** 본문 (치환 토큰 {수신인}/{청구금액} 등 포함 가능) */
  body: string;
  /** 별첨 서식명 */
  attachmentFormName?: string;
  useYn?: 'Y' | 'N';
  updatedAt?: string;
}

/** 수신인 / 발신인 */
export interface NoticeParty {
  name: string;
  orgName?: string;
  zipCode?: string;
  address?: string;
  phone?: string;
}

/** 통지 문서 진행 상태 */
export type NoticeDocStatus =
  | 'draft'      // 작성중(임시저장)
  | 'pending'    // 승인대기(상신 직후)
  | 'progress'   // 결재진행
  | 'approved'   // 승인완료
  | 'rejected'   // 반려
  | 'sent';      // 발송완료

/** 첨부파일(엑셀 별첨 등) */
export interface NoticeAttachment {
  id: string;
  fileName: string;
  fileSize?: number;
  url?: string;
}

/** 통지 문서 */
export interface NoticeDocument {
  id: string;
  docNumber?: string;
  templateType: NoticeTemplateType;
  templateName?: string;
  title: string;
  receiver: NoticeParty;
  sender: NoticeParty;
  /** 청구금액(원) */
  claimAmount?: number;
  body: string;
  attachments?: NoticeAttachment[];
  status: NoticeDocStatus;
  /** 연계된 전자결재 문서 id (승인요청 전송 시 채번) */
  approvalDocId?: string;
  drafterName?: string;
  createdAt?: string;
  updatedAt?: string;
}

/** 작성/임시저장 입력 페이로드 */
export interface NoticeDraftInput {
  id?: string;
  templateType: NoticeTemplateType;
  title: string;
  receiver: NoticeParty;
  sender: NoticeParty;
  claimAmount?: number;
  body: string;
  attachments?: NoticeAttachment[];
  /** 'draft' = 임시저장, 'submit' = 승인요청 전송 */
  status?: NoticeDocStatus;
}

/* ===== 발송관리 ===== */

/** 발송 방식 */
export type SendMethod =
  | 'cert'    // 내용증명 등기
  | 'normal'  // 일반 등기
  | 'email';  // 전자송달

/** 발송 상태 */
export type SendStatusCode =
  | 'ready'      // 발송준비
  | 'sent'       // 발송완료
  | 'delivered'  // 수취완료
  | 'returned'   // 반송
  | 'fulfilled'; // 이행완료

/** 발송 이력 한 줄 */
export interface NoticeSendHistory {
  id: string;
  at: string;
  action: string;
  memo?: string;
}

/** 발송 레코드 */
export interface NoticeSend {
  id: string;
  docId: string;
  docNumber?: string;
  title: string;
  receiverName: string;
  templateType?: NoticeTemplateType;
  sendMethod?: SendMethod;
  sendStatus: SendStatusCode;
  /** 등기번호 */
  registeredNumber?: string;
  sentDate?: string;
  /** 수취일 */
  deliveredDate?: string;
  /** 이행여부 */
  fulfilledYn?: 'Y' | 'N';
  /** 발송비용(원) */
  cost?: number;
  /** 결제카드명 */
  cardName?: string;
  /** 카드 승인번호 */
  cardApprovalNo?: string;
  history?: NoticeSendHistory[];
}

/** 발송 상태 수정 입력 */
export interface SendStatusUpdate {
  sendStatus?: SendStatusCode;
  sendMethod?: SendMethod;
  registeredNumber?: string;
  deliveredDate?: string;
  fulfilledYn?: 'Y' | 'N';
  cost?: number;
  cardName?: string;
  cardApprovalNo?: string;
  memo?: string;
}

/* ===== 공문 디자인 ===== */

/** 강조색 토큰 (CSS 변수 매핑 — 하드코딩 색상 미사용) */
export type DesignAccent = 'default' | 'danger' | 'info' | 'success' | 'warning';

export interface DocDesign {
  /** 레터헤드 회사/기관명 */
  letterheadText?: string;
  letterheadImageUrl?: string;
  /** 직인 이미지 사용 여부 */
  useSeal?: boolean;
  sealImageUrl?: string;
  /** 바닥글 */
  footerText?: string;
  /** 강조색 토큰 */
  accent?: DesignAccent;
  /** 서식(글꼴 계열) */
  fontFamily?: string;
}

/* ===== 후속관리 ===== */

/** 후속관리 유형 */
export type FollowupType =
  | 'returned'        // 반송
  | 'unfulfilled'     // 미이행
  | 'guaranteeClaim'  // 보증청구
  | 'legal';          // 법적조치

export interface NoticeFollowup {
  id: string;
  docId: string;
  docNumber?: string;
  title: string;
  receiverName: string;
  type: FollowupType;
  /** D-day (음수 = 기한 경과) */
  dDay?: number;
  /** 이행기한 */
  dueDate?: string;
  amount?: number;
  /** 진행 상태 설명 */
  status?: string;
  /** 다음 조치 */
  nextAction?: string;
  memo?: string;
}

/** 후속관리 통계 */
export interface FollowupStats {
  returned: number;
  unfulfilled: number;
  guaranteeClaim: number;
  legal: number;
  total: number;
}
