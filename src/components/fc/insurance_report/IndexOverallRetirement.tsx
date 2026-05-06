import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader } from './PageChrome';
import { SemicircleGauge } from './visual/RiskGauges';
import type { InsuranceReport } from '../../../types/insurance_report';

/**
 * 종합분석 (노후준비) — PDF p19.
 *  - 기대수명/노화등수/노화속도 반원 게이지 3개
 *  - 노후자금 표
 *  - 사망보험금 (50년 후 가치 변화 + 추천 사망보험금)
 */

const styles = StyleSheet.create({
  page: { backgroundColor: COLORS.bgPrimary, fontFamily: FONT.family, color: COLORS.text },
  body: { marginTop: 14, marginHorizontal: 50 },
  bottomGap: { height: 40 },
  sectionLabel: { flexDirection: 'row', alignItems: 'center', marginBottom: 8 },
  sectionLabelBar: { width: 3, height: 14, backgroundColor: COLORS.primary, marginRight: 8 },
  sectionLabelText: { fontSize: 13, fontWeight: FONT.weight.bold, color: COLORS.text },

  gaugeRow: { flexDirection: 'row', justifyContent: 'space-around', alignItems: 'flex-start', marginVertical: 12 },
  gaugeWrap: { alignItems: 'center' },
  gaugeTitle: { fontSize: 10, color: COLORS.textSecondary, marginBottom: 4, fontWeight: FONT.weight.semibold },

  notes: {
    marginTop: 6, marginBottom: 14,
  },
  noteLine: { fontSize: 8.5, color: COLORS.textSecondary, lineHeight: 1.6, marginBottom: 2 },
  noteCallout: { fontSize: 9.5, color: COLORS.text, marginTop: 6, lineHeight: 1.6 },

  fundRow: { flexDirection: 'row', gap: 12, marginTop: 6, marginBottom: 12 },
  fundCol: { flex: 1 },
  infoTable: { border: `0.5pt solid ${COLORS.borderDark}`, borderRadius: 4 },
  infoRow: { flexDirection: 'row', borderBottom: `0.3pt solid ${COLORS.border}`, paddingVertical: 6, paddingHorizontal: 10 },
  infoRowLast: { borderBottom: 'none' },
  infoLabel: { flex: 1, fontSize: 9, color: COLORS.textSecondary },
  infoValue: { fontSize: 10, color: COLORS.text, fontWeight: FONT.weight.semibold, textAlign: 'right' },

  highlightBox: {
    backgroundColor: '#FEF2F2', borderRadius: 4, paddingVertical: 12, paddingHorizontal: 14,
  },
  highlightTitle: { fontSize: 9.5, color: COLORS.risk.danger, fontWeight: FONT.weight.bold, marginBottom: 4 },
  highlightValue: { fontSize: 14, color: COLORS.risk.danger, fontWeight: FONT.weight.extrabold, textAlign: 'right' },

  deathBenefitRow: { flexDirection: 'row', gap: 12, alignItems: 'center', marginTop: 6 },
  deathBox: {
    flex: 1, padding: 12, borderRadius: 4, border: `0.7pt solid ${COLORS.borderDark}`,
    alignItems: 'center',
  },
  deathBoxTitle: { fontSize: 9, color: COLORS.text, fontWeight: FONT.weight.bold, marginBottom: 6 },
  deathBoxItem: { fontSize: 10, color: COLORS.text, marginBottom: 3 },
  deathBoxItemAccent: { fontSize: 11, color: COLORS.risk.danger, fontWeight: FONT.weight.bold, marginBottom: 3 },
  arrowText: { fontSize: 14, color: COLORS.textMuted },
});

interface Props {
  report: InsuranceReport;
}

export default function IndexOverallRetirement({ report }: Props) {
  const l = report.estimates.lifespan;
  const c = report.customer;
  if (!l) return null;

  const fmtWon = (n?: number) => n != null ? n.toLocaleString('en-US') + ' 원' : '-';

  return (
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo="종합분석 (노후준비)" titleEn="Overall Analysis _ preparation for life after retirement" />

      <View style={styles.body}>
        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>기대수명</Text>
        </View>

        <View style={styles.gaugeRow}>
          <View style={styles.gaugeWrap}>
            <Text style={styles.gaugeTitle}>기대수명</Text>
            <SemicircleGauge
              centerLabel={`${l.expectedAge}`}
              centerUnit="세"
              subLabel={`${c.name} 님의 기대수명`}
              leftLabel="평균"
              rightLabel=""
              markerPosition={Math.min(1, Math.max(0, (l.expectedAge - 70) / 30))}
              width={150}
            />
          </View>
          <View style={styles.gaugeWrap}>
            <Text style={styles.gaugeTitle}>노화등수</Text>
            <SemicircleGauge
              centerLabel={`${l.agingRank ?? '-'}`}
              centerUnit="등"
              subLabel={`${c.name} 님의 노화등수`}
              leftLabel="1"
              rightLabel="100"
              markerPosition={(l.agingRank ?? 50) / 100}
              width={150}
            />
          </View>
          <View style={styles.gaugeWrap}>
            <Text style={styles.gaugeTitle}>노화속도</Text>
            <SemicircleGauge
              centerLabel={`${l.agingPace ?? '-'}`}
              centerUnit="배"
              subLabel={`${c.name} 님의 노화속도`}
              leftLabel="0.5"
              rightLabel="1.5"
              markerPosition={Math.min(1, Math.max(0, ((l.agingPace ?? 1) - 0.5) / 1))}
              width={150}
            />
          </View>
        </View>

        <View style={styles.notes}>
          <Text style={styles.noteLine}>※ 생체나이에 따른 상대적 사망 위험도와 질병 위험도는 국민건강보험공단 100만 명의 자료를 11년간 추적 분석하여 검증한 것입니다.</Text>
          <Text style={styles.noteLine}>※ 기대수명은 통계청에서 매년 제시하는 성과 나이에 따른 평균수명을 근거로 생체나이와 주민등록나이를 분석하여 제공하는 것입니다.</Text>
          <Text style={styles.noteCallout}>가이드를 꾸준히 실천한다면 기대수명을 늘릴 수 있습니다.</Text>
        </View>

        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>노후자금</Text>
        </View>

        <View style={styles.fundRow}>
          <View style={styles.fundCol}>
            <View style={styles.infoTable}>
              <View style={styles.infoRow}>
                <Text style={styles.infoLabel}>고객님의 현재나이</Text>
                <Text style={styles.infoValue}>{c.age != null ? `${c.age}세` : '-'}</Text>
              </View>
              <View style={styles.infoRow}>
                <Text style={styles.infoLabel}>고객님의 은퇴예상나이</Text>
                <Text style={styles.infoValue}>65.0세</Text>
              </View>
              <View style={styles.infoRow}>
                <Text style={styles.infoLabel}>고객님의 은퇴까지 남은기간</Text>
                <Text style={styles.infoValue}>{l.yearsToRetirement ?? '-'}년</Text>
              </View>
              <View style={[styles.infoRow, styles.infoRowLast]}>
                <Text style={styles.infoLabel}>고객님의 은퇴 ~ 기대수명 생활 기간</Text>
                <Text style={styles.infoValue}>{l.retirementYears ?? '-'}년</Text>
              </View>
            </View>
          </View>
          <View style={styles.fundCol}>
            <View style={[styles.infoTable, { padding: 0 }]}>
              <View style={styles.infoRow}>
                <Text style={styles.infoLabel}>1인 노후 적정 생활비 (월)</Text>
                <Text style={styles.infoValue}>2,170,000 원</Text>
              </View>
            </View>
            <View style={[styles.highlightBox, { marginTop: 8 }]}>
              <Text style={styles.highlightTitle}>고객님의 은퇴~기대수명까지 필요한 노후자금(총액)</Text>
              <Text style={styles.highlightValue}>{fmtWon(l.retirementFund)}</Text>
            </View>
          </View>
        </View>

        <Text style={[styles.noteLine, { marginBottom: 4 }]}>
          ※ 은퇴후 기대수명까지 생활비를 은퇴시기(65세)의 현재가치로 환산한 금액입니다. (물가상승률 1.5% 가정)
        </Text>
        <Text style={[styles.noteLine, { marginBottom: 12 }]}>
          ※ 최소생활비는 1인기준 특별한질병 등이 없는 건강한 노년임을 전제하며 표준적인 생활을 하는데 흡족한 비용을 의미합니다. 출처: 보험개발원 2023 KIDI 은퇴시장 리포트
        </Text>

        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>사망 보험금</Text>
        </View>

        <View style={styles.deathBenefitRow}>
          <View style={styles.deathBox}>
            <Text style={styles.deathBoxTitle}>50 년 후 사망보험금 가치 변화</Text>
            <Text style={styles.deathBoxItem}>{fmtWon(Math.round((l.recommendedDeathBenefit ?? 0) * 0.47))}</Text>
            <Text style={styles.deathBoxItemAccent}>{fmtWon(Math.round((l.recommendedDeathBenefit ?? 0) * 0.67))}</Text>
            <Text style={styles.deathBoxItem}>{fmtWon(Math.round((l.recommendedDeathBenefit ?? 0) * 0.87))}</Text>
          </View>
          <Text style={styles.arrowText}>↔</Text>
          <View style={[styles.deathBox, { backgroundColor: '#FEF2F2', borderColor: '#FCA5A5' }]}>
            <Text style={[styles.deathBoxTitle, { color: COLORS.risk.danger }]}>고객님의 현재기준 필요한 사망보험금</Text>
            <Text style={styles.deathBoxItem}>{fmtWon(l.recommendedDeathBenefit)}</Text>
            <Text style={styles.deathBoxItemAccent}>{fmtWon(Math.round((l.recommendedDeathBenefit ?? 0) * 1.43))}</Text>
            <Text style={styles.deathBoxItem}>{fmtWon(Math.round((l.recommendedDeathBenefit ?? 0) * 1.86))}</Text>
          </View>
        </View>

        <Text style={[styles.noteLine, { marginTop: 10 }]}>
          ※ 부양가족,대출,상속 등 개인사정에 따라 다르오니, 추천사망보험금은 담당자와 상의하세요.
        </Text>

        <View style={styles.bottomGap} />
      </View>
    <View style={{ flexGrow: 1 }} />
    </Page>
  );
}
