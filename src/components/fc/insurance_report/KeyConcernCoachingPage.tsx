import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { Fragment } from 'react';
import { COLORS, FONT } from './tokens';
import { advStyles, PageBody, PageTitle, BlockLabel, Placeholder } from './AdvancedPageChrome';
import type { AdvancedCoreConcern } from '../../../types/insurance_report';

function stripEmoji(s: string | undefined | null): string {
  return (s ?? '').replace(/[\u{1F1E6}-\u{1F1FF}\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{2300}-\u{23FF}\uFE0F]/gu, '').trim();
}

/**
 * INDEX 14 — 핵심 고민 & AI 종합 코칭 (2 page).
 *  ① Q10 인용 + 4과제 + Decision Fatigue + 3단계 로드맵
 *  ② 편지체 코칭 + 생애 타임라인 + 마지막 한 마디
 */
interface Props { data?: AdvancedCoreConcern; }

const local = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    paddingTop: 50,
    paddingBottom: 50,
    paddingHorizontal: 50,
  },
  quoteBox: {
    backgroundColor: COLORS.bgSecondary,
    borderLeftWidth: 3,
    borderLeftColor: COLORS.primary,
    padding: 16,
    borderRadius: 4,
    marginBottom: 16,
  },
  quoteText: {
    fontSize: FONT.size.body,
    color: COLORS.textSecondary,
    lineHeight: 1.7,
    fontStyle: 'normal',
  },
  tasksRow: { flexDirection: 'row', gap: 8, marginBottom: 14 },
  taskCard: {
    flex: 1,
    padding: 12,
    borderRadius: 6,
    borderTopWidth: 3,
  },
  taskTitle: { fontSize: FONT.size.body, fontWeight: FONT.weight.bold, marginBottom: 6 },
  taskDeadline: { fontSize: FONT.size.small, color: COLORS.textSecondary, marginBottom: 4 },
  taskGap: { fontSize: FONT.size.body, fontWeight: FONT.weight.bold },
  // 타임라인
  timelineRow: { flexDirection: 'row', marginBottom: 10 },
  timelineDot: {
    width: 8, height: 8, borderRadius: 4,
    backgroundColor: COLORS.primary, marginTop: 5, marginRight: 10,
  },
  timelinePeriod: {
    fontSize: FONT.size.body, fontWeight: FONT.weight.bold, color: COLORS.primary, marginBottom: 2,
  },
  timelineLabel: { fontSize: FONT.size.body, color: COLORS.text, marginBottom: 2 },
  timelineDetail: { fontSize: FONT.size.small, color: COLORS.textSecondary, lineHeight: 1.5 },
  finalBox: {
    backgroundColor: '#FFF9E6',
    borderLeftWidth: 3,
    borderLeftColor: '#A8650D',
    padding: 14,
    borderRadius: 4,
    marginTop: 16,
  },
  finalTitle: { fontSize: FONT.size.body, fontWeight: FONT.weight.bold, color: '#A8650D', marginBottom: 6 },
});

const TASK_COLORS: Record<string, { bg: string; border: string; titleColor: string }> = {
  orange: { bg: '#FFF1E0', border: '#F89610', titleColor: '#A8650D' },
  red:    { bg: '#FFEFEC', border: '#E5302C', titleColor: '#C2381F' },
  green:  { bg: '#E8F5EC', border: '#0B9B8E', titleColor: '#1B7A3F' },
  blue:   { bg: '#E0EBFF', border: '#3367C8', titleColor: '#1A4DAF' },
};

export default function KeyConcernCoachingPage({ data }: Props) {
  if (!data) {
    return (
      <Page size="A4" style={local.page}>
        <PageBody>
          <PageTitle ko="핵심 고민 & AI 코칭" en="Core Concern & AI Coaching" />
          <Placeholder text="핵심 고민 분석 결과가 아직 준비되지 않았습니다." />
        </PageBody>
      </Page>
    );
  }

  return (
    <Fragment>
      {/* ────────── ① Q10 + 4과제 + Decision Fatigue + 3단계 로드맵 ────────── */}
      <Page size="A4" style={local.page}>
        <PageBody>
          <PageTitle ko="핵심 고민 진단" en="Core Concern Diagnosis" />

          {data.q10Quote && (
            <>
              <Text style={{ fontSize: FONT.size.subtitle, fontWeight: FONT.weight.bold, marginBottom: 6 }}>
                고객님의 현재 상황 {data.q10QuoteEstimated ? '(요약)' : '— Q10 발화 그대로'}
              </Text>
              <View style={local.quoteBox}>
                <Text style={local.quoteText}>"  {data.q10Quote}  "</Text>
              </View>
            </>
          )}

          <BlockLabel text="고객님께서 동시에 마주하신 네 가지 과제" />
          <View style={local.tasksRow}>
            {(data.fourTasks ?? []).map((t, i) => {
              const c = TASK_COLORS[t.colorTone] ?? TASK_COLORS.blue;
              return (
                <View key={i} style={[local.taskCard, { backgroundColor: c.bg, borderTopColor: c.border }]}>
                  <Text style={[local.taskTitle, { color: c.titleColor }]}>{t.title}</Text>
                  <Text style={local.taskDeadline}>{t.deadline}</Text>
                  <Text style={[local.taskGap, { color: c.titleColor }]}>{t.gap}</Text>
                </View>
              );
            })}
          </View>

          {data.decisionFatigue && (
            <>
              <BlockLabel text="왜 막막함을 느끼시는가 — 의사결정 피로 (Decision Fatigue) 진단" />
              <View style={advStyles.paragraphBox}>
                <Text style={advStyles.paragraphText}>{data.decisionFatigue}</Text>
              </View>
            </>
          )}

          {data.resolutionPrinciple && (
            <>
              <BlockLabel text="해결의 핵심 — 「동시에 시작하는 것」이 아니라 「순서를 잡는 것」" />
              <View style={advStyles.paragraphBox}>
                <Text style={advStyles.paragraphText}>{data.resolutionPrinciple}</Text>
              </View>
            </>
          )}

          {data.threeStageRoadmap && data.threeStageRoadmap.length > 0 && (
            <>
              <View break />
              <BlockLabel text="단계별 분할 로드맵" />
              <View style={advStyles.tableHeader}>
                <Text style={[advStyles.tableHeaderCell, { flex: 0.8 }]}>단계</Text>
                <Text style={[advStyles.tableHeaderCell, { flex: 2 }]}>시기</Text>
                <Text style={[advStyles.tableHeaderCell, { flex: 4 }]}>실행 항목</Text>
                <Text style={[advStyles.tableHeaderCell, { flex: 1.5 }]}>월 부담</Text>
              </View>
              {data.threeStageRoadmap.map((r) => (
                <View key={r.stage} style={advStyles.tableRow}>
                  <Text style={[advStyles.tableCell, { flex: 0.8, fontWeight: FONT.weight.bold }]}>{r.stage}단계</Text>
                  <Text style={[advStyles.tableCell, { flex: 2 }]}>{r.period}</Text>
                  <Text style={[advStyles.tableCell, { flex: 4 }]}>{r.action}</Text>
                  <Text style={[advStyles.tableCell, { flex: 1.5 }]}>{r.monthlyBurden}</Text>
                </View>
              ))}
            </>
          )}
        </PageBody>
      </Page>

      {/* ────────── ② 편지체 코칭 + 생애 타임라인 + 마지막 한 마디 ────────── */}
      <Page size="A4" style={local.page}>
        <PageBody>
          <PageTitle ko="AI 종합 코칭" en="AI Life Coaching & Timeline" />

          {data.lifeCoachingMessage && (
            <View wrap={false} style={[advStyles.paragraphBox, { backgroundColor: '#E8F5EC', borderLeftWidth: 3, borderLeftColor: '#0B9B8E', padding: 16 }]}>
              <Text style={[advStyles.cardTitle, { color: '#0B9B8E', marginBottom: 10 }]}>고객님께 드리는 메시지</Text>
              <Text style={[advStyles.paragraphText, { lineHeight: 1.8 }]}>{stripEmoji(data.lifeCoachingMessage)}</Text>
            </View>
          )}

          {data.lifeTimeline && data.lifeTimeline.length > 0 && (
            <>
              <BlockLabel text="생애 타임라인 코칭" />
              {data.lifeTimeline.map((t, i) => (
                <View key={i} style={local.timelineRow}>
                  <View style={local.timelineDot} />
                  <View style={{ flex: 1 }}>
                    <Text style={local.timelinePeriod}>{t.period}</Text>
                    <Text style={local.timelineLabel}>{t.label}</Text>
                    {t.detail && <Text style={local.timelineDetail}>{t.detail}</Text>}
                  </View>
                </View>
              ))}
            </>
          )}

          {data.finalMessage && (
            <View wrap={false} style={local.finalBox}>
              <Text style={local.finalTitle}>마지막 한 마디</Text>
              <Text style={advStyles.paragraphText}>{stripEmoji(data.finalMessage)}</Text>
            </View>
          )}
        </PageBody>
      </Page>
    </Fragment>
  );
}
