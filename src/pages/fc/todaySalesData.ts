/**
 * 오늘의 세일즈 — 잔여 하드코딩 데이터.
 *
 * 대부분의 카드는 실데이터로 전환됨(일정/고객/교육/AI추천 등).
 * 여기 남은 것:
 *  - DEAL: "오늘 계약 진행건" 카드 (청약/심사/증권 상태 소스가 FC에 없어 보류 — 추후 구상)
 *  - SHORTCUT: MDRT 청사진의 분급제 "설명 콘텐츠"(현금흐름/고객자산 모델/funnel/가이드/계약고객).
 *    STEP1·STEP2(지금 내 위치·이번 달 목표)는 실데이터로 대체됨. 나머지는 보고서 기준 모델이라 정적 유지.
 *    출처: ROOT_MDRT_성장청사진_보고서_2027분급제.docx
 */

export type ToneKey = 'or' | 'bl' | 'gr' | 'am' | 'rd' | 'gy' | 'pp';

/* ───────── 오늘 계약 진행건 (mock — 보류) ───────── */
export interface DealItem { nm: string; st: string; tone: ToneKey; memo: string; pct: number; why: string; }
export const DEAL: DealItem[] = [
  { nm: '박명환', st: '청약 완료', tone: 'bl', memo: '1회 보험료 입금 대기 (오늘 18시 마감)', pct: 75,
    why: '1회료 입금 마감 D-day · 실효 방지 즉시 처리' },
  { nm: '김태리', st: '심사 중', tone: 'am', memo: '고혈압 부담보 협의 — 추가 서류 요청', pct: 45,
    why: '심사 지연 3일 · 부담보 협의·서류 보완 필요' },
  { nm: '공유', st: '증권 발행', tone: 'gr', memo: '증권 전달·해피콜 예약 필요', pct: 95,
    why: '증권 발행 완료 · 해피콜 미실시(품질 점검 대상)' },
];

/* ───────── MDRT 청사진 — 분급제 설명 콘텐츠 (정적) ───────── */
export interface FillItem { src: string; add: number; how: string; target: { sec: string; disc?: string } }
export const SHORTCUT = {
  income: '1,200만원', reach: 25,
  db: '100건', deal: '8건',
  gap: [
    { item: '월 계약', cur: 2, tgt: 8, unit: '건' },
    { item: '월 신규 DB 접촉', cur: 35, tgt: 100, unit: '명' },
    { item: '상담 전환', cur: 6, tgt: 20, unit: '명' },
    { item: '실제 미팅', cur: 3, tgt: 12, unit: '명' },
    { item: '기존 고객 점검', cur: 10, tgt: 60, unit: '명' },
    { item: '소개 요청', cur: 2, tgt: 20, unit: '명' },
    { item: '리커넥팅 재접촉', cur: 5, tgt: 50, unit: '명' },
  ],
  fill: [
    { src: '신규 DB', add: 3, how: '매달 신규 100건 발굴 → 12명 미팅', target: { sec: 'discover', disc: 'new' } },
    { src: '기존 고객', add: 1, how: '보장점검 60명 → 리모델링·추가보장', target: { sec: 'discover', disc: 'exist' } },
    { src: '소개', add: 1, how: '기존 고객 소개 요청 20명', target: { sec: 'care' } },
    { src: '리커넥팅', add: 1, how: '거절·미응답 50명 재접촉', target: { sec: 'discover', disc: 'giveup' } },
  ] as FillItem[],
  clients: [
    { nm: '전지현', st: '가입 1주년 · 안부 적기' },
    { nm: '공유', st: '증권 발행 직후 · 해피콜' },
    { nm: '아이유', st: '자동이체 점검 · 실효 방지' },
  ],
  funnel: [
    { src: '신규 DB', flow: '100건 → 연락 70 → 상담 20 → 미팅 12', n: 3 },
    { src: '기존 고객', flow: '보장점검 60명 (리모델링·추가보장)', n: 2 },
    { src: '소개', flow: '소개 요청 20명 (신뢰 기반)', n: 2 },
    { src: '리커넥팅', flow: '미응답·보류·거절 50명 재접촉', n: 1 },
  ],
  cash: [
    { y: '1년차', now: '1,200만', y4: '300만' },
    { y: '2년차', now: '(소진)', y4: '570만' },
    { y: '3년차', now: '—', y4: '810만' },
    { y: '4년차', now: '—', y4: '1,000만' },
    { y: '5년차 이후', now: '—', y4: '1,000만+ 유지' },
  ],
  recover: { now: '즉시', y4: '약 4년차' },
  asset: [
    ['1년차', '80명', '50명', '5명', '2~3건', '정착'],
    ['2년차', '160명', '100명', '20명', '3~4건', '성장'],
    ['3년차', '250명', '160명', '40명', '4~5건', 'MDRT 접근'],
    ['4~5년차', '400명', '250명', '80명', '6~8건', 'MDRT 가능'],
    ['6~10년차', '600명+', '300~500명', '100~150명', '8건+', '지속형 MDRT'],
  ],
  today: [
    ['신규 DB 연락', '5명'], ['기존 고객 점검', '3명'], ['소개 요청 선정', '1명'],
    ['리커넥팅 재연락', '2명'], ['상담 준비', '1건'], ['사후관리 연락', '2명'],
  ],
};
