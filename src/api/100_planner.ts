import apiClient from './client';
import type {
  PageResponse,
  PlannerNoticeListItem,
  PlannerNoticeDetail,
  PlannerNoticeWriteRequest,
  PlannerNoticeFileDownload,
  PlannerInquiryListItem,
  PlannerInquiryDetail,
  PlannerInquiryWriteRequest,
  PlannerInquiryReplyWriteRequest,
} from '../types';

/** metadata(JSON) + files(File[])를 multipart FormData로 묶음. */
function buildNoticeFormData(metadata: PlannerNoticeWriteRequest, newFiles: File[]): FormData {
  const fd = new FormData();
  fd.append('metadata', new Blob([JSON.stringify(metadata)], { type: 'application/json' }));
  for (const f of newFiles) {
    fd.append('files', f);
  }
  return fd;
}

/** 문의 multipart 빌더. images part 이름은 백엔드와 동일. */
function buildInquiryFormData(metadata: PlannerInquiryWriteRequest, newImages: File[]): FormData {
  const fd = new FormData();
  fd.append('metadata', new Blob([JSON.stringify(metadata)], { type: 'application/json' }));
  for (const f of newImages) {
    fd.append('images', f);
  }
  return fd;
}

/* FC(설계사) 전용 API.
 * 백엔드 module-100-fc 와 연동. 모든 엔드포인트는 /v1/fc/* 하위.
 * 인증: client.ts의 요청 인터셉터가 Authorization 헤더 자동 부착.
 * 응답: client.ts 인터셉터가 { result, message, content } 래퍼를 자동 언래핑.
 */
export const plannerApi = {
  // ── 공지사항 (R 전용, Phase 1) ──
  notice: {
    /** 공지 목록 (페이지네이션). category='전체'는 미적용 처리. */
    getList: (params?: {
      category?: string;
      searchField?: string;
      keyword?: string;
      page?: number;
      size?: number;
    }) => apiClient.get<PageResponse<PlannerNoticeListItem>>('/v1/fc/notices', { params }),

    /** 공지 상세 + 조회수 +1 (서버에서 자동). 이전/다음글 정보 포함. */
    getDetail: (id: number) =>
      apiClient.get<PlannerNoticeDetail>(`/v1/fc/notices/${id}`),

    /** 공지 작성 (fc-admin 전용). multipart: metadata JSON + files. 응답: { id } */
    create: (metadata: PlannerNoticeWriteRequest, newFiles: File[]) =>
      apiClient.post<{ id: number }>('/v1/fc/notices', buildNoticeFormData(metadata, newFiles)),

    /** 공지 수정 (fc-admin 전용). existingFileIds에 없는 기존 첨부는 백엔드에서 삭제. */
    update: (id: number, metadata: PlannerNoticeWriteRequest, newFiles: File[]) =>
      apiClient.put<null>(`/v1/fc/notices/${id}`, buildNoticeFormData(metadata, newFiles)),

    /** 공지 소프트 삭제 (fc-admin 전용). 첨부도 S3에서 정리됨. */
    remove: (id: number) =>
      apiClient.delete<null>(`/v1/fc/notices/${id}`),

    /** 개별 첨부 다운로드 URL 발급. 응답의 url로 GET하면 다운로드됨. */
    fileDownload: (noticeId: number, fileId: number) =>
      apiClient.get<PlannerNoticeFileDownload>(`/v1/fc/notices/${noticeId}/files/${fileId}/download`),

    /** 전체 첨부 zip 다운로드. responseType: 'blob' 필수. */
    fileDownloadAll: (noticeId: number) =>
      apiClient.get(`/v1/fc/notices/${noticeId}/files/download-all`, { responseType: 'blob' }),
  },

  // ── 1:1 문의 ──
  inquiry: {
    /** 문의 목록 (페이지네이션). admin은 전체 / 일반 FC는 공개+본인 비밀글만. */
    getList: (params?: {
      category?: string;
      searchField?: string;
      keyword?: string;
      page?: number;
      size?: number;
    }) => apiClient.get<PageResponse<PlannerInquiryListItem>>('/v1/fc/inquiries', { params }),

    /** 상세 + 조회수 +1. 비밀글에 권한 없으면 403. */
    getDetail: (id: number) =>
      apiClient.get<PlannerInquiryDetail>(`/v1/fc/inquiries/${id}`),

    /** 문의 작성 (모든 FC). multipart: metadata + images. */
    create: (metadata: PlannerInquiryWriteRequest, newImages: File[]) =>
      apiClient.post<{ id: number }>('/v1/fc/inquiries', buildInquiryFormData(metadata, newImages)),

    /** 문의 수정 (본인 글만). existingImageIds로 기존 이미지 유지 처리. */
    update: (id: number, metadata: PlannerInquiryWriteRequest, newImages: File[]) =>
      apiClient.put<null>(`/v1/fc/inquiries/${id}`, buildInquiryFormData(metadata, newImages)),

    /** 문의 소프트 삭제 (본인 글만). */
    remove: (id: number) =>
      apiClient.delete<null>(`/v1/fc/inquiries/${id}`),

    /** 답변 작성 (admin 전용). 이미 답변 있으면 409. */
    createReply: (id: number, body: PlannerInquiryReplyWriteRequest) =>
      apiClient.post<null>(`/v1/fc/inquiries/${id}/reply`, body),

    /** 답변 수정 (admin 전용). */
    updateReply: (id: number, body: PlannerInquiryReplyWriteRequest) =>
      apiClient.put<null>(`/v1/fc/inquiries/${id}/reply`, body),

    /** 답변 삭제 (admin 전용). */
    deleteReply: (id: number) =>
      apiClient.delete<null>(`/v1/fc/inquiries/${id}/reply`),

    /** 개별 첨부 다운로드 URL 발급. */
    fileDownload: (inquiryId: number, fileId: number) =>
      apiClient.get<PlannerNoticeFileDownload>(`/v1/fc/inquiries/${inquiryId}/files/${fileId}/download`),

    /** 전체 첨부 zip 다운로드. */
    fileDownloadAll: (inquiryId: number) =>
      apiClient.get(`/v1/fc/inquiries/${inquiryId}/files/download-all`, { responseType: 'blob' }),
  },
};
