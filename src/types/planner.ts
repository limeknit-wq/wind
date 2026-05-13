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
