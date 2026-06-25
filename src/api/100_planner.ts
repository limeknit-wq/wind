import apiClient from './client';
import type { SajuResult } from '../types/insurance_report';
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
  PlannerPaymentPrepareRequest,
  PlannerPaymentPrepareResponse,
  PlannerCartAddRequest,
  PlannerCartLineItem,
  PlannerCartUpdateRequest,
  PlannerEducationLessonProgress,
  PlannerEducationMyPurchase,
  PlannerEducationProductDetail,
  PlannerEducationProductListItem,
  PlannerEducationType,
  PlannerPaymentCartPrepareRequest,
  PlannerPaymentCartPointOnlyRequest,
  PlannerPaymentConfirmRequest,
  PlannerPaymentPointOnlyRequest,
  PlannerPaymentCancelRequest,
  PlannerPaymentDetail,
  PlannerPaymentListItem,
  PlannerPaymentPurpose,
  PlannerPaymentStatus,
  PlannerPointBalance,
  PlannerPointLedgerItem,
  PlannerPointLedgerType,
  PlannerNewsListItem,
  PlannerProfile,
  PlannerProfileUpdateRequest,
  PlannerCustomerListItem,
  PlannerCustomerDetail,
  PlannerCustomerWriteRequest,
  PlannerCustomerStatusRequest,
  PlannerCustomerProgressStatus,
  PlannerCustomerContactItem,
  PlannerCustomerContactWriteRequest,
  PlannerCustomerExcelUploadResult,
  PlannerCustomerAiRecommendation,
  PlannerCustomerStatusCounts,
  PlannerCustomerVoiceItem,
  PlannerScheduleItem,
  PlannerScheduleWriteRequest,
  PlannerMonthlyGoalDetail,
  PlannerMonthlyGoalWriteRequest,
  PlannerFortuneDetail,
  PlannerMatchDetail,
  PlannerWeatherDetail,
  PlannerInsurerNumberListItem,
  PlannerInsurerNumberWriteRequest,
  KniaCleanAgentInfo,
  PlannerFaxClaimItem,
  PlannerSenderNumberItem,
  PlannerReportArchiveItem,
  PlannerSurveySendRequest,
  PlannerSurveySendResponse,
  PlannerSurveyListItem,
  PlannerSurveyDetail,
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

/** 접촉이력 multipart 빌더. file part는 단일 첨부 (선택). */
function buildContactFormData(metadata: PlannerCustomerContactWriteRequest, file: File | null): FormData {
  const fd = new FormData();
  fd.append('metadata', new Blob([JSON.stringify(metadata)], { type: 'application/json' }));
  if (file) fd.append('file', file);
  return fd;
}

/* FC(설계사) 전용 API.
 * 백엔드 module-100-fc 와 연동. 모든 엔드포인트는 /v1/fc/* 하위.
 * 인증: client.ts의 요청 인터셉터가 Authorization 헤더 자동 부착.
 * 응답: client.ts 인터셉터가 { result, message, content } 래퍼를 자동 언래핑.
 */
/** 편의 기능 단독 사주풀이 입력 (건강 컨텍스트는 비움) */
export interface SajuPublicContext {
  customer: {
    name?: string;
    gender?: string;          // "남" | "여"
    birthDate?: string;       // YYYYMMDD
    calendarType?: string;    // "양력" | "음력"
    birthHour?: number | null;
    birthMinute?: number | null;
  };
  metrics: string[];
  smokingDesc: string;
  ownDiseases: string[];
  familyHistory: string[];
  topDiseases: string[];
  topCancers: string[];
  topGaps: string[];
  bioAgeDesc: string;
}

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

  // ── 결제 (토스페이먼츠 위젯 v2) ──
  payment: {
    /** 결제 준비 — orderId 생성 + 금액 서버 보관 (변조 방지). */
    prepare: (body: PlannerPaymentPrepareRequest) =>
      apiClient.post<PlannerPaymentPrepareResponse>('/v1/fc/payments/prepare', body),

    /** 카트 결제 준비 — 본인 카트 라인 묶음 결제. 부족 라인 시 409 + message JSON. */
    prepareCart: (body: PlannerPaymentCartPrepareRequest) =>
      apiClient.post<PlannerPaymentPrepareResponse>('/v1/fc/payments/prepare-cart', body),

    /** 결제 승인 — successUrl 도달 후 호출. paymentKey/orderId/amount 그대로 전달. */
    confirm: (body: PlannerPaymentConfirmRequest) =>
      apiClient.post<PlannerPaymentDetail>('/v1/fc/payments/confirm', body),

    /**
     * 100% 포인트 결제 — 토스 우회. 잔액 ≥ totalPoints 일 때만.
     * 응답: 결제 단건 상세 (즉시 DONE 상태).
     */
    payPointOnly: (body: PlannerPaymentPointOnlyRequest) =>
      apiClient.post<PlannerPaymentDetail>('/v1/fc/payments/point-only', body),

    /**
     * 카트 100% 포인트 결제 — 토스 우회. 카트 라인 묶음 + 잔액 ≥ totalPoints.
     * 부족 라인 시 409 + body JSON (prepareCart 와 동일 포맷).
     */
    payCartPointOnly: (body: PlannerPaymentCartPointOnlyRequest) =>
      apiClient.post<PlannerPaymentDetail>('/v1/fc/payments/cart-point-only', body),

    /** 결제 실패 콜백 기록 — failUrl 도달 후 호출. */
    recordFail: (orderId: string, code?: string, message?: string) =>
      apiClient.post<null>('/v1/fc/payments/fail', null, {
        params: { orderId, ...(code ? { code } : {}), ...(message ? { message } : {}) },
      }),

    /**
     * 결제 흔적 삭제 — 사용자가 토스 결제창을 결제 전에 닫은 케이스(READY + paymentKey NULL).
     * 토스에 기록 없는 사전 취소이므로 DB에서 영구 삭제. 멱등.
     */
    abandon: (orderId: string) =>
      apiClient.delete<null>(`/v1/fc/payments/${orderId}/abandon`, { skipLoading: true } as any),

    /** 결제 취소 (전체/부분). 가상계좌는 refundReceiveAccount 필수. */
    cancel: (orderId: string, body: PlannerPaymentCancelRequest) =>
      apiClient.post<PlannerPaymentDetail>(`/v1/fc/payments/${orderId}/cancel`, body),

    /** 결제 단건 조회. */
    getDetail: (orderId: string) =>
      apiClient.get<PlannerPaymentDetail>(`/v1/fc/payments/${orderId}`),

    /** 결제 이력 (페이지네이션). */
    getList: (params?: {
      purpose?: PlannerPaymentPurpose;
      status?: PlannerPaymentStatus;
      page?: number;
      size?: number;
    }) => apiClient.get<PageResponse<PlannerPaymentListItem>>('/v1/fc/payments', { params }),
  },

  // ── 교육 (root-common-back 카탈로그 + megalife FC_교육구매/진도) ──
  education: {
    /** 교육 유형 코드 리스트 (드롭다운). */
    listTypes: () => apiClient.get<PlannerEducationType[]>('/v1/fc/education/types'),

    /** 카탈로그 페이지네이션. typeCode/tag/keyword 옵션. */
    list: (params?: { typeCode?: string; tag?: string; keyword?: string; page?: number; size?: number }) =>
      apiClient.get<PageResponse<PlannerEducationProductListItem>>('/v1/fc/education', { params }),

    /** 단건 상세 + 강 리스트. */
    get: (id: number) => apiClient.get<PlannerEducationProductDetail>(`/v1/fc/education/${id}`),

    /** 내 구매 목록 (강의실). */
    myPurchases: () => apiClient.get<PlannerEducationMyPurchase[]>('/v1/fc/education/my-purchases'),

    /** 강별 진도 (Player). */
    purchaseLessons: (purchaseId: number) =>
      apiClient.get<PlannerEducationLessonProgress[]>(`/v1/fc/education/purchases/${purchaseId}/lessons`),

    /**
     * 진도 update.
     * - completed=true/false 명시적 완료 토글
     * - positionSeconds + durationSeconds: Player tick (maxReached 누적 + 90% 자동완료)
     * 둘 다 보내도 되고 한 쪽만 보내도 됨.
     */
    updateProgress: (purchaseId: number, lessonId: number, body: {
      completed?: boolean;
      positionSeconds?: number;
      durationSeconds?: number;
    }) =>
      apiClient.patch<null>(`/v1/fc/education/purchases/${purchaseId}/lessons/${lessonId}`, body),
  },

  // ── 장바구니 ──
  cart: {
    /** 본인 카트 라인 전체 (라인별 잔여 카운트 동봉). */
    list: () => apiClient.get<PlannerCartLineItem[]>('/v1/fc/cart'),

    /** 라인 추가 — UNIQUE(담당자, 상품유형, 상품키, 지역그룹) 충돌 시 자동 수량 합산. */
    add: (body: PlannerCartAddRequest) =>
      apiClient.post<PlannerCartLineItem>('/v1/fc/cart', body),

    /** 라인 수량 변경. */
    updateQuantity: (id: number, body: PlannerCartUpdateRequest) =>
      apiClient.patch<PlannerCartLineItem>(`/v1/fc/cart/${id}`, body),

    /** 라인 단건 삭제 (멱등). */
    remove: (id: number) => apiClient.delete<null>(`/v1/fc/cart/${id}`),

    /** 라인 다중 삭제. */
    removeMultiple: (ids: number[]) =>
      apiClient.delete<{ deleted: number }>('/v1/fc/cart', { params: { ids: ids.join(',') } }),
  },

  // ── DB 스토어 (root-common-back 풀 프록시) ──
  dbstore: {
    /**
     * 잔여 카운트 — 결제 진입/지역 변경 시 호출.
     * productSlug: charge/megacare/daiku/refund/fingerprint
     * regionGroup: ALL/SUDOGWON/CHUNGCHEONG/YEONGNAM/HONAM/GANGWON_JEJU
     */
    stockCount: (params: { productSlug: string; regionGroup?: string }) =>
      apiClient.get<{ count: number }>('/v1/fc/dbstore/stock-count', { params, skipLoading: true } as any),
  },

  // ── 포인트 ──
  points: {
    /** 현재 잔액. */
    getBalance: () => apiClient.get<PlannerPointBalance>('/v1/fc/points/balance'),

    /** 거래 이력 (페이지네이션, 최신순). type 옵션: CHARGE/USE/REFUND/EXPIRE/ADJUST. */
    getLedger: (params?: { type?: PlannerPointLedgerType; page?: number; size?: number }) =>
      apiClient.get<PageResponse<PlannerPointLedgerItem>>('/v1/fc/points/ledger', { params }),
  },

  // ── 뉴스 (root-common-back proxy via /api/v1/news) ──
  news: {
    /** 뉴스 리스트 (페이지네이션). 키워드 필터 옵션. */
    getList: (params?: { keyword?: string; page?: number; size?: number }) =>
      apiClient.get<PageResponse<PlannerNewsListItem>>('/v1/news', { params }),
  },

  // ── 본인 프로필 (환경설정 > 프로필 관리) ──
  profile: {
    /** 본인 프로필 조회 (사원마스터$$). */
    get: () => apiClient.get<PlannerProfile>('/v1/fc/me'),

    /** 본인 프로필 수정 — 이름/이메일/휴대폰/생년월일. 응답에 업데이트된 프로필 동봉. */
    update: (body: PlannerProfileUpdateRequest) =>
      apiClient.put<PlannerProfile>('/v1/fc/me/profile', body),
  },

  // ── 고객 관리 (Phase 1 + 2) ──
  customer: {
    /** 본인 담당 고객 목록 (페이지네이션 + statusCounts 포함). */
    getList: (params?: {
      progressStatus?: PlannerCustomerProgressStatus | '전체';
      dbTypeCode?: string;
      keyword?: string;
      tag?: string;
      /** 다중 태그 OR — CSV 또는 배열. 예: ["가망","VIP"] → "가망,VIP" */
      tags?: string | string[];
      /** 등록일 범위 yyyy-MM-dd (해당일 포함). */
      registeredFrom?: string;
      registeredTo?: string;
      sort?: '등록일순' | '이름순' | '최근 접촉일순';
      favoriteOnly?: boolean;
      page?: number;
      size?: number;
    }) => {
      // 배열로 들어오면 CSV로 변환 (axios가 배열을 ?tags=a&tags=b 로 보낼 수 있어 단일 string 강제)
      const p = { ...params } as Record<string, unknown>;
      if (Array.isArray(params?.tags)) p.tags = (params!.tags as string[]).join(',');
      return apiClient.get<PageResponse<PlannerCustomerListItem> & { statusCounts: PlannerCustomerStatusCounts }>(
        '/v1/fc/customers', { params: p }
      );
    },

    /** AI 추천 batch. force=false 기본 (stale만). */
    recommendAi: (customerIds: number[], force = false) =>
      apiClient.post<PlannerCustomerAiRecommendation[]>('/v1/fc/customers/ai-recommend', {
        customerIds, force,
      }),

    /** 즐겨찾기 토글 (body 없으면 toggle, {favorite:true|false}면 명시). */
    toggleFavorite: (id: number, explicit?: boolean) =>
      apiClient.patch<{ favorite: boolean }>(
        `/v1/fc/customers/${id}/favorite`,
        explicit === undefined ? undefined : { favorite: explicit }
      ),

    /** 고객 상세 (본인 소유 아니면 404). */
    getDetail: (id: number) =>
      apiClient.get<PlannerCustomerDetail>(`/v1/fc/customers/${id}`),

    /** 고객 신규 등록 (수동). 응답: { id }. */
    create: (body: PlannerCustomerWriteRequest) =>
      apiClient.post<{ id: number }>('/v1/fc/customers', body),

    /** 고객 기본정보 + 태그 + 메모 일괄 수정. */
    update: (id: number, body: PlannerCustomerWriteRequest) =>
      apiClient.put<null>(`/v1/fc/customers/${id}`, body),

    /**
     * 통신사 upsert — 보고서 출력에서 본인인증 성공 시 통신사 정보를 고객 DB에 저장.
     * 매칭: 이름 + 휴대전화(숫자만) → 다중이면 birthDate 추가 → 1건이면 갱신, 그 외 skip.
     * fire-and-forget: 결과 무관 진행 가능 (실패해도 200).
     */
    upsertCarrier: (body: {
      name: string;
      phone: string;
      birthDate?: string; // YYYY-MM-DD
      mobileCarrier: 'SKT' | 'KT' | 'LG U+' | '알뜰폰';
    }) =>
      apiClient.post<{ updated: boolean }>('/v1/fc/customers/upsert-carrier', body),

    /**
     * 크레딧포유 자격증명 upsert — 보험계약 인증 성공(CF-00000) 시 호출.
     * 매칭 규칙은 upsertCarrier 와 동일. 평문 ID/비번 전송 → 서버에서 AES 암호화 저장.
     */
    upsertCredit4u: (body: {
      name: string;
      phone: string;
      birthDate?: string; // YYYY-MM-DD
      credit4uId: string;
      credit4uPassword: string;
      credit4uAuthMethod?: 'SMS' | 'PASS';
    }) =>
      apiClient.post<{ updated: boolean }>('/v1/fc/customers/upsert-credit4u', body),

    /** 진행상태만 부분 변경. */
    changeStatus: (id: number, body: PlannerCustomerStatusRequest) =>
      apiClient.patch<null>(`/v1/fc/customers/${id}/status`, body),

    /** 고객 소프트 삭제. */
    remove: (id: number) =>
      apiClient.delete<null>(`/v1/fc/customers/${id}`),

    // ── 접촉이력 (1:N, 타임라인) ──
    contact: {
      /** 고객의 접촉이력 전체 (오래된 → 최신 ASC). */
      getList: (customerId: number) =>
        apiClient.get<PlannerCustomerContactItem[]>(`/v1/fc/customers/${customerId}/contacts`),

      /** 접촉이력 등록 (multipart). file 은 선택. 응답: { id }. */
      create: (
        customerId: number,
        metadata: PlannerCustomerContactWriteRequest,
        file: File | null
      ) =>
        apiClient.post<{ id: number }>(
          `/v1/fc/customers/${customerId}/contacts`,
          buildContactFormData(metadata, file)
        ),

      /** 접촉이력 삭제. 첨부도 S3에서 정리. */
      remove: (customerId: number, contactId: number) =>
        apiClient.delete<null>(`/v1/fc/customers/${customerId}/contacts/${contactId}`),

      /** 첨부파일 다운로드 URL 발급. */
      fileDownload: (customerId: number, contactId: number) =>
        apiClient.get<{ url: string }>(`/v1/fc/customers/${customerId}/contacts/${contactId}/file/download`),

      /** 음성 1회성 분석 → 통화 요약을 접촉이력에 자동 1줄 추가. 음성 파일 자체는 보관 X. */
      voiceTranscribe: (customerId: number, file: File) => {
        const fd = new FormData();
        fd.append('file', file);
        return apiClient.post<PlannerCustomerContactItem>(
          `/v1/fc/customers/${customerId}/contacts/voice-transcribe`,
          fd,
        );
      },
    },

    // ── 엑셀 (다운로드 / 양식 / 업로드) ──
    excel: {
      /** 현재 필터 결과 다운로드 (xlsx blob). 필터 파라미터는 목록 조회와 동일. */
      downloadList: (params?: {
        progressStatus?: PlannerCustomerProgressStatus | '전체';
        dbTypeCode?: string;
        keyword?: string;
        tag?: string;
        sort?: '등록일순' | '이름순' | '최근 접촉일순';
      }) => apiClient.get<Blob>('/v1/fc/customers/excel', { params, responseType: 'blob' }),

      /** 빈 양식 다운로드 (헤더만). */
      downloadTemplate: () =>
        apiClient.get<Blob>('/v1/fc/customers/excel/template', { responseType: 'blob' }),

      /** 일괄 업로드 (multipart 'file'). 응답: 성공/실패 리포트. */
      upload: (file: File) => {
        const fd = new FormData();
        fd.append('file', file);
        return apiClient.post<PlannerCustomerExcelUploadResult>('/v1/fc/customers/excel', fd);
      },
    },

    // ── 음성 + AI 분석 (Phase F) ──
    voice: {
      /** 고객의 음성 파일 목록 (최신순). */
      getList: (customerId: number) =>
        apiClient.get<PlannerCustomerVoiceItem[]>(`/v1/fc/customers/${customerId}/voices`),

      /** 음성 업로드 (multipart 'file'). durationSeconds는 HTML5 audio metadata에서 추출 권장. */
      upload: (customerId: number, file: File, durationSeconds?: number | null) => {
        const fd = new FormData();
        fd.append('file', file);
        if (durationSeconds != null && Number.isFinite(durationSeconds)) {
          fd.append('durationSeconds', String(Math.round(durationSeconds)));
        }
        return apiClient.post<{ id: number }>(`/v1/fc/customers/${customerId}/voices`, fd);
      },

      /**
       * AI 분석 lazy trigger. 응답의 analysisStatus 가 'processing' 이면
       * {@link getOne} 으로 3초마다 폴링하여 'ready'/'failed' 로 전환되는 걸 감지.
       */
      analyze: (customerId: number, voiceId: number) =>
        apiClient.post<PlannerCustomerVoiceItem>(
          `/v1/fc/customers/${customerId}/voices/${voiceId}/analyze`
        ),

      /** 단일 음성 GET — 폴링 전용 (skipLoading 으로 인디케이터 안 띄움). */
      getOne: (customerId: number, voiceId: number) =>
        apiClient.get<PlannerCustomerVoiceItem>(
          `/v1/fc/customers/${customerId}/voices/${voiceId}`,
          { skipLoading: true } as any
        ),

      /** 원본 음성 파일 다운로드용 presigned URL (attachment). */
      downloadUrl: (customerId: number, voiceId: number) =>
        apiClient.get<{ url: string }>(`/v1/fc/customers/${customerId}/voices/${voiceId}/download`),

      /** 음성 삭제 (S3 + DB soft delete). */
      remove: (customerId: number, voiceId: number) =>
        apiClient.delete<null>(`/v1/fc/customers/${customerId}/voices/${voiceId}`),
    },
  },

  // ── 일정 (Phase D) ──
  schedule: {
    /** 캘린더 범위 조회 (yyyy-MM-dd inclusive). 월간/주간 캘린더 그리기용. */
    getRange: (params: { from: string; to: string }) =>
      apiClient.get<PlannerScheduleItem[]>('/v1/fc/schedules', { params }),

    /** 특정 날짜 일정. date 미지정 시 서버가 오늘 사용. 사이드바 "오늘의 일정"용. */
    getByDate: (date?: string) =>
      apiClient.get<PlannerScheduleItem[]>('/v1/fc/schedules/by-date', { params: date ? { date } : undefined }),

    /** 일정 상세 (수정 모달 prefill). */
    getDetail: (id: number) =>
      apiClient.get<PlannerScheduleItem>(`/v1/fc/schedules/${id}`),

    /** 신규 등록. */
    create: (body: PlannerScheduleWriteRequest) =>
      apiClient.post<{ id: number }>('/v1/fc/schedules', body),

    /** 일정 수정. */
    update: (id: number, body: PlannerScheduleWriteRequest) =>
      apiClient.put<null>(`/v1/fc/schedules/${id}`, body),

    /** 일정 삭제 (소프트). */
    remove: (id: number) =>
      apiClient.delete<null>(`/v1/fc/schedules/${id}`),
  },

  // ── 월간 목표 (실적 리포트) ──
  goal: {
    /** 서버 today 기준 이번 달 본인 목표. 없으면 content=null. */
    getCurrent: () =>
      apiClient.get<PlannerMonthlyGoalDetail | null>('/v1/fc/goals/current'),

    /** 특정 월(yyyy-MM) 본인 목표. 없으면 content=null. */
    get: (month: string) =>
      apiClient.get<PlannerMonthlyGoalDetail | null>(`/v1/fc/goals/${month}`),

    /** upsert — 같은 월 재호출 시 update. */
    upsert: (month: string, body: PlannerMonthlyGoalWriteRequest) =>
      apiClient.put<PlannerMonthlyGoalDetail>(`/v1/fc/goals/${month}`, body),
  },

  // ── 오늘의 운세 (Gemini lazy 생성 + 폴링) ──
  fortune: {
    /** 본인 오늘 운세. row 없으면 서버가 자동으로 PENDING INSERT + Gemini 호출 트리거. */
    getToday: () => apiClient.get<PlannerFortuneDetail>('/v1/fc/fortune/today', { skipLoading: true } as any),

    /** failed 또는 stale pending 일 때 재호출. */
    retry: () => apiClient.post<PlannerFortuneDetail>('/v1/fc/fortune/today/retry', null),
  },

  // ── 영업궁합 (Gemini lazy + 변경 모달) ──
  match: {
    /** 본인 오늘 매칭. 없으면 selector → PENDING + Gemini 비동기. 본인 고객 0건이면 status="empty". */
    getToday: () => apiClient.get<PlannerMatchDetail>('/v1/fc/match/today', { skipLoading: true } as any),
    /** failed 또는 stale pending 재호출 (같은 고객 그대로). */
    retry: () => apiClient.post<PlannerMatchDetail>('/v1/fc/match/today/retry', null),
    /** 변경 모달에서 고른 고객으로 분석 재호출. 같은 고객 재선택 시 캐시 응답. */
    change: (customerId: number) =>
      apiClient.post<PlannerMatchDetail>(`/v1/fc/match/today/change?customerId=${customerId}`, null),
  },

  // ── 대시보드 날씨 (OpenWeather + Kakao reverse) ──
  weather: {
    /** 좌표 → 현재 날씨 + 오늘 min/max + 미세먼지. 좌표 2자리 반올림 캐시. */
    getCurrent: (lat: number, lon: number) =>
      apiClient.get<PlannerWeatherDetail>('/v1/fc/weather', {
        params: { lat, lon },
        skipLoading: true,
      } as any),
  },

  // ── 보고서 보관 (AI 보험 분석 PDF) ──
  reportArchive: {
    /**
     * 보고서 PDF 업로드. customerId 자동완성 선택 시 함께, 직접 입력은 null.
     * customerName / customerPhone 은 매칭 fallback 용 스냅샷.
     */
    upload: (params: {
      file: Blob;
      customerName: string;
      customerPhone: string;
      customerId?: number | null;
      reportType?: string;
      pageCount?: number;
    }) => {
      const fd = new FormData();
      fd.append('file', params.file, `${params.reportType ?? 'AI보험분석'}.pdf`);
      fd.append('customerName', params.customerName);
      fd.append('customerPhone', params.customerPhone);
      if (params.customerId != null) fd.append('customerId', String(params.customerId));
      if (params.reportType) fd.append('reportType', params.reportType);
      if (params.pageCount != null) fd.append('pageCount', String(params.pageCount));
      return apiClient.post<{ id: number }>('/v1/fc/reports', fd);
    },

    /** 고객 상세 — 본인 담당 보고서 매칭 목록 (customerId OR 이름+휴대전화). */
    listByCustomer: (customerId: number) =>
      apiClient.get<PlannerReportArchiveItem[]>(`/v1/fc/customers/${customerId}/reports`),

    /** 다운로드용 presigned URL (attachment). */
    downloadUrl: (id: number) =>
      apiClient.get<{ url: string }>(`/v1/fc/reports/${id}/download`),

    /** 미리보기용 presigned URL (inline, iframe 용). */
    previewUrl: (id: number) =>
      apiClient.get<{ url: string }>(`/v1/fc/reports/${id}/download`, { params: { inline: true } }),

    remove: (id: number) =>
      apiClient.delete<null>(`/v1/fc/reports/${id}`),
  },

  // ── 팩스 전송 (보험 청구 > 팩스 전송 + 전체 청구 내역) ──
  faxClaim: {
    /** 본인 소유 팩스 전송 이력 페이지. keyword 는 고객명/수신처 contains, status 는 statusKor 정확 일치. */
    getList: (params?: { keyword?: string; status?: string; page?: number; size?: number }) =>
      apiClient.get<PageResponse<PlannerFaxClaimItem>>('/v1/fc/fax-claims', { params }),

    /** 엑셀 다운로드 — 본인 소유 이력만, keyword/status 필터 동일 적용. Blob 반환. */
    downloadExcel: (params?: { keyword?: string; status?: string }) =>
      apiClient.get<Blob>('/v1/fc/fax-claims/excel', { params, responseType: 'blob' }),

    /** 상세 모달용 — 발신번호/외부ID/첨부 리스트 포함. */
    getOne: (id: number) =>
      apiClient.get<import('../types').PlannerFaxClaimDetail>(`/v1/fc/fax-claims/${id}`),
    /** 첨부 다운로드 presigned URL (Content-Disposition=attachment, 10분 TTL) */
    attachmentUrl: (attachmentId: number) =>
      apiClient.get<{ url: string }>(`/v1/fc/fax-claims/attachments/${attachmentId}/download-url`),
    /** 첨부 미리보기(inline) presigned URL — 새 탭에서 바로 렌더 (10분 TTL) */
    attachmentViewUrl: (attachmentId: number) =>
      apiClient.get<{ url: string }>(`/v1/fc/fax-claims/attachments/${attachmentId}/view-url`),
    /** 발송본(병합 PDF) 다운로드 presigned URL */
    mergedPdfUrl: (id: number) =>
      apiClient.get<{ url: string }>(`/v1/fc/fax-claims/${id}/merged-pdf/download-url`),
    /** 발송본(병합 PDF) 미리보기 presigned URL */
    mergedPdfViewUrl: (id: number) =>
      apiClient.get<{ url: string }>(`/v1/fc/fax-claims/${id}/merged-pdf/view-url`),

    /** 신규 전송 — multipart. 응답: { id }. 발송은 백그라운드. */
    create: (params: {
      recipient: string;
      senderNumber: string;
      customerName: string;
      customerId?: number | null;
      files: File[];
    }) => {
      const fd = new FormData();
      fd.append('recipient', params.recipient);
      fd.append('senderNumber', params.senderNumber);
      fd.append('customerName', params.customerName);
      if (params.customerId != null) fd.append('customerId', String(params.customerId));
      for (const f of params.files) fd.append('files', f);
      return apiClient.post<{ id: number }>('/v1/fc/fax-claims', fd);
    },

    /** 소프트 삭제 */
    remove: (id: number) =>
      apiClient.delete<null>(`/v1/fc/fax-claims/${id}`),
  },

  // ── 청구 검토 (AI 보험금 청구 가능성 분석) ──
  claimReview: {
    /** 검토 이력 페이지. verdict null → 전체. */
    getList: (params?: { verdict?: string; page?: number; size?: number }) =>
      apiClient.get<PageResponse<import('../types').PlannerClaimReviewListItem>>('/v1/fc/claim-reviews', { params }),
    /** 진료내역서 + 약관 multipart 업로드 → Gemini multimodal 분석 → 결과 JSON. */
    analyze: (params: { situation: string; medicalFiles: File[]; policyFiles: File[] }) => {
      const fd = new FormData();
      fd.append('situation', params.situation);
      for (const f of params.medicalFiles) fd.append('medicalFiles', f);
      for (const f of params.policyFiles) fd.append('policyFiles', f);
      return apiClient.post<import('../types').PlannerClaimReviewResult>('/v1/fc/claim-reviews', fd);
    },
    /** 저장된 결과 단건 다시 조회 (검토 이력 행 클릭 시). */
    getOne: (id: number) =>
      apiClient.get<import('../types').PlannerClaimReviewResult>(`/v1/fc/claim-reviews/${id}`),
    /** 소프트 삭제 */
    remove: (id: number) =>
      apiClient.delete<null>(`/v1/fc/claim-reviews/${id}`),
    /** 첨부 다운로드 presigned URL (Content-Disposition=attachment, 10분 TTL) */
    attachmentUrl: (attachmentId: number) =>
      apiClient.get<{ url: string }>(`/v1/fc/claim-reviews/attachments/${attachmentId}/download-url`),
    /** 첨부 미리보기(inline) presigned URL — 새 탭에서 바로 렌더 (10분 TTL) */
    attachmentViewUrl: (attachmentId: number) =>
      apiClient.get<{ url: string }>(`/v1/fc/claim-reviews/attachments/${attachmentId}/view-url`),
  },

  // ── 팝빌 (본인 팩스 발신번호 풀 + 관리 페이지 URL) ──
  popbill: {
    /** 본인 등록 발신번호 목록 */
    listSenderNumbers: () =>
      apiClient.get<PlannerSenderNumberItem[]>('/v1/fc/popbill/sender-numbers'),

    /** 발신번호 등록 — 백엔드가 팝빌에 진짜 등록됐는지 검증 후 INSERT */
    addSenderNumber: (body: { senderNumber: string; alias?: string | null }) =>
      apiClient.post<PlannerSenderNumberItem>('/v1/fc/popbill/sender-numbers', body),

    /** 발신번호 삭제 (소프트) */
    deleteSenderNumber: (id: number) =>
      apiClient.delete<null>(`/v1/fc/popbill/sender-numbers/${id}`),

    /** 팝빌 발신번호 관리 페이지 URL — 새 창으로 열어 본인 인증 + 등록 */
    getSenderManagementUrl: () =>
      apiClient.get<{ url: string }>('/v1/fc/popbill/sender-management-url'),
  },

  // ── AI 고급 보고서 (Gemini Pro 3-way, advanced 모드 전용) ──
  advancedReport: {
    /**
     * lazy 캐시 + 비동기 트리거. 응답 status:
     *   - 'READY' → surveySummary/personality/finance/career/family/coreConcern 채워짐
     *   - 'PENDING' → 3초 폴링
     *   - 'FAILED' → failureReason 표시 후 placeholder
     */
    trigger: (body: {
      surveyToken: string;
      customer?: Record<string, unknown>;
      survey?: Record<string, unknown>;
      bioAge?: Record<string, unknown>;
      contractSummary?: Record<string, unknown>;
    }) => apiClient.post<{
      status: 'READY' | 'PENDING' | 'FAILED';
      model?: string;
      generatedAt?: string;
      failureReason?: string;
      surveySummary?: unknown;
      personality?: unknown;
      finance?: unknown;
      career?: unknown;
      family?: unknown;
      coreConcern?: unknown;
    }>('/v1/fc/ai/advanced-report', body),
  },

  // ── AI 사전 설문지 (PlannerInsuranceDesign 고급분석) ──
  survey: {
    /** 알림톡 발송 + 토큰 INSERT. 응답: { id, token, surveyUrl, alimtalkStatus }. */
    send: (body: PlannerSurveySendRequest) =>
      apiClient.post<PlannerSurveySendResponse>('/v1/fc/surveys/send', body),

    /**
     * 불러오기 탭 — 본인 발송 + 고객명·전화 정확 일치 + 완료('C'). 최신순.
     * 좌측 고객정보(이름/전화) 둘 다 있을 때만 호출.
     */
    match: (params: { customerName: string; phone: string }) =>
      apiClient.get<PlannerSurveyListItem[]>('/v1/fc/surveys/match', { params }),

    /** 발송 이력 페이지 (관리 화면용, 현재 모달에서는 미사용). */
    getList: (params?: {
      customerName?: string;
      phone?: string;
      completedOnly?: boolean;
      page?: number;
      size?: number;
    }) => apiClient.get<PageResponse<PlannerSurveyListItem>>('/v1/fc/surveys', { params }),

    /** 상세 — 응답 본문 parsed 포함. */
    getDetail: (id: number) =>
      apiClient.get<PlannerSurveyDetail>(`/v1/fc/surveys/${id}`),

    /** 소프트 삭제. */
    remove: (id: number) =>
      apiClient.delete<null>(`/v1/fc/surveys/${id}`),
  },

  // ── 보험사 번호 (보험 청구 > 보험사 번호) ──
  insurerNumber: {
    /** 본인 소유 보험사 번호 목록 (페이지네이션). keyword 는 보험사 contains. */
    getList: (params?: { keyword?: string; page?: number; size?: number }) =>
      apiClient.get<PageResponse<PlannerInsurerNumberListItem>>(
        '/v1/fc/insurer-numbers',
        { params },
      ),

    /** 보험사 번호 신규 등록 (팩스/담당자번호는 서버에서 숫자만 normalize). 응답: { id }. */
    create: (body: PlannerInsurerNumberWriteRequest) =>
      apiClient.post<{ id: number }>('/v1/fc/insurer-numbers', body),

    /** 보험사 번호 수정. */
    update: (id: number, body: PlannerInsurerNumberWriteRequest) =>
      apiClient.put<null>(`/v1/fc/insurer-numbers/${id}`, body),

    /** 보험사 번호 소프트 삭제. */
    remove: (id: number) =>
      apiClient.delete<null>(`/v1/fc/insurer-numbers/${id}`),
  },

  // ── 실험실 — e-클린 보험설계사 정보 조회 (스크래핑) ──
  lab: {
    eclean: {
      /** 이름 + 고유번호로 e-클린 정보 조회. 캐시 없음. */
      lookup: (body: { name: string; uno: string }) =>
        apiClient.post<KniaCleanAgentInfo>('/v1/fc/lab/eclean/lookup', body),
    },
  },

  subscription: {
    /** 현재 구독 상태. subscribed=true 면 설계요청/보험청구/실적리포트 사용 가능. */
    me: () =>
      apiClient.get<{
        subscribed: boolean;
        plan: string | null;
        billingCycle: string | null;
        status: string | null;
        startedAt: string | null;
        expiresAt: string | null;
      }>('/v1/fc/subscription/me'),

    /** 플랜/주기 전환 미리보기. changeType: NEW/RENEWAL/PRORATE/CYCLE_UP/DOWNGRADE. */
    changePreview: (plan: string, cycle: string) =>
      apiClient.get<{
        changeType: 'NEW' | 'RENEWAL' | 'PRORATE' | 'CYCLE_UP' | 'DOWNGRADE';
        payable: boolean;
        hasActive: boolean;
        currentPlan: string | null;
        currentCycle: string | null;
        currentExpiresAt: string | null;
        targetPlan: string;
        targetCycle: string;
        amount: number;
        newExpiresAt: string | null;
        credit: number;
        fullPrice: number;
        currentPrice: number;
        remainingDays: number;
        totalDays: number;
        note: string | null;
      }>('/v1/fc/subscription/change-preview', { params: { plan, cycle } }),
  },

  // 편의 기능 — 사주풀이 (무료)
  saju: {
    compute: (ctx: SajuPublicContext) =>
      apiClient.post<SajuResult | null>('/v1/fc/ai/saju-public', ctx),
  },
};
