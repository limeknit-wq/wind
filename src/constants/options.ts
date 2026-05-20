/**
 * 프론트엔드 드롭다운 공통 옵션 정의
 * 백엔드 Entity 기반으로 생성
 */

// ────────────────────────────────────────
// 보험사 목록 (InsuranceCompanyCode 엔티티 기반)
// ────────────────────────────────────────
// 생보 — 이름 오름차순 (가나다→영문)
export const LIFE_INSURANCE_OPTIONS = [
  { label: '(구)신한생명', value: 'ISR111' },
  { label: '교보생명', value: 'ISR101' },
  { label: '라이나생명', value: 'ISR114' },
  { label: '메트라이프', value: 'ISR112' },
  { label: '미래에셋생명', value: 'ISR106' },
  { label: '삼성생명', value: 'ISR108' },
  { label: '신한라이프', value: 'ISR118' },
  { label: '동양생명', value: 'ISR103' },
  { label: '처브라이프생명', value: 'ISR120' },
  { label: '카디프생명', value: 'ISR124' },
  { label: '푸르덴셜생명', value: 'ISR121' },
  { label: '푸본현대생명', value: 'ISR117' },
  { label: '하나생명', value: 'ISR126' },
  { label: '한화생명', value: 'ISR107' },
  { label: '흥국생명', value: 'ISR104' },
  { label: '휴먼라이프', value: 'ISR115' },
  { label: 'ABL생명', value: 'ISR110' },
  { label: 'AIA생명', value: 'ISR109' },
  { label: 'DB생명', value: 'ISR102' },
  { label: 'IBK연금', value: 'ISR122' },
  { label: 'iM라이프', value: 'ISR113' },
  { label: 'KB라이프', value: 'ISR119' },
  { label: 'KDB생명', value: 'ISR105' },
  { label: 'NH생명', value: 'ISR116' },
];

// 손보 — 이름 오름차순 (가나다→영문)
export const NON_LIFE_INSURANCE_OPTIONS = [
  { label: '농협손보', value: 'ISR212' },
  { label: '라이나손보', value: 'ISR213' },
  { label: '롯데손보', value: 'ISR209' },
  { label: '메리츠화재', value: 'ISR205' },
  { label: '삼성화재', value: 'ISR210' },
  { label: '한화손보', value: 'ISR206' },
  { label: '현대해상', value: 'ISR207' },
  { label: '흥국화재', value: 'ISR208' },
  { label: 'AIG손보', value: 'ISR204' },
  { label: 'DB손보', value: 'ISR202' },
  { label: 'KB손보', value: 'ISR201' },
  { label: 'MG손보', value: 'ISR203' },
];

export const ALL_INSURANCE_OPTIONS = [
  { label: '-전체-', value: '' },
  ...LIFE_INSURANCE_OPTIONS,
  ...NON_LIFE_INSURANCE_OPTIONS,
];

// 보험사코드 → 보험사명 매핑 (앱 전체 공통 — 하드코딩 금지, 여기서 import할 것)
export const INSURANCE_NAME_MAP: Record<string, string> = Object.fromEntries([
  ...LIFE_INSURANCE_OPTIONS.map((o) => [o.value, o.label]),
  ...NON_LIFE_INSURANCE_OPTIONS.map((o) => [o.value, o.label]),
]);

// ────────────────────────────────────────
// 계약상태 (ContractMaster.contractStatus 기반)
// ────────────────────────────────────────
export const CONTRACT_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '정상', value: 'C01' },
  { label: '청약철회', value: 'C02' },
  { label: '반송', value: 'C04' },
  { label: '해지', value: 'C05' },
  { label: '실효', value: 'C07' },
  { label: '해약', value: 'C08' },
  { label: '소멸', value: 'C09' },
  { label: '휴면', value: 'C10' },
  { label: '민원해지', value: 'C11' },
  { label: '품보해지', value: 'C12' },
  { label: '기타', value: 'C99' },
];

// ────────────────────────────────────────
// 수금상태 (CollectionInfo.collectionStatus 기반)
// ────────────────────────────────────────
export const COLLECTION_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '정상', value: '정상' },
  { label: '연체', value: '연체' },
  { label: '실효', value: '실효' },
  { label: '완납', value: '완납' },
  { label: '미납', value: '미납' },
];

// ────────────────────────────────────────
// 마관구분 (관리이관 관련)
// ────────────────────────────────────────
export const MANAGEMENT_TRANSFER_OPTIONS = [
  { label: '-선택-', value: '' },
  { label: '수금전환', value: '수금전환' },
  { label: '이관', value: '이관' },
  { label: '자동배정', value: '자동배정' },
];

// ────────────────────────────────────────
// 재적구분 (Employee.employmentType 기반)
// ────────────────────────────────────────
export const EMPLOYEE_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '재직', value: '재직' },
  { label: '퇴직', value: '퇴직' },
  { label: '후보자', value: '후보자' },
];

// ────────────────────────────────────────
// 사원등급 (Employee.rankCode 기반)
// ────────────────────────────────────────
export const EMPLOYEE_RANK_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: 'FC', value: 'FC' },
  { label: 'OM', value: 'OM' },
  { label: 'SM', value: 'SM' },
  { label: 'FM', value: 'FM' },
  { label: 'TM', value: 'TM' },
  { label: 'BM', value: 'BM' },
];

// ────────────────────────────────────────
// 보험사종류 (생보/손보 분류)
// ────────────────────────────────────────
export const INSURANCE_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '생보', value: '생보' },
  { label: '손보', value: '손보' },
];

// ────────────────────────────────────────
// 지점구분
// ────────────────────────────────────────
export const BRANCH_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '일반', value: '일반' },
  { label: '직할', value: '직할' },
  { label: '위탁', value: '위탁' },
];

// ────────────────────────────────────────
// 위촉상태 (보험사신청 관련)
// ────────────────────────────────────────
export const APPOINTMENT_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '신청', value: '신청' },
  { label: '승인', value: '승인' },
  { label: '반려', value: '반려' },
  { label: '처리완료', value: '처리완료' },
];

// ────────────────────────────────────────
// 퇴사상태
// ────────────────────────────────────────
export const RESIGNATION_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '신청', value: '신청' },
  { label: '승인', value: '승인' },
  { label: '처리완료', value: '처리완료' },
  { label: '반려', value: '반려' },
];

// ────────────────────────────────────────
// 증명서종류 (DB 코드 = 사원_증명서발급신청.증명서종류)
// ────────────────────────────────────────
export const CERTIFICATE_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '재직증명서', value: 'C101' },
  { label: '위촉증명서', value: 'C105' },
  { label: '해촉증명서', value: 'C102' },
  { label: '해촉증명서(말소용)', value: 'C108' },
  { label: '경력증명서(현재)', value: 'C103' },
  { label: '경력증명서(전체)', value: 'C203' },
  { label: '원천징수영수증', value: 'C104' },
  { label: '영문증명서(재직)', value: 'C201' },
];

// ────────────────────────────────────────
// 증명서 신청상태 (DB 코드 = 사원_증명서발급신청.신청및승인상태)
// ────────────────────────────────────────
export const CERTIFICATE_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '신청', value: '00' },
  { label: '승인', value: '04' },
  { label: '반려', value: '05' },
];

// ────────────────────────────────────────
// 증명서 발행여부 (DB 코드 = 사원_증명서발급신청.발행여부)
// ────────────────────────────────────────
export const CERTIFICATE_PUBLISH_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '미발행', value: 'F' },
  { label: '기발행', value: 'T' },
];

// ────────────────────────────────────────
// FC인사양식 구분
// ────────────────────────────────────────
export const FC_HR_FORM_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '위촉', value: '위촉' },
  { label: '해촉', value: '해촉' },
  { label: '이동', value: '이동' },
  { label: '기타', value: '기타' },
];

// ────────────────────────────────────────
// 보증상태
// ────────────────────────────────────────
export const GUARANTEE_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '정상', value: '정상' },
  { label: '만기', value: '만기' },
  { label: '해지', value: '해지' },
];

// ────────────────────────────────────────
// 신청종류 (협회)
// ────────────────────────────────────────
export const ASSOC_REQUEST_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '개설', value: '개설' },
  { label: '변경', value: '변경' },
  { label: '폐점', value: '폐점' },
];

// ────────────────────────────────────────
// 지점상태 (협회)
// ────────────────────────────────────────
export const ASSOC_BRANCH_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '등록', value: 'T' },
  { label: '폐점', value: 'F' },
];

// ────────────────────────────────────────
// 직무구분 (직무담당 연락망)
// ────────────────────────────────────────
export const DUTY_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '총무', value: '총무' },
  { label: '지점장', value: '지점장' },
  { label: '설계매니저', value: '설계매니저' },
];

// ────────────────────────────────────────
// 재입사/전출입 신청구분
// ────────────────────────────────────────
export const REJOIN_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '재입사', value: '03' },
  { label: '전출', value: '01' },
  { label: '전입', value: '02' },
];

// 재입사/전출입 진행상태
// ────────────────────────────────────────
export const TRANSFER_PROGRESS_OPTIONS = [
  { label: '전체', value: '' },
  { label: '진행', value: '01' },
  { label: '완료', value: '02' },
  { label: '반려', value: '03' },
];

// ────────────────────────────────────────
// 납입방법 (ContractMaster.paymentCycle 기반)
// ────────────────────────────────────────
export const PAYMENT_CYCLE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '월납', value: '월납' },
  { label: '2월납', value: '2월납' },
  { label: '3월납', value: '3월납' },
  { label: '6월납', value: '6월납' },
  { label: '연납', value: '연납' },
  { label: '일시납', value: '일시납' },
];

// ────────────────────────────────────────
// 이관사유 (CollectionTransfer 관련)
// ────────────────────────────────────────
export const TRANSFER_REASON_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '퇴직', value: '퇴직' },
  { label: '조직변경', value: '조직변경' },
  { label: '수금인변경', value: '수금인변경' },
  { label: '기타', value: '기타' },
];

// ────────────────────────────────────────
// 민원유형 (RiskComplaintManagement.complaintCategory 기반)
// ────────────────────────────────────────
export const COMPLAINT_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '불완전판매', value: '불완전판매' },
  { label: '보험금지급', value: '보험금지급' },
  { label: '계약유지관리', value: '계약유지관리' },
  { label: '보험모집', value: '보험모집' },
  { label: '보험료', value: '보험료' },
  { label: '기타', value: '기타' },
];

// ────────────────────────────────────────
// 처리상태 (RiskComplaintManagement.progressStatus 기반)
// ────────────────────────────────────────
export const PROCESSING_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '접수', value: '접수' },
  { label: '처리중', value: '처리중' },
  { label: '완료', value: '완료' },
  { label: '반려', value: '반려' },
];

// ────────────────────────────────────────
// 자동차 계약 상태
// ────────────────────────────────────────
export const AUTO_CONTRACT_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '유지', value: '유지' },
  { label: '만기', value: '만기' },
  { label: '해지', value: '해지' },
  { label: '갱신대기', value: '갱신대기' },
];

// ────────────────────────────────────────
// 자동차 구분
// ────────────────────────────────────────
export const AUTO_CATEGORY_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '입금', value: '입금' },
  { label: '출금', value: '출금' },
  { label: '배서', value: '배서' },
];

// ────────────────────────────────────────
// 자동차 차종구분
// ────────────────────────────────────────
export const AUTO_VEHICLE_CATEGORY_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '승용', value: '승용' },
  { label: '승합', value: '승합' },
  { label: '화물', value: '화물' },
  { label: '특수', value: '특수' },
  { label: '이륜', value: '이륜' },
];

// ────────────────────────────────────────
// 자동차 보험구분 (보종)
// ────────────────────────────────────────
export const AUTO_INSURANCE_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '종합보험', value: '종합보험' },
  { label: '책임보험', value: '책임보험' },
  { label: '의무보험', value: '의무보험' },
];

// ────────────────────────────────────────
// 자동차 접수유형
// ────────────────────────────────────────
export const AUTO_RECEPTION_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '신규', value: '신규' },
  { label: '갱신', value: '갱신' },
];

// ────────────────────────────────────────
// 자료종류 (Auto 기초자료)
// ────────────────────────────────────────
export const AUTO_DATA_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '차량정보', value: '차량정보' },
  { label: '요율정보', value: '요율정보' },
  { label: '특약정보', value: '특약정보' },
  { label: '할인할증', value: '할인할증' },
];

// ────────────────────────────────────────
// 교육 관련 (Compliance 교육)
// ────────────────────────────────────────
export const EDUCATION_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '법정의무교육', value: '법정의무교육' },
  { label: '직무교육', value: '직무교육' },
  { label: '윤리교육', value: '윤리교육' },
  { label: '상품교육', value: '상품교육' },
  { label: '보수교육', value: '보수교육' },
  { label: '기타', value: '기타' },
];

export const COMPLETION_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '이수', value: '이수' },
  { label: '미이수', value: '미이수' },
];

export const COURSE_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '진행중', value: '진행중' },
  { label: '완료', value: '완료' },
  { label: '예정', value: '예정' },
  { label: '취소', value: '취소' },
];

// ────────────────────────────────────────
// 불완전판매 유형
// ────────────────────────────────────────
export const INCOMPLETE_SALES_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '자필서명 누락', value: '자필서명누락' },
  { label: '설명의무 미이행', value: '설명의무미이행' },
  { label: '적합성원칙 위반', value: '적합성원칙위반' },
  { label: '적정성원칙 위반', value: '적정성원칙위반' },
  { label: '기타', value: '기타' },
];

export const INCOMPLETE_SALES_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '발생', value: '발생' },
  { label: '조치완료', value: '조치완료' },
  { label: '조치중', value: '조치중' },
];

// ────────────────────────────────────────
// 감시항목/모니터링 관련
// ────────────────────────────────────────
export const MONITORING_ITEM_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '대량해지', value: '대량해지' },
  { label: '대량실효', value: '대량실효' },
  { label: '자기계약', value: '자기계약' },
  { label: '중복계약', value: '중복계약' },
  { label: '고액실효', value: '고액실효' },
  { label: '월말집중', value: '월말집중' },
];

export const MONITORING_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '정상', value: '정상' },
  { label: '주의', value: '주의' },
  { label: '경고', value: '경고' },
  { label: '위험', value: '위험' },
];

// ────────────────────────────────────────
// 집중관리 (HighAmountLapse 등)
// ────────────────────────────────────────
export const PROGRESS_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '미처리', value: '미처리' },
  { label: '처리중', value: '처리중' },
  { label: '처리완료', value: '처리완료' },
];

export const YES_NO_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '예', value: 'Y' },
  { label: '아니오', value: 'N' },
];

export const PENALTY_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '해당', value: '해당' },
  { label: '비해당', value: '비해당' },
];

// ────────────────────────────────────────
// 인사유의자 상태
// ────────────────────────────────────────
export const HR_CAUTION_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '등록', value: '등록' },
  { label: '해제', value: '해제' },
  { label: '관찰중', value: '관찰중' },
];

// ────────────────────────────────────────
// 점검 관련
// ────────────────────────────────────────
export const INSPECTION_ITEM_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '설명의무', value: '설명의무' },
  { label: '청약서류', value: '청약서류' },
  { label: '적합성진단', value: '적합성진단' },
  { label: '자필서명', value: '자필서명' },
  { label: '기타', value: '기타' },
];

export const INSPECTION_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '정기점검', value: '정기점검' },
  { label: '수시점검', value: '수시점검' },
  { label: '특별점검', value: '특별점검' },
];

export const INSPECTION_RESULT_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '양호', value: '양호' },
  { label: '보통', value: '보통' },
  { label: '미흡', value: '미흡' },
  { label: '심각', value: '심각' },
];

// ────────────────────────────────────────
// 제재 관련
// ────────────────────────────────────────
export const SANCTION_INSTITUTION_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '금융감독원', value: '금융감독원' },
  { label: '금융위원회', value: '금융위원회' },
  { label: '보험협회', value: '보험협회' },
  { label: '기타', value: '기타' },
];

export const SANCTION_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '과태료', value: '과태료' },
  { label: '과징금', value: '과징금' },
  { label: '영업정지', value: '영업정지' },
  { label: '등록취소', value: '등록취소' },
  { label: '경고', value: '경고' },
  { label: '주의', value: '주의' },
  { label: '기타', value: '기타' },
];

export const SANCTION_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '진행중', value: '진행중' },
  { label: '완료', value: '완료' },
  { label: '해제', value: '해제' },
];

// ────────────────────────────────────────
// 조치유형 (자체조치결과)
// ────────────────────────────────────────
export const ACTION_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '시정조치', value: '시정조치' },
  { label: '주의', value: '주의' },
  { label: '경고', value: '경고' },
  { label: '감봉', value: '감봉' },
  { label: '해촉', value: '해촉' },
  { label: '기타', value: '기타' },
];

// ────────────────────────────────────────
// RMS 관련
// ────────────────────────────────────────
export const RMS_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '평가완료', value: '평가완료' },
  { label: '평가중', value: '평가중' },
  { label: '미평가', value: '미평가' },
];

export const RMS_GRADE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: 'A', value: 'A' },
  { label: 'B', value: 'B' },
  { label: 'C', value: 'C' },
  { label: 'D', value: 'D' },
  { label: 'E', value: 'E' },
];

export const INDICATOR_GROUP_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '영업관리', value: '영업관리' },
  { label: '불완전판매', value: '불완전판매' },
  { label: '민원관리', value: '민원관리' },
  { label: '계약유지', value: '계약유지' },
  { label: '준법감시', value: '준법감시' },
];

// ────────────────────────────────────────
// 보류여부 (Accounting)
// ────────────────────────────────────────
export const HOLD_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '보류', value: 'Y' },
  { label: '정상', value: 'N' },
];

// ────────────────────────────────────────
// 사용유무
// ────────────────────────────────────────
export const USE_YN_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '사용', value: 'Y' },
  { label: '미사용', value: 'N' },
];

// ────────────────────────────────────────
// 팝업 관련
// ────────────────────────────────────────
export const POPUP_TYPE_OPTIONS = [
  { label: '선택', value: '' },
  { label: '레이어팝업', value: 'layer' },
  { label: '윈도우팝업', value: 'window' },
];

export const POPUP_CLOSE_TYPE_OPTIONS = [
  { label: '선택', value: '' },
  { label: '오늘하루닫기', value: 'today' },
  { label: '일주일닫기', value: 'week' },
  { label: '닫기만', value: 'close' },
];

// ────────────────────────────────────────
// 사업단 목록 (Organization 기반)
// ────────────────────────────────────────
export const BUSINESS_UNIT_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '1사업단', value: 'BU01' },
  { label: '2사업단', value: 'BU02' },
  { label: '3사업단', value: 'BU03' },
  { label: '4사업단', value: 'BU04' },
  { label: '5사업단', value: 'BU05' },
];

// ────────────────────────────────────────
// Admin: 설계사 상태
// ────────────────────────────────────────
export const PLANNER_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '활동', value: '활동' },
  { label: '휴면', value: '휴면' },
  { label: '해촉', value: '해촉' },
  { label: '대기', value: '대기' },
];

// ────────────────────────────────────────
// Admin: 승인 상태
// ────────────────────────────────────────
export const APPROVAL_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '대기', value: '대기' },
  { label: '승인', value: '승인' },
  { label: '반려', value: '반려' },
];

// ────────────────────────────────────────
// Admin: 요청 유형
// ────────────────────────────────────────
export const REQUEST_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '신규등록', value: '신규등록' },
  { label: '정보변경', value: '정보변경' },
  { label: '재등록', value: '재등록' },
];

// ────────────────────────────────────────
// Admin: 상품 카테고리
// ────────────────────────────────────────
export const PRODUCT_CATEGORY_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '종신보험', value: '종신보험' },
  { label: '건강보험', value: '건강보험' },
  { label: '연금보험', value: '연금보험' },
  { label: '저축보험', value: '저축보험' },
  { label: '변액보험', value: '변액보험' },
];

// ────────────────────────────────────────
// Admin: 서비스 유형 (컨시어지)
// ────────────────────────────────────────
export const SERVICE_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '세무상담', value: '세무상담' },
  { label: '법률상담', value: '법률상담' },
  { label: '부동산상담', value: '부동산상담' },
  { label: '건강검진', value: '건강검진' },
  { label: '기타', value: '기타' },
];

// ────────────────────────────────────────
// Admin: 강의 카테고리
// ────────────────────────────────────────
export const LECTURE_CATEGORY_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '상품교육', value: '상품교육' },
  { label: '영업스킬', value: '영업스킬' },
  { label: '법정교육', value: '법정교육' },
  { label: '리더십', value: '리더십' },
  { label: '온라인', value: '온라인' },
];

// ────────────────────────────────────────
// Admin: 포인트 유형
// ────────────────────────────────────────
export const POINT_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '실적포인트', value: '실적포인트' },
  { label: '교육포인트', value: '교육포인트' },
  { label: '이벤트포인트', value: '이벤트포인트' },
  { label: '차감', value: '차감' },
];

// ────────────────────────────────────────
// Admin: 지급 유형
// ────────────────────────────────────────
export const PAYMENT_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: 'DB수수료', value: 'DB수수료' },
  { label: '성과급', value: '성과급' },
  { label: '포인트환급', value: '포인트환급' },
  { label: '기타', value: '기타' },
];

// ────────────────────────────────────────
// Admin: 게시판 카테고리
// ────────────────────────────────────────
export const BOARD_CATEGORY_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '일반', value: '일반' },
  { label: '중요', value: '중요' },
  { label: '이벤트', value: '이벤트' },
  { label: '시스템', value: '시스템' },
];

// ────────────────────────────────────────
// Admin: FAQ 카테고리
// ────────────────────────────────────────
export const FAQ_CATEGORY_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '가입/탈퇴', value: '가입/탈퇴' },
  { label: '수수료', value: '수수료' },
  { label: '상품', value: '상품' },
  { label: '시스템', value: '시스템' },
  { label: '기타', value: '기타' },
];

// ────────────────────────────────────────
// Admin: 관리자 역할
// ────────────────────────────────────────
export const ADMIN_ROLE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '슈퍼관리자', value: '슈퍼관리자' },
  { label: '일반관리자', value: '일반관리자' },
  { label: '운영자', value: '운영자' },
  { label: '뷰어', value: '뷰어' },
];

// ────────────────────────────────────────
// Admin: 로그 액션
// ────────────────────────────────────────
export const LOG_ACTION_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '로그인', value: '로그인' },
  { label: '조회', value: '조회' },
  { label: '등록', value: '등록' },
  { label: '수정', value: '수정' },
  { label: '삭제', value: '삭제' },
  { label: '다운로드', value: '다운로드' },
];

// ────────────────────────────────────────
// 협회 개설/변경/폐점 신청 관련
// ────────────────────────────────────────

// 신청회차
export const ASSOC_INSTALLMENT_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '1차', value: '1' },
  { label: '2차', value: '2' },
];

// 처리상세
export const ASSOC_PROCESSING_DETAIL_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '개설(등기신청)', value: '개설(등기신청)' },
  { label: '개설(재신청)', value: '개설(재신청)' },
  { label: '지점명(등기)', value: '지점명(등기)' },
  { label: '주소(등기)', value: '주소(등기)' },
  { label: '지점장', value: '지점장' },
  { label: '지점전화번호', value: '지점전화번호' },
  { label: '폐점(등기신청)', value: '폐점(등기신청)' },
];

// 상태(본사)
export const ASSOC_HEAD_OFFICE_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '신청', value: '신청' },
  { label: '본사승인', value: '본사승인' },
  { label: '반려', value: '반려' },
];

// 상태(등기)
export const ASSOC_REGISTRATION_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '신청', value: '신청' },
  { label: '미신청', value: '미신청' },
  { label: '완료', value: '완료' },
  { label: '반려', value: '반려' },
];

// 상태(협회)
export const ASSOC_ASSOCIATION_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '신청', value: '신청' },
  { label: '완료', value: '완료' },
  { label: '반려', value: '반려' },
];

// ────────────────────────────────────────
// 연월 생성 유틸리티
// ────────────────────────────────────────
// ────────────────────────────────────────
// 연도 옵션 생성
// ────────────────────────────────────────
export function generateYearOptions(yearsBack: number = 6): { label: string; value: string }[] {
  const now = new Date();
  const options: { label: string; value: string }[] = [];
  for (let i = 0; i < yearsBack; i++) {
    const year = now.getFullYear() - i;
    options.push({ label: `${year}년`, value: String(year) });
  }
  return options;
}

// ────────────────────────────────────────
// 월 옵션 (전체 포함)
// ────────────────────────────────────────
export const MONTH_OPTIONS = [
  { label: '-전체-', value: '' },
  ...Array.from({ length: 12 }, (_, i) => ({
    label: `${i + 1}월`,
    value: String(i + 1).padStart(2, '0'),
  })),
];

// ────────────────────────────────────────
// 봉사료 구분
// ────────────────────────────────────────
export const COMMISSION_RATE_TYPE_OPTIONS = [
  { label: '전체', value: 'all' },
  { label: '봉', value: 'commission' },
  { label: '급3', value: 'grade3' },
  { label: '급5', value: 'grade5' },
];

// ────────────────────────────────────────
// 해약구분
// ────────────────────────────────────────
export const CANCELLATION_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '해약', value: '해지' },
  { label: '실효', value: '실효' },
  { label: '철회', value: '철회' },
];

// ────────────────────────────────────────
// 연월 생성 유틸리티
// ────────────────────────────────────────
export function generateYearMonthOptions(monthsBack: number = 24): { label: string; value: string }[] {
  const options: { label: string; value: string }[] = [];
  const now = new Date();
  for (let i = 0; i < monthsBack; i++) {
    const d = new Date(now.getFullYear(), now.getMonth() - i, 1);
    const yyyy = d.getFullYear();
    const mm = String(d.getMonth() + 1).padStart(2, '0');
    const value = `${yyyy}${mm}`;
    const label = `${yyyy}년 ${mm}월`;
    options.push({ label, value });
  }
  return options;
}
