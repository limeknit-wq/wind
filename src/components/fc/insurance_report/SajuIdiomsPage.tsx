import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader } from './PageChrome';
import type { CustomerInfo, SajuFiveElement, SajuResult } from '../../../types/insurance_report';

/**
 * 사주풀이 페이지 ③ — 사자성어 5 + 음양오행 100분위 분석.
 *
 * 합쳐진 구조 (페이지 ④ FiveElements 와 통합):
 * 1. 사자성어 5 표 (번호 / 사자성어 한자+한글 / 뜻 / 고객 적용)
 * 2. 오행 100분위 progress bar (5행)
 * 3. 음양 2-card
 * 4. 오행 코칭 + 보강 권고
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
    marginBottom: 10,
  },
  // 서브 섹션 라벨 — 메인 sectionLabel 보다 한 단계 작게
  subSectionLabel: {
    fontSize: 11,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
    marginTop: 8,
    marginBottom: 8,
  },

  // 음양오행 3-column 요약 카드 (일간/사주균형/희신)
  summaryGrid: {
    flexDirection: 'row',
    backgroundColor: COLORS.primarySubtle,
    borderRadius: 8,
    overflow: 'hidden',
    marginBottom: 14,
  },
  summaryCell: {
    flex: 1,
    paddingVertical: 12,
    paddingHorizontal: 14,
    borderRight: '0.5pt solid #CDD0D5',
  },
  summaryCellLast: {
    borderRight: 'none',
  },
  summaryLabel: {
    fontSize: 9.5,
    color: COLORS.textMuted,
    marginBottom: 4,
  },
  summaryHeadline: {
    fontSize: 13,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
    marginBottom: 3,
  },
  summarySubtitle: {
    fontSize: 9.5,
    fontWeight: FONT.weight.semibold,
    color: COLORS.textSecondary,
    marginBottom: 2,
  },
  summaryDesc: {
    fontSize: 9,
    color: COLORS.textSecondary,
    lineHeight: 1.55,
  },

  // 사자성어 5 표
  idiomTable: {
    marginBottom: 18,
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

  // ── 오행 progress bar 테이블 ──
  fiveTable: {
    marginBottom: 14,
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
  fthElement: { width: 60 },
  fthPct: { width: 50 },
  fthBar: { width: 130 },
  fthInterp: { flex: 1 },

  fiveRow: {
    flexDirection: 'row',
    paddingVertical: 6,
    paddingHorizontal: 10,
    borderBottom: '0.5pt solid #CDD0D5',
    alignItems: 'center',
  },
  ftdElement: { width: 60, flexDirection: 'row', alignItems: 'center', gap: 4 },
  ftdElementHanja: { fontSize: 11, fontWeight: FONT.weight.bold, color: COLORS.text },
  ftdElementHangul: { fontSize: 9, color: COLORS.textMuted },
  ftdPct: { width: 50, fontSize: 9.5, fontWeight: FONT.weight.semibold, color: COLORS.text },
  ftdBar: { width: 130 },
  ftdInterp: { flex: 1, fontSize: 8.5, color: COLORS.textSecondary, lineHeight: 1.5, paddingLeft: 6 },

  barTrack: {
    height: 7,
    backgroundColor: '#EDEEEF',
    borderRadius: 4,
    width: 110,
  },
  barFill: {
    height: 7,
    borderRadius: 4,
  },

  // ── 음양 2-card ──
  yinYangGrid: {
    flexDirection: 'row',
    columnGap: 10,
    marginBottom: 14,
  },
  yinYangCard: {
    width: '48.5%',
    border: '0.5pt solid #CDD0D5',
    borderRadius: 8,
    paddingVertical: 10,
    paddingHorizontal: 12,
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
    marginBottom: 4,
    gap: 6,
  },
  yinYangHanja: {
    fontSize: 13,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
  },
  yinYangPct: {
    fontSize: 10,
    fontWeight: FONT.weight.semibold,
    color: COLORS.text,
    marginLeft: 'auto',
  },
  yinYangBarTrack: {
    height: 3,
    backgroundColor: 'rgba(0,0,0,0.07)',
    borderRadius: 2,
    marginBottom: 6,
  },
  yinYangBarFill: {
    height: 3,
    borderRadius: 2,
  },
  yinYangBody: {
    fontSize: 8.5,
    color: COLORS.textSecondary,
    lineHeight: 1.5,
  },

  // ── 코칭 ──
  coachingHeadline: {
    fontSize: 12,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
    marginBottom: 6,
    marginTop: 4,
  },
  coachingBody: {
    fontSize: 9,
    color: COLORS.textSecondary,
    lineHeight: 1.55,
    marginBottom: 10,
  },

  // ── 권고 box ──
  recBox: {
    backgroundColor: COLORS.primarySubtle,
    borderRadius: 8,
    paddingVertical: 10,
    paddingHorizontal: 14,
  },
  recHead: {
    fontSize: 9.5,
    fontWeight: FONT.weight.bold,
    color: COLORS.primary,
    marginBottom: 6,
  },
  recItem: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    marginBottom: 3,
  },
  recNumber: {
    fontSize: 9,
    fontWeight: FONT.weight.bold,
    color: COLORS.primary,
    marginRight: 6,
    minWidth: 14,
  },
  recBody: {
    flex: 1,
    fontSize: 9,
    color: COLORS.textSecondary,
    lineHeight: 1.55,
  },
});

function pctFill(pct: number): number {
  return Math.max(2, Math.min(100, pct));
}

export default function SajuIdiomsPage({ customer, saju }: Props) {
  const iy = saju?.idiomsAndYinyang;
  const idioms = iy?.idioms ?? [];
  const ilgan = iy?.ilgan;
  const balance = iy?.balance;
  const heesin = iy?.heesin;

  const fe = saju?.fiveElements;
  const yy = saju?.yinYang;
  const coaching = saju?.fiveElementCoaching;

  const customerName = customer.name ?? '';
  const dayStem = saju?.pillars?.dayGanji?.[0] ?? '';

  // 음양오행 분석 설명 — 사주 4기둥 동적 포함 (PDF 원본 디자인 "辛未年 · 癸巳月 · 甲子日" 형식)
  const pillars = saju?.pillars;
  const pillarDescParts: string[] = [];
  if (pillars?.yearGanji) pillarDescParts.push(`${pillars.yearGanji}年`);
  if (pillars?.monthGanji) pillarDescParts.push(`${pillars.monthGanji}月`);
  if (pillars?.dayGanji) pillarDescParts.push(`${pillars.dayGanji}日`);
  const pillarDesc = pillarDescParts.length > 0
    ? `생년월일에서 도출된 사주(${pillarDescParts.join(' · ')})의 오행 분포와 음양 비율을 100분위로 시각화했습니다.`
    : '생년월일에서 도출된 사주의 오행 분포와 음양 비율을 100분위로 시각화했습니다.';

  const elements: Array<{ key: string; hanja: string; hangul: string; color: string; row: SajuFiveElement }> =
    fe ? ELEMENT_ROWS.map((r) => ({
      key: r.key,
      hanja: r.hanja,
      hangul: r.hangul,
      color: r.color,
      row: fe[r.key],
    })) : [];

  return (
    <>
      {/* ── 페이지 ③ — 사자성어 5 + 음양오행 100분위 분석 (개요) ── */}
      <Page size="A4" style={styles.page}>
        <SectionHeader titleKo="사주풀이 — 사자성어 & 음양오행" titleEn="Four-Character Idioms & Five Elements" fixed={false} paddingTop={0} />

        <View style={styles.body}>
          {/* 사자성어 5 표 */}
          <View style={styles.sectionLabel}>
            <View style={styles.sectionLabelBar} />
            <Text style={styles.sectionLabelText}>{customerName ? `${customerName} 님께 어울리는 사자성어 5` : '어울리는 사자성어 5'}</Text>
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

          {/* 음양오행 100분위 분석 (개요 — 3-column 카드만) */}
          <View style={styles.sectionLabel}>
            <View style={styles.sectionLabelBar} />
            <Text style={styles.sectionLabelText}>음양오행 100분위 분석</Text>
          </View>
          <Text style={styles.sectionDesc}>{pillarDesc}</Text>

          {(ilgan || balance || heesin) && (
            <View style={styles.summaryGrid} wrap={false}>
              <View style={styles.summaryCell}>
                <Text style={styles.summaryLabel}>일간(日干)</Text>
                <Text style={styles.summaryHeadline}>{ilgan?.headline ?? '—'}</Text>
                {ilgan?.subtitle ? <Text style={styles.summarySubtitle}>{ilgan.subtitle}</Text> : null}
                <Text style={styles.summaryDesc}>{ilgan?.description ?? '—'}</Text>
              </View>
              <View style={styles.summaryCell}>
                <Text style={styles.summaryLabel}>사주 균형</Text>
                <Text style={styles.summaryHeadline}>{balance?.headline ?? '—'}</Text>
                {balance?.subtitle ? <Text style={styles.summarySubtitle}>{balance.subtitle}</Text> : null}
                <Text style={styles.summaryDesc}>{balance?.description ?? '—'}</Text>
              </View>
              <View style={[styles.summaryCell, styles.summaryCellLast]}>
                <Text style={styles.summaryLabel}>희신(喜神)</Text>
                <Text style={styles.summaryHeadline}>{heesin?.headline ?? '—'}</Text>
                {heesin?.subtitle ? <Text style={styles.summarySubtitle}>{heesin.subtitle}</Text> : null}
                <Text style={styles.summaryDesc}>{heesin?.description ?? '—'}</Text>
              </View>
            </View>
          )}
        </View>
      </Page>

      {/* ── 페이지 ④ — 오행 분위 분포 시각화 + 음양 비율 + 오행 코칭 ── */}
      <Page size="A4" style={styles.page}>
        <SectionHeader titleKo="사주풀이 — 오행 100분위" titleEn="Five Elements (100-percentile)" fixed={false} paddingTop={0} />

        <View style={styles.body}>
          {/* 오행 분위 분포 시각화 */}
          {elements.length > 0 && (
            <>
              <View style={styles.sectionLabel}>
                <View style={styles.sectionLabelBar} />
                <Text style={styles.sectionLabelText}>오행 분위 분포 시각화</Text>
              </View>
              <View style={styles.fiveTable} wrap={false}>
                <View style={styles.fiveTableHeader}>
                  <Text style={[styles.fth, styles.fthElement]}>오행</Text>
                  <Text style={[styles.fth, styles.fthPct]}>분위</Text>
                  <Text style={[styles.fth, styles.fthBar]}>시각화</Text>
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
                    <Text style={styles.ftdInterp}>{el.row.interpretation ?? '—'}</Text>
                  </View>
                ))}
              </View>
            </>
          )}

          {/* 음양 비율 */}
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
                  <Text style={styles.yinYangBody}>{yy.yang ?? '—'}</Text>
                </View>
                <View style={[styles.yinYangCard, styles.yinYangCardYin]} wrap={false}>
                  <View style={styles.yinYangHead}>
                    <Text style={styles.yinYangHanja}>陰 (음)</Text>
                    <Text style={styles.yinYangPct}>{yy.yinPercentile}분위</Text>
                  </View>
                  <View style={styles.yinYangBarTrack}>
                    <View style={[styles.yinYangBarFill, { width: `${pctFill(yy.yinPercentile)}%`, backgroundColor: '#1E9BA0' }]} />
                  </View>
                  <Text style={styles.yinYangBody}>{yy.yin ?? '—'}</Text>
                </View>
              </View>
            </>
          )}

          {/* 오행 코칭 */}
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
    </>
  );
}
