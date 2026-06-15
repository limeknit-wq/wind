import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader } from './PageChrome';
import type { CustomerInfo, SajuResult } from '../../../types/insurance_report';

/**
 * 사주풀이 페이지 ③ — 사자성어 7 + 음양오행 100분위 요약.
 *
 * 구성:
 * - 사자성어 7 표 (번호 / 사자성어 한자+한글 / 뜻 / 고객 적용)
 * - 음양오행 100분위 — 3-column 요약 카드 (일간 / 사주 균형 / 희신)
 */

interface Props {
  customer: CustomerInfo;
  saju?: SajuResult;
}

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
    paddingTop: 50,
    paddingBottom: 50,
  },
  body: { marginTop: 22, marginHorizontal: 50 },

  // 섹션 제목
  sectionLabel: {
    flexDirection: 'row',
    alignItems: 'center',
    marginTop: 4,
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
  sectionDesc: {
    fontSize: 9.5,
    color: COLORS.textMuted,
    lineHeight: 1.55,
    marginBottom: 12,
  },

  // 사자성어 7 표
  idiomTable: {
    marginBottom: 22,
  },
  idiomHeader: {
    flexDirection: 'row',
    backgroundColor: COLORS.primary,
    paddingVertical: 6,
    paddingHorizontal: 10,
  },
  ith: {
    fontSize: 9.5,
    fontWeight: FONT.weight.bold,
    color: COLORS.textOnPrimary,
  },
  ithNo:      { width: 28 },
  ithIdiom:   { width: 130 },
  ithMeaning: { width: 160 },
  ithApply:   { flex: 1 },

  idiomRow: {
    flexDirection: 'row',
    paddingVertical: 6,
    paddingHorizontal: 10,
    borderBottom: '0.5pt solid #CDD0D5',
    alignItems: 'flex-start',
  },
  itd: {
    fontSize: 8.5,
    color: COLORS.text,
    lineHeight: 1.5,
  },
  itdNo:      { width: 28, fontSize: 9, fontWeight: FONT.weight.semibold },
  itdIdiom:   {
    width: 130,
    fontSize: 10,
    fontWeight: FONT.weight.semibold,
    color: COLORS.text,
    paddingRight: 4,
  },
  itdMeaning: { width: 160, color: COLORS.textSecondary, paddingHorizontal: 4 },
  itdApply:   { flex: 1, color: COLORS.textSecondary, paddingHorizontal: 4 },

  // 음양오행 3-column 카드
  yyDesc: {
    fontSize: 9.5,
    color: COLORS.textMuted,
    lineHeight: 1.55,
    marginBottom: 12,
  },
  yyGrid: {
    flexDirection: 'row',
    border: '0.5pt solid #CDD0D5',
    borderRadius: 8,
    overflow: 'hidden',
  },
  yyCell: {
    flex: 1,
    paddingVertical: 16,
    paddingHorizontal: 16,
    borderRight: '0.5pt solid #CDD0D5',
  },
  yyCellLast: {
    borderRight: 'none',
  },
  yyLabel: {
    fontSize: 9,
    color: COLORS.textMuted,
    marginBottom: 6,
  },
  yyHeadline: {
    fontSize: 18,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
    marginBottom: 4,
  },
  yySubtitle: {
    fontSize: 10,
    fontWeight: FONT.weight.semibold,
    color: COLORS.textSecondary,
    marginBottom: 2,
  },
  yyDescription: {
    fontSize: 9,
    color: COLORS.textSecondary,
    lineHeight: 1.55,
  },
});

export default function SajuIdiomsPage({ customer, saju }: Props) {
  const iy = saju?.idiomsAndYinyang;
  const idioms = iy?.idioms ?? [];
  const ilgan = iy?.ilgan;
  const balance = iy?.balance;
  const heesin = iy?.heesin;

  const customerName = customer.name ?? '';
  const dayStem = saju?.pillars?.dayGanji?.[0] ?? '';

  return (
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo="사주풀이 — 사자성어 & 음양오행" titleEn="Four-Character Idioms & Five Elements" fixed={false} paddingTop={0} />

      <View style={styles.body}>
        {/* 사자성어 7 표 */}
        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>{customerName ? `${customerName} 님께 어울리는 사자성어 7` : '어울리는 사자성어 7'}</Text>
        </View>
        <Text style={styles.sectionDesc}>
          사주의 일간{dayStem ? ` ${dayStem}` : ''} 특성을 바탕으로 자동 매칭된 사자성어입니다.
        </Text>

        {idioms.length > 0 && (
          <View style={styles.idiomTable} wrap={false}>
            <View style={styles.idiomHeader}>
              <Text style={[styles.ith, styles.ithNo]}>번호</Text>
              <Text style={[styles.ith, styles.ithIdiom]}>사자성어</Text>
              <Text style={[styles.ith, styles.ithMeaning]}>뜻</Text>
              <Text style={[styles.ith, styles.ithApply]}>{customerName ? `${customerName} 님께 적용` : '적용'}</Text>
            </View>
            {idioms.map((it, i) => {
              const idiomText = it.hanja
                ? (it.hangul ? `${it.hanja} (${it.hangul})` : it.hanja)
                : '—';
              return (
                <View key={i} style={styles.idiomRow}>
                  <Text style={[styles.itd, styles.itdNo]}>{it.number ?? i + 1}</Text>
                  <Text style={[styles.itd, styles.itdIdiom]}>{idiomText}</Text>
                  <Text style={[styles.itd, styles.itdMeaning]}>{it.meaning ?? '—'}</Text>
                  <Text style={[styles.itd, styles.itdApply]}>{it.application ?? '—'}</Text>
                </View>
              );
            })}
          </View>
        )}

        {/* 음양오행 100분위 분석 */}
        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>음양오행 100분위 분석</Text>
        </View>
        <Text style={styles.yyDesc}>
          생년월일에서 도출된 사주의 오행 분포와 음양 비율을 100분위로 시각화했습니다.
        </Text>

        {(ilgan || balance || heesin) && (
          <View style={styles.yyGrid} wrap={false}>
            <View style={styles.yyCell}>
              <Text style={styles.yyLabel}>일간(日干)</Text>
              <Text style={styles.yyHeadline}>{ilgan?.headline ?? '—'}</Text>
              {ilgan?.subtitle ? <Text style={styles.yySubtitle}>{ilgan.subtitle}</Text> : null}
              <Text style={styles.yyDescription}>{ilgan?.description ?? '—'}</Text>
            </View>
            <View style={styles.yyCell}>
              <Text style={styles.yyLabel}>사주 균형</Text>
              <Text style={styles.yyHeadline}>{balance?.headline ?? '—'}</Text>
              {balance?.subtitle ? <Text style={styles.yySubtitle}>{balance.subtitle}</Text> : null}
              <Text style={styles.yyDescription}>{balance?.description ?? '—'}</Text>
            </View>
            <View style={[styles.yyCell, styles.yyCellLast]}>
              <Text style={styles.yyLabel}>희신(喜神)</Text>
              <Text style={styles.yyHeadline}>{heesin?.headline ?? '—'}</Text>
              {heesin?.subtitle ? <Text style={styles.yySubtitle}>{heesin.subtitle}</Text> : null}
              <Text style={styles.yyDescription}>{heesin?.description ?? '—'}</Text>
            </View>
          </View>
        )}
      </View>
    </Page>
  );
}
