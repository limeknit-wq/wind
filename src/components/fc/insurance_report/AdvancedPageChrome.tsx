import { View, Text, StyleSheet } from '@react-pdf/renderer';
import type { ReactNode } from 'react';
import { COLORS, FONT } from './tokens';

/**
 * 고급 분석(6개 INDEX) 본문 페이지의 공통 부품.
 *
 * 표 / 카드 / 인용박스 / 라벨바 — PDF p4~14 의 디자인 톤(브랜드 SBT).
 * 각 페이지 컴포넌트가 import 해서 데이터 매핑만 작성.
 */

const styles = StyleSheet.create({
  bodyContainer: {
    // Page 자체에 paddingTop/Bottom 50 + paddingHorizontal 50 적용 (각 페이지 컴포넌트에서).
    // wrap 시 다음 PDF 페이지에도 동일 padding 적용되어 위아래 여백 일관.
    fontFamily: FONT.family,
    color: COLORS.text,
  },
  sectionTitle: {
    fontSize: FONT.size.pageTitle,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
    marginBottom: 6,
  },
  sectionTitleEn: {
    fontSize: FONT.size.body,
    color: COLORS.textMuted,
    marginBottom: 10,
  },
  introBox: {
    backgroundColor: COLORS.bgSecondary,
    borderLeftWidth: 3,
    borderLeftColor: COLORS.primary,
    paddingVertical: 10,
    paddingHorizontal: 14,
    marginBottom: 20,
  },
  introText: {
    fontSize: FONT.size.body,
    color: COLORS.textSecondary,
    lineHeight: 1.6,
  },
  blockLabel: {
    flexDirection: 'row',
    alignItems: 'center',
    marginTop: 18,
    marginBottom: 10,
  },
  blockLabelBar: {
    width: 3, height: 14, backgroundColor: COLORS.primary, marginRight: 8,
  },
  blockLabelText: {
    fontSize: FONT.size.subtitle,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
  },
  // 표
  tableHeader: {
    flexDirection: 'row',
    backgroundColor: COLORS.primary,
    paddingVertical: 8,
    paddingHorizontal: 10,
  },
  tableHeaderCell: {
    color: COLORS.textOnPrimary,
    fontSize: FONT.size.body,
    fontWeight: FONT.weight.semibold,
  },
  tableRow: {
    flexDirection: 'row',
    paddingVertical: 8,
    paddingHorizontal: 10,
    borderBottomWidth: 0.5,
    borderBottomColor: COLORS.border,
  },
  tableCell: {
    fontSize: FONT.size.body,
    color: COLORS.text,
    lineHeight: 1.5,
  },
  // 카드 (3-column 등)
  cardRow: { flexDirection: 'row', gap: 10, marginBottom: 12 },
  card: {
    flex: 1,
    backgroundColor: COLORS.bgSecondary,
    borderRadius: 6,
    padding: 12,
  },
  cardTitle: {
    fontSize: FONT.size.body,
    fontWeight: FONT.weight.bold,
    color: COLORS.primary,
    marginBottom: 10,
  },
  cardBody: {
    fontSize: FONT.size.small,
    color: COLORS.textSecondary,
    lineHeight: 1.6,
  },
  // 단락 박스 (코칭 메시지 등)
  paragraphBox: {
    backgroundColor: COLORS.bgSecondary,
    padding: 14,
    borderRadius: 4,
    marginTop: 8,
  },
  paragraphText: {
    fontSize: FONT.size.body,
    color: COLORS.textSecondary,
    lineHeight: 1.7,
  },
  // 빈/실패 상태
  placeholderBox: {
    backgroundColor: COLORS.bgTertiary,
    padding: 16,
    borderRadius: 4,
    marginTop: 12,
  },
  placeholderText: {
    fontSize: FONT.size.body,
    color: COLORS.textMuted,
    textAlign: 'center',
    lineHeight: 1.6,
  },
  // pill (객관식 선택값 표시)
  pillRow: { flexDirection: 'row', flexWrap: 'wrap', gap: 4 },
  pill: {
    backgroundColor: '#E0EBFF',
    color: '#1A4DAF',
    paddingHorizontal: 8,
    paddingVertical: 3,
    borderRadius: 10,
    fontSize: FONT.size.small,
    marginRight: 4,
    marginBottom: 4,
  },
});

export const advStyles = styles;

export function PageBody({ children }: { children: ReactNode }) {
  return <View style={styles.bodyContainer}>{children}</View>;
}

export function PageTitle({ ko, en, intro }: { ko: string; en: string; intro?: string }) {
  return (
    <>
      <Text style={styles.sectionTitle}>{ko}</Text>
      <Text style={styles.sectionTitleEn}>{en}</Text>
      {intro && (
        <View style={styles.introBox}>
          <Text style={styles.introText}>{intro}</Text>
        </View>
      )}
    </>
  );
}

export function BlockLabel({ text }: { text: string }) {
  return (
    <View style={styles.blockLabel}>
      <View style={styles.blockLabelBar} />
      <Text style={styles.blockLabelText}>{text}</Text>
    </View>
  );
}

export function Placeholder({ text }: { text: string }) {
  return (
    <View style={styles.placeholderBox}>
      <Text style={styles.placeholderText}>{text}</Text>
    </View>
  );
}

export function Pill({ text }: { text: string }) {
  return <Text style={styles.pill}>{text}</Text>;
}

/** 표 행 — cells 의 각 cell 에 flex 1, 마지막 cell flex 2 같이 비율 주려면 style 인자로 */
export function TableRow({
  cells, header, ratios,
}: { cells: string[]; header?: boolean; ratios?: number[] }) {
  const rowStyle = header ? styles.tableHeader : styles.tableRow;
  const cellStyle = header ? styles.tableHeaderCell : styles.tableCell;
  return (
    <View style={rowStyle}>
      {cells.map((c, i) => (
        <Text key={i} style={[cellStyle, { flex: ratios?.[i] ?? 1 }]}>{c}</Text>
      ))}
    </View>
  );
}

export function ParagraphBox({ title, body }: { title?: string; body: string }) {
  return (
    <View style={styles.paragraphBox}>
      {title && <Text style={[styles.cardTitle, { marginBottom: 6 }]}>{title}</Text>}
      <Text style={styles.paragraphText}>{body}</Text>
    </View>
  );
}
