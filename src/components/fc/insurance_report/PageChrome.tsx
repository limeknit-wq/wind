import { View, Text, StyleSheet, Image } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import type { CustomerInfo } from '../../../types/insurance_report';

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
  },
  headerLogo: {
    width: 90, height: 22, objectFit: 'contain',
  },

  // ── CustomerStrip ──
  strip: {
    marginTop: 22,
    marginHorizontal: 50,
    paddingVertical: 14,
    paddingHorizontal: 18,
    backgroundColor: COLORS.bgSecondary,
    borderRadius: 6,
    flexDirection: 'row',
    alignItems: 'center',
  },
  stripCell: {
    flex: 1,
    flexDirection: 'column',
    paddingHorizontal: 14,
    gap: 4,
  },
  stripDivider: {
    width: 0.5,
    alignSelf: 'stretch',
    marginVertical: 2,
    backgroundColor: COLORS.borderDark,
  },
  stripLabel: {
    fontSize: 9,
    color: COLORS.textMuted,
    fontWeight: FONT.weight.regular,
    letterSpacing: 0.6,
  },
  stripValue: {
    fontSize: 11,
    color: COLORS.text,
    fontWeight: FONT.weight.semibold,
  },
});

export function SectionHeader({
  titleKo,
  titleEn,
  fixed = true,
  paddingTop = 50,
}: { titleKo: string; titleEn: string; fixed?: boolean; paddingTop?: number }) {
  return (
    <View style={[styles.header, { paddingTop }]} fixed={fixed}>
      <View style={styles.headerLeft}>
        <Text style={styles.headerTitleKo}>{titleKo}</Text>
        <Text style={styles.headerTitleEn}>{titleEn}</Text>
      </View>
      <View style={styles.headerBrand}>
        <Image src="/insurance_report/logo_sbt.png" style={styles.headerLogo} />
      </View>
    </View>
  );
}

export function CustomerStrip({ customer }: { customer: CustomerInfo }) {
  const birth = customer.birthDate
    ? `${customer.birthDate.slice(0, 4)}.${customer.birthDate.slice(4, 6)}.${customer.birthDate.slice(6, 8)}`
    : '-';
  const insured = customer.insuredAgeDate
    ? customer.insuredAgeDate.replace(/년 |월 /g, '.').replace(/일/g, '')
    : '-';
  const ageText = customer.age != null ? `${Math.floor(customer.age)}세` : '-';
  return (
    <View style={styles.strip}>
      <Cell label="성함" value={customer.name || '-'} />
      <Divider />
      <Cell label="성별 / 나이" value={`${customer.gender ?? '-'} / ${ageText}`} />
      <Divider />
      <Cell label="생년월일" value={birth} />
      <Divider />
      <Cell label="상령일" value={insured} />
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

function Divider() {
  return <View style={styles.stripDivider} />;
}

void Image;
