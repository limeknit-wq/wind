import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader } from './PageChrome';
import { COVERAGE_MATRIX, computeJoinedAmounts, matrixKey } from './coverage-matrix';
import { computeRecommendations } from './coverage-recommend';
import type { InsuranceReport } from '../../../types/insurance_report';

/**
 * 한장 보장 현황 (PDF p7).
 * 38담보 매트릭스. 권장금액은 `coverage-recommend.ts`에서 산출 — Python 카탈로그와
 * 1:1 매핑되는 16개 행만 채우고, 나머지는 "-"로 둠 (단위 불일치/매핑 모호).
 * 가입금액은 보유 정상 계약 + 자동차 정상 1건의 보장 합산 (만원 단위).
 */

interface Props {
  report: InsuranceReport;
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
  gaugeTrack: {
    width: 90,
    height: 4,
    backgroundColor: COLORS.bgTertiary,
    borderRadius: 1,
    overflow: 'hidden',
  },
  gaugeFill: {
    height: '100%',
    borderRadius: 1,
  },
});

export default function OnePageCoverage({ report }: Props) {
  const joined = computeJoinedAmounts(report.insurance.contracts, report.customer.name);
  const recommendations = computeRecommendations(report);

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
          const key = matrixKey(row);
          const amount = joined.get(key);
          const joinedMan = amount != null ? Math.floor(amount / 10000) : 0;
          const recommend = recommendations.get(key);
          const recommendMan = recommend ? Math.round(recommend.recommended) : null;
          const shortageMan = recommendMan != null ? Math.max(0, recommendMan - joinedMan) : null;
          const bg = row.isFirstOfCategory ? CATEGORY_BG[row.category] ?? COLORS.bgSecondary : 'transparent';
          return (
            <View key={key} style={[styles.tr, { backgroundColor: bg }]}>
              <Text style={row.isFirstOfCategory ? styles.tdCategory : styles.tdCategoryEmpty}>
                {row.isFirstOfCategory ? row.category : '-'}
              </Text>
              <Text style={styles.tdName}>{row.name}</Text>
              <Text style={recommendMan != null ? styles.tdNum : styles.tdMuted}>
                {recommendMan != null ? recommendMan.toLocaleString('en-US') : '-'}
              </Text>
              <Text style={joinedMan > 0 ? styles.tdNum : styles.tdMuted}>
                {amount != null ? joinedMan.toLocaleString('en-US') : '0'}
              </Text>
              <Text style={shortageMan != null && shortageMan > 0 ? styles.tdNum : styles.tdMuted}>
                {shortageMan != null ? (shortageMan > 0 ? shortageMan.toLocaleString('en-US') : '0') : '-'}
              </Text>
              <View style={styles.tdStatus}>
                <StatusCell recommendMan={recommendMan} joinedMan={joinedMan} />
              </View>
            </View>
          );
        })}
      </View>
    <View style={{ flexGrow: 1 }} />
    </Page>
  );
}

function StatusCell({
  recommendMan,
  joinedMan,
}: {
  recommendMan: number | null;
  joinedMan: number;
}) {
  if (recommendMan == null || recommendMan === 0) {
    return <Text style={styles.statusText}>-</Text>;
  }
  const ratio = Math.min(1, joinedMan / recommendMan);
  const isOk = joinedMan >= recommendMan;
  const fillColor = isOk ? COLORS.status.success : COLORS.status.danger;
  return (
    <View style={styles.gaugeTrack}>
      <View
        style={[
          styles.gaugeFill,
          { width: `${ratio * 100}%`, backgroundColor: fillColor },
        ]}
      />
    </View>
  );
}
