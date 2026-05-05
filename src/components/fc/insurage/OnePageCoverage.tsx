import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader } from './PageChrome';
import { COVERAGE_MATRIX, computeJoinedAmounts, matrixKey } from './coverage-matrix';
import type { InsuranceContract } from '../../../types/insurage';

/**
 * 한장 보장 현황 (PDF p7).
 * 38담보 매트릭스. 권장금액·부족금액·과부족은 5단계에서 채울 예정 → 지금은 "-".
 * 가입금액은 보유 정상 계약 + 자동차 정상 1건의 보장 합산 (만원 단위).
 */

interface Props {
  contracts: InsuranceContract[];
}

const COL_CATEGORY = 50;
const COL_NAME = 140;
const COL_RECOMMEND = 65;
const COL_JOINED = 65;
const COL_SHORTAGE = 65;
const COL_STATUS = 110;

const CATEGORY_BG: Record<string, string> = {
  '사망': '#FEF2F2',
  '장해·간병': '#F0FDF4',
  '암': '#FEF2F2',
  '뇌': '#EFF6FF',
  '심장': '#FEF2F2',
  '의료비': '#FFF7ED',
  '입원비': '#FFF7ED',
  '수술비': '#FFF7ED',
  '운전자': '#F1F5F9',
  '주택/생활': '#F1F5F9',
};

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
  },
  topRow: {
    flexDirection: 'row',
    justifyContent: 'flex-end',
    marginTop: 18,
    marginHorizontal: 50,
    alignItems: 'center',
    gap: 6,
  },
  topRowTitle: {
    fontSize: 13,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
    flex: 1,
  },
  unitLabel: {
    fontSize: 9,
    color: COLORS.textMuted,
    marginRight: 14,
  },
  legendDot: {
    width: 8, height: 8, borderRadius: 1, marginLeft: 4,
  },
  legendText: {
    fontSize: 9,
    color: COLORS.textSecondary,
    marginLeft: 4,
  },

  table: {
    marginTop: 8,
    marginHorizontal: 50,
    marginBottom: 50,
    border: `0.5pt solid ${COLORS.borderDark}`,
  },
  trHead: {
    flexDirection: 'row',
    backgroundColor: COLORS.primary,
    paddingVertical: 3,
  },
  th: {
    fontSize: 7.5,
    color: COLORS.textOnPrimary,
    fontWeight: FONT.weight.medium,
    textAlign: 'center',
  },
  tr: {
    flexDirection: 'row',
    borderTop: `0.3pt solid ${COLORS.border}`,
    paddingVertical: 1,
  },
  tdCategory: {
    width: COL_CATEGORY,
    fontSize: 7,
    color: COLORS.text,
    fontWeight: FONT.weight.semibold,
    paddingLeft: 6,
    paddingTop: 1,
  },
  tdCategoryEmpty: {
    width: COL_CATEGORY,
    fontSize: 7,
    color: COLORS.textMuted,
    paddingLeft: 6,
    paddingTop: 1,
  },
  tdName: {
    width: COL_NAME,
    fontSize: 7,
    color: COLORS.text,
    paddingLeft: 4,
    paddingTop: 1,
  },
  tdNum: {
    width: COL_RECOMMEND,
    fontSize: 7,
    color: COLORS.text,
    textAlign: 'right',
    paddingRight: 8,
    paddingTop: 1,
  },
  tdMuted: {
    width: COL_RECOMMEND,
    fontSize: 7,
    color: COLORS.textMuted,
    textAlign: 'right',
    paddingRight: 8,
    paddingTop: 1,
  },
  tdStatus: {
    width: COL_STATUS,
    flexDirection: 'row',
    alignItems: 'center',
    paddingLeft: 6,
  },
  statusText: {
    fontSize: 6.5,
    color: COLORS.textMuted,
  },
});

export default function OnePageCoverage({ contracts }: Props) {
  const joined = computeJoinedAmounts(contracts);

  return (
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo="종합분석 보험" titleEn="Comprehensive analysis insurance" />

      <View style={styles.topRow}>
        <Text style={styles.topRowTitle}>한장 보장 현황</Text>
        <Text style={styles.unitLabel}>단위 : 만원</Text>
      </View>

      <View style={styles.table}>
        <View style={styles.trHead}>
          <Text style={[styles.th, { width: COL_CATEGORY }]}>구분</Text>
          <Text style={[styles.th, { width: COL_NAME, textAlign: 'left', paddingLeft: 4 }]}>보장항목</Text>
          <Text style={[styles.th, { width: COL_RECOMMEND }]}>권장금액</Text>
          <Text style={[styles.th, { width: COL_JOINED }]}>가입금액</Text>
          <Text style={[styles.th, { width: COL_SHORTAGE }]}>부족금액</Text>
          <Text style={[styles.th, { width: COL_STATUS, textAlign: 'left', paddingLeft: 8 }]}>과부족</Text>
        </View>

        {COVERAGE_MATRIX.map((row) => {
          const amount = joined.get(matrixKey(row));
          const amountMan = amount != null ? Math.floor(amount / 10000) : null;
          const bg = row.isFirstOfCategory ? CATEGORY_BG[row.category] ?? COLORS.bgSecondary : 'transparent';
          return (
            <View key={matrixKey(row)} style={[styles.tr, { backgroundColor: bg }]}>
              <Text style={row.isFirstOfCategory ? styles.tdCategory : styles.tdCategoryEmpty}>
                {row.isFirstOfCategory ? row.category : '-'}
              </Text>
              <Text style={styles.tdName}>{row.name}</Text>
              <Text style={styles.tdMuted}>-</Text>
              <Text style={amountMan != null && amountMan > 0 ? styles.tdNum : styles.tdMuted}>
                {amountMan != null ? amountMan.toLocaleString('en-US') : '0'}
              </Text>
              <Text style={styles.tdMuted}>-</Text>
              <View style={styles.tdStatus}>
                <Text style={styles.statusText}>(권장금액 산출중)</Text>
              </View>
            </View>
          );
        })}
      </View>
    <View style={{ flexGrow: 1 }} />
    </Page>
  );
}
