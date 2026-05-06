/**
 * 이달의 추천 상품 데이터 — 메가라이프 5월 메가상품전략 기준 (2026.05.04 배포).
 *
 * 출처: `5월 메가상품전략 (05.04일배포).pdf` 및 보험사별 GA소식지 26.05월호.
 * 카테고리 매핑은 보장 분석의 부족 영역(coverage-matrix)과 연결되어
 * 상단 "보장 갭 매칭" 섹션에서 동적으로 매칭됩니다.
 *
 * 자료 갱신: 매월 보험사 소식지 배포 후 본 파일 업데이트 필요.
 */

export type ProductCategory =
  | '암'         // 암 진단/치료 보장
  | '심뇌혈관'    // 심장·뇌
  | '치매간병'    // 치매·간병·요양
  | '실손'        // 실손형 의료비
  | '건강종합'    // 종합 건강 (질병/상해 통합)
  | '운전자'      // 운전자
  | '여성건강'    // 여성 특화
  | '어린이'      // 어린이 보장
  | '종신'        // 종신·사망
  | '연금'        // 연금·자산
  | '상해'        // 상해 통합
  ;

export interface MonthlyProduct {
  /** 고유 ID */
  id: string;
  /** 보험사명 */
  company: string;
  /** 생명/손해 */
  companyType: '생명' | '손해';
  /** 상품명 */
  name: string;
  /** 신상품 여부 */
  isNew?: boolean;
  /** 출시일 (YYYY-MM-DD 또는 표시용 텍스트) */
  releaseDate?: string;
  /** 한 줄 핵심 강점 */
  highlight: string;
  /** 주요 보장 (3~4개) */
  features: string[];
  /** 보험료 예시 (있을 때만) */
  premiumExample?: string;
  /** 매칭 카테고리 */
  categories: ProductCategory[];
  /** 강조 뱃지 라벨 (예: "이달의 신상품", "암 보장 강화", "치매·간병") */
  badge: string;
}

export const MONTHLY_PRODUCTS: MonthlyProduct[] = [
  // ───────── 신상품 (5월) ─────────
  {
    id: 'samsung-family-health-2605',
    company: '삼성생명', companyType: '생명',
    name: '가족대표 건강보험',
    isNew: true, releaseDate: '2026-05-12',
    highlight: '암치료 초기집중 + 2대진단/순환계 통합 보장',
    features: [
      '암진단 후 입원수술비, 2대 진단·순환계 통합',
      '비급여 암 올인원 플랜 (표적/면역/로봇 + 비급여 수술/약물/방사선)',
      '가족결합 할인 0% 추가, 형제자매도 대상',
      '유병력자 인수 — 고지갯수 무제한, 대기기간 없음',
    ],
    badge: '이달의 신상품',
    categories: ['건강종합', '암', '심뇌혈관'],
  },
  {
    id: 'hanwha-young-3035',
    company: '한화생명', companyType: '생명',
    name: '영사모 든든 건강플러스 보험',
    isNew: true, releaseDate: '2026-05-12',
    highlight: '0~35세 전용 건강보험, 5.10.5 갱신형, 100% 환급',
    features: [
      '355 간편고지, 5.10.5 건강고지 선택',
      '100% 환급률, 9대납별',
      '무감액·무면책 바로 보장',
    ],
    badge: '이달의 신상품',
    categories: ['건강종합'],
  },
  {
    id: 'shinhan-refill-2605',
    company: '신한라이프', companyType: '생명',
    name: '리필종신보험',
    isNew: true, releaseDate: '2026-05-07',
    highlight: '암 진단 시 가입금액 100% 지급 + 사망보험금 그대로',
    features: [
      '암 진단 시 진단비 + 사망보험금 가입금액 100%로 리필',
      '해약환급률 최대 115.4% (10년납, 집중납입형)',
      '가입 후 5년 위암 진단 시 암진단비 2천만원',
    ],
    premiumExample: '월 378,460원 (1납입형)',
    badge: '이달의 신상품',
    categories: ['종신', '암'],
  },
  {
    id: 'kb-3105-2605',
    company: 'KB라이프', companyType: '생명',
    name: '딱좋은 건강보험 3.10.5 / 5.10.5 갱신형',
    isNew: true, releaseDate: '2026-05',
    highlight: '갱신형 출시, 통합암진단비 6천 + 항암방사선/약물 4천',
    features: [
      '3.10.5 간편고지 / 5.10.5 건강고지',
      '갱신형 10/20/30년 만기 추가',
      '재해장해보장 위험직 4급 3억, 5급 4억',
      '암검사 진단·치료 8종 갱신형 특약 30년',
    ],
    badge: '이달의 신상품',
    categories: ['건강종합', '암'],
  },
  {
    id: 'miraeasset-mcare-2605',
    company: '미래에셋', companyType: '생명',
    name: 'M-케어 건강보험 355간편고지 갱신형',
    isNew: true, releaseDate: '2026-05',
    highlight: '간편고지 5년 이내 입원·수술, 갱신 만기 10/20/30년',
    features: [
      '5대 실손 공백 비급여 입원+간병 보장',
      '암 검사~치료 + 암 복합치료비 최대 2천',
      '뇌허 진단비 5천 + 특정순환계 통합 5천',
    ],
    badge: '이달의 신상품',
    categories: ['건강종합', '심뇌혈관'],
  },
  {
    id: 'db-life-cancer-high5',
    company: 'DB생명', companyType: '생명',
    name: '생활비 암보험 하이파이브',
    isNew: true, releaseDate: '2026-05',
    highlight: '암생활비 주계약 100만원 (최대 5년) + 종합병원 암주치 70% 선지급',
    features: [
      '일반/간편심사형(3.10.5)',
      '종합병원 항암 복합치료 — 항암약물치료 + 항암방사선 연간 한도 보장',
      '백년친구 700 — 사망보장과 암주요치료비 보장 통합',
    ],
    badge: '이달의 신상품',
    categories: ['암'],
  },
  {
    id: 'db-son-godangji',
    company: 'DB손보', companyType: '손해',
    name: '나에게 맞춘 고.당.지',
    isNew: true, releaseDate: '2026-05-04',
    highlight: '고혈압·당뇨·고지혈증 7가지 플랜, 초경증간편 18% Down',
    features: [
      '80~90세 만기 가입 후 무사고로 100세까지 연장',
      '암·순환계 1회 주는 생활비 (1가지 치료만 받아도)',
      '비갱신 비급여 암치료 플랜 100세까지 보험료 인상 없음',
    ],
    badge: '이달의 신상품',
    categories: ['건강종합', '암', '심뇌혈관'],
  },
  {
    id: 'heungkuk-triple-double',
    company: '흥국생명', companyType: '생명',
    name: '두번 미리받는 트리플더블업종신',
    isNew: true, releaseDate: '2026-05',
    highlight: '첫째 3대질병 100% + 둘째 중증9대질병 90% + 납입면제',
    features: [
      '간편고지 및 신담보 탑재 리뉴얼',
      '납입 완료 시 환급률 100%',
      '8만원 초과 보험료 50% 할인 (최대 5천원)',
    ],
    badge: '이달의 신상품',
    categories: ['종신', '암'],
  },
  {
    id: 'metlife-dollar-pension',
    company: '메트라이프', companyType: '생명',
    name: '(무) 오로지 연금을 위한 달러연금보험',
    isNew: true, releaseDate: '2026-04',
    highlight: '공시이율 연 4.66% (타사 평균 2.4%대), 3번의 안전장치',
    features: [
      '7년 100% / 10년 130% / 연금개시 130% 적립금 보증',
      '0~70세, 무진단/무심사, 저축성 연금',
      '비변액 연금, 추가납입, 원화 고정납입 가능',
    ],
    badge: '이달의 신상품',
    categories: ['연금'],
  },
  {
    id: 'nh-care-yoyang',
    company: '농협생명', companyType: '생명',
    name: 'NH올원더풀 간병안심요양보험',
    isNew: true, releaseDate: '2026-05-08',
    highlight: '간병인 사용일당 일 최대 20만원, 181일 이상 담보 출시',
    features: [
      '입원 간병인 사용 1일당 최대 20만원',
      '장기요양 1~5등급 방문 30, 복합재가 70',
      '장기요양~인지 복지용구 10',
    ],
    badge: '이달의 신상품',
    categories: ['치매간병'],
  },
  {
    id: 'kb-son-simple',
    company: 'KB손보', companyType: '손해',
    name: 'Simple한 유병자보험 (3N? 간편보험)',
    isNew: true, releaseDate: '2026-05',
    highlight: '간편 가입 유병자 종합보험, 출시 예정',
    features: [
      '365일 자기부담없는 간병인 지원 일당',
      '간병인지원 일당 181~365일 + 간병인요양병 365일',
      '간병인 지원서비스 KB헬스케어 1522-8213',
    ],
    badge: '이달의 신상품',
    categories: ['건강종합', '치매간병'],
  },

  // ───────── 카테고리별 추천 상품 (보장 갭 매칭용) ─────────

  // 암 보장 강화
  {
    id: 'meritz-2dae-cancer',
    company: '메리츠화재', companyType: '손해',
    name: '2대 치단비 + 비급여 암 통합치료',
    highlight: '2대 진단비 최고 3천 + 매년 치료비 4천 (매년·만기)',
    features: [
      '2대 진단 시 진단비 + 매년 치료비 (혈전용해, 혈전제거 카테터)',
      '비급여 암 통합치료비 — 면역표적 7천, 표적 4천, 양성자 4천',
      '암 생활비 매년 만기보장 — 수술/항암방사선/약물 2가지 시 최대 2천',
    ],
    premiumExample: '60세 남녀 약 1만원대 (실속형 3천)',
    badge: '암 보장 강화',
    categories: ['암'],
  },
  {
    id: 'heungkuk-cancer-platinum',
    company: '흥국화재', companyType: '손해',
    name: '암 통합치료 플래티넘 월렛',
    highlight: '비급여 암주요치료비 + 생활비 (1회 치료부터 보장)',
    features: [
      '치료별 각 연 1회 보장 (수술 회당, 방사선/약물 연간 1회)',
      '상급종합병원 암주요치료 생활비 매월 100만원, 5년간 최대 6천',
      '암진단비 5년간 매월 지급형',
    ],
    badge: '암 보장 강화',
    categories: ['암'],
  },
  {
    id: 'aig-pancreas',
    company: 'AIG손보', companyType: '손해',
    name: 'AIG 췌장암 플랜',
    highlight: '췌장암 진단 5천 + 수술비 1천 + 항암방사선 1천',
    features: [
      '3N5 플러스 간편건강보험 — 췌장암 담보 4종',
      '암 후유장해 3-100% 2천',
      '암 간병인 사용일당 (요양병원 제외) 20만원',
    ],
    badge: '췌장·고난도암',
    categories: ['암'],
  },

  // 심뇌혈관
  {
    id: 'hanwha-signature-h',
    company: '한화생명', companyType: '생명',
    name: '시그니처H통합보험',
    highlight: '비급여 암주치 8천 + 인공디스크 5백, 카티스템/카티라이프',
    features: [
      '카티스템 2,380 / 카티라이프 1,500',
      '뇌심진단 및 치료비 — 주요치료 순환계 52개 보장, 중환자실',
      '비급여 통치 업계 최고 한도 8천',
    ],
    badge: '심뇌·암 통합',
    categories: ['심뇌혈관', '암'],
  },
  {
    id: 'lina-circulatory',
    company: '라이나손보', companyType: '손해',
    name: '통합순환계 주요치료비',
    highlight: '61개 코드, 연간 최대 1.05억원 보장',
    features: [
      '수술 / 혈전용해 / 혈전제거 각 3천, 중환자실 1.5천',
      '암통합치료비 생활비 — 연간 통합치료 2회 이상 시 연간 1회 최대 3천',
      '더핏간편한 나만의 종합보험',
    ],
    badge: '심뇌혈관 강화',
    categories: ['심뇌혈관'],
  },
  {
    id: 'lina-life-circulatory',
    company: '라이나생명', companyType: '생명',
    name: '순환계 질환 II 통합 1천만원',
    highlight: '무연계, 뇌/허/부정맥/심부전 진단',
    features: [
      '부정맥 진단비 700 — 특정심장 3백, 순환계II 3종 2백',
      '순환계질환 주요치료 — 5월 한도 상향 3천 (순환계II, 연 1회)',
      '통합심뇌혈관 + 순환계주치 — 혈전용해+혈전제거+중환자 8,500',
    ],
    badge: '심뇌혈관 강화',
    categories: ['심뇌혈관'],
  },

  // 치매·간병
  {
    id: 'hanwha-dementia-plus',
    company: '한화생명', companyType: '생명',
    name: '치매담은 간병플러스',
    highlight: '레켐비 2,500 + 납기 무관 75세까지 가입 가능',
    features: [
      '3.0.5도 차등 없이 주계약 최대 10억원',
      '30/50/100 보험료 플랜 — 원하는 보험료 설계 가능',
      '10년납 110% 여성 환급형, 75세까지 레켐비 2천5백만원 가입 가능',
    ],
    badge: '치매·간병 보강',
    categories: ['치매간병'],
  },
  {
    id: 'nh-dementia',
    company: '농협생명', companyType: '생명',
    name: 'NH올원더풀 기억안심 치매보험',
    highlight: '표적치매 최대 3,240만원 (5.8 개정)',
    features: [
      '치매생활자금 경도부터 지급, 급여치매 최대 20',
      '종합병원 치매통원 회당 5',
      '간병플러스 H간병 — 비급여 암주치 8천 (수술/항암방사선/약물)',
    ],
    badge: '치매·간병 보강',
    categories: ['치매간병'],
  },
  {
    id: 'hyundai-parents',
    company: '현대해상', companyType: '손해',
    name: '부모님 플랜 (경증치매·중증간병)',
    highlight: '레켐비 2,200만원 + 1인실 60 + 중증간병인 20',
    features: [
      '치매 주요치료비 최저보험료 조건 폐지 — 50세 이하한',
      '1인실 60, 60세 5만원대',
      '60대~70대 부모님 종합플랜',
    ],
    premiumExample: '60세 5만원대',
    badge: '부모님 보장',
    categories: ['치매간병'],
  },
  {
    id: 'samsung-life-5070',
    company: '삼성생명', companyType: '생명',
    name: '5070 레켐비 플랜',
    highlight: '레켐비 2,200만원 + 치매 검사·치료 플랜',
    features: [
      '치매 검사·진단·치료 플랜',
      '월 1~4만원대 보험료 (50~70대)',
      '청춘대표 일상생활보장 — 종수술/양성수술/질병수술/생활재해',
    ],
    premiumExample: '월 1~4만원대',
    badge: '5070 부모님',
    categories: ['치매간병'],
  },

  // 실손
  {
    id: 'hyundai-5g-silsohn',
    company: '현대해상', companyType: '손해',
    name: '5세대 실손보험 (5.6 출시)',
    isNew: true, releaseDate: '2026-05-06',
    highlight: '4세대 실손 이것만 알자, 통원 20만원, 비급여 비중증 자부담',
    features: [
      '남자 전립선암, 여자 유방암 통원(=암 치료당) 플랜 50세 남녀 2만원대',
      '비중증/비급여 플랜 — 질병수술 + 특정질환 로봇수술 + 간병인',
      '입원 플랜 7만원대',
    ],
    badge: '5세대 실손',
    categories: ['실손'],
  },
  {
    id: 'kb-son-5gigan',
    company: 'KB손보', companyType: '손해',
    name: '5대기관 주요치료비 완성',
    highlight: '간 15개 + 폐 12개 + 신장 3개 (코드별)',
    features: [
      '1천만원 가입 시 간보장 예 — 알코올성 질환 수술 2백, 중환자실 4백, 에크모 1천',
      '플러스 운전자 상해보험 — 검사·치료·수술 통합 관절통합 치료비',
      '5.10.10 Young 플러스 건강보험',
    ],
    badge: '주요장기 치료',
    categories: ['실손', '건강종합'],
  },

  // 종신/연금
  {
    id: 'kyobo-k-value',
    company: '교보생명', companyType: '생명',
    name: '교보K-밸류업종신보험',
    highlight: '환급률 7년 100%, 20년 108.5%, 사망 7년 19,487 / 20년 64,245',
    features: [
      '베이직형 / 라이트형 (다양한 환급 유형)',
      '일반종신, 적립형 전환, 생활자금 전환, 장기요양 전환',
      '교보 K-실손 종신보험 (5년납 기준 5년 시 99.5%, 10년 차 120.2%)',
    ],
    badge: '종신·자산',
    categories: ['종신'],
  },
  {
    id: 'kb-life-pension',
    company: 'KB라이프', companyType: '생명',
    name: 'KB트리플 / 넥스트 레벨업 연금보험',
    highlight: '7년/10년 적립금 UP, 20년 확정 연금형 플랜',
    features: [
      'KB트리플 — 7년, 10년 연금개시시점에 적립금 UP',
      'KB넥스트 — 두번의 적립액 최저보증',
      '20년 확정 연금형 플랜',
    ],
    badge: '연금·노후',
    categories: ['연금'],
  },

  // 운전자
  {
    id: 'hyundai-hicar',
    company: '현대해상', companyType: '손해',
    name: '하이카운전자누구나 관절플랜',
    highlight: '5월 활동 플랜 추천, 5.6 출시 20~70세, 업계누적 제외',
    features: [
      '61~70세 관절담보 가입금액 상향',
      '질병/상해 인공관절(전치환) 최대 425/475',
      '굿앤굿 2040 타겟매칭 — 활동형 주말, 스트레스 K직장인, 어린자녀 가장',
    ],
    badge: '운전자·관절',
    categories: ['운전자', '건강종합'],
  },
  {
    id: 'db-driver',
    company: 'DB손보', companyType: '손해',
    name: '교통사고 변호사 비용 + 변호사 상담비용',
    highlight: '교통사고 변호사 컨설팅 비용 (자가용) 실손형',
    features: [
      '교통사고 변호사 상담비용 (실손)',
      '변호사 자문비용',
      '간병인 사용일당 (20만원) 플랜 유지',
    ],
    badge: '운전자',
    categories: ['운전자'],
  },

  // 여성건강
  {
    id: 'hanwha-son-women',
    company: '한화손보', companyType: '손해',
    name: '시그니처 여성건강보험 (난임)',
    highlight: '쌍둥이 출산 시 최대 2,010만원',
    features: [
      '쌍둥이 출산 — 임신지원 50, 출산지원 4백, 제왕절개 1백',
      '난임 치료 최대 870 — 난임 진단비 20, 난임 치료비 650, 착상검사 2백',
      '암 및 순환계 최대 8천 — 암주치 4,500, 유사암 7백, 순주치 3,500',
    ],
    badge: '여성·임신·출산',
    categories: ['여성건강', '암'],
  },
  {
    id: 'hana-son-women',
    company: '하나손보', companyType: '손해',
    name: '여성 암통합 강화',
    highlight: '삼중음성유방암 진단비 최대 3천 (공통 2천)',
    features: [
      '유방·갑상선 조직병리진단비 각 40, 여성특정 질병수술비 40',
      '유방절제수술비 100→300, 유방암 및 남여생식기암 진단 일반암 대비 2배',
      '5종 수술비 1/2종 각 50, 치매간병보험 (간편심사형 출시) 표적치매약물 회당 100',
    ],
    badge: '여성암',
    categories: ['여성건강', '암'],
  },
];

/**
 * 매트릭스 카테고리(coverage-matrix) → ProductCategory 매핑.
 * 보장 갭이 큰 매트릭스 카테고리에서 추천 상품 카테고리를 찾을 때 사용.
 */
export const MATRIX_TO_PRODUCT_CATEGORY: Record<string, ProductCategory[]> = {
  '사망': ['종신'],
  '장해·간병': ['치매간병'],
  '암': ['암'],
  '뇌': ['심뇌혈관'],
  '심장': ['심뇌혈관'],
  '의료비': ['실손'],
  '입원비': ['실손', '건강종합'],
  '수술비': ['건강종합'],
  '운전자': ['운전자'],
  '주택/생활': ['치매간병'],
};

/** 신상품만 필터 (이달의 신상품 라인업용) */
export function getNewProducts(): MonthlyProduct[] {
  return MONTHLY_PRODUCTS.filter((p) => p.isNew);
}

/** 카테고리에 속한 상품 조회 */
export function getProductsByCategory(category: ProductCategory): MonthlyProduct[] {
  return MONTHLY_PRODUCTS.filter((p) => p.categories.includes(category));
}
