import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { Fragment } from 'react';
import { COLORS, FONT } from './tokens';
import { advStyles, PageBody, PageTitle, BlockLabel, Placeholder } from './AdvancedPageChrome';
import type { AdvancedCareer } from '../../../types/insurance_report';

/**
 * INDEX 6 — 직업·커리어 분석 (2 page).
 *  ① 현재 포지션 + 직군 건강 리스크 + 소득 곡선
 *  ② 4가지 시나리오 + 코칭 핵심
 */
interface Props { data?: AdvancedCareer; }

const local = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    paddingTop: 50,
    paddingBottom: 50,
    paddingHorizontal: 50,
  },
  positionRow: { flexDirection: 'row', gap: 10, marginBottom: 14 },
  positionCol: { flex: 1, backgroundColor: COLORS.bgSecondary, padding: 12, borderRadius: 4 },
  positionLabel: { fontSize: FONT.size.caption, color: COLORS.textMuted, marginBottom: 2 },
  positionValue: { fontSize: FONT.size.body, color: COLORS.text, fontWeight: FONT.weight.semibold },
  intensityPill: {
    paddingHorizontal: 8, paddingVertical: 3,
    borderRadius: 10, fontSize: FONT.size.caption, fontWeight: FONT.weight.semibold,
    alignSelf: 'flex-start',
  },
});

function intensityColor(intensity: string) {
  if (intensity.includes('매우 높음')) return { bg: '#FFEFEC', fg: '#C2381F' };
  if (intensity.includes('높음'))      return { bg: '#FFF1E0', fg: '#A8650D' };
  if (intensity.includes('중'))        return { bg: '#FFF9E6', fg: '#8A6D0E' };
  if (intensity.includes('낮음'))      return { bg: '#E8F5EC', fg: '#1B7A3F' };
  return { bg: COLORS.bgTertiary, fg: COLORS.textMuted };
}

function formatWon(won: number | null | undefined): string {
  if (won == null) return '미지정';
  return `${Math.round(won).toLocaleString('ko-KR')}원`;
}

export default function CareerAnalysisPage({ data }: Props) {
  if (!data) {
    return (
      <Page size="A4" style={local.page}>
        <PageBody>
          <PageTitle ko="직업·커리어 분석" en="Career & Occupational Risk Analysis" />
          <Placeholder text="직업·커리어 분석 결과가 아직 준비되지 않았습니다." />
        </PageBody>
      </Page>
    );
  }

  return (
    <Fragment>
      {/* ────────── ① 포지션 + 리스크 + 소득 ────────── */}
      <Page size="A4" style={local.page}>
        <PageBody>
          <PageTitle
            ko="직업·커리어 분석"
            en="Career & Occupational Risk Analysis"
            intro={`현재 직업의 건강·소득 리스크, 커리어 시나리오별 보장 시사점을 분석합니다.${data.estimated ? ' (옵션·통계 기반 추정값 포함)' : ''}`}
          />

          <BlockLabel text="현재 포지션 진단" />
          <View style={local.positionRow}>
            <View style={local.positionCol}>
              <Text style={local.positionLabel}>소속·직무</Text>
              <Text style={local.positionValue}>{data.position?.company ?? '미지정'}</Text>
            </View>
            <View style={local.positionCol}>
              <Text style={local.positionLabel}>역할</Text>
              <Text style={local.positionValue}>{data.position?.role ?? '미지정'}</Text>
            </View>
            <View style={local.positionCol}>
              <Text style={local.positionLabel}>근무 형태</Text>
              <Text style={local.positionValue}>{data.position?.workType ?? '미지정'}</Text>
            </View>
          </View>

          <BlockLabel text="직군 건강 리스크 프로파일" />
          <View style={advStyles.tableHeader}>
            <Text style={[advStyles.tableHeaderCell, { flex: 2 }]}>리스크 영역</Text>
            <Text style={[advStyles.tableHeaderCell, { flex: 1.2 }]}>강도</Text>
            <Text style={[advStyles.tableHeaderCell, { flex: 4 }]}>해석</Text>
          </View>
          {(data.riskProfile ?? []).map((r, i) => {
            const c = intensityColor(r.intensity);
            return (
              <View key={i} style={advStyles.tableRow}>
                <Text style={[advStyles.tableCell, { flex: 2 }]}>{r.area}</Text>
                <View style={{ flex: 1.2 }}>
                  <Text style={[local.intensityPill, { backgroundColor: c.bg, color: c.fg }]}>{r.intensity}</Text>
                </View>
                <Text style={[advStyles.tableCell, { flex: 4 }]}>{r.interpretation}</Text>
              </View>
            );
          })}

          <View break />
          <BlockLabel text="소득 곡선 시뮬레이션" />
          <View style={advStyles.tableHeader}>
            <Text style={[advStyles.tableHeaderCell, { flex: 1.2 }]}>나이</Text>
            <Text style={[advStyles.tableHeaderCell, { flex: 1.5 }]}>예상 연봉</Text>
            <Text style={[advStyles.tableHeaderCell, { flex: 1.5 }]}>월 세후</Text>
            <Text style={[advStyles.tableHeaderCell, { flex: 3 }]}>가정 · 근거</Text>
          </View>
          {(data.incomeCurve ?? []).map((r, i) => (
            <View key={i} style={advStyles.tableRow}>
              <Text style={[advStyles.tableCell, { flex: 1.2 }]}>{r.age}</Text>
              <Text style={[advStyles.tableCell, { flex: 1.5 }]}>{formatWon(r.annualWon)}</Text>
              <Text style={[advStyles.tableCell, { flex: 1.5 }]}>{formatWon(r.monthlyNetWon)}</Text>
              <Text style={[advStyles.tableCell, { flex: 3 }]}>{r.basis}</Text>
            </View>
          ))}
        </PageBody>
      </Page>

      {/* ────────── ② 4가지 시나리오 + 코칭 ────────── */}
      <Page size="A4" style={local.page}>
        <PageBody>
          <PageTitle ko="커리어 시나리오 4가지" en="Career Scenarios" />

          <View style={advStyles.tableHeader}>
            <Text style={[advStyles.tableHeaderCell, { flex: 2.5 }]}>시나리오</Text>
            <Text style={[advStyles.tableHeaderCell, { flex: 1 }]}>가능성</Text>
            <Text style={[advStyles.tableHeaderCell, { flex: 5 }]}>예상 흐름 & 보장 시사점</Text>
          </View>
          {(data.scenarios ?? []).map((s, i) => (
            <View key={i} style={advStyles.tableRow}>
              <Text style={[advStyles.tableCell, { flex: 2.5, fontWeight: FONT.weight.semibold }]}>{s.name}</Text>
              <Text style={[advStyles.tableCell, { flex: 1, color: COLORS.primary, fontWeight: FONT.weight.bold }]}>
                {Math.round((s.probability ?? 0) * 100)}%
              </Text>
              <View style={{ flex: 5 }}>
                <Text style={advStyles.tableCell}>{s.flow}</Text>
                <Text style={[advStyles.tableCell, { color: COLORS.primary, marginTop: 4, fontWeight: FONT.weight.semibold }]}>
                  보장 시사: {s.insuranceImplication}
                </Text>
              </View>
            </View>
          ))}

          {data.coachingCore && (
            <>
              <BlockLabel text="커리어 코칭 핵심" />
              <View style={advStyles.paragraphBox}>
                <Text style={advStyles.paragraphText}>{data.coachingCore}</Text>
              </View>
            </>
          )}
        </PageBody>
      </Page>
    </Fragment>
  );
}
