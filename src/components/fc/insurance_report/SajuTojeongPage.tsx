import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader } from './PageChrome';
import type { CustomerInfo, SajuResult } from '../../../types/insurance_report';

/**
 * 사주풀이 페이지 ② — 토정비결.
 *
 * 구성:
 * - 안내 banner
 * - 본괘 3-column 카드 (괘명 + 한 줄 요약 + 길흉 종합)
 * - 본괘 풀이 paragraph
 * - 12개월 운세 표 (월/사자성어/풀이/길흉)
 * - 종합 코멘트
 * - 푸터 주의문구
 */

interface Props {
  customer: CustomerInfo;
  saju?: SajuResult;
}

const FORTUNE_COLOR: Record<string, string> = {
  '평길': '#D9A82E',  // 노란/머스타드 계열 — 흰 글자 가독성 OK
  '길': '#48A24A',
  '주의': '#E5912F',
  '긴급': '#E5302C',
};

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
    paddingTop: 50,
    paddingBottom: 50,
  },
  body: { marginTop: 22, marginHorizontal: 50 },

  // 본괘 카드 — CustomerStrip 스타일 (bgSecondary + Divider 컴포넌트)
  mainGwaGrid: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: COLORS.bgSecondary,
    borderRadius: 6,
    paddingVertical: 14,
    paddingHorizontal: 18,
    marginBottom: 18,
  },
  mainGwaCell: {
    flex: 1,
    flexDirection: 'column',
    paddingHorizontal: 14,
    gap: 4,
  },
  mainGwaDivider: {
    width: 0.5,
    alignSelf: 'stretch',
    marginVertical: 2,
    backgroundColor: COLORS.borderDark,
  },
  mainGwaLabel: {
    fontSize: 9,
    color: COLORS.textMuted,
    fontWeight: FONT.weight.regular,
    letterSpacing: 0.6,
  },
  mainGwaValue: {
    fontSize: 13,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
    lineHeight: 1.4,
  },
  mainGwaValueSub: {
    fontSize: 11,
    color: COLORS.text,
    fontWeight: FONT.weight.semibold,
  },

  // 섹션 제목
  sectionLabel: {
    flexDirection: 'row',
    alignItems: 'center',
    marginTop: 6,
    marginBottom: 8,
  },
  sectionLabelBar: {
    width: 3,
    height: 14,
    backgroundColor: COLORS.primary,
    marginRight: 8,
  },
  sectionLabelText: {
    fontSize: 13,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
  },

  // 본괘 풀이
  interpretation: {
    fontSize: 10,
    color: COLORS.textSecondary,
    lineHeight: 1.65,
    marginBottom: 18,
  },

  // 12개월 표
  monthlyTable: {
    marginBottom: 16,
  },
  monthlyHeader: {
    flexDirection: 'row',
    backgroundColor: COLORS.primary,
    paddingVertical: 6,
    paddingHorizontal: 10,
  },
  mth: {
    fontSize: 9.5,
    fontWeight: FONT.weight.bold,
    color: COLORS.textOnPrimary,
  },
  mthMonth: { width: 36 },
  mthIdiom: { width: 140 },
  mthInterp: { flex: 1 },
  mthFortune: { width: 50, textAlign: 'left' },
  monthlyRow: {
    flexDirection: 'row',
    paddingVertical: 5,
    paddingHorizontal: 10,
    borderBottom: '0.5pt solid #CDD0D5',
    alignItems: 'center',
  },
  mtd: {
    fontSize: 9,
    color: COLORS.text,
  },
  mtdMonth: { width: 36 },
  mtdIdiom: {
    width: 140,
    fontSize: 10,
    fontWeight: FONT.weight.semibold,
    color: COLORS.text,
  },
  mtdInterp: { flex: 1, fontSize: 8, color: COLORS.textSecondary, lineHeight: 1.55, paddingHorizontal: 6 },
  fortunePill: {
    width: 44,
    paddingVertical: 2,
    borderRadius: 6,
    alignItems: 'center',
  },
  fortunePillText: {
    fontSize: 8.5,
    fontWeight: FONT.weight.bold,
    color: '#FFFFFF',
  },

  // 종합 코멘트 (상단)
  overallBox: {
    backgroundColor: COLORS.primarySubtle,
    borderRadius: 8,
    paddingVertical: 12,
    paddingHorizontal: 16,
    marginBottom: 16,
  },
  overallHead: {
    fontSize: 11,
    fontWeight: FONT.weight.bold,
    color: COLORS.primary,
    marginBottom: 6,
  },
  overallBody: {
    fontSize: 9.5,
    color: COLORS.textSecondary,
    lineHeight: 1.65,
  },

  footnote: {
    marginTop: 10,
    fontSize: 8.5,
    color: COLORS.textMuted,
    lineHeight: 1.55,
  },
});

export default function SajuTojeongPage({ saju }: Props) {
  const t = saju?.tojeong;
  const mainGwa = t?.mainGwa;
  const monthly = t?.monthlyTojeong ?? [];
  const interpretation = t?.mainGwaInterpretation ?? '토정비결 데이터를 불러오지 못했습니다.';
  const overallComment = t?.overallComment ?? '';

  const seunYear = saju?.pillars?.seunYear ?? '';

  return (
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo={`사주풀이 — 토정비결`} titleEn={`Tojeong Reading${seunYear ? ' — ' + seunYear + '년' : ''}`} fixed={false} paddingTop={0} />

      <View style={styles.body}>
        {/* 종합 코멘트 — 상단으로 이동 (개인화 요약 우선 노출) */}
        {overallComment && (
          <View style={styles.overallBox} wrap={false}>
            <Text style={styles.overallHead}>토정비결 종합 코멘트</Text>
            <Text style={styles.overallBody}>{overallComment}</Text>
          </View>
        )}

        {/* 본괘 카드 — CustomerStrip 스타일 */}
        {mainGwa && (
          <View style={styles.mainGwaGrid} wrap={false}>
            <View style={styles.mainGwaCell}>
              <Text style={styles.mainGwaLabel}>본괘</Text>
              <Text style={styles.mainGwaValue}>{mainGwa.hanja ?? '—'}</Text>
              <Text style={styles.mainGwaValueSub}>
                {mainGwa.hangul ?? ''} · {mainGwa.number}괘
              </Text>
            </View>
            <View style={styles.mainGwaDivider} />
            <View style={styles.mainGwaCell}>
              <Text style={styles.mainGwaLabel}>한 줄 요약</Text>
              <Text style={styles.mainGwaValueSub}>{mainGwa.oneLineSummary ?? '—'}</Text>
            </View>
            <View style={styles.mainGwaDivider} />
            <View style={styles.mainGwaCell}>
              <Text style={styles.mainGwaLabel}>길흉 종합</Text>
              <Text style={styles.mainGwaValueSub}>{mainGwa.fortuneSummary ?? '—'}</Text>
            </View>
          </View>
        )}

        {/* 본괘 풀이 */}
        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>본괘 풀이</Text>
        </View>
        <Text style={styles.interpretation}>{interpretation}</Text>

        {/* 12개월 표 — 섹션 라벨 없이 바로 표 노출 */}
        {monthly.length > 0 && (
          <>
            <View style={styles.monthlyTable} wrap={false}>
              <View style={styles.monthlyHeader}>
                <Text style={[styles.mth, styles.mthMonth]}>월</Text>
                <Text style={[styles.mth, styles.mthIdiom]}>사자(四字) 운세</Text>
                <Text style={[styles.mth, styles.mthInterp]}>풀이</Text>
                <Text style={[styles.mth, styles.mthFortune]}>길흉</Text>
              </View>
              {monthly.map((m, i) => {
                const fortuneColor = m.fortune ? FORTUNE_COLOR[m.fortune] ?? '#8B8E94' : '#8B8E94';
                const idiom = m.idiomHanja
                  ? (m.idiomHangul ? `${m.idiomHanja} (${m.idiomHangul})` : m.idiomHanja)
                  : '—';
                return (
                  <View key={i} style={styles.monthlyRow}>
                    <Text style={[styles.mtd, styles.mtdMonth]}>{`${m.month}월`}</Text>
                    <Text style={styles.mtdIdiom}>{idiom}</Text>
                    <Text style={styles.mtdInterp}>{m.interpretation ?? '—'}</Text>
                    <View style={[styles.fortunePill, { backgroundColor: fortuneColor }]}>
                      <Text style={styles.fortunePillText}>{m.fortune ?? '—'}</Text>
                    </View>
                  </View>
                );
              })}
            </View>
          </>
        )}

        <Text style={styles.footnote}>
          ※ 토정비결은 한 해 운세의 큰 흐름을 짚는 참고용 점법이며, 의학·재무적 결정의 근거가 될 수 없습니다.
        </Text>
      </View>
    </Page>
  );
}
