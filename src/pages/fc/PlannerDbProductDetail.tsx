import { useEffect, useMemo, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { TossPaymentsWidgets } from '@tosspayments/tosspayments-sdk';
import { PlannerTopBar } from '../../components/fc';
import { ChevronLeftIcon, ChevronRightIcon } from '../../components/shared/icons';
import { useAuth } from '../../contexts/AuthContext';
import { usePlannerCart } from '../../contexts/PlannerCartContext';
import { plannerApi } from '../../api/100_planner';
import { mountPaymentWidgets, requestPayment, ANONYMOUS } from '../../utils/tossPaymentsWidget';

interface Feature {
  icon: string;
  image?: string;
  title: string;
  desc: string;
  tone: 'blue' | 'amber' | 'green';
}

interface DataField {
  icon: string;
  image?: string;
  label: string;
}

interface AgeBucket {
  label: string;
  pct: number;
  active?: boolean;
}

export interface ProductDetailData {
  slug: string;
  title: string;
  breadcrumbName: string;
  tags: string[];
  description: string;
  heroImage?: string;
  price: number;
  features: Feature[];
  dataFields: DataField[];
  ageDistribution: AgeBucket[];
  genderRatio: { male: number; female: number };
  analysisSummary: string;
  cautions: string[];
  reviews?: Review[];
  reviewAverage?: number;
  reviewCount?: number;
}

interface Review {
  rating: number;
  date: string;
  author: string;
  content: string;
}

export const PRODUCT_DETAILS: Record<string, ProductDetailData> = {
  megacare: {
    slug: 'megacare',
    title: '메가케어 DB',
    breadcrumbName: '메가케어 DB',
    tags: ['인기 상품', '높은 전환율'],
    description:
      '종합 건강 관리 및 의료비 보장 니즈가 있는 고관여 고객 데이터입니다.\n유병자 및 시니어 케어에 최적화된 DB를 만나보세요.',
    price: 22000,
    features: [
      { icon: 'favorite', title: '건강 관심 고객', desc: '건강검진 이력 보유 고객\n집중 타겟팅', tone: 'blue' },
      { icon: 'elderly', title: '시니어 최적화', desc: '50대 이상 시니어 고객\n의료비 보장 니즈 높음', tone: 'amber' },
      { icon: 'autorenew', title: '실시간 업데이트', desc: '최근 24시간 이내 유입된\n최신 DB만 선별 제공', tone: 'green' },
    ],
    dataFields: [
      { icon: 'person', label: '고객명' },
      { icon: 'phone_iphone', label: '휴대전화' },
      { icon: 'cake', label: '생년월일' },
      { icon: 'location_on', label: '거주 지역' },
      { icon: 'medical_services', label: '기존 보험' },
      { icon: 'event_available', label: '검진일' },
      { icon: 'business_center', label: '기존 보험사' },
      { icon: 'schedule', label: '상담 신청일' },
    ],
    ageDistribution: [
      { label: '40대', pct: 30 },
      { label: '50대', pct: 45, active: true },
      { label: '60대+', pct: 25 },
    ],
    genderRatio: { male: 45, female: 55 },
    analysisSummary: '50대 이상 여성 고객 비중이 높으며 건강 관리 관심도가 매우 높습니다.',
    cautions: [
      '제공되는 DB는 구매일로부터 7일간 열람 및 다운로드가 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의가 완료된 데이터만 제공됩니다.',
      '결번이나 중복 DB의 경우 3일 이내 신고 시 100% 포인트로 환급해 드립니다.',
      '구매한 데이터의 제3자 양도 및 재판매는 법적으로 금지되어 있습니다.',
    ],
  },
  daiku: {
    slug: 'daiku',
    title: '다큐상조 DB',
    breadcrumbName: '다큐상조 DB',
    tags: ['신규 입고', '프리미엄'],
    description:
      '고품격 상조 서비스 및 장례 준비에 관심 있는 고객 데이터입니다.\n40대 이상 가망 고객 확보에 최적화되어 있습니다.',
    price: 18500,
    features: [
      { icon: 'groups', title: '상조 서비스 특화', desc: '상조 상품에 관심 있는\n고객 집중 타겟팅', tone: 'blue' },
      { icon: 'family_restroom', title: '가족 관심군', desc: '가족 단위 상담이 가능한\n고객 데이터 보유', tone: 'amber' },
      { icon: 'autorenew', title: '실시간 업데이트', desc: '최근 24시간 이내 유입된\n최신 DB만 선별 제공', tone: 'green' },
    ],
    dataFields: [
      { icon: 'person', label: '고객명' },
      { icon: 'phone_iphone', label: '휴대전화' },
      { icon: 'cake', label: '생년월일' },
      { icon: 'location_on', label: '거주 지역' },
      { icon: 'family_restroom', label: '가족 구성원' },
      { icon: 'event_available', label: '문의 일자' },
      { icon: 'business_center', label: '관심 상품' },
      { icon: 'schedule', label: '상담 신청일' },
    ],
    ageDistribution: [
      { label: '40대', pct: 40, active: true },
      { label: '50대', pct: 35 },
      { label: '60대+', pct: 25 },
    ],
    genderRatio: { male: 55, female: 45 },
    analysisSummary: '40대 이상 남성 고객 비중이 높으며 가족 관련 상담 니즈가 강합니다.',
    cautions: [
      '제공되는 DB는 구매일로부터 7일간 열람 및 다운로드가 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의가 완료된 데이터만 제공됩니다.',
      '결번이나 중복 DB의 경우 3일 이내 신고 시 100% 포인트로 환급해 드립니다.',
      '구매한 데이터의 제3자 양도 및 재판매는 법적으로 금지되어 있습니다.',
    ],
  },
  refund: {
    slug: 'refund',
    title: '환급금 DB',
    breadcrumbName: '환급금 DB',
    tags: ['검증된 데이터', '높은 전환율'],
    description:
      '미수령 환급금 조회 및 신청 이력을 보유한 고객 데이터입니다.\n자산 관리에 높은 관심을 가진 고객을 만나보세요.',
    price: 11000,
    features: [
      { icon: 'payments', title: '환급금 관심 고객', desc: '미수령 보험금 조회 이력\n보유 고객 타겟팅', tone: 'blue' },
      { icon: 'account_balance', title: '자산 관심군', desc: '자산 관리 및 금융 상품에\n높은 관심도 보유', tone: 'amber' },
      { icon: 'autorenew', title: '실시간 업데이트', desc: '최근 24시간 이내 유입된\n최신 DB만 선별 제공', tone: 'green' },
    ],
    dataFields: [
      { icon: 'person', label: '고객명' },
      { icon: 'phone_iphone', label: '휴대전화' },
      { icon: 'cake', label: '생년월일' },
      { icon: 'location_on', label: '거주 지역' },
      { icon: 'payments', label: '조회 금액' },
      { icon: 'event_available', label: '조회 일자' },
      { icon: 'business_center', label: '기존 보험사' },
      { icon: 'schedule', label: '상담 신청일' },
    ],
    ageDistribution: [
      { label: '30대', pct: 25 },
      { label: '40대', pct: 40, active: true },
      { label: '50대+', pct: 35 },
    ],
    genderRatio: { male: 60, female: 40 },
    analysisSummary: '40대 남성 고객 비중이 높으며 금융 관심도가 매우 높습니다.',
    cautions: [
      '제공되는 DB는 구매일로부터 7일간 열람 및 다운로드가 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의가 완료된 데이터만 제공됩니다.',
      '결번이나 중복 DB의 경우 3일 이내 신고 시 100% 포인트로 환급해 드립니다.',
      '구매한 데이터의 제3자 양도 및 재판매는 법적으로 금지되어 있습니다.',
    ],
  },
  fingerprint: {
    slug: 'fingerprint',
    title: '지문적성 DB',
    breadcrumbName: '지문적성 DB',
    tags: ['교육 특화', '학부모 타겟'],
    description:
      '자녀 적성 검사 및 진로 상담 니즈가 있는 학부모 고객 데이터입니다.\n3040 학부모를 집중 타겟팅합니다.',
    price: 13000,
    features: [
      { icon: 'fingerprint', title: '적성 검사 특화', desc: '자녀 적성 검사에 관심 있는\n학부모 고객 타겟팅', tone: 'blue' },
      { icon: 'school', title: '교육 관심군', desc: '자녀 교육 및 진로 상담에\n높은 관심도 보유', tone: 'amber' },
      { icon: 'autorenew', title: '실시간 업데이트', desc: '최근 24시간 이내 유입된\n최신 DB만 선별 제공', tone: 'green' },
    ],
    dataFields: [
      { icon: 'person', label: '고객명' },
      { icon: 'phone_iphone', label: '휴대전화' },
      { icon: 'cake', label: '생년월일' },
      { icon: 'location_on', label: '거주 지역' },
      { icon: 'child_care', label: '자녀 연령' },
      { icon: 'event_available', label: '검사 희망일' },
      { icon: 'school', label: '관심 분야' },
      { icon: 'schedule', label: '상담 신청일' },
    ],
    ageDistribution: [
      { label: '30대', pct: 45, active: true },
      { label: '40대', pct: 40 },
      { label: '50대+', pct: 15 },
    ],
    genderRatio: { male: 30, female: 70 },
    analysisSummary: '30대 여성 고객 비중이 압도적으로 높으며 자녀 교육 관심도가 매우 높습니다.',
    cautions: [
      '제공되는 DB는 구매일로부터 7일간 열람 및 다운로드가 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의가 완료된 데이터만 제공됩니다.',
      '결번이나 중복 DB의 경우 3일 이내 신고 시 100% 포인트로 환급해 드립니다.',
      '구매한 데이터의 제3자 양도 및 재판매는 법적으로 금지되어 있습니다.',
    ],
  },
  charge: {
    slug: 'charge',
    title: '차금차금 DB',
    breadcrumbName: '차금차금 DB',
    tags: ['검증된 데이터', '높은 전환율'],
    description:
      '자동차 보험 만기 및 미지급 환급금 상담을 직접 요청한 고관여 고객 데이터입니다.\n단순 조회가 아닌 실제 상담 니즈가 있는 3040 오너 드라이버를 만나보세요.',
    heroImage: '/dbstore/charge_hero.png',
    price: 15000,
    features: [
      {
        icon: 'directions_car',
        image: '/dbstore/chr_car.png',
        title: '자동차 보험 특화',
        desc: '만기 1~2개월 전 갱신 시점이\n임박한 고객 집중 타겟팅',
        tone: 'blue',
      },
      {
        icon: 'account_balance',
        image: '/dbstore/chr_needs.png',
        title: '금융 니즈 보유',
        desc: '미지급금 및 숨은 보험금 조회\n이력이 있는 자산 관심군',
        tone: 'amber',
      },
      {
        icon: 'autorenew',
        image: '/dbstore/chr_real.png',
        title: '실시간 업데이트',
        desc: '최근 24시간 이내 유입된 최신\nDB만 선별하여 제공',
        tone: 'green',
      },
    ],
    dataFields: [
      { icon: 'person', image: '/dbstore/df_user.svg', label: '고객명' },
      { icon: 'phone_iphone', image: '/dbstore/df_phone.svg', label: '휴대전화' },
      { icon: 'cake', image: '/dbstore/df_cake.svg', label: '생년월일' },
      { icon: 'location_on', image: '/dbstore/df_pin.svg', label: '거주 지역' },
      { icon: 'directions_car', image: '/dbstore/df_car.svg', label: '소유 차종' },
      { icon: 'event_available', image: '/dbstore/df_expiry.svg', label: '보험 만기일' },
      { icon: 'business_center', image: '/dbstore/df_original.svg', label: '기존 보험사' },
      { icon: 'schedule', image: '/dbstore/df_clock.svg', label: '상담 신청일' },
    ],
    ageDistribution: [
      { label: '30대', pct: 35 },
      { label: '40대', pct: 45, active: true },
      { label: '50대+', pct: 20 },
    ],
    genderRatio: { male: 75, female: 25 },
    analysisSummary: '차량 소유 비율이 높은 3040 남성 고객 비중이 압도적으로 높습니다.',
    cautions: [
      '제공되는 DB는 구매일로부터 7일간 열람 및 다운로드가 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의가 완료된 데이터만 제공됩니다.',
      '결번이나 중복 DB의 경우 3일 이내 신고 시 100% 포인트로 환급해 드립니다.',
      '구매한 데이터의 제3자 양도 및 재판매는 법적으로 금지되어 있습니다.',
    ],
    reviewAverage: 4.5,
    reviewCount: 128,
    reviews: [
      { rating: 5, date: '2025.12.24', author: '박○○', content: '막연하게 "써니계"라고만 해왔는데, 이번 강의를 통해 비교어 자동차 구조와 그게 유리한 지점을 수치로 설명할 수 있게 되었습니다. 교육 ...' },
      { rating: 4, date: '2025.07.13', author: '이○○', content: '활용된다는 말에 거부감을 느끼는 고객분들에게 어떻게 접근해야 할지 막막했는데, 강사님이 알려주신 "보험료 자족형 화법"이 신의 한 수였습니다. 자신감이 생겼어요.' },
      { rating: 5, date: '2025.04.07', author: '김○○', content: '팀원분 교육 자료 점말랑가 막막했는데, 강의에서 제공된 비교 표와 시나리오 덕분에 지점 조회 시간이 형성하됐습니다. 실무자라면 꼭꼭 강의입니다.' },
      { rating: 5, date: '2025.02.12', author: '이○○', content: '최근 도수치료시 비급여 항목 때문에 보상 분쟁이 많아 고민이었는데, 개정 약관의 정확한 가이드라인을 배우고 나니 고객에게 확실한 기준을 안내할 수 있게 되었습니다. 단순히 상품을 파는 사람이 아니라 "전문가라는 인상을 심어주기에 충분한 강의였습니다.' },
      { rating: 3, date: '2024.12.05', author: '정○○', content: '기존 1, 2세대 유지가 무조건 답이라고 생각하던 고정관념이 깨졌어요. 연한대형 보험료 시뮬레이션은 정말 새로워했지만, 파트별 효율, 강의에서 다소 한정한 적기적인 논리력으로 설득하는 법을 배웠습니다.' },
      { rating: 5, date: '2024.08.01', author: '신○○', content: '개정 소식을 듣을 때마다 약관이 어려워서 회피하곤 했는데, 3D 구조도와 비교 표로 설명해주셔서 어떻게에 쏙쏙 들어왔습니다.' },
    ],
  },
  hobby: {
    slug: 'hobby',
    title: '계절별 취미 DB',
    breadcrumbName: '계절별 취미 DB',
    tags: ['라이프스타일', '시즌 타겟'],
    description:
      '시즌별 취미·여가 활동에 관심이 높은 고객 데이터입니다.\n라이프스타일 기반 보장 상품 매칭에 적합합니다.',
    price: 12000,
    features: [
      { icon: 'sports_soccer', title: '취미 활동 특화', desc: '계절별 액티비티 참여\n이력 보유 고객 타겟팅', tone: 'blue' },
      { icon: 'favorite', title: '라이프스타일 관심군', desc: '여가·여행·취미에 적극\n지출하는 고관여 고객', tone: 'amber' },
      { icon: 'autorenew', title: '실시간 업데이트', desc: '최근 24시간 이내 유입된\n최신 DB만 선별 제공', tone: 'green' },
    ],
    dataFields: [
      { icon: 'person', label: '고객명' },
      { icon: 'phone_iphone', label: '휴대전화' },
      { icon: 'cake', label: '생년월일' },
      { icon: 'location_on', label: '거주 지역' },
      { icon: 'sports_soccer', label: '관심 취미' },
      { icon: 'event_available', label: '활동 시즌' },
      { icon: 'business_center', label: '기존 보험' },
      { icon: 'schedule', label: '상담 신청일' },
    ],
    ageDistribution: [
      { label: '20대', pct: 25 },
      { label: '30대', pct: 45, active: true },
      { label: '40대+', pct: 30 },
    ],
    genderRatio: { male: 55, female: 45 },
    analysisSummary: '30대 고객 비중이 높으며 여가·취미 관련 소비 성향이 강합니다.',
    cautions: [
      '제공되는 DB는 구매일로부터 7일간 열람 및 다운로드가 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의가 완료된 데이터만 제공됩니다.',
      '결번이나 중복 DB의 경우 3일 이내 신고 시 100% 포인트로 환급해 드립니다.',
      '구매한 데이터의 제3자 양도 및 재판매는 법적으로 금지되어 있습니다.',
    ],
  },
  military: {
    slug: 'military',
    title: '군인 DB',
    breadcrumbName: '군인 DB',
    tags: ['특수 타겟', '단체 보장'],
    description:
      '현역·예비역 및 군인 가족 고객 데이터입니다.\n단체 보험 및 연금 상품 연결에 최적화되어 있습니다.',
    price: 14000,
    features: [
      { icon: 'military_tech', title: '군 복지 특화', desc: '현역·예비역 및 군인 가족\n고객 집중 타겟팅', tone: 'blue' },
      { icon: 'shield', title: '보장성 관심군', desc: '복지·연금·단체 보장에\n높은 관심도 보유', tone: 'amber' },
      { icon: 'autorenew', title: '실시간 업데이트', desc: '최근 24시간 이내 유입된\n최신 DB만 선별 제공', tone: 'green' },
    ],
    dataFields: [
      { icon: 'person', label: '고객명' },
      { icon: 'phone_iphone', label: '휴대전화' },
      { icon: 'cake', label: '생년월일' },
      { icon: 'location_on', label: '거주 지역' },
      { icon: 'military_tech', label: '복무 구분' },
      { icon: 'event_available', label: '전역 예정일' },
      { icon: 'business_center', label: '기존 보험' },
      { icon: 'schedule', label: '상담 신청일' },
    ],
    ageDistribution: [
      { label: '20대', pct: 50, active: true },
      { label: '30대', pct: 35 },
      { label: '40대+', pct: 15 },
    ],
    genderRatio: { male: 85, female: 15 },
    analysisSummary: '20대 남성 비중이 압도적으로 높으며 보장성 보험 관심도가 높습니다.',
    cautions: [
      '제공되는 DB는 구매일로부터 7일간 열람 및 다운로드가 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의가 완료된 데이터만 제공됩니다.',
      '결번이나 중복 DB의 경우 3일 이내 신고 시 100% 포인트로 환급해 드립니다.',
      '구매한 데이터의 제3자 양도 및 재판매는 법적으로 금지되어 있습니다.',
    ],
  },
  business: {
    slug: 'business',
    title: '사업자 DB',
    breadcrumbName: '사업자 DB',
    tags: ['B2B 잠재', '세제 적격'],
    description:
      '개인사업자·소상공인 고객 데이터입니다.\n단체보험 및 세제 적격 상품 타겟에 최적화되어 있습니다.',
    price: 17000,
    features: [
      { icon: 'storefront', title: '사업자 특화', desc: '개인사업자·법인 대표\n고객 집중 타겟팅', tone: 'blue' },
      { icon: 'savings', title: '세제 적격 관심군', desc: '연금저축·노란우산 등\n절세 상품 관심도 보유', tone: 'amber' },
      { icon: 'autorenew', title: '실시간 업데이트', desc: '최근 24시간 이내 유입된\n최신 DB만 선별 제공', tone: 'green' },
    ],
    dataFields: [
      { icon: 'person', label: '대표자명' },
      { icon: 'phone_iphone', label: '휴대전화' },
      { icon: 'cake', label: '생년월일' },
      { icon: 'location_on', label: '사업장 지역' },
      { icon: 'storefront', label: '업종' },
      { icon: 'event_available', label: '사업자 등록일' },
      { icon: 'business_center', label: '기존 보험' },
      { icon: 'schedule', label: '상담 신청일' },
    ],
    ageDistribution: [
      { label: '30대', pct: 30 },
      { label: '40대', pct: 45, active: true },
      { label: '50대+', pct: 25 },
    ],
    genderRatio: { male: 65, female: 35 },
    analysisSummary: '40대 남성 비중이 높으며 세제 혜택 상품 관심도가 매우 높습니다.',
    cautions: [
      '제공되는 DB는 구매일로부터 7일간 열람 및 다운로드가 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의가 완료된 데이터만 제공됩니다.',
      '결번이나 중복 DB의 경우 3일 이내 신고 시 100% 포인트로 환급해 드립니다.',
      '구매한 데이터의 제3자 양도 및 재판매는 법적으로 금지되어 있습니다.',
    ],
  },
  lifecycle: {
    slug: 'lifecycle',
    title: '생애주기 DB',
    breadcrumbName: '생애주기 DB',
    tags: ['종합 설계', '이벤트 트리거'],
    description:
      '결혼·출산·은퇴 등 생애 이벤트 관심 고객 데이터입니다.\n종합 재무 설계 제안에 최적화되어 있습니다.',
    price: 16000,
    features: [
      { icon: 'family_restroom', title: '생애 이벤트 특화', desc: '결혼·출산·은퇴 등\n전환점 임박 고객 타겟팅', tone: 'blue' },
      { icon: 'savings', title: '종합 설계 관심군', desc: '장기 재무 설계 및 보장\n조합 제안에 호의적', tone: 'amber' },
      { icon: 'autorenew', title: '실시간 업데이트', desc: '최근 24시간 이내 유입된\n최신 DB만 선별 제공', tone: 'green' },
    ],
    dataFields: [
      { icon: 'person', label: '고객명' },
      { icon: 'phone_iphone', label: '휴대전화' },
      { icon: 'cake', label: '생년월일' },
      { icon: 'location_on', label: '거주 지역' },
      { icon: 'family_restroom', label: '생애 단계' },
      { icon: 'event_available', label: '이벤트 예정일' },
      { icon: 'business_center', label: '기존 보험' },
      { icon: 'schedule', label: '상담 신청일' },
    ],
    ageDistribution: [
      { label: '30대', pct: 40, active: true },
      { label: '40대', pct: 35 },
      { label: '50대+', pct: 25 },
    ],
    genderRatio: { male: 50, female: 50 },
    analysisSummary: '30대 비중이 높고 가족 단위 종합 설계 니즈가 강합니다.',
    cautions: [
      '제공되는 DB는 구매일로부터 7일간 열람 및 다운로드가 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의가 완료된 데이터만 제공됩니다.',
      '결번이나 중복 DB의 경우 3일 이내 신고 시 100% 포인트로 환급해 드립니다.',
      '구매한 데이터의 제3자 양도 및 재판매는 법적으로 금지되어 있습니다.',
    ],
  },
  civic: {
    slug: 'civic',
    title: '시민보장 DB',
    breadcrumbName: '시민보장 DB',
    tags: ['지자체 채널', '보장성'],
    description:
      '시민 안전·재해 보장에 관심 있는 고객 데이터입니다.\n지자체 연계 보장성 상품 매칭에 적합합니다.',
    price: 10000,
    features: [
      { icon: 'verified_user', title: '시민 안전 특화', desc: '지자체 시민보험 가입\n이력 보유 고객 타겟팅', tone: 'blue' },
      { icon: 'shield', title: '보장 확대 관심군', desc: '재해·상해 보장 확대에\n관심을 보이는 고객', tone: 'amber' },
      { icon: 'autorenew', title: '실시간 업데이트', desc: '최근 24시간 이내 유입된\n최신 DB만 선별 제공', tone: 'green' },
    ],
    dataFields: [
      { icon: 'person', label: '고객명' },
      { icon: 'phone_iphone', label: '휴대전화' },
      { icon: 'cake', label: '생년월일' },
      { icon: 'location_on', label: '거주 지역' },
      { icon: 'verified_user', label: '시민보험 가입' },
      { icon: 'event_available', label: '가입 일자' },
      { icon: 'business_center', label: '기존 보험' },
      { icon: 'schedule', label: '상담 신청일' },
    ],
    ageDistribution: [
      { label: '40대', pct: 30 },
      { label: '50대', pct: 40, active: true },
      { label: '60대+', pct: 30 },
    ],
    genderRatio: { male: 45, female: 55 },
    analysisSummary: '5060 비중이 높으며 보장 강화에 대한 니즈가 뚜렷합니다.',
    cautions: [
      '제공되는 DB는 구매일로부터 7일간 열람 및 다운로드가 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의가 완료된 데이터만 제공됩니다.',
      '결번이나 중복 DB의 경우 3일 이내 신고 시 100% 포인트로 환급해 드립니다.',
      '구매한 데이터의 제3자 양도 및 재판매는 법적으로 금지되어 있습니다.',
    ],
  },
  kids: {
    slug: 'kids',
    title: '어린이 DB',
    breadcrumbName: '어린이 DB',
    tags: ['학부모 타겟', '어린이보험'],
    description:
      '영유아·초등 자녀를 둔 학부모 고객 데이터입니다.\n어린이보험 및 교육비 보장 상품 매칭에 최적화되어 있습니다.',
    price: 15000,
    features: [
      { icon: 'child_care', title: '학부모 특화', desc: '0~12세 자녀 보유 학부모\n고객 집중 타겟팅', tone: 'blue' },
      { icon: 'school', title: '교육·보장 관심군', desc: '어린이보험 및 교육비\n보장 상품에 높은 관심', tone: 'amber' },
      { icon: 'autorenew', title: '실시간 업데이트', desc: '최근 24시간 이내 유입된\n최신 DB만 선별 제공', tone: 'green' },
    ],
    dataFields: [
      { icon: 'person', label: '학부모명' },
      { icon: 'phone_iphone', label: '휴대전화' },
      { icon: 'cake', label: '학부모 생년월일' },
      { icon: 'location_on', label: '거주 지역' },
      { icon: 'child_care', label: '자녀 연령' },
      { icon: 'event_available', label: '관심 시점' },
      { icon: 'business_center', label: '기존 어린이보험' },
      { icon: 'schedule', label: '상담 신청일' },
    ],
    ageDistribution: [
      { label: '30대', pct: 55, active: true },
      { label: '40대', pct: 35 },
      { label: '50대+', pct: 10 },
    ],
    genderRatio: { male: 30, female: 70 },
    analysisSummary: '30대 여성 비중이 압도적으로 높으며 자녀 보장 니즈가 강합니다.',
    cautions: [
      '제공되는 DB는 구매일로부터 7일간 열람 및 다운로드가 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의가 완료된 데이터만 제공됩니다.',
      '결번이나 중복 DB의 경우 3일 이내 신고 시 100% 포인트로 환급해 드립니다.',
      '구매한 데이터의 제3자 양도 및 재판매는 법적으로 금지되어 있습니다.',
    ],
  },
  finance: {
    slug: 'finance',
    title: '재무설계 DB',
    breadcrumbName: '재무설계 DB',
    tags: ['고관여', '자산 컨설팅'],
    description:
      '자산관리·은퇴설계 컨설팅 의향이 있는 고관여 고객 데이터입니다.\n종합 재무설계 제안에 최적화되어 있습니다.',
    price: 20000,
    features: [
      { icon: 'account_balance', title: '재무 설계 특화', desc: '자산관리 컨설팅 요청\n이력 보유 고객 타겟팅', tone: 'blue' },
      { icon: 'savings', title: '고자산 관심군', desc: '은퇴설계·자산 이전에\n적극적인 고관여 고객', tone: 'amber' },
      { icon: 'autorenew', title: '실시간 업데이트', desc: '최근 24시간 이내 유입된\n최신 DB만 선별 제공', tone: 'green' },
    ],
    dataFields: [
      { icon: 'person', label: '고객명' },
      { icon: 'phone_iphone', label: '휴대전화' },
      { icon: 'cake', label: '생년월일' },
      { icon: 'location_on', label: '거주 지역' },
      { icon: 'account_balance', label: '자산 관심 영역' },
      { icon: 'event_available', label: '상담 희망일' },
      { icon: 'business_center', label: '기존 금융사' },
      { icon: 'schedule', label: '상담 신청일' },
    ],
    ageDistribution: [
      { label: '40대', pct: 35 },
      { label: '50대', pct: 40, active: true },
      { label: '60대+', pct: 25 },
    ],
    genderRatio: { male: 60, female: 40 },
    analysisSummary: '4050 비중이 높으며 자산관리·은퇴설계에 매우 적극적입니다.',
    cautions: [
      '제공되는 DB는 구매일로부터 7일간 열람 및 다운로드가 가능합니다.',
      '가망 고객의 개인정보 보호를 위해 마케팅 활용 동의가 완료된 데이터만 제공됩니다.',
      '결번이나 중복 DB의 경우 3일 이내 신고 시 100% 포인트로 환급해 드립니다.',
      '구매한 데이터의 제3자 양도 및 재판매는 법적으로 금지되어 있습니다.',
    ],
  },
};

interface RegionOption {
  label: string;
  /** root-common-back 광역 그룹 코드. 'ALL' = 전국 (필터 없음). */
  code: 'ALL' | 'SUDOGWON' | 'CHUNGCHEONG' | 'YEONGNAM' | 'HONAM' | 'GANGWON_JEJU';
}
const REGION_OPTIONS: RegionOption[] = [
  { label: '지역 무관 (전국)',         code: 'ALL' },
  { label: '수도권 (서울·경기·인천)',  code: 'SUDOGWON' },
  { label: '충청권',                    code: 'CHUNGCHEONG' },
  { label: '영남권',                    code: 'YEONGNAM' },
  { label: '호남권',                    code: 'HONAM' },
  { label: '강원/제주',                 code: 'GANGWON_JEJU' },
];

const TABS = ['상품 상세', '데이터 구성', '타겟 분석', '이용 후기', '취소 · 환불 정책'] as const;
type TabName = (typeof TABS)[number];

function formatPrice(n: number): string {
  return n.toLocaleString('ko-KR');
}

export default function PlannerDbProductDetail({ data }: { data: ProductDetailData }) {
  const navigate = useNavigate();
  const { user } = useAuth();
  const cartCtx = usePlannerCart();
  const [quantity, setQuantity] = useState(10);
  const [region, setRegion] = useState<RegionOption>(REGION_OPTIONS[0]);
  const [stockCount, setStockCount] = useState<number | null>(null);
  const [activeTab, setActiveTab] = useState<TabName>('상품 상세');
  const [widgetReady, setWidgetReady] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [payError, setPayError] = useState<string | null>(null);
  const [pointBalance, setPointBalance] = useState<number>(0);
  const [pointsToUse, setPointsToUse] = useState<number>(0);
  const widgetsRef = useRef<TossPaymentsWidgets | null>(null);
  const customerKey = user?.noEmp ?? ANONYMOUS;
  const scrollRef = useRef<HTMLDivElement | null>(null);
  const tabsRef = useRef<HTMLDivElement | null>(null);
  const sectionRefs = useRef<Record<TabName, HTMLElement | null>>({
    '상품 상세': null,
    '데이터 구성': null,
    '타겟 분석': null,
    '이용 후기': null,
    '취소 · 환불 정책': null,
  });

  const isScrollingByClickRef = useRef(false);

  const scrollToTab = (t: TabName) => {
    const target = sectionRefs.current[t];
    const wrap = scrollRef.current;
    if (!target || !wrap) return;
    const tabsHeight = tabsRef.current?.offsetHeight ?? 0;
    const targetTop = target.offsetTop - tabsHeight - 24;
    isScrollingByClickRef.current = true;
    setActiveTab(t);
    wrap.scrollTo({ top: targetTop, behavior: 'smooth' });
    window.setTimeout(() => { isScrollingByClickRef.current = false; }, 600);
  };

  useEffect(() => {
    const wrap = scrollRef.current;
    if (!wrap) return;
    const onScroll = () => {
      if (isScrollingByClickRef.current) return;
      const tabsHeight = tabsRef.current?.offsetHeight ?? 0;
      const triggerLine = wrap.scrollTop + tabsHeight + 40;
      const order: TabName[] = ['상품 상세', '데이터 구성', '타겟 분석', '이용 후기', '취소 · 환불 정책'];
      let current: TabName = order[0];
      for (const name of order) {
        const el = sectionRefs.current[name];
        if (!el) continue;
        if (el.offsetTop <= triggerLine) current = name;
      }
      setActiveTab((prev) => (prev === current ? prev : current));
    };
    wrap.addEventListener('scroll', onScroll, { passive: true });
    return () => wrap.removeEventListener('scroll', onScroll);
  }, []);
  const [regionOpen, setRegionOpen] = useState(false);
  const [reviewPage, setReviewPage] = useState(1);

  const REVIEW_PAGE_SIZE = 6;
  const reviewTotalPages = useMemo(() => {
    return Math.max(1, Math.ceil((data?.reviewCount ?? 0) / REVIEW_PAGE_SIZE));
  }, [data?.reviewCount]);
  const reviewPaginationPages = useMemo((): (number | '...')[] => {
    const total = reviewTotalPages;
    const current = reviewPage;
    if (total <= 5) return Array.from({ length: total }, (_, i) => i + 1);
    const pages: (number | '...')[] = [];
    if (current <= 3) pages.push(1, 2, 3, '...', total);
    else if (current >= total - 2) pages.push(1, '...', total - 2, total - 1, total);
    else pages.push(1, '...', current, '...', total);
    return pages;
  }, [reviewPage, reviewTotalPages]);

  const total = useMemo(() => data.price * quantity, [data.price, quantity]);

  // 사용 가능한 최대 포인트 — min(잔액, 총액). 토스 최소 100원 제약은 결제 시 별도 안내
  const maxUsablePoints = useMemo(() => Math.min(pointBalance, total), [pointBalance, total]);
  // 토스로 결제할 실제 금액 (포인트 차감 후)
  const paymentAmount = useMemo(() => Math.max(0, total - pointsToUse), [total, pointsToUse]);
  // 포인트로 전액 결제는 백엔드 후처리 TODO — 일단 토스 100원 미만이면 차단
  const tossTooSmall = paymentAmount > 0 && paymentAmount < 100;

  // 포인트 잔액 조회
  useEffect(() => {
    plannerApi.points.getBalance()
      .then((res) => setPointBalance(res.data.balance ?? 0))
      .catch(() => setPointBalance(0));
  }, []);

  // 수량/잔액 변경 시 입력값 자동 보정 (한도 초과 → 자동 캡)
  useEffect(() => {
    if (pointsToUse > maxUsablePoints) setPointsToUse(maxUsablePoints);
  }, [maxUsablePoints, pointsToUse]);

  // 토스 위젯 마운트 (user 로딩 후 1회) — point-charge 패턴과 동일
  useEffect(() => {
    if (!user) return;
    let cancelled = false;
    (async () => {
      try {
        const widgets = await mountPaymentWidgets({
          customerKey,
          amount: paymentAmount >= 100 ? paymentAmount : data.price,
          paymentMethodSelector: '#fcdd-payment-method',
          agreementSelector: '#fcdd-agreement',
        });
        if (cancelled) return;
        widgetsRef.current = widgets;
        setWidgetReady(true);
      } catch (e) {
        const message = e instanceof Error ? e.message : '결제 모듈 로드 실패';
        if (!cancelled) setPayError(message);
      }
    })();
    return () => { cancelled = true; };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [user?.noEmp]);

  // 금액 변경 시 위젯 setAmount (포인트 차감 후 금액 반영)
  useEffect(() => {
    if (!widgetReady || !widgetsRef.current) return;
    if (paymentAmount < 100) return; // 토스 최소 100원
    widgetsRef.current.setAmount({ currency: 'KRW', value: paymentAmount }).catch(() => {});
  }, [paymentAmount, widgetReady]);

  // 잔여 카운트 — 페이지 진입 + 지역 변경 시 갱신 (폴링은 안 함)
  const refreshStock = () => {
    plannerApi.dbstore.stockCount({ productSlug: data.slug, regionGroup: region.code })
      .then((res) => setStockCount(res.data.count))
      .catch(() => setStockCount(0));
  };
  useEffect(() => {
    refreshStock();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [data.slug, region.code]);

  // 잔여 변경 시 수량 자동 조정
  // - 잔여가 quantity 이상이면 그대로
  // - 잔여 < quantity 이면 quantity 를 잔여로 캡
  // - 잔여 0 이면 quantity 도 0 (품절 상태)
  useEffect(() => {
    if (stockCount == null) return;
    if (stockCount === 0) { setQuantity(0); return; }
    if (quantity > stockCount) setQuantity(stockCount);
    else if (quantity === 0) setQuantity(Math.min(10, stockCount));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [stockCount]);

  const isSoldOut = stockCount === 0;
  // 수량 stepper 한계 — 잔여 < 10 이면 min=잔여, 그 외 min=10
  const minQty = stockCount == null ? 10 : (stockCount > 0 && stockCount < 10 ? stockCount : 10);
  const maxQty = stockCount == null ? 9999 : Math.max(stockCount, 0);

  const handlePay = async () => {
    if (isSoldOut) {
      alert('현재 품절된 상품입니다.');
      return;
    }
    // 결제 직전 잔여 재검증 — 페이지 진입 후 다른 사용자가 사가서 부족해진 경우 사전 차단
    try {
      const fresh = await plannerApi.dbstore.stockCount({ productSlug: data.slug, regionGroup: region.code });
      const freshCount = fresh.data.count;
      setStockCount(freshCount);
      if (freshCount === 0) { alert('현재 품절된 상품입니다.'); return; }
      if (freshCount < quantity) {
        alert(`재고가 부족해졌습니다 (남은 수량: ${freshCount}건). 수량이 자동 조정되었습니다.`);
        setQuantity(freshCount);
        return;
      }
    } catch {/* 검증 실패시 그대로 진행 — 백엔드에서 409 떨어짐 */}

    if (!widgetsRef.current) {
      setPayError('결제 위젯이 아직 준비되지 않았습니다.');
      return;
    }
    // 100% 포인트 결제 — 토스 우회 별도 흐름
    if (paymentAmount === 0 && pointsToUse > 0) {
      setPayError(null);
      setSubmitting(true);
      try {
        const orderName = `${data.title} ${quantity}건 (포인트 ${pointsToUse.toLocaleString()}P 전액 사용)`;
        const res = await plannerApi.payment.payPointOnly({
          purpose: 'DB_PURCHASE',
          totalPoints: pointsToUse,
          orderName,
          productSlug: data.slug,
          quantity,
          regionGroup: region.code === 'ALL' ? undefined : region.code,
        });
        navigate(`/planner/payment-complete?orderId=${encodeURIComponent(res.data.orderId)}`);
      } catch (e) {
        const message = e instanceof Error ? e.message : '결제 요청 실패';
        setPayError(message);
        setSubmitting(false);
      }
      return;
    }
    if (paymentAmount < 100) {
      setPayError('결제 금액이 100원 미만입니다. 포인트 사용 금액을 줄여주세요.');
      return;
    }
    setPayError(null);
    setSubmitting(true);
    try {
      const orderName = pointsToUse > 0
        ? `${data.title} ${quantity}건 (포인트 ${pointsToUse.toLocaleString()}P 사용)`
        : `${data.title} ${quantity}건`;
      const prep = await plannerApi.payment.prepare({
        purpose: 'DB_PURCHASE',
        amount: paymentAmount,
        orderName,
        pointsToUse: pointsToUse > 0 ? pointsToUse : undefined,
        productSlug: data.slug,
        quantity,
        regionGroup: region.code === 'ALL' ? undefined : region.code,
      });
      try {
        await requestPayment(widgetsRef.current, {
          orderId: prep.data.orderId,
          orderName: prep.data.orderName,
          successUrl: `${window.location.origin}/planner/payment-success`,
          failUrl: `${window.location.origin}/planner/payment-fail`,
          customerName: user?.name,
        });
      } catch (e) {
        // 사용자가 결제창을 닫음 등 — prepare 한 결제 흔적 정리 (best-effort, 실패 무시)
        plannerApi.payment.abandon(prep.data.orderId).catch(() => {});
        throw e;
      }
    } catch (e) {
      const message = e instanceof Error ? e.message : '결제 요청 실패';
      setPayError(message);
      setSubmitting(false);
    }
  };

  const donut = useMemo(() => {
    const { male, female } = data.genderRatio;
    const malePct = male / (male + female);
    const maleDeg = malePct * 360;
    return `conic-gradient(#3B82F6 0 ${maleDeg}deg, #EC4899 ${maleDeg}deg 360deg)`;
  }, [data.genderRatio]);

  return (
    <div className="fcd">
      <PlannerTopBar
        breadcrumb={[
          { label: 'DB 스토어', onClick: () => navigate('/planner/db-store') },
          { label: data.breadcrumbName },
        ]}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcdd-wrap" ref={scrollRef}>
        <div className="fcdd-main">
          <section
            className={`fcdd-hero fcdd-hero--${data.slug}`}
            style={
              data.heroImage && data.slug !== 'charge'
                ? { backgroundImage: `url(${data.heroImage})` }
                : undefined
            }
          >
            <div className="fcdd-hero-overlay" />
            <div className="fcdd-hero-inner">
              <div className="fcdd-hero-tags">
                {data.tags.map((t) => (
                  <span key={t} className="fcdd-hero-tag">
                    {t}
                  </span>
                ))}
              </div>
              <h1 className="fcdd-hero-title">{data.title}</h1>
              <p className="fcdd-hero-desc">{data.description}</p>
            </div>
            {data.slug === 'charge' && (
              <img className="fcdd-hero-logo" src="/dbstore/logo_cha.png" alt="" />
            )}
          </section>

          <div className="fcdd-tabs" ref={tabsRef}>
            {TABS.map((t) => (
              <button
                key={t}
                className={`fcdd-tab${activeTab === t ? ' active' : ''}`}
                onClick={() => scrollToTab(t)}
              >
                {t}
                {t === '이용 후기' && <span className="fcdd-tab-badge">128</span>}
              </button>
            ))}
          </div>

          <section
            className="fcdd-section"
            ref={(el) => { sectionRefs.current['상품 상세'] = el; }}
          >
            <h2 className="fcdd-section-title">주요 특징</h2>
            <div className="fcdd-features">
              {data.features.map((f) => (
                <div key={f.title} className="fcdd-feature">
                  {f.image ? (
                    <img className="fcdd-feature-img" src={f.image} alt="" />
                  ) : (
                    <div className={`fcdd-feature-icon fcdd-feature-icon--${f.tone}`}>
                      <span className="material-symbols-rounded">{f.icon}</span>
                    </div>
                  )}
                  <div className="fcdd-feature-title">{f.title}</div>
                  <div className="fcdd-feature-desc">{f.desc}</div>
                </div>
              ))}
            </div>
          </section>

          <hr className="fcdd-section-divider" />

          <section
            className="fcdd-section"
            ref={(el) => { sectionRefs.current['데이터 구성'] = el; }}
          >
            <h2 className="fcdd-section-title">제공 데이터 항목</h2>
            <p className="fcdd-section-sub">
              구매 시 엑셀 파일 형태로 다운로드 가능하며, CRM에 자동 연동됩니다.
            </p>
            <div className="fcdd-datagrid">
              {data.dataFields.map((f) => (
                <div key={f.label} className="fcdd-datafield">
                  {f.image ? (
                    <img className="fcdd-datafield-icon" src={f.image} alt="" />
                  ) : (
                    <span className="material-symbols-rounded">{f.icon}</span>
                  )}
                  <span className="fcdd-datafield-label">{f.label}</span>
                </div>
              ))}
            </div>
          </section>

          <hr className="fcdd-section-divider" />

          <section
            className="fcdd-section"
            ref={(el) => { sectionRefs.current['타겟 분석'] = el; }}
          >
            <h2 className="fcdd-section-title">타겟 고객 분석</h2>
            <div className="fcdd-charts">
              <div className="fcdd-chart-card">
                <div className="fcdd-chart-title">연령별 분포</div>
                <div className="fcdd-bars">
                  {data.ageDistribution.map((b) => (
                    <div key={b.label} className="fcdd-bar-row">
                      <span className="fcdd-bar-label">{b.label}</span>
                      <div className="fcdd-bar-track">
                        <div
                          className={`fcdd-bar-fill${b.active ? ' fcdd-bar-fill--active' : ''}`}
                          style={{ width: `${b.pct}%` }}
                        />
                      </div>
                      <span
                        className={`fcdd-bar-pct${b.active ? ' fcdd-bar-pct--active' : ''}`}
                      >
                        {b.pct}%
                      </span>
                    </div>
                  ))}
                </div>
              </div>

              <div className="fcdd-chart-card">
                <div className="fcdd-chart-title">성별 분포</div>
                <div className="fcdd-donut-row">
                  <div className="fcdd-donut" style={{ background: donut }}>
                    <div className="fcdd-donut-hole" />
                  </div>
                  <div className="fcdd-donut-legend">
                    <div className="fcdd-legend-item">
                      <span className="fcdd-legend-dot fcdd-legend-dot--male" />
                      남성 <strong>{data.genderRatio.male}%</strong>
                    </div>
                    <div className="fcdd-legend-item">
                      <span className="fcdd-legend-dot fcdd-legend-dot--female" />
                      여성 <strong>{data.genderRatio.female}%</strong>
                    </div>
                  </div>
                </div>
              </div>
            </div>

            <div className="fcdd-summary">
              {data.analysisSummary.split(' ').map((w, i, arr) =>
                /\d/.test(w) || w.includes('남성') ? (
                  <strong key={i}>{w}{i < arr.length - 1 ? ' ' : ''}</strong>
                ) : (
                  <span key={i}>{w}{i < arr.length - 1 ? ' ' : ''}</span>
                )
              )}
            </div>
          </section>

          {data.reviews && data.reviews.length > 0 && (
            <>
            <hr className="fcdd-section-divider fcdd-section-divider--reviews" />
            <section
              className="fcdd-section"
              ref={(el) => { sectionRefs.current['이용 후기'] = el; }}
            >
              <h2 className="fcdd-section-title">이용자 후기</h2>
              <div className="fcdd-reviews-header">
                <div className="fcdd-reviews-rating">
                  <img className="fcdd-reviews-star" src="/dbstore/star_ac.svg" alt="" />
                  <span className="fcdd-reviews-avg">{data.reviewAverage?.toFixed(1)}</span>
                  <span className="fcdd-reviews-sep" aria-hidden="true" />
                  <span className="fcdd-reviews-total">전체 {data.reviewCount}개</span>
                </div>
                <button type="button" className="fcdd-reviews-sort">
                  추천순
                  <span className="material-symbols-rounded">expand_more</span>
                </button>
              </div>
              <div className="fcdd-reviews-grid">
                {/* prettier-ignore */}
                {data.reviews.map((r, idx) => (
                  <div key={idx} className="fcdd-review-card">
                    <div className="fcdd-review-head">
                      <span className="fcdd-review-stars" aria-hidden="true">
                        {Array.from({ length: 5 }).map((_, i) => (
                          <img
                            key={i}
                            className="fcdd-review-star"
                            src={i < r.rating ? '/dbstore/star_ac.svg' : '/dbstore/star_un.svg'}
                            alt=""
                          />
                        ))}
                      </span>
                      <span className="fcdd-review-rating-num">{r.rating}</span>
                    </div>
                    <div className="fcdd-review-meta">
                      <span className="fcdd-review-author">{r.author}</span>
                      <span className="fcdd-review-date">{r.date}</span>
                    </div>
                    <p className="fcdd-review-content">{r.content}</p>
                    <button type="button" className="fcdd-review-more">더보기</button>
                  </div>
                ))}
              </div>

              {reviewTotalPages > 1 && (
                <div className="fcn-pagination fcdd-reviews-pagination">
                  <button
                    className="fcn-page-btn fcn-page-btn--nav"
                    onClick={() => setReviewPage((p) => Math.max(1, p - 1))}
                    disabled={reviewPage === 1}
                  >
                    <ChevronLeftIcon />
                  </button>
                  {reviewPaginationPages.map((page, idx) =>
                    page === '...' ? (
                      <span key={`dots-${idx}`} className="fcn-page-btn fcn-page-dots">...</span>
                    ) : (
                      <button
                        key={page}
                        className={`fcn-page-btn${reviewPage === page ? ' fcn-page-btn--active' : ''}`}
                        onClick={() => setReviewPage(page)}
                      >
                        {page}
                      </button>
                    )
                  )}
                  <button
                    className="fcn-page-btn fcn-page-btn--nav"
                    onClick={() => setReviewPage((p) => Math.min(reviewTotalPages, p + 1))}
                    disabled={reviewPage === reviewTotalPages}
                  >
                    <ChevronRightIcon />
                  </button>
                </div>
              )}
            </section>
            </>
          )}

          <hr className="fcdd-section-divider" />

          <h2
            className="fcdd-section-title"
            ref={(el) => { sectionRefs.current['취소 · 환불 정책'] = el; }}
          >취소 · 환불 정책</h2>

          <section className="fcdd-warning">
            <div className="fcdd-warning-header">
              구매 시 유의사항
            </div>
            <ul className="fcdd-warning-list">
              {data.cautions.map((c, i) => (
                <li key={i}>{c}</li>
              ))}
            </ul>
          </section>
        </div>

        <aside className="fcdd-side">
          <div className="fcdd-purchase">
            <div className="fcdd-purchase-top">
              <div>
                <div className="fcdd-purchase-label">건당 가격</div>
                <div className="fcdd-purchase-price">
                  {formatPrice(data.price)} <span>원</span>
                </div>
              </div>
              <button className="fcdd-purchase-fav" aria-label="찜">
                <span className="material-symbols-rounded">favorite_border</span>
              </button>
            </div>

            <hr className="fcdd-purchase-divider" />

            <div className="fcdd-field">
              <label className="fcdd-field-label">선호 지역 선택 (옵션)</label>
              <button
                type="button"
                className={`fcdd-select${regionOpen ? ' open' : ''}`}
                onClick={() => setRegionOpen((v) => !v)}
              >
                <span>{region.label}</span>
                <span className="material-symbols-rounded">expand_more</span>
              </button>
              {regionOpen && (
                <div className="fcdd-select-menu">
                  {REGION_OPTIONS.map((opt) => (
                    <button
                      key={opt.code}
                      className={`fcdd-select-opt${region.code === opt.code ? ' active' : ''}`}
                      onClick={() => {
                        setRegion(opt);
                        setRegionOpen(false);
                      }}
                    >
                      {opt.label}
                    </button>
                  ))}
                </div>
              )}
            </div>

            <div className="fcdd-field">
              <label className="fcdd-field-label">구매 수량</label>
              <div className="fcdd-stepper">
                <button
                  type="button"
                  onClick={() => setQuantity((q) => Math.max(minQty, q - 1))}
                  aria-label="수량 감소"
                  disabled={isSoldOut || quantity <= minQty}
                >
                  <span className="material-symbols-rounded">remove</span>
                </button>
                <input
                  type="text"
                  inputMode="numeric"
                  className="fcdd-stepper-val"
                  value={quantity}
                  onChange={(e) => {
                    const v = e.target.value.replace(/[^0-9]/g, '');
                    setQuantity(v === '' ? 0 : parseInt(v, 10));
                  }}
                  onBlur={() => {
                    if (quantity < minQty) setQuantity(minQty);
                    else if (quantity > maxQty) setQuantity(maxQty);
                  }}
                  aria-label="수량 입력"
                  disabled={isSoldOut}
                />
                <button
                  type="button"
                  onClick={() => setQuantity((q) => Math.min(maxQty, q + 1))}
                  aria-label="수량 증가"
                  disabled={isSoldOut || quantity >= maxQty}
                >
                  <span className="material-symbols-rounded">add</span>
                </button>
              </div>
              {stockCount != null && stockCount <= 10 ? (
                <div className="fcdd-min-note fcdd-min-note--low">
                  재고 수량 {stockCount}개
                </div>
              ) : (
                <div className="fcdd-min-note">* 최소 10건부터 구매 가능</div>
              )}
            </div>

            <hr className="fcdd-purchase-divider" />

            <div className="fcdd-total-row">
              <span className="fcdd-total-label">총 상품 금액</span>
              <span className="fcdd-total-val">{formatPrice(total)} 원</span>
            </div>

            <div className="fcdd-field">
              <label className="fcdd-field-label">
                포인트 사용
                <span className="fcdd-point-balance">(보유 {formatPrice(pointBalance)}P)</span>
              </label>
              <div className="fcdd-point-input-row">
                <input
                  type="text"
                  inputMode="numeric"
                  className="fcdd-point-input"
                  placeholder="0"
                  value={pointsToUse ? pointsToUse.toLocaleString() : ''}
                  onChange={(e) => {
                    const v = parseInt(e.target.value.replace(/[^0-9]/g, ''), 10);
                    const next = Number.isFinite(v) ? v : 0;
                    setPointsToUse(Math.min(next, maxUsablePoints));
                  }}
                  disabled={maxUsablePoints === 0}
                />
                <span className="fcdd-point-unit">P</span>
                <button
                  type="button"
                  className="fcdd-point-max-btn"
                  onClick={() => setPointsToUse(maxUsablePoints)}
                  disabled={maxUsablePoints === 0}
                >
                  전액 사용
                </button>
              </div>
            </div>

            <div className="fcdd-total-row fcdd-total-row--final">
              <span className="fcdd-total-label">최종 결제 금액</span>
              <span className="fcdd-total-val">{formatPrice(paymentAmount)} 원</span>
            </div>
            {tossTooSmall && (
              <div className="fcdd-min-note" style={{ color: 'var(--text-danger, #e57373)' }}>
                * 토스 결제 최소 금액은 100원입니다. 포인트 사용 금액을 줄여주세요.
              </div>
            )}
          </div>

          {/* 토스 결제위젯 — 결제수단 + 약관 (충전하기 패턴) */}
          <div className="fcpc-payment-card">
            <h3 className="fcpc-payment-title">결제 방법</h3>
            <div id="fcdd-payment-method" />
            <div id="fcdd-agreement" />
          </div>

          {payError && (
            <p style={{ color: 'var(--text-danger, #e57373)', fontSize: 13, marginTop: -8 }}>
              {payError}
            </p>
          )}

          <button
            className="fcdd-buy-btn"
            onClick={handlePay}
            disabled={submitting || (!isSoldOut && paymentAmount > 0 && paymentAmount < 100) || (!isSoldOut && paymentAmount > 0 && !widgetReady)}
          >
            {isSoldOut ? '품절' : submitting ? '결제 진행 중...' : (paymentAmount === 0 && pointsToUse > 0) ? '포인트로 결제하기' : '결제하기'}
          </button>
          <button
            className="fcdd-cart-btn"
            onClick={async () => {
              if (isSoldOut) { alert('현재 품절된 상품입니다.'); return; }
              try {
                await plannerApi.cart.add({
                  productType: 'DB_PURCHASE',
                  productKey: data.slug,
                  quantity,
                  regionGroup: region.code,
                });
                void cartCtx?.refresh();
                if (window.confirm('장바구니에 담았습니다. 장바구니로 이동할까요?')) {
                  navigate('/planner/cart');
                }
              } catch (e) {
                alert(e instanceof Error ? e.message : '장바구니 담기 실패');
              }
            }}
          >
            장바구니 담기
          </button>

          <div className="fcdd-bulk">
            <div className="fcdd-bulk-icon">
              <img src="/dbstore/cs.svg" alt="" />
            </div>
            <div className="fcdd-bulk-body">
              <div className="fcdd-bulk-title">대량 구매 문의</div>
              <div className="fcdd-bulk-desc">
                500건 이상 구매 시 기업 할인율이 적용됩니다.
              </div>
              <button className="fcdd-bulk-link" onClick={() => navigate('/planner/inquiry')}>
                영업팀 상담하기 →
              </button>
            </div>
          </div>
        </aside>
      </div>

      <button className="fcd-chatbot-fab" aria-label="챗봇 열기">
        <img src="/images/robot.png" alt="chatbot" />
      </button>
    </div>
  );
}
