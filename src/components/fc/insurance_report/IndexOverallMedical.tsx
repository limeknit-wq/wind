import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader } from './PageChrome';
import { PeerCompareBar } from './visual/PeerCompareBar';
import { computeJoinedAmounts } from './coverage-matrix';
import type { InsuranceReport } from '../../../types/insurance_report';

/**
 * 종합분석 (의료비) — PDF p18.
 *  - 의료비 예측 (내년/10년/생애 누적)
 *  - 외래진료 일수 / 입원 일수
 *  - 의료비 보장 분석결과 + 보장현황 표
 */

const styles = StyleSheet.create({
  page: { backgroundColor: COLORS.bgPrimary, fontFamily: FONT.family, color: COLORS.text },
  body: { marginTop: 14, marginHorizontal: 50 },
  bottomGap: { height: 50 },
  sectionLabel: { flexDirection: 'row', alignItems: 'center', marginBottom: 8 },
  sectionLabelBar: { width: 3, height: 14, backgroundColor: COLORS.primary, marginRight: 8 },
  sectionLabelText: { fontSize: 13, fontWeight: FONT.weight.bold, color: COLORS.text },

  costBox: {
    border: `0.5pt solid ${COLORS.borderDark}`, borderRadius: 4,
    padding: 14, marginBottom: 10,
  },
  costHeader: {
    flexDirection: 'row', justifyContent: 'space-between',
    alignItems: 'baseline', marginBottom: 6,
  },
  costTitle: { fontSize: 11, fontWeight: FONT.weight.semibold, color: COLORS.text },
  costLegend: { flexDirection: 'row', gap: 12 },
  legendItem: { flexDirection: 'row', alignItems: 'center', gap: 3 },
  legendDot: { width: 8, height: 8, borderRadius: 1 },
  legendText: { fontSize: 8, color: COLORS.textSecondary, marginLeft: 3 },

  message: {
    marginVertical: 14, fontSize: 11, color: COLORS.text, textAlign: 'center', lineHeight: 1.6,
  },
  messageHighlight: { color: COLORS.risk.danger, fontWeight: FONT.weight.bold },
  subNote: {
    fontSize: 8, color: COLORS.textMuted, textAlign: 'center', marginTop: -8, marginBottom: 12,
  },

  daysRow: { flexDirection: 'row', gap: 12, marginBottom: 12 },
  daysCol: {
    flex: 1, border: `0.5pt solid ${COLORS.border}`, borderRadius: 4, padding: 10,
  },
  daysTitle: { fontSize: 10, fontWeight: FONT.weight.bold, color: COLORS.text, marginBottom: 6 },

  unitLabel: { fontSize: 8, color: COLORS.textMuted, textAlign: 'right', marginBottom: 2 },
  table: { border: `0.5pt solid ${COLORS.borderDark}` },
  tableHeader: { flexDirection: 'row', backgroundColor: COLORS.primary, paddingVertical: 5 },
  th: { fontSize: 8.5, color: COLORS.textOnPrimary, fontWeight: FONT.weight.medium, textAlign: 'center', flex: 1 },
  tr: { flexDirection: 'row', borderTop: `0.3pt solid ${COLORS.border}`, paddingVertical: 4 },
  td: { fontSize: 8.5, color: COLORS.text, textAlign: 'center', flex: 1 },
  tdLeft: { fontSize: 8.5, color: COLORS.text, paddingLeft: 8 },
  tdShortage: { fontSize: 8.5, color: COLORS.risk.danger, fontWeight: FONT.weight.bold, textAlign: 'center', flex: 1 },
});

interface Props {
  report: InsuranceReport;
}

interface Cell { text: string | number; shortage?: boolean; }

const SELF_COLOR = '#3DB3F0';

const MEDICAL_COVERAGE_TABLE = [
  { name: '질병입원의료비', matrix: '의료비::질병입원의료비', recommend: 5000 },
  { name: '질병통원의료비', matrix: '의료비::질병통원의료비', recommend: 30 },
  { name: '질병입원일당', matrix: '입원비::질병입원일당', recommend: 5 },
  { name: '질병수술', matrix: '수술비::질병수술', recommend: 2000 },
  { name: '질병종수술', matrix: '수술비::질병종수술', recommend: 2000 },
  { name: '특정질병수술', matrix: '수술비::특정질병수술', recommend: 1500 },
];

export default function IndexOverallMedical({ report }: Props) {
  const m = report.estimates.medicalCosts;
  const joined = computeJoinedAmounts(report.insurance.contracts, report.customer.name);
  if (!m) return null;

  return (
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo="종합분석 (의료비)" titleEn="Overall Analysis _ Medical expenses" />

      <View style={styles.body}>
        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>의료비 예측</Text>
        </View>

        <View style={styles.costBox}>
          <View style={styles.costHeader}>
            <Text style={styles.costTitle}>의료비 (원)</Text>
            <View style={styles.costLegend}>
              <View style={styles.legendItem}>
                <View style={[styles.legendDot, { backgroundColor: COLORS.borderDark }]} />
                <Text style={styles.legendText}>동년배 평균</Text>
              </View>
              <View style={styles.legendItem}>
                <View style={[styles.legendDot, { backgroundColor: SELF_COLOR }]} />
                <Text style={styles.legendText}>본인</Text>
              </View>
            </View>
          </View>
          <PeerCompareBar label="내년" selfValue={m.nextYear.self} peerValue={m.nextYear.peerAverage} />
          <PeerCompareBar label="10년 누적" selfValue={m.tenYear.self} peerValue={m.tenYear.peerAverage} />
          <PeerCompareBar label="생애 누적" selfValue={m.lifetime.self} peerValue={m.lifetime.peerAverage} />
        </View>

        <Text style={styles.message}>
          {report.customer.name}님의 기대수명까지 지출할 의료비는 총{' '}
          <Text style={styles.messageHighlight}>{m.lifetime.self.toLocaleString('en-US')}원</Text> 입니다.
        </Text>
        <Text style={styles.subNote}>
          표적항암약물치료비, 중입자 치료 등의 비급여 항목은 포함되지 않은 최소로 준비해야할 금액입니다
        </Text>

        <View style={styles.daysRow}>
          <View style={styles.daysCol}>
            <Text style={styles.daysTitle}>외래진료 일수</Text>
            {m.outpatientDays && (
              <>
                <PeerCompareBar label="내년도" selfValue={m.outpatientDays.nextYear} peerValue={m.outpatientDays.nextYear + 2}
                  selfFormat={(v) => v.toString()} width={220} />
                <PeerCompareBar label="10년 누적" selfValue={m.outpatientDays.tenYear} peerValue={Math.round(m.outpatientDays.tenYear * 1.1)}
                  selfFormat={(v) => v.toString()} width={220} />
                <PeerCompareBar label="생애 누적" selfValue={m.outpatientDays.lifetime} peerValue={m.outpatientDays.peerLifetime}
                  selfFormat={(v) => v.toLocaleString('en-US')} width={220} />
              </>
            )}
          </View>
          <View style={styles.daysCol}>
            <Text style={styles.daysTitle}>입원 일수</Text>
            {m.inpatientDays && (
              <>
                <PeerCompareBar label="내년도" selfValue={m.inpatientDays.nextYear} peerValue={m.inpatientDays.nextYear + 2}
                  selfFormat={(v) => v.toString()} width={220} />
                <PeerCompareBar label="10년 누적" selfValue={m.inpatientDays.tenYear} peerValue={Math.round(m.inpatientDays.tenYear * 1.1)}
                  selfFormat={(v) => v.toString()} width={220} />
                <PeerCompareBar label="생애 누적" selfValue={m.inpatientDays.lifetime} peerValue={m.inpatientDays.peerLifetime}
                  selfFormat={(v) => v.toLocaleString('en-US')} width={220} />
              </>
            )}
          </View>
        </View>

        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>의료비 보장 분석결과</Text>
        </View>
        <Text style={[styles.message, { fontSize: 10, marginVertical: 4, textAlign: 'left' }]}>
          <Text style={styles.messageHighlight}>의료비, 입원비, 수술비</Text> 항목의 보장이 부족해요.
        </Text>

        <Text style={styles.unitLabel}>(단위: 만원)</Text>
        <View style={styles.table}>
          <View style={styles.tableHeader}>
            <Text style={[styles.th, { flex: 0.7 }]}>구분</Text>
            {MEDICAL_COVERAGE_TABLE.map((c) => (
              <Text key={c.name} style={styles.th}>{c.name}</Text>
            ))}
          </View>
          {([
            { label: '권장금액', cells: MEDICAL_COVERAGE_TABLE.map((c) => ({ text: c.recommend.toLocaleString('en-US') } as Cell)) },
            { label: '가입금액', cells: MEDICAL_COVERAGE_TABLE.map((c) => {
              const j = joined.get(c.matrix);
              return { text: j != null ? Math.floor(j / 10000).toLocaleString('en-US') : '-' } as Cell;
            }) },
            { label: '부족금액', cells: MEDICAL_COVERAGE_TABLE.map((c) => {
              const j = (joined.get(c.matrix) ?? 0) / 10000;
              return { text: Math.max(0, c.recommend - Math.floor(j)).toLocaleString('en-US'), shortage: true } as Cell;
            }) },
            { label: '과부족', cells: MEDICAL_COVERAGE_TABLE.map(() => ({ text: '부족', shortage: true } as Cell)) },
          ] satisfies { label: string; cells: Cell[] }[]).map((row) => (
            <View key={row.label} style={styles.tr}>
              <Text style={[styles.tdLeft, { flex: 0.7 }]}>{row.label}</Text>
              {row.cells.map((cell, i) => (
                <Text key={i} style={cell.shortage ? styles.tdShortage : styles.td}>{cell.text}</Text>
              ))}
            </View>
          ))}
        </View>

        <View style={styles.bottomGap} />
      </View>
    <View style={{ flexGrow: 1 }} />
    </Page>
  );
}
