import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';

/**
 * 목차 페이지 — INDEX1 직전.
 * 활성화된 INDEX 섹션 타이틀(한글·영문)을 2열로 배치. 인덱스는 활성 순서대로 1..N 재배정.
 */

export interface ContentsSection {
  ko: string;
  en: string;
}

const DEFAULT_SECTIONS: ContentsSection[] = [
  { ko: '보유계약 리스트', en: 'List of holding contracts' },
  { ko: '생체나이 분석', en: 'Biological Age Analysis' },
  { ko: '종합 분석', en: 'Overall Analysis' },
  { ko: '건강분석', en: 'Health Analysis' },
  { ko: '질병 위험도 & 보험 보장 분석', en: 'Disease Risk & Insurance Coverage' },
  { ko: '암 위험도 & 보험 보장 분석', en: 'Cancer Risk & Insurance Coverage' },
  { ko: '이번달 추천 상품', en: 'Monthly Recommended Products' },
  { ko: '사주풀이', en: 'Saju Reading' },
  { ko: '부록', en: 'Appendix' },
];

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
    paddingTop: 130,
    paddingLeft: 90,
    paddingRight: 50,
    paddingBottom: 50,
  },

  // 타이틀 영역
  titleEn: {
    fontSize: 13,
    fontWeight: FONT.weight.semibold,
    color: COLORS.textSecondary,
    letterSpacing: 1.2,
    marginBottom: 14,
  },
  titleKo: {
    fontSize: 42,
    fontWeight: FONT.weight.extrabold,
    color: COLORS.text,
    letterSpacing: -1.5,
    marginBottom: 26,
  },
  underlineWrap: {
    flexDirection: 'row',
    alignItems: 'center',
    width: 270,
    marginBottom: 64,
  },
  underline: {
    flex: 1,
    height: 0.7,
    backgroundColor: COLORS.borderDark,
  },
  underlineDot: {
    width: 10,
    height: 10,
    borderRadius: 5,
    backgroundColor: COLORS.primary,
    marginLeft: -2,
  },

  // 2열 레이아웃
  grid: {
    flexDirection: 'row',
    gap: 40,
  },
  column: {
    flex: 1,
  },

  // 항목
  item: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingVertical: 18,
    borderTop: `0.5pt solid ${COLORS.border}`,
  },
  itemLast: {
    borderBottom: `0.5pt solid ${COLORS.border}`,
  },
  numberWrap: {
    width: 64,
    flexDirection: 'row',
    alignItems: 'baseline',
  },
  numberLabel: {
    fontSize: 8.5,
    color: COLORS.textMuted,
    fontWeight: FONT.weight.semibold,
    letterSpacing: 0.9,
    marginRight: 6,
  },
  number: {
    fontSize: 20,
    fontWeight: FONT.weight.extrabold,
    color: COLORS.primary,
    letterSpacing: -0.4,
  },
  textWrap: {
    flex: 1,
  },
  itemKo: {
    fontSize: 13,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
    letterSpacing: -0.2,
  },
  itemEn: {
    marginTop: 4,
    fontSize: 9,
    color: COLORS.textSecondary,
    letterSpacing: 0.2,
  },
});

export default function ContentsPage({ sections }: { sections?: ContentsSection[] } = {}) {
  const list = sections && sections.length > 0 ? sections : DEFAULT_SECTIONS;
  const half = Math.ceil(list.length / 2);
  const leftItems = list.slice(0, half);
  const rightItems = list.slice(half);

  return (
    <Page size="A4" style={styles.page}>
      <Text style={styles.titleEn}>CONTENTS</Text>
      <Text style={styles.titleKo}>분석 내용</Text>
      <View style={styles.underlineWrap}>
        <View style={styles.underline} />
        <View style={styles.underlineDot} />
      </View>

      <View style={styles.grid}>
        <View style={styles.column}>
          {leftItems.map((s, i) => (
            <ContentsItem
              key={s.ko}
              section={s}
              indexNumber={i + 1}
              isLast={i === leftItems.length - 1}
            />
          ))}
        </View>
        <View style={styles.column}>
          {rightItems.map((s, i) => (
            <ContentsItem
              key={s.ko}
              section={s}
              indexNumber={half + i + 1}
              isLast={i === rightItems.length - 1}
            />
          ))}
        </View>
      </View>
    </Page>
  );
}

function ContentsItem({
  section,
  indexNumber,
  isLast,
}: {
  section: { ko: string; en: string };
  indexNumber: number;
  isLast: boolean;
}) {
  return (
    <View style={[styles.item, isLast ? styles.itemLast : {}]}>
      <View style={styles.numberWrap}>
        <Text style={styles.numberLabel}>INDEX</Text>
        <Text style={styles.number}>{String(indexNumber).padStart(2, '0')}</Text>
      </View>
      <View style={styles.textWrap}>
        <Text style={styles.itemKo}>{section.ko}</Text>
        <Text style={styles.itemEn}>{section.en}</Text>
      </View>
    </View>
  );
}
