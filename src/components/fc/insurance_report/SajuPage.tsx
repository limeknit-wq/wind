import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader, CustomerStrip } from './PageChrome';
import type {
  CustomerInfo,
  SajuResult,
  SajuCoverageInsight,
} from '../../../types/insurance_report';

/**
 * 사주풀이 페이지 — 생년월일 + 건강 데이터 기반.
 * `report.estimates.saju` (Gemini 산출 결과)가 있으면 사용,
 * 없으면 전체 placeholder 노출.
 */

interface Props {
  customer: CustomerInfo;
  saju?: SajuResult;
}

interface SajuSection {
  key: string;
  title: string;
  body: string;
}

const PLACEHOLDER_SECTIONS: SajuSection[] = [
  {
    key: 'general',
    title: '종합 운세',
    body: '사주풀이 데이터를 불러오지 못했습니다. 잠시 후 다시 시도해 주세요.',
  },
  { key: 'health', title: '건강 운', body: '-' },
  { key: 'business', title: '사업 운', body: '-' },
  { key: 'finance', title: '금전 운', body: '-' },
  { key: 'love', title: '연애 운', body: '-' },
];

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
    paddingTop: 50,
    paddingBottom: 50,
  },
  body: { marginTop: 22, marginHorizontal: 50 },

  introBox: {
    backgroundColor: COLORS.primarySubtle,
    borderRadius: 6,
    paddingVertical: 14,
    paddingHorizontal: 18,
    marginBottom: 18,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  introLabel: {
    fontSize: 10,
    color: COLORS.primary,
    fontWeight: FONT.weight.bold,
    letterSpacing: 0.5,
    marginBottom: 4,
  },
  introName: {
    fontSize: 16,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
  },
  introMeta: {
    flexDirection: 'column',
    alignItems: 'flex-end',
  },
  introMetaLabel: {
    fontSize: 9,
    color: COLORS.textMuted,
    marginBottom: 2,
  },
  introMetaValue: {
    fontSize: 11,
    color: COLORS.text,
    fontWeight: FONT.weight.semibold,
  },

  section: {
    border: `0.5pt solid ${COLORS.border}`,
    borderRadius: 4,
    paddingVertical: 12,
    paddingHorizontal: 18,
    marginBottom: 10,
  },
  sectionHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: 6,
  },
  sectionBar: {
    width: 3, height: 13,
    backgroundColor: COLORS.primary,
    marginRight: 8,
  },
  sectionTitle: {
    fontSize: 12,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
  },
  sectionBody: {
    fontSize: 10,
    color: COLORS.textSecondary,
    lineHeight: 1.65,
  },

  // 보장 인사이트
  insightLabel: {
    flexDirection: 'row',
    alignItems: 'center',
    marginTop: 14,
    marginBottom: 6,
  },
  insightLabelBar: {
    width: 3, height: 14, backgroundColor: COLORS.primary, marginRight: 8,
  },
  insightLabelText: {
    fontSize: 13, fontWeight: FONT.weight.bold, color: COLORS.text,
  },
  insightCard: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    border: `0.5pt solid ${COLORS.border}`,
    borderRadius: 4,
    paddingVertical: 10,
    paddingHorizontal: 14,
    marginBottom: 8,
    gap: 10,
  },
  severityPill: {
    paddingVertical: 3,
    paddingHorizontal: 7,
    borderRadius: 8,
    minWidth: 36,
    alignItems: 'center',
  },
  severityText: {
    fontSize: 8.5,
    fontWeight: FONT.weight.bold,
    color: COLORS.textOnPrimary,
    letterSpacing: 0.3,
  },
  insightContent: { flex: 1 },
  insightConcern: {
    fontSize: 10.5,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
    marginBottom: 3,
  },
  insightRecommendation: {
    fontSize: 9.5,
    color: COLORS.textSecondary,
    lineHeight: 1.6,
  },

  footnote: {
    marginTop: 10,
    fontSize: 8,
    color: COLORS.textMuted,
    lineHeight: 1.6,
  },
});

function formatBirth(b?: string): string {
  if (!b || b.length < 8) return '-';
  return `${b.slice(0, 4)}.${b.slice(4, 6)}.${b.slice(6, 8)}`;
}

function buildSections(saju?: SajuResult): SajuSection[] {
  // Gemini 호출 실패/응답 비정상 시 saju 자체가 부분적일 수 있어 saju.saju 까지 가드.
  if (!saju || !saju.saju) return PLACEHOLDER_SECTIONS;
  const s = saju.saju;
  return [
    { key: 'general', title: '종합 운세', body: s.general ?? '-' },
    { key: 'health', title: '건강 운', body: s.health ?? '-' },
    { key: 'business', title: '사업 운', body: s.business ?? '-' },
    { key: 'finance', title: '금전 운', body: s.finance ?? '-' },
    { key: 'love', title: '연애 운', body: s.love ?? '-' },
  ];
}

function severityColor(s: SajuCoverageInsight['severity']): string {
  switch (s) {
    case 'high': return COLORS.status.danger;
    case 'medium': return COLORS.status.warning;
    case 'low': return COLORS.textSecondary;
  }
}

function severityLabel(s: SajuCoverageInsight['severity']): string {
  switch (s) {
    case 'high': return '즉시';
    case 'medium': return '권장';
    case 'low': return '참고';
  }
}

export default function SajuPage({ customer, saju }: Props) {
  const sections = buildSections(saju);
  const insights = saju?.coverageInsights ?? [];

  return (
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo="사주풀이" titleEn="Saju Reading" fixed={false} paddingTop={0} />
      <CustomerStrip customer={customer} />

      <View style={styles.body}>
        <View style={styles.introBox}>
          <View>
            <Text style={styles.introLabel}>SAJU READING</Text>
            <Text style={styles.introName}>{customer.name}님의 사주풀이</Text>
          </View>
          <View style={styles.introMeta}>
            <Text style={styles.introMetaLabel}>생년월일</Text>
            <Text style={styles.introMetaValue}>{formatBirth(customer.birthDate)}</Text>
          </View>
        </View>

        {sections.map((s) => (
          <View key={s.key} style={styles.section} wrap={false}>
            <View style={styles.sectionHeader}>
              <View style={styles.sectionBar} />
              <Text style={styles.sectionTitle}>{s.title}</Text>
            </View>
            <Text style={styles.sectionBody}>{s.body}</Text>
          </View>
        ))}

        {insights.length > 0 && (
          <>
            <View style={styles.insightLabel}>
              <View style={styles.insightLabelBar} />
              <Text style={styles.insightLabelText}>사주가 전하는 보장 길잡이</Text>
            </View>
            {insights.map((it, i) => (
              <View key={i} style={styles.insightCard} wrap={false}>
                <View style={[styles.severityPill, { backgroundColor: severityColor(it.severity) }]}>
                  <Text style={styles.severityText}>{severityLabel(it.severity)}</Text>
                </View>
                <View style={styles.insightContent}>
                  <Text style={styles.insightConcern}>{it.concern}</Text>
                  <Text style={styles.insightRecommendation}>{it.recommendation}</Text>
                </View>
              </View>
            ))}
          </>
        )}

        <Text style={styles.footnote}>
          · 본 사주풀이는 생년월일을 기반으로 한 참고용 운세 분석이며, 의학·재무적 결정의 근거가 될 수 없습니다.
        </Text>
      </View>
    </Page>
  );
}
