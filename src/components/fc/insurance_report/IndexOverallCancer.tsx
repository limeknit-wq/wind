import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader } from './PageChrome';
import { HumanBody10Cancer } from './visual/HumanBody';
import { computeJoinedAmounts } from './coverage-matrix';
import { isContractForCustomer } from './mapper';
import type { InsuranceReport } from '../../../types/insurance_report';

/**
 * 종합분석 (암) — PDF p17.
 * 인체 10종 다이어그램 + 보장 분석결과 + 보장현황 + 가입담보현황 (2열).
 */

const styles = StyleSheet.create({
  page: { backgroundColor: COLORS.bgPrimary, fontFamily: FONT.family, color: COLORS.text },
  body: { marginTop: 14, marginHorizontal: 50 },
  bottomGap: { height: 50 },
  sectionLabel: { flexDirection: 'row', alignItems: 'center', marginBottom: 6 },
  sectionLabelBar: { width: 3, height: 14, backgroundColor: COLORS.primary, marginRight: 8 },
  sectionLabelText: { fontSize: 13, fontWeight: FONT.weight.bold, color: COLORS.text },
  subTitle: { fontSize: 11, color: COLORS.text, marginBottom: 4, fontWeight: FONT.weight.semibold },
  diagramWrap: { alignItems: 'center', marginVertical: 4 },
  resultMessage: { marginTop: 4, fontSize: 10, color: COLORS.text, lineHeight: 1.6 },
  highlightDanger: { color: COLORS.risk.danger, fontWeight: FONT.weight.bold },
  highlightWarning: { color: COLORS.risk.warning, fontWeight: FONT.weight.bold },

  bottomRow: { flexDirection: 'row', gap: 12, marginTop: 8 },
  bottomCol: { flex: 1 },
  unitLabel: { fontSize: 8, color: COLORS.textMuted, textAlign: 'right', marginBottom: 2 },

  table: { border: `0.5pt solid ${COLORS.borderDark}` },
  tableHeader: { flexDirection: 'row', backgroundColor: COLORS.primary, paddingVertical: 4 },
  th: { fontSize: 8, color: COLORS.textOnPrimary, fontWeight: FONT.weight.medium, textAlign: 'center', flex: 1 },
  tr: { flexDirection: 'row', borderTop: `0.3pt solid ${COLORS.border}`, paddingVertical: 3 },
  td: { fontSize: 8, color: COLORS.text, textAlign: 'center', flex: 1 },
  tdLeft: { fontSize: 8, color: COLORS.text, paddingLeft: 8 },
  tdShortage: { fontSize: 8, color: COLORS.risk.danger, fontWeight: FONT.weight.bold, textAlign: 'center', flex: 1 },
});

interface Props {
  report: InsuranceReport;
}

interface Cell { text: string | number; color?: string; shortage?: boolean; }

const CANCER_KO: Record<string, string> = {
  liver: '간암', stomach: '위암', kidney: '신장암', bladder: '방광암',
  prostate: '전립선암', lung: '폐암', gallbladder: '담낭암',
  pancreas: '췌장암', colon: '대장암', thyroid: '갑상선암',
};

const CANCER_COVERAGE_TABLE = [
  { name: '고액암진단', matrix: '암::고액암진단비', recommend: '10,000' },
  { name: '일반암진단', matrix: '암::일반암진단비', recommend: '10,000' },
  { name: '소액암진단', matrix: '암::소액암진단비', recommend: '3,000' },
];

export default function IndexOverallCancer({ report }: Props) {
  const cancers = report.estimates.cancerRisks;
  const contracts = report.insurance.contracts
    .filter((c) => c.status === '정상')
    .filter((c) => isContractForCustomer(c, report.customer.name));
  const joined = computeJoinedAmounts(report.insurance.contracts, report.customer.name);

  const dangerous = Object.entries(cancers ?? {})
    .filter(([, v]) => v && v.relativeRisk > 0.4)
    .map(([k]) => CANCER_KO[k] ?? k);

  // 가입담보현황 (암 진단 관련 담보) — 본인 피보험자 보장만 노출
  const cancerCoverages: { name: string; amount: string; company: string }[] = [];
  for (const c of contracts) {
    for (const cv of c.coverages) {
      if (cv.insuredPerson && cv.insuredPerson !== report.customer.name) continue;
      if (cv.name?.includes('암') && typeof cv.amount === 'number' && cv.amount > 0) {
        cancerCoverages.push({
          name: cv.name,
          amount: Math.floor(cv.amount / 10000).toLocaleString('en-US'),
          company: c.company ?? '',
        });
      }
    }
  }

  return (
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo="종합분석 (암)" titleEn="Overall Analysis _ Cancer" />

      <View style={styles.body}>
        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>암 발생 위험도 분석</Text>
        </View>
        <Text style={styles.subTitle}>한국인의 발생률 높은 암 10종</Text>

        <View style={styles.diagramWrap}>
          {cancers && <HumanBody10Cancer cancers={cancers} />}
        </View>

        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>암 보장 분석결과</Text>
        </View>

        <Text style={styles.resultMessage}>
          {report.customer.name}님은{' '}
          {dangerous.length > 0 ? (
            <Text style={styles.highlightDanger}>{dangerous.join(', ')}</Text>
          ) : '전반적인 암'}
          이(가) 상대적으로 발생위험도가 높아요.{'\n'}
          <Text style={styles.highlightWarning}>일반암, 고액암</Text> 진단비 항목의 보장이 부족해요.
        </Text>

        <View style={styles.bottomRow}>
          {/* 좌: 보장현황 */}
          <View style={styles.bottomCol}>
            <Text style={styles.subTitle}>보장현황</Text>
            <Text style={styles.unitLabel}>(단위: 만원)</Text>
            <View style={styles.table}>
              <View style={styles.tableHeader}>
                <Text style={[styles.th, { flex: 0.6 }]}>구분</Text>
                {CANCER_COVERAGE_TABLE.map((c) => (
                  <Text key={c.name} style={styles.th}>{c.name}</Text>
                ))}
              </View>
              {([
                { label: '건강위험도', cells: CANCER_COVERAGE_TABLE.map(() => ({ text: '양호', color: COLORS.risk.safe } as Cell)) },
                { label: '권장금액', cells: CANCER_COVERAGE_TABLE.map((c) => ({ text: c.recommend } as Cell)) },
                { label: '가입금액', cells: CANCER_COVERAGE_TABLE.map((c) => {
                  const j = joined.get(c.matrix);
                  return { text: j != null ? Math.floor(j / 10000).toLocaleString('en-US') : '-' } as Cell;
                }) },
                { label: '부족금액', cells: CANCER_COVERAGE_TABLE.map((c) => {
                  const j = (joined.get(c.matrix) ?? 0) / 10000;
                  const rec = parseInt(c.recommend.replace(/,/g, ''), 10);
                  return { text: Math.max(0, rec - Math.floor(j)).toLocaleString('en-US'), shortage: true } as Cell;
                }) },
                { label: '과부족', cells: CANCER_COVERAGE_TABLE.map(() => ({ text: '부족', shortage: true } as Cell)) },
              ] satisfies { label: string; cells: Cell[] }[]).map((row) => (
                <View key={row.label} style={styles.tr}>
                  <Text style={[styles.tdLeft, { flex: 0.6 }]}>{row.label}</Text>
                  {row.cells.map((cell, i) => (
                    <Text key={i} style={cell.shortage ? styles.tdShortage : [styles.td, { color: cell.color ?? COLORS.text }]}>
                      {cell.text}
                    </Text>
                  ))}
                </View>
              ))}
            </View>
          </View>

          {/* 우: 가입담보현황 */}
          <View style={styles.bottomCol}>
            <Text style={styles.subTitle}>가입담보현황</Text>
            <Text style={styles.unitLabel}>(단위: 만원)</Text>
            <View style={styles.table}>
              <View style={styles.tableHeader}>
                <Text style={styles.th}>구분</Text>
                <Text style={styles.th}>가입금액</Text>
                <Text style={styles.th}>보험사</Text>
              </View>
              {cancerCoverages.length > 0 ? cancerCoverages.slice(0, 9).map((c, i) => (
                <View key={i} style={styles.tr}>
                  <Text style={styles.td}>{c.name.length > 10 ? c.name.slice(0, 10) + '…' : c.name}</Text>
                  <Text style={styles.td}>{c.amount}</Text>
                  <Text style={styles.td}>{c.company.length > 6 ? c.company.slice(0, 6) + '…' : c.company}</Text>
                </View>
              )) : (
                <View style={styles.tr}>
                  <Text style={[styles.td, { flex: 3, color: COLORS.textMuted }]}>가입한 암 담보가 없습니다.</Text>
                </View>
              )}
            </View>
          </View>
        </View>

        <View style={styles.bottomGap} />
      </View>
    <View style={{ flexGrow: 1 }} />
    </Page>
  );
}
