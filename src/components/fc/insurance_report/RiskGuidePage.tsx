import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';

/**
 * 인슈에이지 보고서 p3 — 질병 위험도 8등급 가이드 + 암 위험도 5등급 가이드 + 의료비 예측 가이드.
 * INDEX4·INDEX5·INDEX3에서 사용될 위험도 표기·차트 형식을 본 페이지에서 미리 안내.
 * 의료비 예측 차트는 sample 수치라 실제 보고서 페이지 전까지 placeholder로만.
 *
 * 페이지 안에 모든 콘텐츠가 들어가야 함 → <Page> + 섹션별 spacing 타이트하게.
 * 5등급은 좌우 분할(원형 배지 / 설명 박스)로 공간 절약.
 */

const DISEASE_GRADES: Array<{ label: string; color: string; description: string }> = [
  { label: '양호',   color: COLORS.risk.safe,     description: '질병 발생 위험도가 상대적으로 낮은 상태' },
  { label: '보통',   color: COLORS.risk.normal,   description: '질병 발생 위험도가 보통인 상태' },
  { label: '관심',   color: COLORS.risk.interest, description: "'주의'보다는 낮으나, 관심이 필요한 상태" },
  { label: '주의',   color: COLORS.risk.caution,  description: '상대적으로 다소 높은 편으로, 관리에 유의해야 하는 상태' },
  { label: '경계',   color: COLORS.risk.watch,    description: "'주의'보다는 높은 상태" },
  { label: '경고',   color: COLORS.risk.warning,  description: '상대적으로 높은 편으로, 지속 관리가 필요한 상태' },
  { label: '위험',   color: COLORS.risk.danger,   description: "'경고'보다 높은 상태" },
  { label: '고위험', color: COLORS.risk.critical, description: '매우 높은 편으로, 집중 관리가 필요한 상태' },
];

const CANCER_GRADES: Array<{ label: string; color: string; description: string }> = [
  { label: '양호',   color: COLORS.cancer.safe,     description: '암 발생 위험도가 상대적으로 낮은 상태' },
  { label: '주의',   color: COLORS.cancer.caution,  description: "'경고'보다 낮으나, 관리에 유의해야 하는 상태" },
  { label: '경고',   color: COLORS.cancer.warning,  description: '상대적으로 높은 편으로, 지속 관리가 필요한 상태' },
  { label: '위험',   color: COLORS.cancer.danger,   description: '상대적으로 다소 높은 편으로, 관리가 필요한 상태' },
  { label: '고위험', color: COLORS.cancer.critical, description: '매우 높은 편으로, 집중 관리가 필요한 상태' },
];

const SAMPLE_MEDICAL_BARS = [
  { label: '내년도',     myAmount: 2079827,   peerAmount: 1704641 },
  { label: '10년 누적',  myAmount: 25866139,  peerAmount: 21235802 },
  { label: '생애 누적',  myAmount: 156522097, peerAmount: 134377640 },
];

const BORDER = `0.7pt solid ${COLORS.borderDark}`;

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
    paddingTop: 36,
    paddingHorizontal: 50,
    paddingBottom: 36,
  },
  section: {
    marginBottom: 14,
  },
  sectionLast: {
    marginBottom: 0,
  },
  sectionTitle: {
    fontSize: 13,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
    marginBottom: 5,
  },
  sectionDesc: {
    fontSize: 9,
    color: COLORS.textSecondary,
    lineHeight: 1.5,
    marginBottom: 10,
  },
  emphasis: {
    fontWeight: FONT.weight.semibold,
    color: COLORS.text,
  },

  // 위험도 라벨
  gradeRailLabel: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: 8,
  },
  gradeRailLabelBar: {
    width: 3,
    height: 13,
    backgroundColor: COLORS.primary,
    marginRight: 7,
  },
  gradeRailLabelText: {
    fontSize: 11,
    fontWeight: FONT.weight.semibold,
    color: COLORS.text,
  },

  // 8등급 가로 배너
  diseaseRail: {
    flexDirection: 'row',
    gap: 4,
    marginBottom: 10,
  },
  diseaseChip: {
    flex: 1,
    paddingVertical: 6,
    borderRadius: 4,
    alignItems: 'center',
  },
  diseaseChipText: {
    fontSize: 10,
    fontWeight: FONT.weight.bold,
    color: COLORS.textOnPrimary,
  },

  // 등급 설명 박스 (8등급용 — 2열)
  gradeBox: {
    border: BORDER,
    borderRadius: 4,
    paddingVertical: 9,
    paddingHorizontal: 12,
    flexDirection: 'row',
    gap: 12,
    backgroundColor: COLORS.bgPrimary,
  },
  gradeCol: {
    flex: 1,
    flexDirection: 'column',
    gap: 5,
  },
  gradeItem: { flexDirection: 'column' },
  gradeName: {
    fontSize: 9.5,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
  },
  gradeDesc: {
    fontSize: 8.5,
    color: COLORS.textSecondary,
    lineHeight: 1.45,
    marginTop: 1,
  },

  // 5등급 — 위(원형 배지 가로) → 아래(설명 박스 5행 한 줄)
  cancerRailFull: {
    flexDirection: 'row',
    gap: 12,
    paddingHorizontal: 4,
    paddingVertical: 6,
    marginBottom: 8,
    justifyContent: 'flex-start',
  },
  cancerBadge: {
    width: 44, height: 44, borderRadius: 22,
    alignItems: 'center', justifyContent: 'center',
  },
  cancerBadgeText: {
    fontSize: 10,
    fontWeight: FONT.weight.bold,
    color: COLORS.textOnPrimary,
  },
  cancerDescBox: {
    border: BORDER,
    borderRadius: 4,
    paddingVertical: 9,
    paddingHorizontal: 14,
    flexDirection: 'column',
    gap: 5,
    backgroundColor: COLORS.bgPrimary,
  },
  cancerListRow: {
    flexDirection: 'row',
    alignItems: 'baseline',
  },
  cancerListLabel: {
    width: 56,                /* '고위험'(3글자) 수용해서 콜론 줄맞춤 */
    fontSize: 9.5,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
  },
  cancerListSep: {
    fontSize: 9.5,
    color: COLORS.textMuted,
    marginRight: 6,
  },
  cancerListDesc: {
    flex: 1,
    fontSize: 9,
    color: COLORS.textSecondary,
    lineHeight: 1.45,
  },

  // 의료비 차트 (좌) + 설명 (우)
  medicalRow: {
    flexDirection: 'row',
    gap: 12,
  },
  chartWrap: {
    flex: 1.4,
    border: BORDER,
    borderRadius: 4,
    paddingVertical: 10,
    paddingHorizontal: 12,
    backgroundColor: COLORS.bgPrimary,
  },
  legendRow: {
    flexDirection: 'row',
    justifyContent: 'flex-start',
    gap: 10,
    marginBottom: 6,
  },
  legendItem: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 3,
  },
  legendDot: {
    width: 7, height: 7, borderRadius: 1,
  },
  legendText: {
    fontSize: 8,
    color: COLORS.textSecondary,
    marginLeft: 3,
  },
  barRow: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: 5,
  },
  barLabel: {
    width: 52,
    fontSize: 9,
    color: COLORS.textSecondary,
    fontWeight: FONT.weight.semibold,
  },
  barCol: {
    flex: 1,
    flexDirection: 'column',
    gap: 3,
  },
  barLine: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 5,
  },
  barFill: {
    height: 8,
    borderRadius: 2,
  },
  barAmount: {
    fontSize: 8,
    color: COLORS.textSecondary,
    fontWeight: FONT.weight.semibold,
  },
  medicalTextCol: {
    flex: 1,
    paddingTop: 3,
  },
  medicalText: {
    fontSize: 9,
    color: COLORS.textSecondary,
    lineHeight: 1.55,
    marginBottom: 5,
  },
});

export default function RiskGuidePage() {
  const medMax = Math.max(...SAMPLE_MEDICAL_BARS.flatMap((b) => [b.myAmount, b.peerAmount]));

  return (
    <Page size="A4" style={styles.page}>
      {/* 질병 위험도 분석 */}
      <View style={styles.section}>
        <Text style={styles.sectionTitle}>질병 위험도 분석</Text>
        <Text style={styles.sectionDesc}>
          질병 위험도 분석은 노화 관련 주요 질병에 대한 발생 위험도를 예측하여{' '}
          <Text style={styles.emphasis}>8등급으로 표시</Text>하고, 각 질병별 위험도와 발생률 통계 및 경고신호, 예방 가이드를 제공합니다.
        </Text>

        <View style={styles.gradeRailLabel}>
          <View style={styles.gradeRailLabelBar} />
          <Text style={styles.gradeRailLabelText}>위험도 8등급</Text>
        </View>
        <View style={styles.diseaseRail}>
          {DISEASE_GRADES.map((g) => (
            <View key={g.label} style={[styles.diseaseChip, { backgroundColor: g.color }]}>
              <Text style={styles.diseaseChipText}>{g.label}</Text>
            </View>
          ))}
        </View>

        <View style={styles.gradeBox}>
          <View style={styles.gradeCol}>
            {DISEASE_GRADES.slice(0, 4).reverse().map((g) => (
              <View key={g.label} style={styles.gradeItem}>
                <Text style={styles.gradeName}>{g.label}</Text>
                <Text style={styles.gradeDesc}>{g.description}</Text>
              </View>
            ))}
          </View>
          <View style={styles.gradeCol}>
            {DISEASE_GRADES.slice(4).reverse().map((g) => (
              <View key={g.label} style={styles.gradeItem}>
                <Text style={styles.gradeName}>{g.label}</Text>
                <Text style={styles.gradeDesc}>{g.description}</Text>
              </View>
            ))}
          </View>
        </View>
      </View>

      {/* 암 위험도 분석 */}
      <View style={styles.section}>
        <Text style={styles.sectionTitle}>암 위험도 분석</Text>
        <Text style={styles.sectionDesc}>
          암 위험도 분석은 한국인 기준 발생률이 높은 주요 암에 대한 발생 위험도를 예측하여{' '}
          <Text style={styles.emphasis}>5등급으로 표시</Text>합니다. 각 암종별 위험도와 발생률 통계 및 예방 가이드를 제공합니다.
        </Text>

        <View style={styles.gradeRailLabel}>
          <View style={styles.gradeRailLabelBar} />
          <Text style={styles.gradeRailLabelText}>위험도 5등급</Text>
        </View>
        <View style={styles.cancerRailFull}>
          {CANCER_GRADES.map((g) => (
            <View key={g.label} style={[styles.cancerBadge, { backgroundColor: g.color }]}>
              <Text style={styles.cancerBadgeText}>{g.label}</Text>
            </View>
          ))}
        </View>
        <View style={styles.cancerDescBox}>
          {CANCER_GRADES.map((g) => (
            <View key={g.label} style={styles.cancerListRow}>
              <Text style={styles.cancerListLabel}>{g.label}</Text>
              <Text style={styles.cancerListSep}>:</Text>
              <Text style={styles.cancerListDesc}>{g.description}</Text>
            </View>
          ))}
        </View>
      </View>

      {/* 의료비 예측 */}
      <View style={[styles.section, styles.sectionLast]}>
        <Text style={styles.sectionTitle}>의료비 및 의료 이용 예측 분석</Text>

        <View style={styles.medicalRow}>
          <View style={styles.chartWrap}>
            <View style={styles.legendRow}>
              <View style={styles.legendItem}>
                <View style={[styles.legendDot, { backgroundColor: '#E91E63' }]} />
                <Text style={styles.legendText}>나의 총 의료비 (원)</Text>
              </View>
              <View style={styles.legendItem}>
                <View style={[styles.legendDot, { backgroundColor: COLORS.borderDark }]} />
                <Text style={styles.legendText}>동년배 평균 (원)</Text>
              </View>
            </View>

            {SAMPLE_MEDICAL_BARS.map((b) => (
              <View key={b.label} style={styles.barRow}>
                <Text style={styles.barLabel}>{b.label}</Text>
                <View style={styles.barCol}>
                  <View style={styles.barLine}>
                    <View
                      style={[
                        styles.barFill,
                        { backgroundColor: COLORS.borderDark, width: `${(b.peerAmount / medMax) * 100}%` },
                      ]}
                    />
                    <Text style={styles.barAmount}>{b.peerAmount.toLocaleString('en-US')}</Text>
                  </View>
                  <View style={styles.barLine}>
                    <View
                      style={[
                        styles.barFill,
                        { backgroundColor: '#E91E63', width: `${(b.myAmount / medMax) * 100}%` },
                      ]}
                    />
                    <Text style={styles.barAmount}>{b.myAmount.toLocaleString('en-US')}</Text>
                  </View>
                </View>
              </View>
            ))}
          </View>

          <View style={styles.medicalTextCol}>
            <Text style={styles.medicalText}>
              생체나이를 토대로 동년배 평균과 비교하여 다음을 제공합니다.
            </Text>
            <Text style={styles.medicalText}>
              · <Text style={styles.emphasis}>의료비 예측</Text> (내년도 / 10년 누적 / 생애 누적)
            </Text>
            <Text style={styles.medicalText}>
              · <Text style={styles.emphasis}>외래진료 일수 예측</Text> (내년도 / 10년 누적 / 생애 누적)
            </Text>
            <Text style={styles.medicalText}>
              · <Text style={styles.emphasis}>입원 일수 예측</Text> (내년도 / 10년 누적 / 생애 누적)
            </Text>
          </View>
        </View>
      </View>
    <View style={{ flexGrow: 1 }} />
    </Page>
  );
}
