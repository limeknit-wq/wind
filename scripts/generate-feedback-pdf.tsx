/**
 * 보고서 기획 피드백 PDF 생성 스크립트.
 *
 * 실행: npx tsx scripts/generate-feedback-pdf.tsx
 * 출력: ~/Downloads/보고서기획_피드백_SBT.pdf
 */

import * as React from 'react';
void React; // JSX 변환 시 React.createElement 참조 보장

import {
  Document,
  Page,
  Text,
  View,
  StyleSheet,
  renderToFile,
  Font,
} from '@react-pdf/renderer';
import { homedir } from 'os';
import { join } from 'path';

// Pretendard CDN 등록
const FONT_BASE =
  'https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/packages/pretendard/dist/public/static';
Font.register({
  family: 'Pretendard',
  fonts: [
    { src: `${FONT_BASE}/Pretendard-Regular.otf`, fontWeight: 400 },
    { src: `${FONT_BASE}/Pretendard-Medium.otf`, fontWeight: 500 },
    { src: `${FONT_BASE}/Pretendard-SemiBold.otf`, fontWeight: 600 },
    { src: `${FONT_BASE}/Pretendard-Bold.otf`, fontWeight: 700 },
    { src: `${FONT_BASE}/Pretendard-ExtraBold.otf`, fontWeight: 800 },
  ],
});
Font.registerHyphenationCallback((w) => [w]);

const C = {
  primary: '#003284',
  primaryDark: '#001F5C',
  primaryLight: '#E0E7F2',
  accent: '#3367C8',
  text: '#1F2937',
  textSecondary: '#4B5563',
  textMuted: '#9CA3AF',
  border: '#E5E7EB',
  borderDark: '#D1D5DB',
  bg: '#FFFFFF',
  bgSubtle: '#F9FAFB',
  bgWarn: '#FEF3C7',
  warnText: '#92400E',
  success: '#0B9B8E',
};

const s = StyleSheet.create({
  page: {
    backgroundColor: C.bg,
    fontFamily: 'Pretendard',
    color: C.text,
    paddingTop: 44,
    paddingHorizontal: 50,
    paddingBottom: 44,
    fontSize: 10,
    lineHeight: 1.55,
  },
  /* ── 표지 ── */
  coverWrap: {
    flex: 1,
    justifyContent: 'flex-start',
    paddingTop: 80,
  },
  coverEyebrow: {
    fontSize: 11,
    color: C.primary,
    fontWeight: 700,
    letterSpacing: 6,
    marginBottom: 16,
  },
  coverTitle: {
    fontSize: 32,
    fontWeight: 800,
    color: C.text,
    letterSpacing: -1,
    lineHeight: 1.2,
  },
  coverTitleAccent: { color: C.primary },
  coverMetaBox: {
    marginTop: 80,
    paddingTop: 18,
    borderTop: `0.6pt solid ${C.borderDark}`,
  },
  coverMetaRow: { flexDirection: 'row', marginBottom: 6 },
  coverMetaLabel: { width: 90, fontSize: 10, color: C.textMuted },
  coverMetaValue: { fontSize: 10, color: C.text, fontWeight: 600 },

  /* ── 본문 공통 ── */
  h1: {
    fontSize: 16,
    fontWeight: 800,
    color: C.text,
    marginTop: 20,
    marginBottom: 10,
    letterSpacing: -0.4,
  },
  h1First: {
    fontSize: 16,
    fontWeight: 800,
    color: C.text,
    marginTop: 0,
    marginBottom: 10,
    letterSpacing: -0.4,
  },
  h2: {
    fontSize: 12,
    fontWeight: 700,
    color: C.primaryDark,
    marginTop: 10,
    marginBottom: 6,
  },
  p: {
    fontSize: 10,
    color: C.text,
    lineHeight: 1.6,
    marginBottom: 6,
  },
  pMuted: {
    fontSize: 9.5,
    color: C.textSecondary,
    lineHeight: 1.6,
  },
  bold: { fontWeight: 700 },
  accentText: { color: C.primary, fontWeight: 600 },

  bullet: {
    flexDirection: 'row',
    marginBottom: 4,
  },
  bulletDot: {
    width: 8,
    color: C.primary,
    fontWeight: 700,
  },
  bulletText: { flex: 1, fontSize: 10, lineHeight: 1.55, color: C.text },
  subItemText: {
    fontSize: 10,
    color: C.text,
    lineHeight: 1.55,
    marginBottom: 4,
    marginLeft: 8,
  },

  /* ── 소제목 (③ ④ 등 단계 헤딩) ── */
  subhead: {
    fontSize: 10.5,
    fontWeight: 700,
    color: C.text,
    marginTop: 8,
    marginBottom: 4,
  },

  /* ── 콜아웃 박스 (강조 / 인사이트) ── */
  calloutBox: {
    borderLeftWidth: 3,
    borderLeftColor: C.primary,
    backgroundColor: C.primaryLight,
    paddingVertical: 7,
    paddingLeft: 10,
    paddingRight: 10,
    marginTop: 4,
    marginBottom: 8,
  },
  calloutTitle: {
    fontSize: 9.5,
    fontWeight: 700,
    color: C.primaryDark,
    marginBottom: 4,
  },
  calloutBullet: {
    fontSize: 9,
    color: C.primaryDark,
    lineHeight: 1.5,
    marginBottom: 2,
  },

  /* ── 콜아웃 박스 (오렌지 — 직접 인가 강조용) ── */
  calloutBoxOrange: {
    borderLeftWidth: 3,
    borderLeftColor: '#EA580C',
    backgroundColor: '#FFF7ED',
    paddingVertical: 7,
    paddingLeft: 10,
    paddingRight: 10,
    marginTop: 4,
    marginBottom: 8,
  },
  calloutTitleRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: 4,
  },
  calloutTitleOrange: {
    fontSize: 9.5,
    fontWeight: 700,
    color: '#9A3412',
    flex: 1,
  },
  calloutBulletOrange: {
    fontSize: 9,
    color: '#9A3412',
    lineHeight: 1.5,
    marginBottom: 2,
  },
  difficultyBadge: {
    backgroundColor: '#DC2626',
    paddingHorizontal: 7,
    height: 16,
    borderRadius: 3,
    display: 'flex',
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
  },
  difficultyBadgeText: {
    fontSize: 8,
    fontWeight: 700,
    color: '#fff',
    lineHeight: 1,
  },

  /* ── 카드 ── */
  card: {
    border: `0.6pt solid ${C.borderDark}`,
    borderRadius: 4,
    padding: 10,
    marginBottom: 8,
    backgroundColor: C.bg,
  },
  cardHead: {
    fontSize: 10,
    fontWeight: 700,
    color: C.text,
    marginBottom: 4,
  },
  cardBody: { fontSize: 9, color: C.textSecondary, lineHeight: 1.5 },

  /* ── 강조 박스 (경고/하이라이트) ── */
  warnBox: {
    backgroundColor: C.bgWarn,
    borderRadius: 4,
    padding: 10,
    marginBottom: 10,
    border: `0.5pt solid #FBBF24`,
  },
  warnTitle: {
    fontSize: 10.5,
    fontWeight: 700,
    color: C.warnText,
    marginBottom: 3,
  },
  warnBody: { fontSize: 9.5, color: C.warnText, lineHeight: 1.55 },

  /* ── 표 ── */
  table: {
    border: `0.6pt solid ${C.borderDark}`,
    borderRadius: 3,
    marginBottom: 10,
    overflow: 'hidden',
  },
  tr: { flexDirection: 'row' },
  th: {
    backgroundColor: C.primary,
    paddingVertical: 4,
    paddingHorizontal: 6,
  },
  thText: {
    fontSize: 8,
    fontWeight: 700,
    color: '#fff',
  },
  td: {
    paddingVertical: 3.5,
    paddingHorizontal: 6,
    borderTop: `0.4pt solid ${C.border}`,
    justifyContent: 'center',           /* 세로 가운데 정렬 */
  },
  tdText: { fontSize: 8, color: C.text, lineHeight: 1.4 },
  tdBold: { fontSize: 8, color: C.text, fontWeight: 600, lineHeight: 1.4 },
  tdMuted: { fontSize: 8, color: C.textSecondary, lineHeight: 1.4 },
  zebra: { backgroundColor: C.bgSubtle },

  /* ── 상태 뱃지 ── */
  badge: {
    height: 16,
    paddingHorizontal: 7,
    borderRadius: 3,
    alignSelf: 'flex-start',
    display: 'flex',
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
  },
  badgeText: {
    fontSize: 8,
    fontWeight: 700,
    color: '#fff',
    lineHeight: 1,
  },

  /* ── 범례 ── */
  legendRow: {
    flexDirection: 'row',
    gap: 14,
    marginTop: 6,
    marginBottom: 8,
  },
  legendItem: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 4,
  },
  legendDot: {
    width: 8, height: 8,
    borderRadius: 2,
    marginRight: 4,
  },
  legendText: {
    fontSize: 9,
    color: C.textSecondary,
  },

  /* ── 발자국 (footer) ── */
  pageFoot: {
    position: 'absolute',
    bottom: 22,
    left: 50,
    right: 50,
    flexDirection: 'row',
    justifyContent: 'space-between',
    fontSize: 8,
    color: C.textMuted,
  },
});

interface Col { width: string | number; label: string; }
function Header({ cols }: { cols: Col[] }) {
  return (
    <View style={[s.tr, s.th]}>
      {cols.map((c, i) => (
        <View key={i} style={{ width: c.width as number, justifyContent: 'center' }}>
          <Text style={s.thText}>{c.label}</Text>
        </View>
      ))}
    </View>
  );
}

function Row({ cells, zebra }: { cells: { width: string | number; node: React.ReactNode }[]; zebra?: boolean }) {
  return (
    <View style={[s.tr, zebra ? s.zebra : {}]}>
      {cells.map((c, i) => (
        <View key={i} style={[s.td, { width: c.width as number }]}>
          {typeof c.node === 'string' ? <Text style={s.tdText}>{c.node}</Text> : c.node}
        </View>
      ))}
    </View>
  );
}

function Foot({ page, total }: { page: number; total: number }) {
  return (
    <View style={s.pageFoot} fixed>
      <Text>SBT · 보장분석 보고서 기획 피드백</Text>
      <Text>{page} / {total}</Text>
    </View>
  );
}

function StatusBadge({
  kind,
  sub,
}: {
  kind: 'done' | 'possible' | 'review' | 'logic-review';
  sub?: string;
}) {
  const map = {
    done: { color: C.success, label: '이미 구현' },
    possible: { color: C.accent, label: '구현 가능' },
    review: { color: '#DC2626', label: '추가 인증 검토 필요' },
    'logic-review': { color: '#EA580C', label: '로직 검토 필요' },
  } as const;
  const { color, label } = map[kind];
  return (
    <View style={[s.badge, { backgroundColor: color }]}>
      <Text style={s.badgeText}>{sub ? `${label} (${sub})` : label}</Text>
    </View>
  );
}

function Bullet({ children }: { children: React.ReactNode }) {
  return (
    <View style={s.bullet}>
      <Text style={s.bulletDot}>·</Text>
      <Text style={s.bulletText}>{children}</Text>
    </View>
  );
}

const today = new Date();
const todayStr = `${today.getFullYear()}년 ${today.getMonth() + 1}월 ${today.getDate()}일`;

const Feedback = () => (
  <Document
    title="보고서 기획 피드백"
    author="SBT 개발팀"
    creator="SBT"
    producer="SBT"
  >
    {/* ── 표지 ── */}
    <Page size="A4" style={s.page}>
      <View style={s.coverWrap}>
        <Text style={s.coverEyebrow}>SBT INTERNAL MEMO</Text>
        <Text style={s.coverTitle}>
          보장분석 보고서 기획안{'\n'}
          <Text style={s.coverTitleAccent}>구현 검토 피드백</Text>
        </Text>
        <View style={s.coverMetaBox}>
          <View style={s.coverMetaRow}>
            <Text style={s.coverMetaLabel}>작 성 일</Text>
            <Text style={s.coverMetaValue}>{todayStr}</Text>
          </View>
          <View style={s.coverMetaRow}>
            <Text style={s.coverMetaLabel}>작 성 자</Text>
            <Text style={s.coverMetaValue}>김종완 (개발)</Text>
          </View>
        </View>
      </View>
      <Foot page={1} total={5} />
    </Page>

    {/* ── 1~2 ── */}
    <Page size="A4" style={s.page}>
      {/* 1. 기획안 요약 */}
      <Text style={s.h1First}>1. 기획안 요약</Text>
      <Text style={s.p}>
        PM 전달 기획안의 보고서 구성 항목은 아래와 같습니다.{'\n'}
        본 문서는 각 항목의 데이터 출처와 구현 가능성, 그리고 사용자 인증 흐름 측면의 제약을 중심으로 검토합니다.
      </Text>

      <View style={s.table}>
        <Header cols={[
          { width: 80, label: '영역' },
          { width: 245, label: '항목' },
          { width: 170, label: '구현 상태' },
        ]} />
        <Row cells={[
          { width: 80, node: '기본 정보' },
          { width: 245, node: '소득 (등급표)' },
          { width: 170, node: <StatusBadge kind="review" /> },
        ]} />
        <Row zebra cells={[
          { width: 80, node: '기본 정보' },
          { width: 245, node: '직업' },
          { width: 170, node: <StatusBadge kind="possible" sub="직접 입력 방식" /> },
        ]} />
        <Row cells={[
          { width: 80, node: '기본 정보' },
          { width: 245, node: '가족 구성' },
          { width: 170, node: <StatusBadge kind="review" /> },
        ]} />
        <Row zebra cells={[
          { width: 80, node: '보험' },
          { width: 245, node: '보험 가입 현황' },
          { width: 170, node: <StatusBadge kind="done" /> },
        ]} />
        <Row cells={[
          { width: 80, node: '보험' },
          { width: 245, node: '보험금 수령 내역' },
          { width: 170, node: <StatusBadge kind="done" /> },
        ]} />
        <Row zebra cells={[
          { width: 80, node: '보험' },
          { width: 245, node: '병원비 내역' },
          { width: 170, node: <StatusBadge kind="review" /> },
        ]} />
        <Row cells={[
          { width: 80, node: '보험' },
          { width: 245, node: '특정 보험 가입 시 기대 수령액 시뮬레이션' },
          { width: 170, node: <StatusBadge kind="logic-review" /> },
        ]} />
        <Row zebra cells={[
          { width: 80, node: '건강' },
          { width: 245, node: '건강 분석' },
          { width: 170, node: <StatusBadge kind="done" /> },
        ]} />
        <Row cells={[
          { width: 80, node: '건강' },
          { width: 245, node: '검사 추천 (메가케어 연계)' },
          { width: 170, node: <StatusBadge kind="possible" /> },
        ]} />
        <Row zebra cells={[
          { width: 80, node: '보장' },
          { width: 245, node: '보장 분석 (연령별 추천 금액)' },
          { width: 170, node: <StatusBadge kind="done" /> },
        ]} />
        <Row cells={[
          { width: 80, node: '추천' },
          { width: 245, node: '이번달 추천 상품' },
          { width: 170, node: <StatusBadge kind="possible" /> },
        ]} />
        <Row zebra cells={[
          { width: 80, node: '부가' },
          { width: 245, node: '보험금 수령 내역에 따른 사주풀이 (건강/사업/금전/연애 운)' },
          { width: 170, node: <StatusBadge kind="possible" /> },
        ]} />
        <Row cells={[
          { width: 80, node: '부가' },
          { width: 245, node: '사주풀이 기반 추천 보장' },
          { width: 170, node: <StatusBadge kind="possible" /> },
        ]} />
      </View>


      <Foot page={2} total={5} />
    </Page>

    {/* ── 2 + 3 ── */}
    <Page size="A4" style={s.page}>
      {/* 2. 현재 인증 구조 */}
      <Text style={s.h1First}>2. 현재 인증 구조</Text>
      <Text style={s.p}>
        본 보고서는 두 개의 외부 데이터 소스를 사용하며, 각각 별도의 본인인증을 요구합니다.{'\n'}
        (금일 메디에이지 보고서 동작 확인 결과 동일 구조)
      </Text>

      <View style={s.card}>
        <Text style={s.cardHead}>① 건강보험공단 (NHIS) — 건강검진 내역</Text>
        <Text style={s.cardBody}>
          <Text style={s.bold}>인증 방식:</Text> 카카오톡 본인인증 (간편인증){'\n'}
          <Text style={s.bold}>제공 데이터:</Text> 최근 검진 결과 / 문진 / 신체계측 / 혈액·소변 검사 등
        </Text>
      </View>

      <View style={s.card}>
        <Text style={s.cardHead}>② 보험상품 조회 — 크레딧포유 (credit4u)</Text>
        <Text style={s.cardBody}>
          <Text style={s.bold}>인증 방식:</Text> 크레딧포유 ID/PW + SMS 또는 PASS 본인확인{'\n'}
          <Text style={s.bold}>제공 데이터:</Text> 보유 보험계약 (실손/정액/자동차/화재특종/저축성), 실손 지급 내역, 분석 통계
        </Text>
      </View>

      {/* 3. 추가 인증이 필요한 항목 및 대체 방안 */}
      <Text style={s.h1}>3. 추가 인증이 필요한 항목 및 대체 방안</Text>
      <Text style={s.p}>
        기획안의 일부 항목은 위 두 인증으로 커버되지 않으며, <Text style={s.bold}>각 데이터마다 별도의 추가 인증</Text>이
        필요합니다. 항목이 늘어날수록 사용자가 보고서 1건을 받는 데 거쳐야 하는 인증 단계가 비례적으로 증가합니다.
      </Text>

      <Text style={s.h2}>3-1. 필요한 추가 인증</Text>
      <View style={s.table}>
        <Header cols={[
          { width: 130, label: '항목' },
          { width: 175, label: '데이터 출처 / API' },
          { width: 190, label: '필요한 추가 인증' },
        ]} />
        <Row cells={[
          { width: 130, node: <Text style={s.tdBold}>소득 (등급표)</Text> },
          { width: 175, node: '홈택스 — 표준재무제표 / 종합소득세 신고 자료' },
          { width: 190, node: <Text style={s.tdText}>카카오톡 또는 공동/금융 인증서{'\n'}(홈택스 별도 로그인)</Text> },
        ]} />
        <Row zebra cells={[
          { width: 130, node: <Text style={s.tdBold}>가족 구성</Text> },
          { width: 175, node: '정부24 — 가족관계증명서' },
          { width: 190, node: <Text style={s.tdText}>카카오톡 또는 공동인증서{'\n'}(정부24 별도 로그인)</Text> },
        ]} />
        <Row cells={[
          { width: 130, node: <Text style={s.tdBold}>병원비 / 진료 내역</Text> },
          { width: 175, node: 'NHIS — 진료 및 투약정보 API' },
          { width: 190, node: <Text style={s.tdText}>카카오톡 추가 인증{'\n'}(POC 호출 성공 확인)</Text> },
        ]} />
        <Row zebra cells={[
          { width: 130, node: <Text style={s.tdBold}>건강나이</Text> },
          { width: 175, node: 'NHIS — 건강나이 알아보기 API' },
          { width: 190, node: <Text style={s.tdText}>카카오톡 추가 인증{'\n'}(POC 호출 성공 확인)</Text> },
        ]} />
      </View>

      <Text style={s.h2}>3-2. 대체 방안 (추가 인증 없이 처리)</Text>
      <View style={s.table}>
        <Header cols={[
          { width: 130, label: '항목' },
          { width: 175, label: '데이터 출처 / API' },
          { width: 190, label: '대체 방안' },
        ]} />
        <Row cells={[
          { width: 130, node: <Text style={s.tdBold}>소득 (등급표)</Text> },
          { width: 175, node: '홈택스 — 표준재무제표 / 종합소득세 신고 자료' },
          { width: 190, node: <Text style={s.tdText}>사용자 직접 선택{'\n'}(대분류 등급: 5천만 이하 / 5천~1억 / 1억 이상 등)</Text> },
        ]} />
        <Row zebra cells={[
          { width: 130, node: <Text style={s.tdBold}>가족 구성</Text> },
          { width: 175, node: '정부24 — 가족관계증명서' },
          { width: 190, node: <Text style={s.tdText}>사용자 직접 입력{'\n'}(배우자 유무 / 자녀 수 등 보장 설계 핵심 정보만)</Text> },
        ]} />
        <Row cells={[
          { width: 130, node: <Text style={s.tdBold}>병원비 / 진료 내역</Text> },
          { width: 175, node: 'NHIS — 진료 및 투약정보 API' },
          { width: 190, node: '-' },
        ]} />
        <Row zebra cells={[
          { width: 130, node: <Text style={s.tdBold}>건강나이</Text> },
          { width: 175, node: 'NHIS — 건강나이 알아보기 API' },
          { width: 190, node: <Text style={s.tdText}>자체 산출 생체나이로 대체{'\n'}(이미 구현된 BioAge 엔진 활용)</Text> },
        ]} />
      </View>

      <Foot page={3} total={5} />
    </Page>

    {/* ── 4~6 ── */}
    <Page size="A4" style={s.page}>
      {/* 4. 해결 방안 — 마이데이터 */}
      <Text style={s.h1First}>4. 해결 방안 — 마이데이터</Text>
      <Text style={s.p}>
        한국의 마이데이터는 영역별로 분리되어 있어 <Text style={s.bold}>1회 동의 = 단일 마이데이터 영역 내</Text>에서만 적용됩니다.
        기획에서 작성된 데이터는 의료/금융/공공 영역에 걸쳐 있어, 마이데이터로 대체하면 3회 동의가 필요합니다.
      </Text>

      <Text style={s.h2}>4-1. 마이데이터 영역 분할</Text>
      <View style={s.table}>
        <Header cols={[
          { width: 110, label: '종류' },
          { width: 95, label: '관할 부처' },
          { width: 290, label: '커버 데이터' },
        ]} />
        <Row cells={[
          { width: 110, node: <Text style={s.tdBold}>의료 마이데이터</Text> },
          { width: 95, node: '보건복지부' },
          { width: 290, node: 'NHIS (건강검진 / 진료·투약 / 건강나이), 의료기관 진료, 약국 처방' },
        ]} />
        <Row zebra cells={[
          { width: 110, node: <Text style={s.tdBold}>금융 마이데이터</Text> },
          { width: 95, node: '금융위' },
          { width: 290, node: '보험계약 / 실손지급, 은행 / 카드 / 증권' },
        ]} />
        <Row cells={[
          { width: 110, node: <Text style={s.tdBold}>공공 마이데이터</Text> },
          { width: 95, node: '행정안전부' },
          { width: 290, node: '정부24 (가족관계 등), 홈택스 (소득 / 종합소득세), 국민연금 등' },
        ]} />
      </View>

      <Text style={s.h2}>4-2. 기획 기준 인증 횟수 비교</Text>
      <View style={s.table}>
        <Header cols={[
          { width: 195, label: '시나리오' },
          { width: 70, label: '인증 횟수' },
          { width: 230, label: '비고' },
        ]} />
        <Row cells={[
          { width: 195, node: <Text style={s.tdBold}>현재 (Codef 공개 API)</Text> },
          { width: 70, node: <Text style={[s.tdBold, { color: '#DC2626' }]}>5~7회</Text> },
          { width: 230, node: '데이터 영역마다 별도 인증 (가장 피로도 높음)' },
        ]} />
        <Row zebra cells={[
          { width: 195, node: <Text style={s.tdBold}>의료 + 금융 마이데이터</Text> },
          { width: 70, node: <Text style={[s.tdBold, { color: '#EA580C' }]}>2회</Text> },
          { width: 230, node: 'NHIS 1회 + 금융(보험·신용) 1회 — 현 credit4u 대체' },
        ]} />
        <Row cells={[
          { width: 195, node: <Text style={s.tdBold}>의료 + 금융 + 공공 모두</Text> },
          { width: 70, node: <Text style={[s.tdBold, { color: C.primary }]}>3회</Text> },
          { width: 230, node: '위 + 공공(소득/가족) 1회 — 기획안 전 항목 커버' },
        ]} />
      </View>

      <Text style={s.h2}>4-3. 도입 과정 / 방법</Text>

      <Text style={s.subhead}>① 사업자 자격 확보 — 3가지 옵션</Text>
      <View style={s.table}>
        <Header cols={[
          { width: 110, label: '옵션' },
          { width: 130, label: '자본·조직 요건' },
          { width: 75, label: '도입 기간' },
          { width: 180, label: '특징' },
        ]} />
        <Row cells={[
          { width: 110, node: <Text style={s.tdBold}>(a) 직접 인가 신청</Text> },
          { width: 130, node: <Text style={s.tdText}>자본금 5억+ / 보안·데이터 전담 조직 필수 (아래 상세)</Text> },
          { width: 75, node: <Text style={[s.tdBold, { color: '#DC2626' }]}>6~12개월</Text> },
          { width: 180, node: <Text style={s.tdText}>자율성·브랜드 통제 ↑ / 초기 비용·기간 부담 큼. 장기 사업 의지 있을 때 적합.</Text> },
        ]} />
        <Row zebra cells={[
          { width: 110, node: <Text style={s.tdBold}>(b) 기존 사업자 제휴</Text> },
          { width: 130, node: <Text style={s.tdText}>자체 인가 불요 / API 호출 권한만 받음</Text> },
          { width: 75, node: <Text style={[s.tdBold, { color: '#EA580C' }]}>1~2개월</Text> },
          { width: 180, node: <Text style={s.tdText}>가장 빠른 도입. 호출당 수수료 발생 + 제휴사 정책 변경 리스크.</Text> },
        ]} />
        <Row cells={[
          { width: 110, node: <Text style={s.tdBold}>(c) 종합포털 위탁</Text> },
          { width: 130, node: <Text style={s.tdText}>자체 인가 불요 / 표준 인터페이스만 연동</Text> },
          { width: 75, node: <Text style={[s.tdBold, { color: '#EA580C' }]}>1~3개월</Text> },
          { width: 180, node: <Text style={s.tdText}>금융결제원 등 종합포털 활용. 표준화 ↑ / 커스터마이즈 제약, 위탁료+호출 수수료.</Text> },
        ]} />
      </View>

      <View style={s.calloutBoxOrange}>
        <View style={s.calloutTitleRow}>
          <Text style={s.calloutTitleOrange}>※ (a) 직접 인가 시 주요 요건 — 금융 마이데이터 (본인신용정보관리업) 기준</Text>
          <View style={s.difficultyBadge}>
            <Text style={s.difficultyBadgeText}>어려움</Text>
          </View>
        </View>
        <Text style={s.calloutBulletOrange}>· 자본금 최소 <Text style={s.bold}>5억원</Text> (납입 자본 기준)</Text>
        <Text style={s.calloutBulletOrange}>· 조직: 정보보호 최고책임자(CISO), 개인정보 보호책임자(CPO), 데이터 분석 전담 인력</Text>
        <Text style={s.calloutBulletOrange}>· 시스템: <Text style={s.bold}>ISMS-P 인증</Text>, 본인인증 인프라, 데이터 안전 보관·암호화 체계</Text>
        <Text style={s.calloutBulletOrange}>· 심사: 금융위 본인신용정보관리업 인가 (서류 + 현장 검사 + 면접) — 6~12개월</Text>
        <Text style={s.calloutBulletOrange}>· 운영 의무: 연 1회 보안 점검, 분기별 운영 보고, 정기 감사 수검</Text>
        <Text style={s.calloutBulletOrange}>· 의료 마이데이터(보건복지부)·공공 마이데이터(행안부)는 별도 인가 절차 필요 (요건 일부 상이)</Text>
      </View>

      <View style={s.calloutBox}>
        <Text style={s.calloutTitle}>※ (b) 기존 사업자 제휴 — 대표 예시</Text>
        <Text style={s.calloutBullet}>· <Text style={s.bold}>금융 마이데이터</Text>: 토스(비바리퍼블리카) · 카카오페이 · 네이버파이낸셜 · 핀크 · KB국민카드 · 신한카드 · 미래에셋증권 등</Text>
        <Text style={s.calloutBullet}>· <Text style={s.bold}>의료 마이데이터</Text>: 메디블록 · 라이프시맨틱스 · 일부 대형병원(서울아산·세브란스 등)</Text>
        <Text style={s.calloutBullet}>· 우리(SBT)가 직접 인가받지 않고, 인가받은 위 사업자와 API 제휴 계약을 체결해 그들의 백엔드를 통해 데이터를 호출하는 방식</Text>
      </View>

      <Foot page={4} total={5} />
    </Page>

    {/* ── 4-3 (c) + ② + 5번 (5페이지) ── */}
    <Page size="A4" style={s.page}>
      <View style={s.calloutBox}>
        <Text style={s.calloutTitle}>※ (c) 종합포털 위탁 — 대표 예시</Text>
        <Text style={s.calloutBullet}>· <Text style={s.bold}>금융 마이데이터</Text>: 금융결제원(KFTC)이 운영하는 마이데이터 종합포털 — 표준 API · 동의관리 · 인증 인프라 제공</Text>
        <Text style={s.calloutBullet}>· <Text style={s.bold}>의료 마이데이터</Text>: 보건복지부의 <Text style={s.bold}>마이헬스웨이(My Healthway) 플랫폼</Text> — 의료기관·약국·NHIS 데이터 표준 인터페이스</Text>
        <Text style={s.calloutBullet}>· <Text style={s.bold}>공공 마이데이터</Text>: 행안부 공공 마이데이터 게이트웨이</Text>
      </View>

      <Text style={s.subhead}>② 단계별 도입</Text>
      <Bullet>의료 → 금융 → 공공 순으로 우선순위 도입</Bullet>
      <Bullet>전 영역 동시 도입은 비현실적 — 핵심 영역(의료)부터 PoC 후 확장 권장</Bullet>

      {/* 5. 제안 — 단/중장기 */}
      <Text style={s.h1}>5. 제안 (방향성)</Text>

      <Text style={s.h2}>5-1. 단기 — 인증 2회 흐름 유지</Text>
      <Bullet>1차 보고서 범위: <Text style={s.bold}>건강검진 결과 + 보유 보험계약</Text>만 사용</Bullet>
      <Bullet>다음 항목은 보고서에 넣지 않음:</Bullet>
      <Text style={s.subItemText}>　→ 진료/투약 내역</Text>
      <Text style={s.subItemText}>　→ NHIS 건강나이</Text>
      <Text style={s.subItemText}>　→ 소득 / 가족구성 — 사용자 직접 입력으로 대체</Text>

      <Text style={s.h2}>5-2. 중장기 — 마이데이터 단계별 도입</Text>
      <Bullet>1단계: 의료 마이데이터 — NHIS 통합 (건강검진 + 진료/투약 + 건강나이를 1회 인증으로)</Bullet>
      <Bullet>2단계: 금융 마이데이터 — 보험계약 + 신용 정보 1회 인증 (현 credit4u 대체)</Bullet>
      <Bullet>3단계 (선택): 공공 마이데이터 — 소득 / 가족구성 자동 수집</Bullet>
      <Bullet>각 단계마다 사업자 인가 또는 제휴 필요 (3~6개월/건)</Bullet>

      <Foot page={5} total={5} />
    </Page>
  </Document>
);

const OUT = join(homedir(), 'Downloads', '보고서기획_피드백_SBT.pdf');

renderToFile(<Feedback />, OUT)
  .then(() => {
    console.log(`✓ PDF 생성 완료: ${OUT}`);
  })
  .catch((err) => {
    console.error('✗ PDF 생성 실패:', err);
    process.exit(1);
  });
