import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader, CustomerStrip } from './PageChrome';
import type { CustomerInfo, SajuFiveElement, SajuResult } from '../../../types/insurance_report';

/**
 * 사주풀이 페이지 ④ — 오행 100분위.
 *
 * - 5행 progress bar 테이블 (오행 / 분위 / 시각화 / 해석)
 * - 음양 비율 2-card (陽 / 陰 각 분위 + AI 해석)
 * - 오행 코칭 (헤드라인 + 본문)
 * - 보강 권고 3행 box
 */

interface Props {
  customer: CustomerInfo;
  saju?: SajuResult;
}

const ELEMENT_ROWS: Array<{
  key: keyof NonNullable<SajuResult['fiveElements']>;
  hanja: string;
  hangul: string;
  color: string;
}> = [
  { key: 'wood',  hanja: '木', hangul: '목', color: '#48A24A' },
  { key: 'fire',  hanja: '火', hangul: '화', color: '#E36B3E' },
  { key: 'earth', hanja: '土', hangul: '토', color: '#A1683B' },
  { key: 'metal', hanja: '金', hangul: '금', color: '#8B8E94' },
  { key: 'water', hanja: '水', hangul: '수', color: '#1E9BA0' },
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

  subtitleRow: {
    marginBottom: 14,
  },
  subtitle: {
    fontSize: 12,
    fontWeight: FONT.weight.semibold,
    color: COLORS.text,
    marginBottom: 6,
  },
  subtitleDesc: {
    fontSize: 9.5,
    color: COLORS.textMuted,
    lineHeight: 1.55,
  },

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

  // ── 오행 progress bar 테이블 ──
  fiveTable: {
    marginBottom: 18,
  },
  fiveTableHeader: {
    flexDirection: 'row',
    backgroundColor: COLORS.primary,
    paddingVertical: 6,
    paddingHorizontal: 10,
    borderTopLeftRadius: 4,
    borderTopRightRadius: 4,
  },
  fth: {
    fontSize: 9.5,
    fontWeight: FONT.weight.bold,
    color: COLORS.textOnPrimary,
  },
  fthElement: { width: 70 },
  fthPct: { width: 60 },
  fthBar: { width: 150 },
  fthInterp: { flex: 1 },

  fiveRow: {
    flexDirection: 'row',
    paddingVertical: 7,
    paddingHorizontal: 10,
    borderBottom: '0.5pt solid #CDD0D5',
    alignItems: 'center',
  },
  ftdElement: { width: 70, flexDirection: 'row', alignItems: 'center', gap: 4 },
  ftdElementHanja: { fontSize: 11, fontWeight: FONT.weight.bold, color: COLORS.text },
  ftdElementHangul: { fontSize: 9, color: COLORS.textMuted },
  ftdPct: { width: 60, fontSize: 10, fontWeight: FONT.weight.semibold, color: COLORS.text },
  ftdBar: { width: 150 },
  ftdInterp: { flex: 1, fontSize: 9, color: COLORS.textSecondary, lineHeight: 1.55, paddingLeft: 6 },

  barTrack: {
    height: 8,
    backgroundColor: '#EDEEEF',
    borderRadius: 4,
    width: 130,
  },
  barFill: {
    height: 8,
    borderRadius: 4,
  },

  // ── 음양 2-card ──
  yinYangGrid: {
    flexDirection: 'row',
    columnGap: 10,
    marginBottom: 18,
  },
  yinYangCard: {
    width: '48.5%',
    border: '0.5pt solid #CDD0D5',
    borderRadius: 8,
    paddingVertical: 12,
    paddingHorizontal: 14,
  },
  yinYangCardYang: {
    backgroundColor: '#FFF6E8',
  },
  yinYangCardYin: {
    backgroundColor: '#EAF1F8',
  },
  yinYangHead: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: 6,
    gap: 6,
  },
  yinYangHanja: {
    fontSize: 14,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
  },
  yinYangPct: {
    fontSize: 11,
    fontWeight: FONT.weight.semibold,
    color: COLORS.text,
    marginLeft: 'auto',
  },
  yinYangBarTrack: {
    height: 4,
    backgroundColor: 'rgba(0,0,0,0.07)',
    borderRadius: 2,
    marginBottom: 8,
  },
  yinYangBarFill: {
    height: 4,
    borderRadius: 2,
  },
  yinYangBody: {
    fontSize: 9.5,
    color: COLORS.textSecondary,
    lineHeight: 1.6,
  },

  // ── 코칭 paragraph ──
  coachingHeadline: {
    fontSize: 13,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
    marginBottom: 8,
    marginTop: 4,
  },
  coachingBody: {
    fontSize: 10,
    color: COLORS.textSecondary,
    lineHeight: 1.65,
    marginBottom: 14,
  },

  // ── 권고 box ──
  recBox: {
    backgroundColor: COLORS.primarySubtle,
    borderRadius: 8,
    paddingVertical: 12,
    paddingHorizontal: 16,
  },
  recHead: {
    fontSize: 10,
    fontWeight: FONT.weight.bold,
    color: COLORS.primary,
    marginBottom: 10,
  },
  recItem: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    marginBottom: 4,
  },
  recNumber: {
    fontSize: 9.5,
    fontWeight: FONT.weight.bold,
    color: COLORS.primary,
    marginRight: 6,
    minWidth: 16,
  },
  recBody: {
    flex: 1,
    fontSize: 9.5,
    color: COLORS.textSecondary,
    lineHeight: 1.6,
  },
});

function pctFill(pct: number): number {
  return Math.max(2, Math.min(100, pct));
}

export default function SajuFiveElementsPage({ customer, saju }: Props) {
  const fe = saju?.fiveElements;
  const yy = saju?.yinYang;
  const coaching = saju?.fiveElementCoaching;

  const elements: Array<{ key: string; hanja: string; hangul: string; color: string; row: SajuFiveElement }> =
    fe ? ELEMENT_ROWS.map((r) => ({
      key: r.key,
      hanja: r.hanja,
      hangul: r.hangul,
      color: r.color,
      row: fe[r.key],
    })) : [];

  return (
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo="사주풀이 — 오행 100분위" titleEn="Five Elements (100-percentile)" fixed={false} paddingTop={0} />
      <CustomerStrip customer={customer} />

      <View style={styles.body}>
        <View style={styles.subtitleRow}>
          <Text style={styles.subtitle}>오행 분위 분포 시각화</Text>
          <Text style={styles.subtitleDesc}>
            생년월일에서 도출된 사주의 오행(목·화·토·금·수) 분포와 음양 비율을 100분위로 시각화했습니다.
          </Text>
        </View>

        {/* ── 5행 progress bar 테이블 ── */}
        {elements.length > 0 && (
          <View style={styles.fiveTable} wrap={false}>
            <View style={styles.fiveTableHeader}>
              <Text style={[styles.fth, styles.fthElement]}>오행</Text>
              <Text style={[styles.fth, styles.fthPct]}>분위</Text>
              <Text style={[styles.fth, styles.fthBar]}>분포 시각화</Text>
              <Text style={[styles.fth, styles.fthInterp]}>해석</Text>
            </View>
            {elements.map((el) => (
              <View key={el.key} style={styles.fiveRow}>
                <View style={styles.ftdElement}>
                  <Text style={styles.ftdElementHanja}>{el.hanja}</Text>
                  <Text style={styles.ftdElementHangul}>({el.hangul})</Text>
                </View>
                <Text style={styles.ftdPct}>{el.row.percentile}분위</Text>
                <View style={styles.ftdBar}>
                  <View style={styles.barTrack}>
                    <View style={[styles.barFill, { width: `${pctFill(el.row.percentile)}%`, backgroundColor: el.color }]} />
                  </View>
                </View>
                <Text style={styles.ftdInterp}>{el.row.interpretation ?? '-'}</Text>
              </View>
            ))}
          </View>
        )}

        {/* ── 음양 2-card ── */}
        {yy && (
          <>
            <View style={styles.sectionLabel}>
              <View style={styles.sectionLabelBar} />
              <Text style={styles.sectionLabelText}>음양 비율</Text>
            </View>
            <View style={styles.yinYangGrid}>
              <View style={[styles.yinYangCard, styles.yinYangCardYang]} wrap={false}>
                <View style={styles.yinYangHead}>
                  <Text style={styles.yinYangHanja}>陽 (양)</Text>
                  <Text style={styles.yinYangPct}>{yy.yangPercentile}분위</Text>
                </View>
                <View style={styles.yinYangBarTrack}>
                  <View style={[styles.yinYangBarFill, { width: `${pctFill(yy.yangPercentile)}%`, backgroundColor: '#E36B3E' }]} />
                </View>
                <Text style={styles.yinYangBody}>{yy.yang ?? '-'}</Text>
              </View>
              <View style={[styles.yinYangCard, styles.yinYangCardYin]} wrap={false}>
                <View style={styles.yinYangHead}>
                  <Text style={styles.yinYangHanja}>陰 (음)</Text>
                  <Text style={styles.yinYangPct}>{yy.yinPercentile}분위</Text>
                </View>
                <View style={styles.yinYangBarTrack}>
                  <View style={[styles.yinYangBarFill, { width: `${pctFill(yy.yinPercentile)}%`, backgroundColor: '#1E9BA0' }]} />
                </View>
                <Text style={styles.yinYangBody}>{yy.yin ?? '-'}</Text>
              </View>
            </View>
          </>
        )}

        {/* ── 코칭 ── */}
        {coaching?.headline && (
          <>
            <View style={styles.sectionLabel}>
              <View style={styles.sectionLabelBar} />
              <Text style={styles.sectionLabelText}>오행 코칭</Text>
            </View>
            <Text style={styles.coachingHeadline}>「{coaching.headline}」</Text>
            {coaching.body && <Text style={styles.coachingBody}>{coaching.body}</Text>}

            {coaching.recommendations && coaching.recommendations.length > 0 && (
              <View style={styles.recBox} wrap={false}>
                <Text style={styles.recHead}>오행 보강 권고</Text>
                {coaching.recommendations.map((r, i) => (
                  <View key={i} style={styles.recItem}>
                    <Text style={styles.recNumber}>{`${i + 1}.`}</Text>
                    <Text style={styles.recBody}>{r}</Text>
                  </View>
                ))}
              </View>
            )}
          </>
        )}
      </View>
    </Page>
  );
}
