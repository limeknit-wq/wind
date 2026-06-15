import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { advStyles, PageBody, PageTitle, Pill, Placeholder } from './AdvancedPageChrome';
import type { AdvancedSurveySummary } from '../../../types/insurance_report';

/** NanumGothic 폰트에 이모지 글리프 없음 → PDF 에서 □ 로 깨짐. 옛 응답의 이모지 strip. */
function stripEmoji(s: string): string {
  return (s ?? '').replace(/[\u{1F1E6}-\u{1F1FF}\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{2300}-\u{23FF}\uFE0F]/gu, '').trim();
}

/**
 * INDEX 4 — 설문 응답 요약.
 * Q1~Q10 표. 좌: Q번호 / 카테고리 / 옵션(pill) / 자유입력
 */
interface Props {
  data?: AdvancedSurveySummary;
}

const local = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    paddingTop: 50,
    paddingBottom: 50,
    paddingHorizontal: 50,
  },
  row: {
    flexDirection: 'row',
    paddingVertical: 10,
    paddingHorizontal: 10,
    borderBottomWidth: 0.5,
    borderBottomColor: COLORS.border,
  },
  cellQ:   { flex: 0.6, fontSize: FONT.size.body, fontWeight: FONT.weight.bold, color: COLORS.text },
  cellCat: { flex: 1.2, fontSize: FONT.size.body, color: COLORS.textSecondary },
  cellOpt: { flex: 2 },
  cellCustom: { flex: 3, fontSize: FONT.size.small, color: COLORS.textSecondary, lineHeight: 1.5 },
});

export default function SurveySummaryPage({ data }: Props) {
  return (
    <Page size="A4" style={local.page}>
      <PageBody>
        <PageTitle
          ko="설문 응답 요약"
          en="Mentoring Survey Summary"
          intro={data?.intro || 'AI 멘토링 사전 설문지 응답을 정리한 표입니다.'}
        />
        {!data?.rows || data.rows.length === 0 ? (
          <Placeholder text="설문 응답이 아직 도착하지 않았습니다." />
        ) : (
          <>
            <View style={[advStyles.tableHeader, { paddingVertical: 8 }]}>
              <Text style={[advStyles.tableHeaderCell, { flex: 0.6 }]}>Q</Text>
              <Text style={[advStyles.tableHeaderCell, { flex: 1.2 }]}>카테고리</Text>
              <Text style={[advStyles.tableHeaderCell, { flex: 2 }]}>고객 응답 (선택지)</Text>
              <Text style={[advStyles.tableHeaderCell, { flex: 3 }]}>고객 자유 입력</Text>
            </View>
            {data.rows.map((r) => (
              <View key={r.no} style={local.row}>
                <Text style={local.cellQ}>{r.no}</Text>
                <Text style={local.cellCat}>{r.category}</Text>
                <View style={local.cellOpt}>
                  <View style={advStyles.pillRow}>
                    {(r.selectedPills ?? []).map((p, i) => {
                      const clean = stripEmoji(p);
                      return clean ? <Pill key={i} text={clean} /> : null;
                    })}
                    {(!r.selectedPills || r.selectedPills.length === 0) && (
                      <Text style={{ fontSize: FONT.size.small, color: COLORS.textMuted }}>—</Text>
                    )}
                  </View>
                </View>
                <Text style={local.cellCustom}>
                  {r.customNote && stripEmoji(r.customNote).length > 0
                    ? `「${stripEmoji(r.customNote)}」`
                    : '—'}
                </Text>
              </View>
            ))}
          </>
        )}
      </PageBody>
    </Page>
  );
}
