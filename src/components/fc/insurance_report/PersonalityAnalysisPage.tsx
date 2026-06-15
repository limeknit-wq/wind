import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { advStyles, PageBody, PageTitle, BlockLabel, Placeholder } from './AdvancedPageChrome';
import type { AdvancedPersonality } from '../../../types/insurance_report';

/**
 * INDEX 7 — 성향·가치관 분석.
 * 핵심 키워드 5 + 6대 축 표 + 효과적/피해야 할 접근 카드 2.
 */
interface Props { data?: AdvancedPersonality; }

const local = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    paddingTop: 50,
    paddingBottom: 50,
    paddingHorizontal: 50,
  },
  keywordRow: { flexDirection: 'row', gap: 6, marginBottom: 12, flexWrap: 'wrap' },
  keyword: {
    backgroundColor: '#E0EBFF',
    color: '#1A4DAF',
    paddingHorizontal: 10,
    paddingVertical: 4,
    borderRadius: 12,
    fontSize: FONT.size.small,
    fontWeight: FONT.weight.semibold,
  },
  approachRow: { flexDirection: 'row', gap: 10, marginTop: 10 },
  approachCard: {
    flex: 1,
    backgroundColor: COLORS.bgSecondary,
    borderRadius: 6,
    padding: 12,
  },
  approachTitle: { fontSize: FONT.size.body, fontWeight: FONT.weight.bold, marginBottom: 12 },
  approachItem: {
    fontSize: FONT.size.small,
    color: COLORS.textSecondary,
    lineHeight: 1.6,
    marginBottom: 3,
  },
});

const AXIS_ORDER: Array<{ key: string; label: string }> = [
  { key: 'extroversion', label: '외향 ↔ 내향' },
  { key: 'logic',        label: '감정 ↔ 논리' },
  { key: 'planning',     label: '즉흥 ↔ 계획' },
  { key: 'stability',    label: '위험 추구 ↔ 안정' },
  { key: 'familyFocus',  label: '개인 ↔ 가족' },
  { key: 'trust',        label: '신뢰 ↔ 의심' },
];

export default function PersonalityAnalysisPage({ data }: Props) {
  return (
    <Page size="A4" style={local.page}>
      <PageBody>
        <PageTitle
          ko="성향·가치관 분석"
          en="Personality & Values"
          intro="설문 Q2 응답을 기반으로 한 의사결정 스타일 분석입니다. 본 보고서의 어조와 코칭 방식이 이 결과를 따릅니다."
        />

        {!data ? (
          <Placeholder text="성향 분석 결과가 아직 준비되지 않았습니다." />
        ) : (
          <>
            <BlockLabel text="핵심 키워드 5" />
            <View style={local.keywordRow}>
              {(data.keywords ?? []).map((k, i) => (
                <Text key={i} style={local.keyword}>{k}</Text>
              ))}
            </View>

            <BlockLabel text="의사결정 6대 축 분석" />
            <View style={advStyles.tableHeader}>
              <Text style={[advStyles.tableHeaderCell, { flex: 1.4 }]}>분석 축</Text>
              <Text style={[advStyles.tableHeaderCell, { flex: 1.2 }]}>위치</Text>
              <Text style={[advStyles.tableHeaderCell, { flex: 3 }]}>해석</Text>
            </View>
            {AXIS_ORDER.map(({ key, label }) => {
              const ax = data.axes?.[key];
              return (
                <View key={key} style={advStyles.tableRow}>
                  <Text style={[advStyles.tableCell, { flex: 1.4 }]}>{label}</Text>
                  <Text style={[advStyles.tableCell, { flex: 1.2, fontWeight: FONT.weight.bold }]}>{ax?.label ?? '—'}</Text>
                  <Text style={[advStyles.tableCell, { flex: 3 }]}>{ax?.interpretation ?? '—'}</Text>
                </View>
              );
            })}

            <View break />
            <BlockLabel text="고객님께 맞는 의사결정 방식" />
            <View style={local.approachRow}>
              <View style={[local.approachCard, { borderTopWidth: 3, borderTopColor: COLORS.risk.safe }]}>
                <Text style={[local.approachTitle, { color: COLORS.risk.safe }]}>✓ 효과적인 접근</Text>
                {(data.effectiveApproach ?? []).map((s, i) => (
                  <Text key={i} style={local.approachItem}>· {s}</Text>
                ))}
              </View>
              <View style={[local.approachCard, { borderTopWidth: 3, borderTopColor: COLORS.risk.danger }]}>
                <Text style={[local.approachTitle, { color: COLORS.risk.danger }]}>✗ 피해야 할 접근</Text>
                {(data.avoidApproach ?? []).map((s, i) => (
                  <Text key={i} style={local.approachItem}>· {s}</Text>
                ))}
              </View>
            </View>

            {data.toneGuide && (
              <View wrap={false}>
                <BlockLabel text="본 보고서 전반의 어조 — Q2 응답 반영" />
                <View style={advStyles.paragraphBox}>
                  <Text style={advStyles.paragraphText}>{data.toneGuide}</Text>
                </View>
              </View>
            )}
          </>
        )}
      </PageBody>
    </Page>
  );
}
