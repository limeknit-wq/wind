import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { advStyles, PageBody, PageTitle, BlockLabel } from './AdvancedPageChrome';

/**
 * INDEX — 이번달 추천 상품 (FC 전용).
 *
 * 고객용 추천(`RecommendedProductsPage`) 과는 별개. 시책·수수료 등 설계사 지급 내역 포함이라
 * **출력 항목 설정 패널에서 기본 OFF** — FC 가 본인 소장용으로만 체크해서 PDF 에 포함.
 *
 * 디자인 레퍼런스: 추천상품_대시보드.html
 *  - 상단 "설계사 전용 · 고객 비공개" 배지
 *  - KPI 4개 카드 (추천상품 종수 / 합산 월납 / 예상 시책 / 예상 수수료)
 *  - 추천상품 표 (월납 / 시책 / 1회차 수수료 / 13회차 수수료)
 *  - 상품별 월납 비중 미니 바 + 부족보장 커버 현황
 */
interface Props {
  data?: RecommendedFcData;
}

export interface RecommendedFcData {
  period?: string;                                        // "2026년 6월 · 김종완 고객 · 추천 3종"
  totalMonthly?: number;                                  // 합산 월납 (원)
  expectedScheme?: number;                                // 예상 시책 합계 (원)
  expectedCommission?: number;                            // 예상 수수료 합계 (원)
  products?: Array<{
    name: string;                                         // 상품명
    coverageGap: string;                                  // 채우는 부족보장
    monthlyPremium: number;                               // 월납
    schemeNextMonth: number;                              // 시책(익월)
    commissionFirst: number;                              // 1회차 수수료
    commission13th: number;                               // 13회차 수수료
    priority: number;                                     // 우선순위
  }>;
  coverageStatus?: Array<{                                // 부족보장 커버 현황
    name: string;
    covered: boolean;
  }>;
}

const DEFAULT: RecommendedFcData = {
  period: '2026년 6월 · 추천 3종 (예시 데이터)',
  totalMonthly: 200000,
  expectedScheme: 780000,
  expectedCommission: 1170000,
  products: [
    { name: '(무)종합건강보장보험', coverageGap: '일반암·고액항암·질병사망·후유·수술', monthlyPremium: 120000, schemeNextMonth: 480000, commissionFirst: 550000, commission13th: 230000, priority: 1 },
    { name: '(무)암통합보험',         coverageGap: '일반암·고액·표적항암치료비 보강',     monthlyPremium: 50000,  schemeNextMonth: 250000, commissionFirst: 230000, commission13th: 100000, priority: 2 },
    { name: '(무)실손의료보험',       coverageGap: '상해·질병 입원의료비',                monthlyPremium: 30000,  schemeNextMonth: 50000,  commissionFirst: 40000,  commission13th: 20000,  priority: 3 },
  ],
  coverageStatus: [
    { name: '질병사망',     covered: true },
    { name: '질병후유장해', covered: true },
    { name: '일반암진단비', covered: true },
    { name: '고액·표적항암', covered: true },
    { name: '상해입원의료비', covered: true },
    { name: '질병수술비',   covered: true },
  ],
};

const local = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    paddingTop: 50,
    paddingBottom: 50,
    paddingHorizontal: 50,
  },
  lockBadge: {
    alignSelf: 'flex-start',
    backgroundColor: '#FDEAF0',
    color: '#D8345F',
    fontSize: FONT.size.caption,
    fontWeight: FONT.weight.bold,
    paddingHorizontal: 10,
    paddingVertical: 3,
    borderRadius: 11,
    marginBottom: 8,
  },
  periodBadge: {
    alignSelf: 'flex-start',
    backgroundColor: '#EEF3FC',
    color: '#2F5FBF',
    fontSize: FONT.size.caption,
    fontWeight: FONT.weight.bold,
    paddingHorizontal: 12,
    paddingVertical: 3,
    borderRadius: 12,
    marginBottom: 16,
  },
  kpiRow: { flexDirection: 'row', gap: 8, marginBottom: 14 },
  kpiCard: {
    flex: 1,
    borderWidth: 1,
    borderColor: COLORS.border,
    borderRadius: 6,
    paddingVertical: 9,
    paddingHorizontal: 10,
  },
  kpiCardHl: {
    backgroundColor: '#2F5FBF',
    borderColor: '#2F5FBF',
  },
  kpiLabel:    { fontSize: FONT.size.caption, color: COLORS.textMuted, fontWeight: FONT.weight.bold },
  kpiLabelHl:  { color: '#FFFFFF' },
  kpiValue:    { fontSize: 14, fontWeight: FONT.weight.bold, marginTop: 3 },
  kpiValueHl:  { color: '#FFFFFF' },
  kpiValueAccent: { color: '#2F5FBF' },
  kpiUnit:     { fontSize: 9, color: COLORS.textMuted, fontWeight: FONT.weight.semibold, marginLeft: 2 },
  kpiUnitHl:   { color: '#FFFFFF' },

  // 표 — 다른 페이지(advStyles.tableCell)과 동일하게 small(10) 유지, padding 만 축소
  thBlue: { backgroundColor: '#5B6B8C', color: '#FFFFFF', paddingVertical: 6, paddingHorizontal: 6, fontSize: 9, fontWeight: FONT.weight.semibold },
  td: { paddingVertical: 5, paddingHorizontal: 6, fontSize: 9, lineHeight: 1.4, color: COLORS.text, borderBottomWidth: 0.5, borderBottomColor: COLORS.border },
  tfoot: { paddingVertical: 7, paddingHorizontal: 6, fontSize: 9.5, fontWeight: FONT.weight.bold, backgroundColor: '#F1F4FA', borderTopWidth: 1.5, borderTopColor: '#5B6B8C' },
  priorityBadge: {
    alignSelf: 'flex-start',
    backgroundColor: '#EEF3FC',
    color: '#2F5FBF',
    fontSize: 8.5,
    fontWeight: FONT.weight.bold,
    paddingHorizontal: 6,
    paddingVertical: 2,
    borderRadius: 9,
  },
  schemeNote: {
    fontSize: FONT.size.caption,
    color: COLORS.textSecondary,
    marginTop: 8,
    lineHeight: 1.6,
  },

  // 한눈에 보기 — 세로 정렬로 변경. 각 카드가 가로 전체 너비를 차지해 게이지가 끝까지 채워짐.
  mixColumn: { flexDirection: 'column', gap: 10, marginTop: 8 },
  mixCard: {
    borderWidth: 1,
    borderColor: COLORS.border,
    borderRadius: 6,
    padding: 12,
  },
  mixTitle: { fontSize: FONT.size.caption, fontWeight: FONT.weight.bold, color: COLORS.textMuted, marginBottom: 8 },
  mixItem: { flexDirection: 'row', alignItems: 'center', gap: 10, marginVertical: 3 },
  mixName: { width: 110, fontSize: FONT.size.caption, color: COLORS.textMuted, fontWeight: FONT.weight.semibold },
  mixTrack: { flex: 1, height: 7, backgroundColor: '#EEF0F5', borderRadius: 4 },
  mixFill: { height: '100%', backgroundColor: '#2F5FBF', borderRadius: 4 },
  mixFillGreen: { backgroundColor: '#1F9D5B' },
  mixNum: { width: 70, textAlign: 'right', fontSize: FONT.size.caption, fontWeight: FONT.weight.bold },

  // 푸터 면책
  foot: {
    marginTop: 14,
    borderTopWidth: 0.5,
    borderTopColor: COLORS.border,
    paddingTop: 10,
    fontSize: FONT.size.caption,
    color: COLORS.textMuted,
    lineHeight: 1.7,
  },
  footWarning: { color: '#D8345F', fontWeight: FONT.weight.bold },
});

function won(n: number | undefined): string {
  if (n == null) return '—';
  return n.toLocaleString('ko-KR');
}

export default function RecommendedProductsFcPage({ data = DEFAULT }: Props) {
  const d = { ...DEFAULT, ...data };
  const products = d.products ?? [];
  const coverage = d.coverageStatus ?? [];
  const totalMonthly = products.reduce((s, p) => s + p.monthlyPremium, 0);
  const totalScheme = products.reduce((s, p) => s + p.schemeNextMonth, 0);
  const totalFirst = products.reduce((s, p) => s + p.commissionFirst, 0);
  const total13th = products.reduce((s, p) => s + p.commission13th, 0);
  const maxMonthly = Math.max(...products.map((p) => p.monthlyPremium), 1);

  return (
    <Page size="A4" style={local.page}>
      <PageBody>
        <Text style={local.lockBadge}>설계사 전용 · 고객 비공개</Text>
        <PageTitle ko="이번달 추천 상품 (FC 전용)" en="Recommended product set & commission overview (agent only)" />
        {d.period && <Text style={local.periodBadge}>{d.period}</Text>}

        {/* KPI 4 카드 */}
        <View style={local.kpiRow}>
          <View style={local.kpiCard}>
            <Text style={local.kpiLabel}>추천상품</Text>
            <Text style={local.kpiValue}>{products.length}<Text style={local.kpiUnit}> 종</Text></Text>
          </View>
          <View style={local.kpiCard}>
            <Text style={local.kpiLabel}>합산 월납보험료</Text>
            <Text style={[local.kpiValue, local.kpiValueAccent]}>{won(totalMonthly)}<Text style={local.kpiUnit}> 원</Text></Text>
          </View>
          <View style={[local.kpiCard, local.kpiCardHl]}>
            <Text style={[local.kpiLabel, local.kpiLabelHl]}>예상 시책 합계</Text>
            <Text style={[local.kpiValue, local.kpiValueHl]}>{won(totalScheme)}<Text style={[local.kpiUnit, local.kpiUnitHl]}> 원</Text></Text>
          </View>
          <View style={local.kpiCard}>
            <Text style={local.kpiLabel}>예상 수수료 합계</Text>
            <Text style={[local.kpiValue, local.kpiValueAccent]}>{won(totalFirst + total13th)}<Text style={local.kpiUnit}> 원</Text></Text>
          </View>
        </View>

        <BlockLabel text="이 고객에게 추천한 상품" />

        {/* 추천상품 표 */}
        <View style={{ flexDirection: 'row' }}>
          <Text style={[local.thBlue, { flex: 2.2 }]}>추천상품</Text>
          <Text style={[local.thBlue, { flex: 3.4 }]}>채우는 부족보장</Text>
          <Text style={[local.thBlue, { flex: 1, textAlign: 'right' }]}>월납</Text>
          <Text style={[local.thBlue, { flex: 1.1, textAlign: 'right' }]}>시책(익월)</Text>
          <Text style={[local.thBlue, { flex: 1, textAlign: 'right' }]}>1회차</Text>
          <Text style={[local.thBlue, { flex: 1, textAlign: 'right' }]}>13회차</Text>
          <Text style={[local.thBlue, { flex: 0.9, textAlign: 'right' }]}>우선순위</Text>
        </View>
        {products.map((p) => (
          <View key={p.name} style={{ flexDirection: 'row' }}>
            <Text style={[local.td, { flex: 2.2, fontWeight: FONT.weight.semibold }]}>{p.name}</Text>
            <Text style={[local.td, { flex: 3.4, color: COLORS.textSecondary }]}>{p.coverageGap}</Text>
            <Text style={[local.td, { flex: 1, textAlign: 'right', fontWeight: FONT.weight.bold }]}>{won(p.monthlyPremium)}</Text>
            <Text style={[local.td, { flex: 1.1, textAlign: 'right', fontWeight: FONT.weight.bold, color: '#2F5FBF' }]}>{won(p.schemeNextMonth)}</Text>
            <Text style={[local.td, { flex: 1, textAlign: 'right', fontWeight: FONT.weight.bold }]}>{won(p.commissionFirst)}</Text>
            <Text style={[local.td, { flex: 1, textAlign: 'right', fontWeight: FONT.weight.bold }]}>{won(p.commission13th)}</Text>
            <View style={[local.td, { flex: 0.9, alignItems: 'flex-end' }]}>
              <Text style={local.priorityBadge}>{p.priority}순위</Text>
            </View>
          </View>
        ))}

        {/* 합계 row */}
        <View style={{ flexDirection: 'row' }}>
          <Text style={[local.tfoot, { flex: 5.6 }]}>합계</Text>
          <Text style={[local.tfoot, { flex: 1, textAlign: 'right' }]}>{won(totalMonthly)}</Text>
          <Text style={[local.tfoot, { flex: 1.1, textAlign: 'right', color: '#2F5FBF' }]}>{won(totalScheme)}</Text>
          <Text style={[local.tfoot, { flex: 1, textAlign: 'right' }]}>{won(totalFirst)}</Text>
          <Text style={[local.tfoot, { flex: 1, textAlign: 'right' }]}>{won(total13th)}</Text>
          <Text style={[local.tfoot, { flex: 0.9 }]}> </Text>
        </View>

        <Text style={local.schemeNote}>
          · 실손의료보험은 시책·수수료율이 건강·암보험보다 낮게 책정됩니다.
          합계 수수료(1+13회차) {won(totalFirst + total13th)}원 + 시책 {won(totalScheme)}원
          = 설계사 총 {won(totalFirst + total13th + totalScheme)}원 (예시).
        </Text>

        {/* 한눈에 보기 */}
        <BlockLabel text="한눈에 보기" />
        <View style={local.mixColumn}>
          <View style={local.mixCard}>
            <Text style={local.mixTitle}>상품별 월납 비중 (원)</Text>
            {products.map((p) => (
              <View key={p.name} style={local.mixItem}>
                <Text style={local.mixName}>{p.name.replace(/\(무\)/, '').slice(0, 8)}</Text>
                <View style={local.mixTrack}>
                  <View style={[local.mixFill, { width: `${(p.monthlyPremium / maxMonthly) * 100}%` }]} />
                </View>
                <Text style={local.mixNum}>{won(p.monthlyPremium)}</Text>
              </View>
            ))}
          </View>
          <View style={local.mixCard}>
            <Text style={local.mixTitle}>
              부족보장 커버 현황 <Text style={{ color: '#1F9D5B' }}>{coverage.filter((c) => c.covered).length}/{coverage.length}</Text>
            </Text>
            {coverage.map((c) => (
              <View key={c.name} style={local.mixItem}>
                <Text style={local.mixName}>{c.name}</Text>
                <View style={local.mixTrack}>
                  <View style={[local.mixFill, local.mixFillGreen, { width: c.covered ? '100%' : '0%' }]} />
                </View>
                <Text style={[local.mixNum, { color: c.covered ? '#1F9D5B' : COLORS.textMuted }]}>{c.covered ? '✓' : '–'}</Text>
              </View>
            ))}
          </View>
        </View>

        <Text style={local.foot}>
          · <Text style={local.footWarning}>설계사 전용 화면</Text> — 시책·수수료 등 지급내역이 포함되어 있어 고객 보고서에는 노출하지 않습니다.{'\n'}
          · 부족보장 분석을 채우기 위해 추천한 상품을 모아 표시합니다. 수치는 자리표시용 예시입니다.
        </Text>
      </PageBody>
    </Page>
  );
}
