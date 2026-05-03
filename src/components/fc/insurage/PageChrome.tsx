import { View, Text, StyleSheet, Image } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import type { CustomerInfo } from '../../../types/insurage';

/**
 * 인슈에이지 보고서의 일반 페이지 상단을 구성하는 두 부품.
 *  - SectionHeader: 페이지 큰 제목 + 영문 부제 + 우측 브랜드 표기
 *  - CustomerStrip: 성함 / 성별·나이 / 생년월일 / 상령일 띠
 *
 * INDEX 표지(IndexCover.tsx)는 별도 레이아웃이라 여기 안 씀.
 */

const styles = StyleSheet.create({
  // ── SectionHeader ──
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'flex-start',
    paddingTop: 50,
    paddingHorizontal: 50,
  },
  headerLeft: {
    flexDirection: 'column',
  },
  headerTitleKo: {
    fontSize: 26,
    fontWeight: FONT.weight.extrabold,
    color: COLORS.text,
    letterSpacing: -0.8,
  },
  headerTitleEn: {
    marginTop: 6,
    fontSize: 11,
    color: COLORS.textSecondary,
    letterSpacing: 0.3,
  },
  headerBrand: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 4,
  },
  headerBrandMark: {
    width: 18, height: 18, borderRadius: 9,
    backgroundColor: COLORS.primary,
    marginRight: 6,
  },
  headerBrandText: {
    fontSize: 14,
    fontWeight: FONT.weight.bold,
    color: COLORS.primary,
    letterSpacing: 0.5,
  },

  // ── CustomerStrip ──
  strip: {
    marginTop: 22,
    marginHorizontal: 50,
    paddingVertical: 14,
    paddingHorizontal: 26,
    backgroundColor: COLORS.bgSecondary,
    borderRadius: 6,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  stripCell: {
    flexDirection: 'row',
    alignItems: 'baseline',
    gap: 8,
  },
  stripLabel: {
    fontSize: 10,
    color: COLORS.textSecondary,
    fontWeight: FONT.weight.semibold,
    letterSpacing: 0.5,
  },
  stripValue: {
    fontSize: 11,
    color: COLORS.text,
    fontWeight: FONT.weight.semibold,
  },
});

export function SectionHeader({ titleKo, titleEn }: { titleKo: string; titleEn: string }) {
  return (
    <View style={styles.header} fixed>
      <View style={styles.headerLeft}>
        <Text style={styles.headerTitleKo}>{titleKo}</Text>
        <Text style={styles.headerTitleEn}>{titleEn}</Text>
      </View>
      <View style={styles.headerBrand}>
        <View style={styles.headerBrandMark} />
        <Text style={styles.headerBrandText}>MEGALIFE</Text>
      </View>
    </View>
  );
}

export function CustomerStrip({ customer }: { customer: CustomerInfo }) {
  const birth = customer.birthDate
    ? `${customer.birthDate.slice(0, 4)}년 ${customer.birthDate.slice(4, 6)}월 ${customer.birthDate.slice(6, 8)}일`
    : '-';
  return (
    <View style={styles.strip}>
      <Cell label="성  함" value={customer.name || '-'} />
      <Cell
        label="성별 / 나이"
        value={`${customer.gender ?? '-'} / ${customer.age != null ? `${customer.age}세` : '-'}`}
      />
      <Cell label="생년월일" value={birth} />
      <Cell label="상 령 일" value={customer.insuredAgeDate ?? '-'} />
    </View>
  );
}

function Cell({ label, value }: { label: string; value: string }) {
  return (
    <View style={styles.stripCell}>
      <Text style={styles.stripLabel}>{label}</Text>
      <Text style={styles.stripValue}>{value}</Text>
    </View>
  );
}

void Image;
