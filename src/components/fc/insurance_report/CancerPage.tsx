import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader } from './PageChrome';
import { CancerRiskBadge } from './visual/RiskGauges';
import { computeJoinedAmounts } from './coverage-matrix';
import { hasFamilyHistoryFor } from './family-history';
import type { CancerRiskItem, InsuranceReport } from '../../../types/insurance_report';

/**
 * INDEX5 — 암 1종 1페이지 템플릿.
 * 위험도 5등급 + 발병률 + 보장 분석 + 경고신호 + 예방 가이드
 */

export interface CancerDetail {
  key: string;
  name: string;
  description: string;
  /** 연간 한국인 발생률 (10만명당) */
  incidence: string;
  /** 발병 시 평균 치료비 */
  cost: string;
  /** 관련 보장 담보 */
  coverages: { matrix: string; name: string; recommend: number }[];
  warningSigns: string[];
  preventionTips: string[];
}

interface Props {
  report: InsuranceReport;
  detail: CancerDetail;
  risk?: CancerRiskItem;
}

const styles = StyleSheet.create({
  page: { backgroundColor: COLORS.bgPrimary, fontFamily: FONT.family, color: COLORS.text },
  body: { marginTop: 28, marginHorizontal: 50 },

  topRow: { flexDirection: 'row', alignItems: 'center', gap: 22, marginBottom: 22 },
  gaugeWrap: { width: 130, alignItems: 'center' },
  topInfo: { flex: 1 },
  nameRow: { flexDirection: 'row', alignItems: 'center', gap: 10, marginBottom: 8 },
  cancerName: { fontSize: 24, fontWeight: FONT.weight.extrabold, color: COLORS.text },
  cancerDesc: { fontSize: 11, color: COLORS.textSecondary, lineHeight: 1.7 },
  familyBadge: {
    backgroundColor: '#FFF1F0',
    borderColor: COLORS.status.danger,
    borderWidth: 0.5,
    borderRadius: 10,
    paddingHorizontal: 8,
    paddingVertical: 3,
  },
  familyBadgeText: {
    fontSize: 9,
    color: COLORS.status.danger,
    fontWeight: FONT.weight.semibold,
  },

  sectionLabel: { flexDirection: 'row', alignItems: 'center', marginTop: 24, marginBottom: 10 },
  sectionLabelBar: { width: 3, height: 14, backgroundColor: COLORS.primary, marginRight: 8 },
  sectionLabelText: { fontSize: 12.5, fontWeight: FONT.weight.bold, color: COLORS.text },

  statsRow: { flexDirection: 'row', gap: 14 },
  statBox: {
    flex: 1, backgroundColor: COLORS.bgSecondary, borderRadius: 4,
    paddingVertical: 18, paddingHorizontal: 18,
  },
  statLabel: { fontSize: 10, color: COLORS.textSecondary, marginBottom: 6 },
  statValue: { fontSize: 15, fontWeight: FONT.weight.bold, color: COLORS.text },
  statValueDanger: { fontSize: 15, fontWeight: FONT.weight.bold, color: COLORS.risk.danger },

  table: { border: `0.5pt solid ${COLORS.borderDark}` },
  tableHeader: { flexDirection: 'row', backgroundColor: COLORS.primary, paddingVertical: 9 },
  th: { fontSize: 10.5, color: COLORS.textOnPrimary, fontWeight: FONT.weight.medium, textAlign: 'center' },
  tr: { flexDirection: 'row', borderTop: `0.3pt solid ${COLORS.border}`, paddingVertical: 9 },
  td: { fontSize: 10.5, color: COLORS.text, textAlign: 'center' },
  tdLeft: { fontSize: 10.5, color: COLORS.text, paddingLeft: 10 },
  tdShortage: { fontSize: 10.5, color: COLORS.risk.danger, fontWeight: FONT.weight.bold, textAlign: 'center' },
  unitLabel: { fontSize: 9, color: COLORS.textMuted, textAlign: 'right', marginBottom: 4 },

  twoCol: { flexDirection: 'row', gap: 14, marginTop: 16 },
  oneCol: {
    flex: 1, border: `0.5pt solid ${COLORS.border}`, borderRadius: 4, padding: 16,
  },
  bullet: { flexDirection: 'row', alignItems: 'flex-start', marginBottom: 8 },
  bulletDot: { width: 4, height: 4, borderRadius: 2, backgroundColor: COLORS.primary, marginTop: 6, marginRight: 8 },
  bulletText: { flex: 1, fontSize: 11, color: COLORS.textSecondary, lineHeight: 1.7 },
});

export default function CancerPage({ report, detail, risk }: Props) {
  const joined = computeJoinedAmounts(report.insurance.contracts, report.customer.name);
  const hasFamily = hasFamilyHistoryFor(detail.key, 'cancer', report.health);

  return (
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo="암 위험도 분석" titleEn={`Cancer Risk _ ${detail.name}`} />

      <View style={styles.body}>
        <View style={styles.topRow}>
          <View style={styles.gaugeWrap}>
            {risk && <CancerRiskBadge grade={risk.grade} relativeRisk={risk.relativeRisk} size={120} />}
          </View>
          <View style={styles.topInfo}>
            <View style={styles.nameRow}>
              <Text style={styles.cancerName}>{detail.name}</Text>
              {hasFamily && (
                <View style={styles.familyBadge}>
                  <Text style={styles.familyBadgeText}>가족력 있음</Text>
                </View>
              )}
            </View>
            <Text style={styles.cancerDesc}>{detail.description}</Text>
          </View>
        </View>

        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>발병 통계</Text>
        </View>
        <View style={styles.statsRow}>
          <View style={styles.statBox}>
            <Text style={styles.statLabel}>연간 발생률 (한국인)</Text>
            <Text style={styles.statValue}>{detail.incidence}</Text>
          </View>
          <View style={styles.statBox}>
            <Text style={styles.statLabel}>발병 시 평균 치료비</Text>
            <Text style={styles.statValueDanger}>{detail.cost}</Text>
          </View>
        </View>

        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>보장 분석</Text>
        </View>
        <Text style={styles.unitLabel}>(단위: 만원)</Text>
        <View style={styles.table}>
          <View style={styles.tableHeader}>
            <Text style={[styles.th, { flex: 2 }]}>관련 담보</Text>
            <Text style={[styles.th, { flex: 1 }]}>권장금액</Text>
            <Text style={[styles.th, { flex: 1 }]}>가입금액</Text>
            <Text style={[styles.th, { flex: 1 }]}>부족금액</Text>
            <Text style={[styles.th, { flex: 1 }]}>과부족</Text>
          </View>
          {detail.coverages.map((c) => {
            const j = (joined.get(c.matrix) ?? 0) / 10000;
            const shortage = Math.max(0, c.recommend - Math.floor(j));
            const sufficient = shortage === 0;
            return (
              <View key={c.matrix} style={styles.tr}>
                <Text style={[styles.tdLeft, { flex: 2 }]}>{c.name}</Text>
                <Text style={[styles.td, { flex: 1 }]}>{c.recommend.toLocaleString('en-US')}</Text>
                <Text style={[styles.td, { flex: 1 }]}>{Math.floor(j).toLocaleString('en-US')}</Text>
                <Text style={[sufficient ? styles.td : styles.tdShortage, { flex: 1 }]}>{shortage.toLocaleString('en-US')}</Text>
                <Text style={[sufficient ? { ...styles.td, color: COLORS.primary, fontWeight: FONT.weight.bold } : styles.tdShortage, { flex: 1 }]}>
                  {sufficient ? '적절' : '부족'}
                </Text>
              </View>
            );
          })}
        </View>

        <View style={styles.twoCol}>
          <View style={styles.oneCol}>
            <View style={styles.sectionLabel}>
              <View style={styles.sectionLabelBar} />
              <Text style={styles.sectionLabelText}>경고신호</Text>
            </View>
            {detail.warningSigns.map((sign, i) => (
              <View key={i} style={styles.bullet}>
                <View style={styles.bulletDot} />
                <Text style={styles.bulletText}>{sign}</Text>
              </View>
            ))}
          </View>
          <View style={styles.oneCol}>
            <View style={styles.sectionLabel}>
              <View style={styles.sectionLabelBar} />
              <Text style={styles.sectionLabelText}>예방 가이드</Text>
            </View>
            {detail.preventionTips.map((tip, i) => (
              <View key={i} style={styles.bullet}>
                <View style={styles.bulletDot} />
                <Text style={styles.bulletText}>{tip}</Text>
              </View>
            ))}
          </View>
        </View>
      </View>

      <View style={{ flexGrow: 1 }} />
    </Page>
  );
}
