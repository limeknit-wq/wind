import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader } from './PageChrome';
import { HumanBody9Disease } from './visual/HumanBody';
import { computeJoinedAmounts } from './coverage-matrix';
import type { InsuranceReport } from '../../../types/insurance_report';

/**
 * 종합분석 (질병) — PDF p16.
 * 인체 9종 다이어그램 + 보장 분석결과 텍스트 + 보장현황 표 (치매/심장/뇌).
 */

const styles = StyleSheet.create({
  page: { backgroundColor: COLORS.bgPrimary, fontFamily: FONT.family, color: COLORS.text },
  body: { marginTop: 14, marginHorizontal: 50 },
  bottomGap: { height: 50 }, // 페이지 하단 여백
  sectionLabel: {
    flexDirection: 'row', alignItems: 'center', marginBottom: 6,
  },
  sectionLabelBar: { width: 3, height: 14, backgroundColor: COLORS.primary, marginRight: 8 },
  sectionLabelText: { fontSize: 13, fontWeight: FONT.weight.bold, color: COLORS.text },
  subSectionTitle: { fontSize: 11, color: COLORS.text, marginBottom: 4, fontWeight: FONT.weight.semibold },
  diagramWrap: { alignItems: 'center', marginVertical: 4 },
  resultMessage: {
    marginTop: 4,
    fontSize: 10,
    color: COLORS.text,
    lineHeight: 1.6,
  },
  highlightDanger: { color: COLORS.risk.danger, fontWeight: FONT.weight.bold },
  highlightWarning: { color: COLORS.risk.warning, fontWeight: FONT.weight.bold },

  table: {
    marginTop: 8, border: `0.5pt solid ${COLORS.borderDark}`, borderRadius: 2,
  },
  tableHeader: {
    flexDirection: 'row', backgroundColor: COLORS.primary, paddingVertical: 4,
  },
  th: { fontSize: 8, color: COLORS.textOnPrimary, fontWeight: FONT.weight.medium, textAlign: 'center' },
  tr: { flexDirection: 'row', borderTop: `0.3pt solid ${COLORS.border}`, paddingVertical: 3 },
  td: { fontSize: 8, color: COLORS.text, textAlign: 'center' },
  tdLeft: { fontSize: 8, color: COLORS.text, paddingLeft: 8 },
  tdShortage: { fontSize: 8, color: COLORS.risk.danger, fontWeight: FONT.weight.bold, textAlign: 'center' },
  unitLabel: { fontSize: 8, color: COLORS.textMuted, textAlign: 'right', marginBottom: 2 },
});

interface Props {
  report: InsuranceReport;
}

// 표 컬럼: 카테고리(치매/심장/뇌) + 보장항목들
const TABLE_COLS: { category: string; cols: { name: string; matrix: string }[] }[] = [
  {
    category: '치매',
    cols: [
      { name: '치매진단', matrix: '주택/생활::치매진단' },
      { name: '치매진단(경증)', matrix: '주택/생활::치매진단' },
    ],
  },
  {
    category: '심장',
    cols: [
      { name: '급성심근경색', matrix: '심장::급성심근경색증진단비' },
      { name: '허혈성심장질환', matrix: '심장::허혈성심장질환진단비' },
    ],
  },
  {
    category: '뇌',
    cols: [
      { name: '뇌졸중진단', matrix: '뇌::뇌졸중진단비' },
      { name: '뇌출혈진단', matrix: '뇌::뇌출혈진단비' },
      { name: '뇌혈관질환진단', matrix: '뇌::뇌혈관질환진단비' },
    ],
  },
];

export default function IndexOverallDisease({ report }: Props) {
  const diseases = report.estimates.diseaseRisks;
  const joined = computeJoinedAmounts(report.insurance.contracts, report.customer.name);

  // 위험도 높은 질병 찾기
  const dangerous = Object.entries(diseases ?? {})
    .filter(([, v]) => v && v.relativeRisk > 0.3)
    .map(([k]) => DISEASE_KO[k] ?? k);

  return (
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo="종합분석 (질병)" titleEn="Overall Analysis _ Disease" />

      <View style={styles.body}>
        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>질병 발생 위험도 분석</Text>
        </View>
        <Text style={styles.subSectionTitle}>한국인의 발생률 높은 질병 9종</Text>

        <View style={styles.diagramWrap}>
          {diseases && <HumanBody9Disease diseases={diseases} />}
        </View>

        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>질병 보장 분석결과</Text>
        </View>

        <Text style={styles.resultMessage}>
          {report.customer.name}님은{' '}
          {dangerous.length > 0 ? (
            <Text style={styles.highlightDanger}>{dangerous.join(', ')}</Text>
          ) : '대부분 질병'}
          이(가) 상대적으로 발생위험도가 높아요.{'\n'}
          <Text style={styles.highlightWarning}>
            치매진단, 급성심근경색, 허혈성심장질환, 뇌졸중진단
          </Text>
          {' '}등의 보장이 부족해요.
        </Text>

        <View>
          <Text style={[styles.unitLabel, { marginTop: 12 }]}>(단위: 만원)</Text>
          <View style={styles.table}>
            <View style={styles.tableHeader}>
              <Text style={[styles.th, { width: 50 }]}>구분</Text>
              {TABLE_COLS.flatMap((cat) => cat.cols.map((c) => (
                <Text key={cat.category + c.name} style={[styles.th, { flex: 1 }]}>{c.name}</Text>
              )))}
            </View>
            {/* 카테고리 헤더 행 */}
            <View style={styles.tr}>
              <Text style={[styles.tdLeft, { width: 50, fontWeight: FONT.weight.bold }]}>카테고리</Text>
              {TABLE_COLS.flatMap((cat) => cat.cols.map((c, i) => (
                <Text key={cat.category + c.name} style={[styles.td, { flex: 1, color: COLORS.primary, fontWeight: FONT.weight.semibold }]}>
                  {i === 0 ? cat.category : ''}
                </Text>
              )))}
            </View>
            {/* 건강위험도 */}
            <View style={styles.tr}>
              <Text style={[styles.tdLeft, { width: 50 }]}>건강위험도</Text>
              {TABLE_COLS.flatMap((cat) => cat.cols.map((c) => (
                <Text key={cat.category + c.name + 'risk'} style={[styles.td, { flex: 1, color: COLORS.risk.safe }]}>양호</Text>
              )))}
            </View>
            {/* 권장금액 */}
            <View style={styles.tr}>
              <Text style={[styles.tdLeft, { width: 50 }]}>권장금액</Text>
              {TABLE_COLS.flatMap((cat) => cat.cols.map((c) => {
                const rec = RECOMMEND_TABLE[c.matrix] ?? '-';
                return <Text key={`${cat.category}-${c.name}-rec`} style={[styles.td, { flex: 1 }]}>{rec}</Text>;
              }))}
            </View>
            {/* 가입금액 */}
            <View style={styles.tr}>
              <Text style={[styles.tdLeft, { width: 50 }]}>가입금액</Text>
              {TABLE_COLS.flatMap((cat) => cat.cols.map((c) => {
                const j = joined.get(c.matrix);
                const v = j != null ? Math.floor(j / 10000).toLocaleString('en-US') : '0';
                return <Text key={`${cat.category}-${c.name}-j`} style={[styles.td, { flex: 1 }]}>{v}</Text>;
              }))}
            </View>
            {/* 부족금액 */}
            <View style={styles.tr}>
              <Text style={[styles.tdLeft, { width: 50 }]}>부족금액</Text>
              {TABLE_COLS.flatMap((cat) => cat.cols.map((c) => {
                const j = (joined.get(c.matrix) ?? 0) / 10000;
                const recRaw = parseInt(RECOMMEND_TABLE[c.matrix]?.replace(/,/g, '') ?? '0', 10);
                const sh = Math.max(0, recRaw - Math.floor(j));
                return <Text key={`${cat.category}-${c.name}-sh`} style={[styles.tdShortage, { flex: 1 }]}>{sh.toLocaleString('en-US')}</Text>;
              }))}
            </View>
            {/* 과부족 */}
            <View style={styles.tr}>
              <Text style={[styles.tdLeft, { width: 50 }]}>과부족</Text>
              {TABLE_COLS.flatMap((cat) => cat.cols.map((c) => (
                <Text key={`${cat.category}-${c.name}-st`} style={[styles.tdShortage, { flex: 1 }]}>부족</Text>
              )))}
            </View>
          </View>
        </View>

        <View style={styles.bottomGap} />
      </View>
    <View style={{ flexGrow: 1 }} />
    </Page>
  );
}

const DISEASE_KO: Record<string, string> = {
  obesity: '비만', hyperlipidemia: '고지혈증', hypertension: '고혈압', diabetes: '당뇨병',
  ischemicHeart: '허혈심장질환', acuteMI: '급성심근경색', cerebrovascular: '뇌혈관질환',
  stroke: '뇌졸중', dementia: '치매',
};

// 권장금액 (만원) — INDEX1 한장보장과 동일 룰 (5단계에서 정밀화)
const RECOMMEND_TABLE: Record<string, string> = {
  '주택/생활::치매진단': '5,000',
  '심장::급성심근경색증진단비': '10,000',
  '심장::허혈성심장질환진단비': '10,000',
  '뇌::뇌졸중진단비': '7,000',
  '뇌::뇌출혈진단비': '10,000',
  '뇌::뇌혈관질환진단비': '5,000',
};
