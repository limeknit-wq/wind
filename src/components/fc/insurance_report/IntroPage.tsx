import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';

/**
 * 인슈에이지 보고서 p2 — 회사 소개 / 검사 소개 / 생체나이 / 연구논문.
 * 정적 콘텐츠. 텍스트는 추후 메가라이프 본사에서 검토·교체 예정.
 */

const PAPERS: Array<{
  no: string;
  journal: string;
  titleKo: string;
  subEn: string;
}> = [
  {
    no: '논문 1',
    journal: '국제SCI 저널 | Clinical Interventions in Aging, 2018',
    titleKo: '한국인의 주요질병과 사망 위험도 예측을 위한 건강지표로서 생체나이',
    subEn:
      'National Health Insurance Service – Health screening 11-year follow-up study\nBiological age as a health index for mortality and major age-related disease incidence in Koreans',
  },
  {
    no: '논문 2',
    journal: '국제SCI 저널 | Archives of Gerontology and Geriatrics, 2022',
    titleKo: '생체나이를 기반으로 한 노화관련 질병 발생 위험도 예측',
    subEn:
      'Predicting the incidence of age-related diseases based on biological age:\nThe 11-year national health examination data follow-up',
  },
  {
    no: '논문 3',
    journal: '국제SCI 저널 | PLOS ONE, 2023',
    titleKo: '생체나이에 따른 의료비 지출과 의료이용 10년 추적 연구',
    subEn:
      'National Health Insurance Service Health Screening Cohort (NHIS-HealS 2002~2019)\n10-year follow-up study on medical expenses and medical care use according to biological age',
  },
];

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
    paddingTop: 90,
    paddingHorizontal: 70,
    paddingBottom: 50,
  },
  section: {
    marginBottom: 28,
  },
  sectionLast: {
    marginBottom: 0,
  },
  title: {
    fontSize: 14,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
    marginBottom: 10,
  },
  divider: {
    height: 0.5,
    backgroundColor: COLORS.border,
    marginBottom: 12,
  },
  body: {
    fontSize: 10.5,
    color: COLORS.textSecondary,
    lineHeight: 1.7,
  },
  bodyStrong: {
    color: COLORS.text,
    fontWeight: FONT.weight.semibold,
  },
  bodyMuted: {
    fontSize: 10,
    color: COLORS.textMuted,
    lineHeight: 1.6,
    marginTop: 4,
  },

  // 연구논문
  paperRow: {
    flexDirection: 'row',
    marginBottom: 14,
  },
  paperNo: {
    width: 36,
    fontSize: 10,
    color: COLORS.textMuted,
    paddingTop: 1,
  },
  paperBody: { flex: 1 },
  paperJournal: {
    fontSize: 10,
    color: COLORS.textSecondary,
  },
  paperTitleKo: {
    fontSize: 11,
    fontWeight: FONT.weight.semibold,
    color: COLORS.text,
    marginTop: 2,
  },
  paperSubEn: {
    fontSize: 9,
    color: COLORS.textMuted,
    lineHeight: 1.6,
    marginTop: 3,
  },
});

export default function IntroPage() {
  return (
    <Page size="A4" style={styles.page}>
      {/* 회사 소개 */}
      <View style={styles.section}>
        <Text style={styles.title}>주식회사 SBT</Text>
        <Text style={styles.body}>
          <Text style={styles.bodyStrong}>주식회사 SBT</Text>는 보험 종합 시스템 ROOT를 운영하며, 데이터 기반 보장분석을 통해 고객 맞춤형 보장 설계 서비스를 제공합니다.
          {'\n'}임상 의료진·데이터 분석 전문가·보험 전문가가 함께 위험도 산출과 보장 권장 룰을 지속 연구·개선하고 있습니다.
        </Text>
      </View>
      <View style={styles.divider} />

      {/* 검사 소개 */}
      <View style={styles.section}>
        <Text style={styles.title}>검사소개</Text>
        <Text style={styles.body}>
          본 보고서는 <Text style={styles.bodyStrong}>생체나이 기반 질병·암 발생 위험도 및 의료비 예측 분석 솔루션</Text>입니다.{'\n'}
          국민건강보험공단 맞춤형DB 1,000만 명 11년 추적자료와 연세의료원 바이오뱅크 DB 16만 명의{'\n'}
          최대 18년 추적자료를 분석하여 검증된 솔루션입니다.{'\n'}{'\n'}
          본 검사에서의 질병, 암 발생 위험도는 검사자와 동일한 성·연령 군과 비교한{' '}
          <Text style={styles.bodyStrong}>상대적 위험도</Text>를 말합니다.
        </Text>
        <Text style={styles.bodyMuted}>
          ※ 실제 위험도는 각 개인의 유전적 요인·생활습관·환경적 요인 등에 의해 달라질 수 있습니다.
        </Text>
      </View>
      <View style={styles.divider} />

      {/* 생체나이 */}
      <View style={styles.section}>
        <Text style={styles.title}>생체나이</Text>
        <Text style={styles.body}>
          본 검사의 기반이 되는 <Text style={styles.bodyStrong}>생체나이</Text>란, 전반적인 건강과 노화 상태를 나타내는 지표입니다.{'\n'}
          비만체형 나이와 각 장기 나이(심장·간·췌장·신장)를 종합하여 이해하기 쉽게 '나이'로 표현한 것으로,{'\n'}
          생체나이가 주민등록나이보다 많다는 것은 동년배와 비교하였을 때 건강과 노화 상태가 좋지 않다는 것을 의미합니다.
        </Text>
      </View>
      <View style={styles.divider} />

      {/* 연구논문 */}
      <View style={[styles.section, styles.sectionLast]}>
        <Text style={styles.title}>연구논문</Text>
        {PAPERS.map((p) => (
          <View key={p.no} style={styles.paperRow}>
            <Text style={styles.paperNo}>{p.no}</Text>
            <View style={styles.paperBody}>
              <Text style={styles.paperJournal}>{p.journal}</Text>
              <Text style={styles.paperTitleKo}>{p.titleKo}</Text>
              <Text style={styles.paperSubEn}>{p.subEn}</Text>
            </View>
          </View>
        ))}
      </View>
    </Page>
  );
}
