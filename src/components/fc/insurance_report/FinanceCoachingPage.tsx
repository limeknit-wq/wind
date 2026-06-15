import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { Fragment } from 'react';
import { COLORS, FONT } from './tokens';
import { advStyles, PageBody, PageTitle, BlockLabel, Placeholder } from './AdvancedPageChrome';
import type { AdvancedFinance } from '../../../types/insurance_report';

/**
 * INDEX 5 — 재무·자산 코칭 (3 page).
 *  ① 현금흐름 진단
 *  ② 자산·부채 대차 + 재무 비율 + 3년 로드맵
 *  ③ 은퇴 시뮬레이션 + 부족분 3시나리오 + 권장 결론
 */
interface Props { data?: AdvancedFinance; }

const local = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    paddingTop: 50,
    paddingBottom: 50,
    paddingHorizontal: 50,
  },
  topRow: { flexDirection: 'row', gap: 10, marginBottom: 14 },
  topCard: {
    flex: 1,
    backgroundColor: COLORS.bgSecondary,
    padding: 12,
    borderRadius: 4,
    alignItems: 'center',
  },
  topCardValue: {
    fontSize: 22, fontWeight: FONT.weight.bold, color: COLORS.primary, marginBottom: 2,
  },
  topCardLabel: {
    fontSize: FONT.size.small, color: COLORS.textSecondary,
  },
  scenarioRow: { flexDirection: 'row', gap: 8, marginTop: 10 },
  scenarioCard: {
    flex: 1,
    backgroundColor: COLORS.bgSecondary,
    padding: 12,
    borderRadius: 4,
    borderTopWidth: 3,
  },
  scenarioTitle: { fontSize: FONT.size.body, fontWeight: FONT.weight.bold, marginBottom: 6 },
  scenarioBody: { fontSize: FONT.size.small, color: COLORS.textSecondary, lineHeight: 1.6, marginBottom: 8 },
  scenarioOutcome: { fontSize: FONT.size.small, fontWeight: FONT.weight.semibold, color: COLORS.primary },
});

// ───────────── helpers ─────────────

function formatWon(won: number | null | undefined): string {
  if (won == null) return '미지정';
  return `${Math.round(won).toLocaleString('ko-KR')}원`;
}
function formatRatio(r: number | null | undefined): string {
  if (r == null) return '—';
  return `${(r * 100).toFixed(1)}%`;
}
/** NanumGothic 이모지 글리프 없음 → 깨진 □ 방지. */
function stripEmoji(s: string | undefined | null): string {
  return (s ?? '').replace(/[\u{1F1E6}-\u{1F1FF}\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{2300}-\u{23FF}\uFE0F]/gu, '').trim();
}

export default function FinanceCoachingPage({ data }: Props) {
  if (!data) {
    return (
      <Page size="A4" style={local.page}>
        <PageBody>
          <PageTitle ko="재무·자산 코칭" en="Financial Coaching" />
          <Placeholder text="재무·자산 코칭 결과가 아직 준비되지 않았습니다." />
        </PageBody>
      </Page>
    );
  }

  const monthlyIncome = formatWon(data.householdIncomeWon);
  const monthlyIncomeShort = data.householdIncomeWon != null
    ? `${Math.round(data.householdIncomeWon / 10000)}만원` : '미지정';
  const savingRatePct = formatRatio(data.savingRate);
  const debtRatioPct = formatRatio(data.debtRatio);

  return (
    <Fragment>
      {/* ────────── ① 현금흐름 ────────── */}
      <Page size="A4" style={local.page}>
        <PageBody>
          <PageTitle
            ko="재무·자산 코칭 ①"
            en="Financial Coaching — Cashflow"
            intro={`가구의 현금흐름과 자산 구성, 향후 자금 흐름을 종합 진단합니다.${data.estimated ? ' (옵션·통계 기반 추정값 포함)' : ''}`}
          />

          <View style={local.topRow}>
            <View style={local.topCard}>
              <Text style={local.topCardValue}>{monthlyIncomeShort}</Text>
              <Text style={local.topCardLabel}>가구 월 총소득 (세후)</Text>
            </View>
            <View style={[local.topCard, { backgroundColor: '#E8F5EC' }]}>
              <Text style={[local.topCardValue, { color: '#1B7A3F' }]}>{savingRatePct}</Text>
              <Text style={local.topCardLabel}>실질 저축률</Text>
            </View>
            <View style={[local.topCard, { backgroundColor: '#FFEFEC' }]}>
              <Text style={[local.topCardValue, { color: '#C2381F' }]}>{debtRatioPct}</Text>
              <Text style={local.topCardLabel}>총자산 대비 부채 비율</Text>
            </View>
          </View>

          <BlockLabel text={`가구 월간 현금흐름 진단 ${data.asOfMonth ? `(${data.asOfMonth} 기준)` : ''}`} />
          <View style={advStyles.tableHeader}>
            <Text style={[advStyles.tableHeaderCell, { flex: 2 }]}>항목</Text>
            <Text style={[advStyles.tableHeaderCell, { flex: 1.2 }]}>월 금액</Text>
            <Text style={[advStyles.tableHeaderCell, { flex: 0.7 }]}>비중</Text>
            <Text style={[advStyles.tableHeaderCell, { flex: 3 }]}>진단 및 동년배 비교</Text>
          </View>
          {(data.cashflow ?? []).map((row, i) => (
            <View key={i} style={advStyles.tableRow}>
              <Text style={[advStyles.tableCell, { flex: 2 }]}>{row.category}</Text>
              <Text style={[advStyles.tableCell, { flex: 1.2 }]}>{formatWon(row.amountWon)}</Text>
              <Text style={[advStyles.tableCell, { flex: 0.7 }]}>{formatRatio(row.ratio)}</Text>
              <Text style={[advStyles.tableCell, { flex: 3 }]}>{row.diagnosis}</Text>
            </View>
          ))}

          {data.cashflowVerdict && (
            <View wrap={false}>
              <BlockLabel text={`현금흐름 진단 — 「${stripEmoji(data.cashflowVerdict.headline)}」`} />
              <View style={advStyles.paragraphBox}>
                <Text style={advStyles.paragraphText}>{stripEmoji(data.cashflowVerdict.body)}</Text>
              </View>
            </View>
          )}
        </PageBody>
      </Page>

      {/* ────────── ② 자산·부채 대차 + 재무 비율 ────────── */}
      <Page size="A4" style={local.page}>
        <PageBody>
          <PageTitle
            ko="재무·자산 코칭 ②"
            en="Financial Coaching — Asset Allocation"
            intro="자산 구성과 부채 구조, 재무 비율을 진단하고 자산 배분 방향을 제시합니다."
          />

          <BlockLabel text={`자산·부채 대차대조표 ${data.asOfMonth ? `(${data.asOfMonth} 기준)` : ''}`} />
          <View style={advStyles.tableHeader}>
            <Text style={[advStyles.tableHeaderCell, { flex: 2 }]}>항목</Text>
            <Text style={[advStyles.tableHeaderCell, { flex: 1.5 }]}>금액</Text>
            <Text style={[advStyles.tableHeaderCell, { flex: 0.7 }]}>비중</Text>
            <Text style={[advStyles.tableHeaderCell, { flex: 3 }]}>특이사항</Text>
          </View>
          {(data.balanceSheet ?? []).map((row, i) => (
            <View key={i} style={advStyles.tableRow}>
              <Text style={[advStyles.tableCell, { flex: 2 }]}>{row.category}</Text>
              <Text style={[advStyles.tableCell, { flex: 1.5 }]}>{formatWon(row.amountWon)}</Text>
              <Text style={[advStyles.tableCell, { flex: 0.7 }]}>{formatRatio(row.ratio)}</Text>
              <Text style={[advStyles.tableCell, { flex: 3 }]}>{row.note || '—'}</Text>
            </View>
          ))}

          <BlockLabel text="주요 재무 비율 — 「자산은 양호, 유동성은 매우 빈약」" />
          <View style={advStyles.cardRow}>
            {(data.keyRatios ?? []).map((k, i) => (
              <View key={i} style={advStyles.card}>
                <Text style={advStyles.cardTitle}>{k.title}</Text>
                <Text style={advStyles.cardBody}>{k.body}</Text>
              </View>
            ))}
          </View>

        </PageBody>
      </Page>

      {/* ────────── ②-2 3년 로드맵 + 핵심 메시지 (별도 페이지, 제목 중복 X) ────────── */}
      <Page size="A4" style={local.page}>
        <PageBody>
          <BlockLabel text="권장 자산 재배분 (3년 로드맵)" />
          <View wrap={false}>
            <View style={advStyles.tableHeader}>
              <Text style={[advStyles.tableHeaderCell, { flex: 1.8 }]}>자산 카테고리</Text>
              <Text style={[advStyles.tableHeaderCell, { flex: 1 }]}>현재</Text>
              <Text style={[advStyles.tableHeaderCell, { flex: 1 }]}>3년 후 목표</Text>
              <Text style={[advStyles.tableHeaderCell, { flex: 3 }]}>실행 액션</Text>
            </View>
            {(data.rebalance3y ?? []).map((row, i) => (
              <View key={i} style={advStyles.tableRow}>
                <Text style={[advStyles.tableCell, { flex: 1.8 }]}>{row.category}</Text>
                <Text style={[advStyles.tableCell, { flex: 1 }]}>{row.current}</Text>
                <Text style={[advStyles.tableCell, { flex: 1 }]}>{row.target}</Text>
                <Text style={[advStyles.tableCell, { flex: 3 }]}>{row.action}</Text>
              </View>
            ))}
          </View>

          {data.coreMessage && (
            <View wrap={false} style={[advStyles.paragraphBox, { marginTop: 20, backgroundColor: '#FFF9E6' }]}>
              <Text style={[advStyles.cardTitle, { color: '#A8650D', marginBottom: 6 }]}>핵심 메시지</Text>
              <Text style={advStyles.paragraphText}>{stripEmoji(data.coreMessage)}</Text>
            </View>
          )}
        </PageBody>
      </Page>

      {/* ────────── ③ 은퇴 시뮬레이션 ────────── */}
      <Page size="A4" style={local.page}>
        <PageBody>
          <PageTitle
            ko="재무·자산 코칭 ③"
            en="Financial Coaching — Retirement Simulation"
            intro="은퇴 시점 필요 자금, 현 패턴 유지 시 예상 자산, 부족 금액 보완 시나리오입니다."
          />

          <BlockLabel text="현 패턴 유지 시 65세 시점 예상 자산" />
          <View style={advStyles.tableHeader}>
            <Text style={[advStyles.tableHeaderCell, { flex: 2 }]}>자산 항목</Text>
            <Text style={[advStyles.tableHeaderCell, { flex: 1.2 }]}>현재</Text>
            <Text style={[advStyles.tableHeaderCell, { flex: 1.4 }]}>65세 시점 예상</Text>
            <Text style={[advStyles.tableHeaderCell, { flex: 3 }]}>가정 · 근거</Text>
          </View>
          {(data.retirement?.assumptions ?? []).map((row, i) => (
            <View key={i} style={advStyles.tableRow}>
              <Text style={[advStyles.tableCell, { flex: 2 }]}>{row.category}</Text>
              <Text style={[advStyles.tableCell, { flex: 1.2 }]}>{row.current}</Text>
              <Text style={[advStyles.tableCell, { flex: 1.4 }]}>{row.at65}</Text>
              <Text style={[advStyles.tableCell, { flex: 3 }]}>{row.basis}</Text>
            </View>
          ))}

          {data.retirement?.shortageWon != null && (
            <View style={[advStyles.paragraphBox, { marginTop: 14, backgroundColor: '#FFEFEC' }]}>
              <Text style={{ fontSize: FONT.size.body, fontWeight: FONT.weight.bold, color: '#C2381F', marginBottom: 4 }}>
                필요액 {formatWon(data.retirement.neededWon)} 대비 약 {formatWon(data.retirement.shortageWon)} 부족
              </Text>
            </View>
          )}

          <View break />
          <BlockLabel text={`부족분 메우는 ${data.shortageScenarios?.length ?? 3}가지 시나리오`} />
          <View style={local.scenarioRow}>
            {(data.shortageScenarios ?? []).map((s, i) => {
              const colors = ['#3367C8', '#F89610', '#E5302C'];
              const bgs    = ['#E0EBFF', '#FFF1E0', '#FFEFEC'];
              return (
                <View key={i} style={[local.scenarioCard, { borderTopColor: colors[i] ?? COLORS.primary, backgroundColor: bgs[i] ?? COLORS.bgSecondary }]}>
                  <Text style={local.scenarioTitle}>{s.title}</Text>
                  <Text style={local.scenarioBody}>{s.body}</Text>
                  <Text style={local.scenarioOutcome}>{s.outcome}</Text>
                </View>
              );
            })}
          </View>

          {data.recommendation && (
            <View wrap={false} style={[advStyles.paragraphBox, { marginTop: 16 }]}>
              <Text style={[advStyles.cardTitle, { marginBottom: 6 }]}>권장 결론</Text>
              <Text style={advStyles.paragraphText}>{stripEmoji(data.recommendation)}</Text>
            </View>
          )}
        </PageBody>
      </Page>
    </Fragment>
  );
}
