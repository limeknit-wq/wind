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

export type PlannerPaymentPurpose = 'POINT_CHARGE' | 'DB_PURCHASE' | 'EDU_PURCHASE' | 'SUBSCRIPTION';
export type PlannerPaymentMethod =
  | 'CARD' | 'VIRTUAL_ACCOUNT' | 'TRANSFER' | 'EASY_PAY' | 'MOBILE_PHONE' | 'GIFT_CERTIFICATE' | 'FOREIGN_EASY_PAY' | 'UNKNOWN';
export type PlannerPaymentStatus =
  | 'READY' | 'IN_PROGRESS' | 'WAITING_FOR_DEPOSIT' | 'DONE'
  | 'CANCELED' | 'PARTIAL_CANCELED' | 'ABORTED' | 'EXPIRED' | 'FAILED';

// ── 교육 ──

export interface PlannerEducationType {
  code: string;
  label: string;
  sortOrder: number;
  activeYn: string;
}

export interface PlannerEducationProductListItem {
  id: number;
  typeCode: string;
  title: string;
  instructor: string | null;
  summary: string | null;
  thumbnailUrl: string | null;
  originalPrice: number | null;
  discountPrice: number | null;
  level: string | null;
  totalLessons: number | null;
  totalMinutes: number | null;
  tags: string[];
  bannerUrl: string | null;
  bannerVisible: string;       // 'T' 일 때만 노출
}

export interface PlannerEducationLesson {
  id: number;
  sequence: number;
  title: string;
  duration: string;
  preview: boolean;
  videoUrl: string | null;
  muxPlaybackId: string | null;
  muxStatus: string | null;
}

export interface PlannerEducationProductDetail {
  id: number;
  typeCode: string;
  title: string;
  instructor: string | null;
  instructorDetail: string | null;
  summary: string | null;
  description: string | null;
  thumbnailUrl: string | null;
  originalPrice: number | null;
  discountPrice: number | null;
  totalLessons: number | null;
  totalMinutes: number | null;
  accessDays: number | null;
  level: string | null;
  publishedAt: string | null;
  recommendedFor: string | null;
  features: string | null;
  tags: string[];
  bannerUrl: string | null;
  bannerVisible: string;       // 'T' 일 때만 노출
  lessons: PlannerEducationLesson[];
}

export interface PlannerEducationMyPurchase {
  id: number;
  educationProductId: number;
  title: string;
  instructor: string | null;
  thumbnailUrl: string | null;
  totalLessons: number | null;
  totalMinutes: number | null;
  progressPercent: number;
  purchasedAt: string;
  accessEndsAt: string | null;
  lastStudiedAt: string | null;
}

export interface PlannerEducationLessonProgress {
  lessonId: number;
  sequence: number;
  title: string;
  duration: string;
  preview: boolean;
  muxPlaybackId: string | null;
  muxStatus: string | null;
  completed: boolean;
  completedAt: string | null;
  /** 진도율 계산 기준 — 한 번 도달한 최고 위치(초). monotonic. */
  maxReachedSeconds: number | null;
  /** 이어보기 seek 위치(초) — Player 진입 시 startTime 으로 사용. */
  lastPositionSeconds: number | null;
  /** 영상 총 길이(초) — Mux/메타에서 첫 저장된 값. */
  videoDurationSeconds: number | null;
  /** 마지막 학습 시각 (yyyy-MM-dd HH:mm). 포커스 복원용. */
  lastWatchedAt: string | null;
}

// ── 장바구니 ──

export type PlannerCartProductType = 'DB_PURCHASE' | 'EDU_PURCHASE';
export type PlannerCartRegionGroup = 'ALL' | 'SUDOGWON' | 'CHUNGCHEONG' | 'YEONGNAM' | 'HONAM' | 'GANGWON_JEJU';

export interface PlannerCartLineItem {
  id: number;
  productType: PlannerCartProductType;
  productKey: string;          // DB는 슬러그, EDU는 강의 식별자
  productTitle: string;        // 표시명 ("차금차금 DB" 등)
  quantity: number;
  regionGroup: PlannerCartRegionGroup | string;
  regionLabel: string;         // "수도권 (서울·경기·인천)" 등 사용자 표시
  unitPrice: number | null;    // DB는 슬러그 단가, EDU는 root-common 카탈로그의 discountPrice ?: originalPrice
  stockAvailable: number | null; // DB만, EDU는 null (라이센스 무한)
  optionsJson: string | null;
  registeredAt: string;
  thumbnailUrl?: string | null; // EDU 전용 — root-common 카탈로그 썸네일
  accessDays?: number | null;   // EDU 전용 — 수강 일수, null=무제한
}

export interface PlannerCartAddRequest {
  productType: PlannerCartProductType;
  productKey: string;
  quantity: number;
  regionGroup?: string;        // 없으면 ALL
  optionsJson?: string;
}

export interface PlannerCartUpdateRequest {
  quantity: number;
}

export interface PlannerCartShortage {
  cartLineId: number;
  productKey: string;
  regionGroup: string;
  requested: number;
  available: number;
}

/**
 * 카트 결제 prepare — 본인 카트 라인을 묶어 한 결제 record 로.
 * cartLineIds null/빈 리스트면 전체 카트 결제, 아니면 선택된 라인만.
 * 한 라인이라도 풀 부족이면 409 + message 에 "DB 재고 부족 [{cartLineId,productKey,regionGroup,requested,available}, ...]".
 */
export interface PlannerPaymentCartPrepareRequest {
  cartLineIds?: number[];
  amount: number;
  orderName: string;
  pointsToUse?: number;
}

/**
 * 카트 100% 포인트 결제 요청 — 토스 우회. {@link PlannerPaymentCartPrepareRequest} + point-only 결합.
 * 잔액 ≥ totalPoints 이면서 카트 선택 라인 총액과 정확히 일치할 때만 가능.
 */
export interface PlannerPaymentCartPointOnlyRequest {
  cartLineIds?: number[];
  totalPoints: number;
  orderName: string;
}

/**
 * 100% 포인트 결제 요청 — 토스 우회.
 * 잔액 ≥ totalPoints 일 때만 가능. DB_PURCHASE/EDU_PURCHASE 만 허용.
 */
export interface PlannerPaymentPointOnlyRequest {
  purpose: 'DB_PURCHASE' | 'EDU_PURCHASE' | 'SUBSCRIPTION';
  totalPoints: number;          // 사용할 포인트 (전액)
  orderName: string;            // ≤100자
  productSlug?: string;         // DB_PURCHASE 필수
  quantity?: number;            // DB_PURCHASE/EDU_PURCHASE 필수
  regionGroup?: string;         // ALL/SUDOGWON/...
  /** 교육 상품 ID — EDU_PURCHASE 필수. */
  educationProductId?: number;
}

export interface PlannerPaymentPrepareRequest {
  purpose: PlannerPaymentPurpose;
  amount: number;        // 원 단위 정수, 최소 100원 — 포인트 차감 후 토스로 결제할 현금 금액
  orderName: string;     // ≤100자
  /** (옵션) 결제 시 사용할 포인트. PURCHASE 계열에서만 사용. 잔액 부족 시 백엔드 400. */
  pointsToUse?: number;
  /** DB 스토어 상품 슬러그 — DB_PURCHASE 에서 필수. 예: "charge", "megacare". */
  productSlug?: string;
  /** 구매 수량(건수) — DB_PURCHASE/EDU_PURCHASE 에서 필수. */
  quantity?: number;
  /** 광역 지역 그룹 — DB_PURCHASE 에서 옵션. ALL/SUDOGWON/CHUNGCHEONG/YEONGNAM/HONAM/GANGWON_JEJU. */
  regionGroup?: string;
  /** 교육 상품 ID — EDU_PURCHASE 필수. */
  educationProductId?: number;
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
  pointsToUse: number | null;
  productSlug: string | null;
  quantity: number | null;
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
  pointsToUse: number | null;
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
  /** paymentId가 있을 때 결제 상세 모달 점프용 (FC_결제.주문번호). */
  orderId: string | null;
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

// ── 고객 관리 ──

export type PlannerCustomerProgressStatus = '대기' | '진행' | '계약' | '취소';
export type PlannerCustomerGenderDisplay = '남성' | '여성' | '모름';
export type PlannerCustomerSourceType = '수동' | 'DB스토어';
export type PlannerCustomerTodayContact = '전화' | '문자' | '방문' | '일정' | '-';

/** 목록 1행 응답 (백엔드 FcCustomerListItem에 1:1). */
export interface PlannerCustomerListItem {
  id: number;
  name: string;
  age: number | null;
  birthDate: string | null;        // yyyy-MM-dd
  gender: PlannerCustomerGenderDisplay;
  tags: string[];
  registeredAt: string;            // yyyy-MM-dd HH:mm
  phone: string;
  region: string | null;           // 지역 (예: "서울 강남구")
  address: string;                 // 기본주소 + 상세주소 합본 (정확한 주소만 — region 폴백 없음)
  dbTypeCode: string;
  dbTypeLabel: string;
  progressStatus: PlannerCustomerProgressStatus;
  todayContact: PlannerCustomerTodayContact;
  recentContactAt: string | null;  // 'yyyy-MM-dd HH:mm' or null
  /** 오늘추천계산일자 ≠ 오늘 → 프론트가 ai-recommend batch 호출 대상 */
  todayActionStale: boolean;
  favorite: boolean;
}

/** 탭별 카운트. */
export interface PlannerCustomerStatusCounts {
  '전체': number;
  '즐겨찾기': number;
  '대기': number;
  '진행': number;
  '계약': number;
  '취소': number;
}

/** AI 추천 1건. */
export interface PlannerCustomerAiRecommendation {
  id: number;
  recommendedContact: '전화' | '문자' | '방문' | '-';
  todayAction: string | null;
}

/** 상세 응답. */
export interface PlannerCustomerDetail {
  id: number;
  sourceType: PlannerCustomerSourceType;
  dbStoreItemId: number | null;
  campaignName: string | null;
  name: string;
  age: number | null;
  gender: PlannerCustomerGenderDisplay;
  phone: string;
  birthDate: string | null;        // yyyy-MM-dd
  occupation: string | null;
  email: string | null;
  region: string | null;
  addressMain: string | null;
  addressDetail: string | null;
  dbTypeCode: string;
  dbTypeLabel: string;
  progressStatus: PlannerCustomerProgressStatus;
  consultAt: string | null;        // yyyy-MM-dd HH:mm
  tags: string[];
  memo: string | null;
  todayRecommendedContact: string | null;   // '전화'/'문자'/'방문'/'-' or null
  todayAction: string | null;
  todayActionStale: boolean;
  favorite: boolean;
  /** 사주풀이 등 분석용 (선택 입력, null 가능). */
  calendarType: '양력' | '음력' | null;
  birthHour: number | null;        // 0~23
  birthMinute: number | null;      // 0~59
  /** 'SKT' / 'KT' / 'LG U+' / '알뜰폰' / null — 보고서 출력에서 인증 시 자동 채움 */
  mobileCarrier: 'SKT' | 'KT' | 'LG U+' | '알뜰폰' | null;
  /** 크레딧포유 ID 평문 (서버가 AES 복호화) — 보험계약 인증 시 자동 채움. 미저장 시 null. */
  credit4uId: string | null;
  /** 크레딧포유 비밀번호 평문 (서버가 AES 복호화) — 보험계약 인증 시 자동 채움. 미저장 시 null. */
  credit4uPassword: string | null;
  /** 본인인증 방식 — 'SMS' / 'PASS' / null. CODEF 호출 직전 '0'/'1' 코드로 변환. */
  credit4uAuthMethod: 'SMS' | 'PASS' | null;
  registeredAt: string;
  modifiedAt: string;
}

/** 등록/수정 요청 (수동 등록). */
export interface PlannerCustomerWriteRequest {
  name: string;
  phone: string;
  birthDate: string;               // yyyy-MM-dd
  gender?: '남성' | '여성' | null;
  occupation?: string | null;
  email?: string | null;
  region?: string | null;
  addressMain?: string | null;
  addressDetail?: string | null;
  dbTypeCode: string;
  progressStatus?: PlannerCustomerProgressStatus;
  consultAt?: string | null;       // ISO datetime
  tags?: string[];                 // 최대 3개, 초과분은 서버에서 잘림
  memo?: string | null;
  /** 주소 검색에서 받은 위도/경도. 있으면 백엔드는 재geocode 안 함. */
  latitude?: number | null;
  longitude?: number | null;
  /** 사주풀이 등 분석용 (선택 입력, null 가능). */
  calendarType?: '양력' | '음력' | null;
  birthHour?: number | null;
  birthMinute?: number | null;
}

export interface PlannerCustomerStatusRequest {
  progressStatus: PlannerCustomerProgressStatus;
}

// ── 고객 접촉이력 ──

export type PlannerContactType = '전화' | '문자' | '방문' | '일정' | '기타';

export interface PlannerCustomerContactAttachment {
  fileName: string;
  fileSize: number | null;
}

export interface PlannerCustomerContactItem {
  id: number;
  contactType: PlannerContactType | null;
  content: string;
  contactedAt: string;             // yyyy-MM-dd HH:mm
  attachment: PlannerCustomerContactAttachment | null;
}

/** multipart 'metadata' part. 첨부는 'file' part로 별도 전송. */
export interface PlannerCustomerContactWriteRequest {
  contactType?: PlannerContactType | null;
  content: string;
  contactedAt?: string | null;     // ISO datetime, null이면 서버 now()
}

// ── 고객 엑셀 업로드 결과 ──
export interface PlannerCustomerExcelRowError {
  rowNumber: number;
  reason: string;
}

export interface PlannerCustomerExcelUploadResult {
  successCount: number;
  failedCount: number;
  errors: PlannerCustomerExcelRowError[];
}

// ── 오늘의 운세 (대시보드 hero) ──

export type PlannerFortuneStatus = 'ready' | 'pending' | 'failed';

export interface PlannerFortuneLuckyColor {
  name: string | null;
  hex: string | null;
}

export interface PlannerFortuneDetail {
  status: PlannerFortuneStatus;
  fortuneDate: string;               // yyyy-MM-dd
  overallScore: number | null;       // 0~100
  overall: string | null;
  sales: string | null;
  relationship: string | null;
  wealth: string | null;
  health: string | null;
  advice: string | null;
  luckyColor: PlannerFortuneLuckyColor | null;
  luckyNumber: number | null;
  luckyDirection: string | null;
  luckyTime: string | null;
  failureReason: string | null;
}

// ── 월간 목표 (실적 리포트) ──

export interface PlannerMonthlyGoalDetail {
  id: number;
  employeeCode: string;
  targetMonth: string;     // yyyy-MM (예: "2026-05")
  goalAmount: number;
  goalContracts: number;
  registeredAt: string;
  modifiedAt: string;
}

export interface PlannerMonthlyGoalWriteRequest {
  goalAmount: number;
  goalContracts: number;
}

// ── 일정 (Phase D) ──
export type PlannerScheduleType = '개인 일정' | '고객 미팅' | '교육' | '내부 일정' | '기타';

export interface PlannerScheduleItem {
  id: number;
  title: string;
  scheduleType: PlannerScheduleType;
  customerId: number | null;
  customerName: string | null;
  scheduleDate: string;           // yyyy-MM-dd
  startTime: string | null;       // HH:mm (종일이면 null)
  endTime: string | null;
  allDay: boolean;
  memo: string | null;
  registeredAt: string;
  modifiedAt: string;
}

export interface PlannerScheduleWriteRequest {
  title: string;
  scheduleType: PlannerScheduleType;
  customerId?: number | null;
  scheduleDate: string;           // yyyy-MM-dd
  startTime?: string | null;      // HH:mm
  endTime?: string | null;
  allDay: boolean;
  memo?: string | null;
}

// ── 영업궁합 (대시보드 hero) ──

export type PlannerMatchStatus = 'pending' | 'ready' | 'failed' | 'empty';

export interface PlannerMatchDetail {
  status: PlannerMatchStatus;
  customerId: number | null;
  customerName: string | null;
  customerProgressStatus: string | null;  // "진행" / "대기" / "계약" / "취소"
  customerLastContactedAt: string | null; // "yyyy-MM-dd HH:mm"
  expectedSuccessRate: number | null;     // 0~100 (도넛)
  matchScore: number | null;              // 0~100 (헤드라인)
  traits: string[];                       // 2~3개 (enum)
  productSuggestion: string | null;       // 콤마 구분
  strategy: string | null;
  caution: string | null;
  failureReason: string | null;           // status="failed" 일 때
  registeredAt: string | null;            // "yyyy-MM-dd HH:mm"
}

// ── 날씨 (대시보드 hero) ──

export interface PlannerWeatherDetail {
  location: string | null;           // "서울특별시 중구 명동"
  temperature: number | null;        // °C
  description: string | null;        // "맑음"
  iconCode: string | null;           // OpenWeather icon code (예: "01d")
  minTemp: number | null;
  maxTemp: number | null;
  pm10: number | null;
  pm10Grade: '좋음' | '보통' | '나쁨' | '매우나쁨' | null;
  pm25: number | null;
  pm25Grade: '좋음' | '보통' | '나쁨' | '매우나쁨' | null;
  // 상세 모달용 추가 필드
  feelsLike: number | null;          // 체감 °C
  humidity: number | null;           // 습도 %
  windSpeed: number | null;          // 풍속 m/s
  windDirection: string | null;      // 풍향 한글 8방위
  pressure: number | null;           // 기압 hPa
  clouds: number | null;             // 운량 %
  visibilityKm: number | null;       // 가시거리 km (0.1km 정밀도)
  sunriseAt: string | null;          // "HH:mm" (도시 timezone)
  sunsetAt: string | null;           // "HH:mm"
  observedAt: string;                // "yyyy-MM-dd HH:mm" (KST)
}

// ── 고객 음성 (Phase F) ──
/**
 * 분석 상태:
 * - `idle` — 한 번도 분석 안 함
 * - `processing` — Gemini 호출 진행 중 (프론트는 3초 간격 폴링)
 * - `ready` — 분석 완료, aiAnalysisResult 채워짐
 * - `failed` — 실패. analysisError 에 사유. 재호출 가능
 */
export type PlannerVoiceAnalysisStatus = 'idle' | 'processing' | 'ready' | 'failed';

export interface PlannerCustomerVoiceItem {
  id: number;
  fileName: string;
  fileSize: number | null;
  durationSeconds: number | null;
  aiAnalysisResult: string | null;
  analyzedAt: string | null;            // yyyy-MM-dd HH:mm or null
  registeredAt: string;                 // yyyy-MM-dd HH:mm
  analysisStatus: PlannerVoiceAnalysisStatus;
  analysisStartedAt: string | null;     // yyyy-MM-dd HH:mm:ss, processing 시 경과 시간 계산용
  analysisError: string | null;         // failed 시 사유, 그 외 null
}

// ── 보험사 번호 (보험 청구 > 보험사 번호) ──

/** 보험사 번호 목록/상세. 전화번호는 숫자만 — formatPhoneNumber 로 표시. */
export interface PlannerInsurerNumberListItem {
  id: number;
  insurer: string;
  fax: string;                       // 숫자만
  managerPhone: string | null;       // 숫자만
  memo: string | null;
  registeredAt: string;              // yyyy-MM-dd HH:mm
  modifiedAt: string;
}

/** 등록/수정 요청. 전화번호는 임의 형식 (서버에서 숫자만 추출). */
export interface PlannerInsurerNumberWriteRequest {
  insurer: string;
  fax: string;
  managerPhone?: string | null;
  memo?: string | null;
}

// ── 팩스 전송 (보험 청구) ──

/** 검토 이력 목록 항목 — GET /v1/fc/claim-reviews 응답 row. */
export interface PlannerClaimReviewListItem {
  id: number;
  registeredAt: string;                 // yyyy-MM-dd HH:mm
  situationPreview: string;             // 청구상황 앞 60자 + ...
  verdict: 'likely' | 'risky' | 'unlikely' | null;
  probabilityPercent: number | null;
  summary: string | null;
  medicalFileCount: number;
  policyFileCount: number;
  modelUsed: string | null;
  errorMessage: string | null;
}

/** 청구 검토 첨부 파일 메타 (S3 보관). */
export interface PlannerClaimReviewAttachment {
  id: number;
  kind: 'medical' | 'policy';
  fileName: string;
  fileSize: number;
  mime?: string;
}

/** 청구 검토 (AI 분석) 결과 — POST /v1/fc/claim-reviews 응답. */
export interface PlannerClaimReviewResult {
  id: number;
  verdict: 'likely' | 'risky' | 'unlikely';
  probabilityPercent: number;
  summary: string;
  groundsByCategory: {
    contract: string[];
    precedent: string[];
    medical: string[];
    risk: string[];
  };
  recommendations: string[];
  modelUsed?: string;
  // 모달 메타 (getOne 응답)
  situation?: string;
  registeredAt?: string;
  medicalFileCount?: number;
  policyFileCount?: number;
  attachments?: PlannerClaimReviewAttachment[];
}

/** 팩스 전송 첨부 (S3 보관). */
export interface PlannerFaxAttachment {
  id: number;
  fileName: string;
  fileSize: number;
  mime?: string;
}

/** 팩스 상세 모달 응답 — getOne. */
export interface PlannerFaxClaimDetail {
  id: number;
  registeredAt: string;
  customerName: string;
  customerId: number | null;
  recipient: string;
  faxNumber: string;
  senderNumber: string | null;
  status: '대기' | '전송중' | '성공' | '실패';
  pageCount: number | null;
  externalId: string | null;
  failureReason: string | null;
  completedAt: string | null;
  attachments: PlannerFaxAttachment[];
  /** 발송본 (병합 PDF) S3 보관 여부 — 모달에서 "실제 발송본" 카드 노출 분기 */
  mergedPdfReady: boolean;
}

/** 팩스 전송 이력 항목 — 전체 청구 내역 테이블 + 상세 공용. */
export interface PlannerFaxClaimItem {
  id: number;
  registeredAt: string;             // yyyy-MM-dd HH:mm
  customerName: string;
  customerId: number | null;        // 자동완성 선택 시 FC_고객 FK, 자유 입력은 null
  recipient: string;                // 보험사명
  faxNumber: string;                // 숫자만
  status: '대기' | '전송중' | '성공' | '실패';
  pageCount: number | null;
  attachmentCount: number;
  failureReason: string | null;
  completedAt: string | null;
}

/** FC 본인 등록 팩스 발신번호 (팝빌 풀). */
export interface PlannerSenderNumberItem {
  id: number;
  senderNumber: string;             // 숫자만 (예: "0212345678")
  alias: string | null;             // "내 휴대폰" 등 별칭
  registeredAt: string;
}

// ── 보고서 보관 (AI 보험 분석 PDF) ──

/** 발급된 보고서 1건 — PlannerCustomerDetail 의 보고서 카드용. */
export interface PlannerReportArchiveItem {
  id: number;
  reportType: string;            // 'AI보험분석' 등
  issuedAt: string;              // yyyy-MM-dd HH:mm
  fileSize: number;
  pageCount: number | null;
  /** true=자동완성 선택으로 customerId 연결, false=이름+휴대전화 매칭 */
  linkedById: boolean;
}

// ── AI 사전 설문지 (PlannerInsuranceDesign 고급분석) ──

/** 발송 입력 — 좌측 고객정보에서 prefill. 전화는 형식 무관 입력, 서버에서 숫자만 normalize. */
export interface PlannerSurveySendRequest {
  customerName: string;
  phone: string;
  birthDate?: string;  // YYYY-MM-DD 또는 YYYYMMDD
}

/** 발송 응답 — 알림톡 발송 결과 포함. */
export interface PlannerSurveySendResponse {
  id: number;
  token: string;
  surveyUrl: string;
  /** 'SENT' | 'FAILED' | 'SMS_FALLBACK' | null */
  alimtalkStatus?: string | null;
  alimtalkError?: string;
}

/** 발송 이력 / 불러오기 매칭 결과 항목 — 응답 본문 미포함. */
export interface PlannerSurveyListItem {
  id: number;
  /** UUID v4 hex 32자. 보고서 출력 시 AdvancedReport 캐시 키. */
  token: string;
  customerName: string;
  phone: string;
  birthDate: string | null;
  /** 'S' | 'C' | 'E' */
  status: string;
  sentAt: string;
  expiresAt: string;
  completedAt: string | null;
  alimtalkStatus: string | null;
}

/** 상세 — 응답 본문(parsed JSON) 포함. */
export interface PlannerSurveyDetail extends PlannerSurveyListItem {
  response: PlannerSurveyResponseEnvelope | null;
}

/** 응답 봉투 — submit 시 백엔드가 envelope.answers/customer/consents 구조로 저장. */
export interface PlannerSurveyResponseEnvelope {
  customer?: {
    name?: string;
    birthDate?: string;
    phone?: string;
  };
  answers?: Record<string, {
    options?: string[];
    priorities?: string[];   // q7 만
    custom?: string;
  }>;
  consents?: {
    mydataAuth: boolean;
    credit4uAuth: boolean;
    privacy: boolean;
  };
  /** 선택 — 고객이 설문에서 직접 입력한 크레딧포유 자격증명. 불러오기 시 서버가 복호화한 평문. 미입력 시 생략. */
  credentials?: {
    credit4uId?: string | null;
    credit4uPassword?: string | null;
  };
  submittedAt?: string;
}

// ── 실험실 — e-클린 보험설계사 정보 조회 ───────────────────────────────
export interface KniaCleanCareer { period: string | null; corpName: string | null; }
export interface KniaCleanSanction { period: string | null; content: string | null; emptyMessage: string | null; }
export interface KniaCleanFraudSanction {
  reportedDate: string | null; company: string | null; type: string | null;
  amount: string | null; startDate: string | null; endDate: string | null;
  emptyMessage: string | null;
}
export interface KniaCleanExcellence {
  year: string | null; corpName: string | null; type: string | null; certNo: string | null; emptyMessage: string | null;
}
export interface KniaCleanRatioRow {
  pefoYm: string;
  life13: string | null;
  nonLife13: string | null;
  life25: string | null;
  nonLife25: string | null;
  total: string | null;
  isYearTotal: boolean;
}
export interface KniaCleanIndustryAverage {
  year: string;
  lifeBadSales: string | null;
  nonLifeBadSales: string | null;
  life13Retention: string | null;
  nonLife13Retention: string | null;
  life25Retention: string | null;
  nonLife25Retention: string | null;
}
export interface KniaCleanAgentInfo {
  name: string;
  uno: string;
  corpName: string;
  asOfDate: string;
  careers: KniaCleanCareer[];
  sanctions: KniaCleanSanction[];
  fraudSanctions: KniaCleanFraudSanction[];
  excellences: KniaCleanExcellence[];
  infOpenYn: boolean;
  badSalesRates: KniaCleanRatioRow[];
  retentionRates: KniaCleanRatioRow[];
  industryAverages: KniaCleanIndustryAverage[];
}
