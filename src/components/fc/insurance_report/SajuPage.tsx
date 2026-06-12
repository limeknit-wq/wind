import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader, CustomerStrip } from './PageChrome';
import type {
  CustomerInfo,
  SajuFortunes,
  SajuMonthlyAlert,
  SajuResult,
} from '../../../types/insurance_report';

/**
 * 사주풀이 페이지 ① — 종합운세 + 4구역 카드 + 월별 주의 시기 5행.
 * Phase A: 백엔드 deterministic 4기둥 + Gemini Pro 산출 본문.
 * 데이터 누락 시 placeholder 폴백.
 */

interface Props {
  customer: CustomerInfo;
  saju?: SajuResult;
}

const PLACEHOLDER_FORTUNES: SajuFortunes = {
  health: '데이터를 불러오지 못했습니다.',
  wealth: '데이터를 불러오지 못했습니다.',
  family: '데이터를 불러오지 못했습니다.',
  career: '데이터를 불러오지 못했습니다.',
};

const QUADRANTS: Array<{ key: keyof SajuFortunes; label: string }> = [
  { key: 'health', label: '건강 운' },
  { key: 'wealth', label: '금전 운' },
  { key: 'family', label: '가족 운' },
  { key: 'career', label: '커리어 운' },
];

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
    paddingTop: 50,
    paddingBottom: 50,
  },
  body: { marginTop: 22, marginHorizontal: 50 },

  // ── 사주 정보 스트립 (성함/생년월일/사주/세운) ──
  infoStrip: {
    backgroundColor: COLORS.primarySubtle,
    borderRadius: 6,
    paddingVertical: 12,
    paddingHorizontal: 16,
    marginBottom: 16,
    flexDirection: 'row',
    flexWrap: 'wrap',
    alignItems: 'center',
    columnGap: 14,
    rowGap: 4,
  },
  infoLabel: {
    fontSize: 9,
    color: COLORS.textMuted,
    marginRight: 4,
  },
  infoValue: {
    fontSize: 11,
    fontWeight: FONT.weight.semibold,
    color: COLORS.text,
    marginRight: 8,
  },
  infoValueHanja: {
    fontSize: 11,
    fontWeight: FONT.weight.bold,
    color: COLORS.primary,
  },

  // ── 섹션 제목 (좌측 바) ──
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

  // ── 종합 운세 paragraph ──
  overallBody: {
    fontSize: 10,
    color: COLORS.textSecondary,
    lineHeight: 1.65,
    marginBottom: 14,
  },

  // ── 4구역 카드 그리드 ──
  quadGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    columnGap: 10,
    rowGap: 10,
    marginBottom: 14,
  },
  quadCard: {
    width: '48.5%',
    border: `0.5pt solid ${COLORS.border}`,
    borderRadius: 4,
    paddingVertical: 12,
    paddingHorizontal: 14,
  },
  quadHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: 6,
  },
  quadIcon: {
    width: 12,
    height: 12,
    backgroundColor: COLORS.primaryLight,
    borderRadius: 6,
    marginRight: 6,
  },
  quadTitle: {
    fontSize: 11,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
  },
  quadBody: {
    fontSize: 9.5,
    color: COLORS.textSecondary,
    lineHeight: 1.6,
  },

  // ── 월별 주의 시기 테이블 ──
  table: {
    borderRadius: 4,
    overflow: 'hidden',
    marginBottom: 14,
  },
  tableHeader: {
    flexDirection: 'row',
    backgroundColor: COLORS.primary,
    paddingVertical: 7,
    paddingHorizontal: 10,
  },
  th: {
    fontSize: 9.5,
    fontWeight: FONT.weight.bold,
    color: COLORS.textOnPrimary,
  },
  thMonth: { width: 70 },
  thElement: { width: 70 },
  thPoint: { flex: 1 },
  tableRow: {
    flexDirection: 'row',
    paddingVertical: 8,
    paddingHorizontal: 10,
    borderBottom: `0.5pt solid ${COLORS.border}`,
    alignItems: 'center',
  },
  td: {
    fontSize: 9.5,
    color: COLORS.text,
  },
  tdMonth: { width: 70 },
  tdElement: { width: 70, color: COLORS.primary, fontWeight: FONT.weight.semibold },
  tdPoint: { flex: 1, color: COLORS.textSecondary, lineHeight: 1.55 },

  // ── 안내 박스 ──
  infoBox: {
    backgroundColor: COLORS.primarySubtle,
    borderLeft: `3pt solid ${COLORS.primaryAccent}`,
    paddingVertical: 10,
    paddingHorizontal: 14,
    marginTop: 6,
  },
  infoBoxHead: {
    fontSize: 10,
    fontWeight: FONT.weight.bold,
    color: COLORS.primary,
    marginBottom: 4,
  },
  infoBoxBullet: {
    fontSize: 9,
    color: COLORS.textSecondary,
    lineHeight: 1.65,
  },
});

function formatBirth(b?: string): string {
  if (!b || b.length < 8) return '-';
  return `${b.slice(0, 4)}.${b.slice(4, 6)}.${b.slice(6, 8)}`;
}

function buildPillarsLabel(saju?: SajuResult): string {
  const p = saju?.pillars;
  if (!p) return '— / — / — / —';
  const hour = p.hourGanji ?? '—';
  return `${p.yearGanji} / ${p.monthGanji} / ${p.dayGanji} / ${hour}`;
}

function buildSeunLabel(saju?: SajuResult): string {
  const p = saju?.pillars;
  if (!p) return '—';
  return `${p.seunYear} 세운 ${p.seunGanji} (${p.seunElementDesc})`;
}

function calendarLabel(cal?: string): string {
  if (cal === '음력') return '(음력)';
  return '(양력)';
}

export default function SajuPage({ customer, saju }: Props) {
  const fortunes = saju?.fortunes ?? PLACEHOLDER_FORTUNES;
  const monthlyAlerts: SajuMonthlyAlert[] = saju?.monthlyAlerts ?? [];
  const overall = saju?.overall ?? '사주풀이 데이터를 불러오지 못했습니다. 잠시 후 다시 시도해 주세요.';

  return (
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo="사주풀이" titleEn="Saju Reading" fixed={false} paddingTop={0} />
      <CustomerStrip customer={customer} />

      <View style={styles.body}>
        {/* ── 사주 정보 스트립 ── */}
        <View style={styles.infoStrip}>
          <Text style={styles.infoLabel}>성함</Text>
          <Text style={styles.infoValue}>{customer.name}</Text>
          <Text style={styles.infoLabel}>생년월일</Text>
          <Text style={styles.infoValue}>
            {formatBirth(customer.birthDate)} {calendarLabel(customer.calendarType)}
          </Text>
          <Text style={styles.infoLabel}>사주</Text>
          <Text style={styles.infoValueHanja}>{buildPillarsLabel(saju)}</Text>
          <Text style={styles.infoLabel}>·</Text>
          <Text style={styles.infoValueHanja}>{buildSeunLabel(saju)}</Text>
        </View>

        {/* ── 종합 운세 ── */}
        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>종합 운세</Text>
        </View>
        <Text style={styles.overallBody}>{overall}</Text>

        {/* ── 4구역 카드 ── */}
        <View style={styles.quadGrid}>
          {QUADRANTS.map((q) => (
            <View key={q.key} style={styles.quadCard} wrap={false}>
              <View style={styles.quadHeader}>
                <View style={styles.quadIcon} />
                <Text style={styles.quadTitle}>{q.label}</Text>
              </View>
              <Text style={styles.quadBody}>{fortunes[q.key] ?? '-'}</Text>
            </View>
          ))}
        </View>

        {/* ── 월별 주의 시기 ── */}
        {monthlyAlerts.length > 0 && (
          <>
            <View style={styles.sectionLabel}>
              <View style={styles.sectionLabelBar} />
              <Text style={styles.sectionLabelText}>월별 주의 시기</Text>
            </View>
            <View style={styles.table} wrap={false}>
              <View style={styles.tableHeader}>
                <Text style={[styles.th, styles.thMonth]}>월</Text>
                <Text style={[styles.th, styles.thElement]}>기운</Text>
                <Text style={[styles.th, styles.thPoint]}>주의 포인트</Text>
              </View>
              {monthlyAlerts.map((a, i) => (
                <View key={i} style={styles.tableRow}>
                  <Text style={[styles.td, styles.tdMonth]}>{a.month}</Text>
                  <Text style={[styles.td, styles.tdElement]}>{a.element}</Text>
                  <Text style={[styles.td, styles.tdPoint]}>{a.point}</Text>
                </View>
              ))}
            </View>
          </>
        )}

        {/* ── 안내 박스 ── */}
        <View style={styles.infoBox}>
          <Text style={styles.infoBoxHead}>◆ 안내</Text>
          <Text style={styles.infoBoxBullet}>· 본 사주풀이는 생년월일을 기반으로 한 참고용 운세 분석입니다.</Text>
          <Text style={styles.infoBoxBullet}>· 의학적 진단이나 재무·보험 결정의 근거가 될 수 없습니다.</Text>
          <Text style={styles.infoBoxBullet}>· 구체적인 보장·재무 계획은 본 보고서의 다른 챕터를 참고해 주세요.</Text>
        </View>
      </View>
    </Page>
  );
}
