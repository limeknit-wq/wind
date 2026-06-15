import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { advStyles, PageBody, PageTitle, BlockLabel, Placeholder } from './AdvancedPageChrome';
import type { AdvancedFamily } from '../../../types/insurance_report';

/**
 * INDEX 8 — 가족·관계 분석.
 * 가족 구성원 표 + 부양 부담 타임라인 + 가족 보장 핵심 결론 카드 2.
 */
interface Props { data?: AdvancedFamily; }

const local = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    paddingTop: 50,
    paddingBottom: 50,
    paddingHorizontal: 50,
  },
  conclusionRow: { flexDirection: 'row', gap: 10, marginTop: 10 },
  conclusionCard: {
    flex: 1,
    backgroundColor: COLORS.bgSecondary,
    borderLeftWidth: 3,
    borderLeftColor: COLORS.status.danger,
    padding: 12,
    borderRadius: 4,
  },
  conclusionTitle: {
    fontSize: FONT.size.body, fontWeight: FONT.weight.bold,
    color: COLORS.status.danger, marginBottom: 6,
  },
  conclusionBody: {
    fontSize: FONT.size.small, color: COLORS.textSecondary, lineHeight: 1.6,
  },
});

export default function FamilyAnalysisPage({ data }: Props) {
  return (
    <Page size="A4" style={local.page}>
      <PageBody>
        <PageTitle
          ko="가족·관계 분석"
          en="Family & Dependent Analysis"
          intro="가족 구성원별 상태, 부양 책임, 보장 시사점을 정리합니다."
        />

        {!data ? (
          <Placeholder text="가족·관계 분석 결과가 아직 준비되지 않았습니다." />
        ) : (
          <>
            <BlockLabel text="가족 구성원 프로파일" />
            <View style={advStyles.tableHeader}>
              <Text style={[advStyles.tableHeaderCell, { flex: 1.4 }]}>구성원</Text>
              <Text style={[advStyles.tableHeaderCell, { flex: 1.6 }]}>상태</Text>
              <Text style={[advStyles.tableHeaderCell, { flex: 1.8 }]}>보장 시사점</Text>
              <Text style={[advStyles.tableHeaderCell, { flex: 2.5 }]}>해석</Text>
            </View>
            {(data.members ?? []).map((m, i) => (
              <View key={i} style={advStyles.tableRow}>
                <Text style={[advStyles.tableCell, { flex: 1.4, fontWeight: FONT.weight.bold }]}>{m.role}</Text>
                <Text style={[advStyles.tableCell, { flex: 1.6 }]}>{m.status || '—'}</Text>
                <Text style={[advStyles.tableCell, { flex: 1.8 }]}>{m.insuranceImplication || '—'}</Text>
                <Text style={[advStyles.tableCell, { flex: 2.5 }]}>{m.detail || '—'}</Text>
              </View>
            ))}

            <BlockLabel text="부양 부담 타임라인 — 「샌드위치 구간」 분석" />
            <View style={advStyles.tableHeader}>
              <Text style={[advStyles.tableHeaderCell, { flex: 1.4 }]}>시기</Text>
              <Text style={[advStyles.tableHeaderCell, { flex: 1.8 }]}>자녀 단계</Text>
              <Text style={[advStyles.tableHeaderCell, { flex: 1.8 }]}>부모 단계</Text>
              <Text style={[advStyles.tableHeaderCell, { flex: 2.5 }]}>가구 상황</Text>
            </View>
            {(data.sandwichTimeline ?? []).map((s, i) => (
              <View key={i} style={advStyles.tableRow}>
                <Text style={[advStyles.tableCell, { flex: 1.4 }]}>{s.period}</Text>
                <Text style={[advStyles.tableCell, { flex: 1.8 }]}>{s.childStage}</Text>
                <Text style={[advStyles.tableCell, { flex: 1.8 }]}>{s.parentStage}</Text>
                <Text style={[advStyles.tableCell, { flex: 2.5 }]}>{s.situation}</Text>
              </View>
            ))}

            <BlockLabel text="가족 보장 핵심 결론" />
            <View style={local.conclusionRow}>
              {(data.coverageConclusions ?? []).map((c, i) => (
                <View key={i} style={local.conclusionCard}>
                  <Text style={local.conclusionTitle}>가장 시급한 갭 {c.priority === 1 ? '①' : '②'} — {c.title}</Text>
                  <Text style={local.conclusionBody}>{c.body}</Text>
                </View>
              ))}
            </View>
          </>
        )}
      </PageBody>
    </Page>
  );
}
