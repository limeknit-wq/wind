import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT, SPACE } from './tokens';

/**
 * INDEX 섹션 표지 (재사용). PDF p5(INDEX1), p13(INDEX2) 같은 형식.
 * 좌측 위에 "INDEXn / 한글타이틀 / 영문타이틀" + 라인 + 점(틸).
 * 옵션으로 하단에 부연설명 박스.
 */

interface Props {
  /** 1~6 */
  index: number;
  titleKo: string;
  titleEn: string;
  /** 하단 부연설명 박스 (옵션). null이면 표지만. */
  footnoteHeading?: string;
  footnoteBody?: string;
}

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
    paddingTop: 200,
    paddingLeft: 90,
    paddingRight: 50,
    paddingBottom: 50,
  },
  indexLabel: {
    fontSize: 13,
    fontWeight: FONT.weight.semibold,
    color: COLORS.text,
    letterSpacing: 0.5,
    marginBottom: 10,
  },
  titleKo: {
    fontSize: 38,
    fontWeight: FONT.weight.extrabold,
    color: COLORS.text,
    letterSpacing: -1.5,
    marginBottom: 18,
  },
  underlineWrap: {
    flexDirection: 'row',
    alignItems: 'center',
    width: 270,
    marginBottom: 14,
  },
  underline: {
    flex: 1,
    height: 0.7,
    backgroundColor: COLORS.borderDark,
  },
  underlineDot: {
    width: 10, height: 10, borderRadius: 5,
    backgroundColor: COLORS.primary,
    marginLeft: -2,
  },
  titleEn: {
    fontSize: 14,
    fontWeight: FONT.weight.bold,
    color: COLORS.primary,
    letterSpacing: 0.3,
  },

  // 하단 부연설명 박스
  footnote: {
    position: 'absolute',
    left: 90, right: 50,
    bottom: 90,
    border: `1pt solid ${COLORS.border}`,
    borderRadius: 8,
    paddingTop: 22,
    paddingBottom: 22,
    paddingHorizontal: 28,
  },
  footnoteHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: 10,
  },
  footnoteHeaderBar: {
    width: 3,
    height: 14,
    backgroundColor: COLORS.primary,
    marginRight: 8,
  },
  footnoteHeading: {
    fontSize: 14,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
  },
  footnoteBody: {
    fontSize: 11,
    color: COLORS.textSecondary,
    lineHeight: 1.7,
    paddingLeft: 11,
  },
});

export default function IndexCover({ index, titleKo, titleEn, footnoteHeading, footnoteBody }: Props) {
  return (
    <Page size="A4" style={styles.page}>
      <Text style={styles.indexLabel}>INDEX{index}</Text>
      <Text style={styles.titleKo}>{titleKo}</Text>
      <View style={styles.underlineWrap}>
        <View style={styles.underline} />
        <View style={styles.underlineDot} />
      </View>
      <Text style={styles.titleEn}>{titleEn}</Text>

      {footnoteHeading && footnoteBody && (
        <View style={styles.footnote}>
          <View style={styles.footnoteHeader}>
            <View style={styles.footnoteHeaderBar} />
            <Text style={styles.footnoteHeading}>{footnoteHeading}</Text>
          </View>
          <Text style={styles.footnoteBody}>{footnoteBody}</Text>
        </View>
      )}
    </Page>
  );
}

// SPACE 사용 표시 (lint)
void SPACE;
