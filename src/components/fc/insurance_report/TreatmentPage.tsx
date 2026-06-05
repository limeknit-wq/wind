import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader, CustomerStrip } from './PageChrome';
import type { CustomerInfo, TreatmentVisit } from '../../../types/insurance_report';

/**
 * 진료/투약 내역 페이지 — INDEX4(건강분석) 뒤에 배치.
 * 출처: NHIS `/v1/kr/public/pp/nhis-treatment/information` (CODEF passthrough).
 *
 * 표시 방식: 진료 1회차(병원 방문) = 1 블록.
 *   상단: 진료시작일 / 의료기관 / 진료유형 (+ 내원일수 · 처방횟수 · 투약횟수)
 *   하단: 그 진료에서 처방받은 약 리스트(표).
 * 같은 날 병원 갔다가 약국 간 경우 자연스럽게 묶여 표시됨.
 */

interface Props {
  customer: CustomerInfo;
  treatments: TreatmentVisit[];
}

const COL_NUM_W = 28;
const COL_DAYS = 28;
const FLEX_DRUG = 2.4;
const FLEX_EFFECT = 1.4;
const FLEX_FORMULA = 0.7;
const FLEX_BRAND = 1.2;
const FLEX_CATEGORY = 1.6;

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
    paddingBottom: 50,
  },
  body: { marginTop: 24, marginHorizontal: 50 },

  notice: {
    backgroundColor: COLORS.primarySubtle,
    borderLeft: `2pt solid ${COLORS.primary}`,
    paddingVertical: 10,
    paddingHorizontal: 14,
    marginBottom: 20,
  },
  noticeTitle: {
    fontSize: 10,
    color: COLORS.primary,
    fontWeight: FONT.weight.bold,
    marginBottom: 4,
  },
  noticeText: {
    fontSize: 9,
    color: COLORS.textSecondary,
    lineHeight: 1.6,
  },

  summaryRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'baseline',
    paddingBottom: 8,
    borderBottom: `0.5pt solid ${COLORS.borderDark}`,
    marginBottom: 16,
  },
  summaryTitle: {
    fontSize: 13,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
  },
  summaryStat: {
    fontSize: 10,
    color: COLORS.textSecondary,
  },
  summaryStatAccent: {
    fontSize: 11,
    color: COLORS.primary,
    fontWeight: FONT.weight.bold,
  },

  // 진료 1건 카드
  visit: {
    borderTop: `1pt solid ${COLORS.primary}`,
    borderBottom: `0.5pt solid ${COLORS.border}`,
    paddingVertical: 10,
    marginBottom: 14,
  },
  visitHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'baseline',
    marginBottom: 4,
  },
  visitDate: {
    fontSize: 11,
    fontWeight: FONT.weight.bold,
    color: COLORS.primary,
    minWidth: 70,
  },
  visitHospital: {
    flex: 1,
    fontSize: 11,
    fontWeight: FONT.weight.semibold,
    color: COLORS.text,
    paddingLeft: 12,
  },
  visitType: {
    fontSize: 9,
    color: COLORS.textSecondary,
    fontWeight: FONT.weight.medium,
  },
  visitMeta: {
    flexDirection: 'row',
    gap: 14,
    fontSize: 9,
    color: COLORS.textMuted,
    marginBottom: 8,
  },
  visitMetaItem: {
    fontSize: 9,
    color: COLORS.textMuted,
  },

  // 표
  trHead: {
    flexDirection: 'row',
    backgroundColor: COLORS.primary,
    paddingVertical: 6,
    marginTop: 4,
  },
  th: {
    fontSize: 8,
    color: COLORS.textOnPrimary,
    fontWeight: FONT.weight.medium,
    textAlign: 'center',
  },
  tr: {
    flexDirection: 'row',
    paddingVertical: 6,
    borderBottom: `0.3pt solid ${COLORS.border}`,
    alignItems: 'flex-start',
  },
  cellPad: { paddingHorizontal: 4 },
  td: {
    fontSize: 8,
    color: COLORS.text,
    textAlign: 'center',
    lineHeight: 1.5,
  },
  tdLeft: {
    fontSize: 8,
    color: COLORS.text,
    textAlign: 'left',
    lineHeight: 1.5,
  },

  noMedi: {
    fontSize: 9,
    color: COLORS.textMuted,
    fontStyle: 'italic',
    marginTop: 4,
  },

  empty: { paddingVertical: 30, alignItems: 'center' },
  emptyText: { fontSize: 11, color: COLORS.textMuted },
});

export default function TreatmentPage({ customer, treatments }: Props) {
  const totalMedi = treatments.reduce((acc, v) => acc + v.medications.length, 0);

  return (
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo="진료 · 투약 내역" titleEn="Treatment & Medication History" />
      <CustomerStrip customer={customer} />

      <View style={styles.body}>
        <View style={styles.notice}>
          <Text style={styles.noticeTitle}>※ 진료·투약 내역 안내</Text>
          <Text style={styles.noticeText}>
            본 내역은 국민건강보험공단이 제공하는 진료내역(요양기관 이용기록)과
            그에 따른 처방·투약 정보를 기준으로 합니다. 같은 진료일·의료기관에 묶인
            처방약은 해당 진료에서 발급된 약으로 표시됩니다.
          </Text>
        </View>

        <View style={styles.summaryRow}>
          <Text style={styles.summaryTitle}>진료 · 투약 요약</Text>
          <Text style={styles.summaryStat}>
            진료 <Text style={styles.summaryStatAccent}>{treatments.length}</Text>건
            {'  /  '}
            처방약 <Text style={styles.summaryStatAccent}>{totalMedi}</Text>건
          </Text>
        </View>

        {treatments.length === 0 ? (
          <View style={styles.empty}>
            <Text style={styles.emptyText}>조회된 진료 내역이 없습니다.</Text>
          </View>
        ) : (
          treatments.map((v, i) => (
            <View key={i} style={styles.visit} wrap={false}>
              <View style={styles.visitHeader}>
                <Text style={styles.visitDate}>{formatYmd(v.treatStartDate)}</Text>
                <Text style={styles.visitHospital}>{v.hospitalName ?? '-'}</Text>
                <Text style={styles.visitType}>{v.treatType ?? '-'}</Text>
              </View>
              <View style={styles.visitMeta}>
                <Text style={styles.visitMetaItem}>내원 {v.visitDays ?? 0}일</Text>
                <Text style={styles.visitMetaItem}>처방 {v.prescribeCnt ?? 0}회</Text>
                <Text style={styles.visitMetaItem}>투약 {v.medicationCnt ?? 0}회</Text>
                {v.ownerType && <Text style={styles.visitMetaItem}>{v.ownerType}</Text>}
              </View>

              {v.medications.length === 0 ? (
                <Text style={styles.noMedi}>처방약 정보 없음</Text>
              ) : (
                <>
                  <View style={styles.trHead}>
                    <View style={{ width: COL_NUM_W }}><Text style={styles.th}>구분</Text></View>
                    <View style={[styles.cellPad, { flex: FLEX_DRUG }]}>
                      <Text style={[styles.th, { textAlign: 'left' }]}>약명</Text>
                    </View>
                    <View style={[styles.cellPad, { flex: FLEX_EFFECT }]}>
                      <Text style={[styles.th, { textAlign: 'left' }]}>효능</Text>
                    </View>
                    <View style={{ width: COL_DAYS }}><Text style={styles.th}>일수</Text></View>
                    <View style={[styles.cellPad, { flex: FLEX_FORMULA }]}>
                      <Text style={[styles.th, { textAlign: 'left' }]}>제형</Text>
                    </View>
                    <View style={[styles.cellPad, { flex: FLEX_BRAND }]}>
                      <Text style={[styles.th, { textAlign: 'left' }]}>제조사</Text>
                    </View>
                    <View style={[styles.cellPad, { flex: FLEX_CATEGORY }]}>
                      <Text style={[styles.th, { textAlign: 'left' }]}>분류</Text>
                    </View>
                  </View>
                  {v.medications.map((m, j) => (
                    <View key={j} style={styles.tr}>
                      <View style={{ width: COL_NUM_W }}>
                        <Text style={styles.td}>{m.treatTypeDet ?? '-'}</Text>
                      </View>
                      <View style={[styles.cellPad, { flex: FLEX_DRUG }]}>
                        <Text style={styles.tdLeft}>{m.drugName ?? '-'}</Text>
                      </View>
                      <View style={[styles.cellPad, { flex: FLEX_EFFECT }]}>
                        <Text style={styles.tdLeft}>{m.drugEffect ?? '-'}</Text>
                      </View>
                      <View style={{ width: COL_DAYS }}>
                        <Text style={styles.td}>{m.prescribeDays != null ? `${m.prescribeDays}일` : '-'}</Text>
                      </View>
                      <View style={[styles.cellPad, { flex: FLEX_FORMULA }]}>
                        <Text style={styles.tdLeft}>{m.formula ?? '-'}</Text>
                      </View>
                      <View style={[styles.cellPad, { flex: FLEX_BRAND }]}>
                        <Text style={styles.tdLeft}>{m.brand ?? '-'}</Text>
                      </View>
                      <View style={[styles.cellPad, { flex: FLEX_CATEGORY }]}>
                        <Text style={styles.tdLeft}>{m.categorize ?? '-'}</Text>
                      </View>
                    </View>
                  ))}
                </>
              )}
            </View>
          ))
        )}
      </View>
    </Page>
  );
}

function formatYmd(ymd?: string): string {
  if (!ymd || ymd.length < 8) return '-';
  return `${ymd.slice(2, 4)}.${ymd.slice(4, 6)}.${ymd.slice(6, 8)}`;
}
