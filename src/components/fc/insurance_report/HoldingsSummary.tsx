import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader, CustomerStrip } from './PageChrome';
import { isHoldingDisplayed, isContractForCustomer } from './mapper';
import type { CustomerInfo, InsuranceContract, InsuranceReport } from '../../../types/insurance_report';

/**
 * 종합분석 보험 (PDF p6).
 * 고객정보 띠 + 보험계약 현황·보험료 분석 + 보유 계약 리스트.
 * 표시 룰은 mapper.ts의 isHoldingDisplayed 사용.
 */

interface Props {
  customer: CustomerInfo;
  report: InsuranceReport;
}

const PRODUCT_COL = 230;
const PERIOD_COL = 90;
const PAID_COL = 80;
const COUNT_COL = 60;
const PREMIUM_COL = 80;

const FIRST_PAGE_LIMIT = 6;
const CONTINUATION_PAGE_LIMIT = 11;

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
    paddingBottom: 50,
  },
  continuationPage: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
    paddingTop: 50,
    paddingBottom: 50,
  },

  // 분석 섹션
  analysisSection: {
    marginTop: 24,
    marginHorizontal: 50,
    flexDirection: 'row',
  },
  analysisCol: {
    flex: 1,
    paddingRight: 16,
  },
  analysisColRight: {
    paddingRight: 0,
    paddingLeft: 16,
    borderLeft: `0.5pt solid ${COLORS.border}`,
  },
  analysisTitle: {
    fontSize: 13,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
    paddingBottom: 8,
    borderBottom: `0.5pt solid ${COLORS.borderDark}`,
    marginBottom: 12,
  },
  analysisRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'baseline',
    marginBottom: 8,
  },
  analysisLabel: {
    fontSize: 11,
    color: COLORS.textSecondary,
  },
  analysisValue: {
    fontSize: 11,
    color: COLORS.text,
  },
  analysisValueAccent: {
    fontSize: 16,
    color: COLORS.primary,
    fontWeight: FONT.weight.bold,
    marginRight: 4,
  },
  analysisFootnote: {
    marginTop: 14,
    fontSize: 9,
    color: COLORS.textMuted,
    lineHeight: 1.6,
  },

  // 보유 계약 리스트
  holdingsSection: {
    marginTop: 32,
    marginHorizontal: 50,
  },
  holdingsTitleRow: {
    flexDirection: 'row',
    alignItems: 'baseline',
    paddingBottom: 8,
    borderBottom: `1pt solid ${COLORS.borderDark}`,
  },
  holdingsTitle: {
    fontSize: 14,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
  },

  table: { marginTop: 4 },
  tr: {
    flexDirection: 'row',
    paddingVertical: 12,
    borderBottom: `0.5pt solid ${COLORS.border}`,
  },
  trHead: {
    paddingVertical: 8,
    backgroundColor: COLORS.primary,
  },
  thNo: { width: 28, fontSize: 10, color: COLORS.textOnPrimary, paddingLeft: 12 },
  th: { fontSize: 10, color: COLORS.textOnPrimary, fontWeight: FONT.weight.medium, textAlign: 'center' },
  tdNo: { width: 28, fontSize: 10, color: COLORS.text, paddingLeft: 12 },
  tdProductMain: {
    fontSize: 11,
    color: COLORS.text,
    fontWeight: FONT.weight.semibold,
  },
  tdProductSub: {
    fontSize: 9,
    color: COLORS.textSecondary,
    marginTop: 2,
  },
  tdNum: {
    fontSize: 10,
    color: COLORS.text,
    textAlign: 'center',
  },
  tdMuted: {
    fontSize: 10,
    color: COLORS.textMuted,
    textAlign: 'center',
  },
});

export default function HoldingsSummary({ customer, report }: Props) {
  const { contracts } = report.insurance;
  const rows = contracts
    .filter(isHoldingDisplayed)
    .filter((c) => isContractForCustomer(c, customer.name))
    .sort((a, b) => (a.startDate ?? '').localeCompare(b.startDate ?? ''));

  // 본인 명의 기준으로 합계 재계산 (자녀/타인 계약 제외)
  const totals = {
    activeContractCount: rows.length,
    monthlyPremiumSum: rows
      .filter((c) => c.paymentCycle === '매월납' || c.paymentCycle === '월납')
      .reduce((acc, c) => acc + (c.premium ?? 0), 0),
    paidPremiumSum: rows
      .filter((c) => c.paymentCycle === '매월납' || c.paymentCycle === '월납')
      .reduce((acc, c) => acc + (c.paidPremiumSum ?? 0), 0),
  };

  const firstPageRows = rows.slice(0, FIRST_PAGE_LIMIT);
  const remainingRows = rows.slice(FIRST_PAGE_LIMIT);
  const continuationChunks: InsuranceContract[][] = [];
  for (let i = 0; i < remainingRows.length; i += CONTINUATION_PAGE_LIMIT) {
    continuationChunks.push(remainingRows.slice(i, i + CONTINUATION_PAGE_LIMIT));
  }

  return (
    <>
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo="종합분석 보험" titleEn="Comprehensive analysis insurance" fixed={false} />
      <CustomerStrip customer={customer} />

      {/* 보험계약 현황 / 보험료 분석 */}
      <View style={styles.analysisSection}>
        <View style={styles.analysisCol}>
          <Text style={styles.analysisTitle}>보험계약 현황</Text>
          <View style={styles.analysisRow}>
            <Text style={styles.analysisLabel}>정상계약</Text>
            <View style={{ flexDirection: 'row', alignItems: 'baseline' }}>
              <Text style={styles.analysisValueAccent}>{totals.activeContractCount}</Text>
              <Text style={styles.analysisValue}>건</Text>
            </View>
          </View>
          <View style={styles.analysisRow}>
            <Text style={styles.analysisLabel}>월 보험료</Text>
            <View style={{ flexDirection: 'row', alignItems: 'baseline' }}>
              <Text style={styles.analysisValueAccent}>{formatNumber(totals.monthlyPremiumSum)}</Text>
              <Text style={styles.analysisValue}>원</Text>
            </View>
          </View>
          <Text style={styles.analysisFootnote}>
            - 납기가 월납인 계약의 보험료만 합산되었습니다.{'\n'}
            - 단독 실손보험 등 일부 계약은 합계에서 제외되었습니다.
          </Text>
        </View>

        <View style={[styles.analysisCol, styles.analysisColRight]}>
          <Text style={styles.analysisTitle}>보험료 분석</Text>
          <View style={styles.analysisRow}>
            <Text style={styles.analysisLabel}>기납보험료</Text>
            <View style={{ flexDirection: 'row', alignItems: 'baseline' }}>
              <Text style={styles.analysisValueAccent}>{formatNumber(totals.paidPremiumSum)}</Text>
              <Text style={styles.analysisValue}>원</Text>
            </View>
          </View>
          <Text style={styles.analysisFootnote}>
            - 실손형 보험 및 자동차보험은 유지여부, 보험사 정보를 제공해드리며, 납입 보험료는 제공되지 않습니다.
          </Text>
        </View>
      </View>

      {/* 보유 계약 리스트 */}
      <View style={styles.holdingsSection}>
        <View style={styles.holdingsTitleRow}>
          <Text style={styles.holdingsTitle}>보유 계약 리스트</Text>
        </View>

        <View style={styles.table}>
          {/* 헤더 */}
          <View style={[styles.tr, styles.trHead]}>
            <Text style={styles.thNo}>No</Text>
            <View style={{ width: PRODUCT_COL, paddingLeft: 10 }}>
              <Text style={[styles.th, { textAlign: 'left' }]}>상품정보</Text>
            </View>
            <View style={{ width: PERIOD_COL }}>
              <Text style={styles.th}>계약년월{'\n'}만기년월</Text>
            </View>
            <View style={{ width: PAID_COL }}><Text style={styles.th}>납입완료보험료</Text></View>
            <View style={{ width: COUNT_COL }}><Text style={styles.th}>납입횟수</Text></View>
            <View style={{ width: PREMIUM_COL }}><Text style={styles.th}>1회 보험료</Text></View>
          </View>

          {/* 행 */}
          {firstPageRows.map((c, i) => (
            <ContractRow key={`${c.policyNumber ?? c.insuranceName ?? i}`} contract={c} index={i + 1} />
          ))}

          {rows.length === 0 && (
            <View style={[styles.tr, { justifyContent: 'center' }]}>
              <Text style={styles.tdMuted}>표시할 정상 계약이 없습니다.</Text>
            </View>
          )}
        </View>
      </View>
    </Page>

    {continuationChunks.map((chunk, pageIdx) => (
      <Page key={`cont-${pageIdx}`} size="A4" style={styles.continuationPage}>
        <View style={styles.holdingsSection}>
          <View style={styles.table}>
            {chunk.map((c, i) => {
              const globalIdx = FIRST_PAGE_LIMIT + pageIdx * CONTINUATION_PAGE_LIMIT + i + 1;
              return (
                <ContractRow
                  key={`${c.policyNumber ?? c.insuranceName ?? globalIdx}`}
                  contract={c}
                  index={globalIdx}
                />
              );
            })}
          </View>
        </View>
      </Page>
    ))}
    </>
  );
}

function ContractRow({ contract: c, index }: { contract: InsuranceContract; index: number }) {
  return (
    <View style={styles.tr}>
      <Text style={styles.tdNo}>{index}</Text>
      <View style={{ width: PRODUCT_COL, paddingLeft: 10, paddingRight: 8 }}>
        <Text style={styles.tdProductMain}>{c.company ?? '-'}</Text>
        <Text style={styles.tdProductSub}>{c.insuranceName ?? ''}</Text>
      </View>
      <View style={{ width: PERIOD_COL }}>
        <Text style={styles.tdNum}>{formatPeriod(c.startDate, c.endDate)}</Text>
      </View>
      <Text style={[styles.tdNum, { width: PAID_COL }]}>
        {c.paidPremiumSum != null ? formatPaidPremium(c.paidPremiumSum) : '-'}
      </Text>
      <Text style={[styles.tdNum, { width: COUNT_COL }]}>
        {c.paymentCount != null ? `${c.paymentCount}회` : '1회'}
      </Text>
      <Text style={[styles.tdNum, { width: PREMIUM_COL }]}>
        {c.paymentCycle === '매월납' || c.paymentCycle === '월납'
          ? c.premium != null ? `${formatNumber(c.premium)}원` : '-'
          : '-'}
      </Text>
    </View>
  );
}

// ──────────── helpers ────────────

function formatNumber(n: number): string {
  return n.toLocaleString('en-US');
}

function formatPaidPremium(n: number): string {
  if (n < 10000) return `${formatNumber(n)}원`;
  const man = Math.floor(n / 10000);
  return `${formatNumber(man)}만원`;
}

function formatPeriod(start?: string, end?: string): string {
  return `${formatYm(start)}\n~${formatYm(end)}`;
}

function formatYm(ymd?: string): string {
  if (!ymd || ymd.length < 6) return '-';
  if (/^9{8}$/.test(ymd)) return '종신';
  return `${ymd.slice(0, 4)}.${ymd.slice(4, 6)}`;
}
