import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader, CustomerStrip } from './PageChrome';
import type { CustomerInfo, InsuranceContract, Coverage } from '../../../types/insurance_report';

/**
 * 보험현황 분석 (PDF p8~p11) — 계약 1건당 1페이지.
 * 상단: 보험가입현황 상세내용 (보험사/상품명/기간/납입/보험료)
 * 하단: 가입담보명 및 가입금액 — 좌/우 2열로 분할
 */

interface Props {
  customer: CustomerInfo;
  contract: InsuranceContract;
}

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
  },

  body: {
    marginTop: 30,
    marginHorizontal: 50,
  },

  // 보험가입현황 상세내용
  detailTitle: {
    fontSize: 13,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
    paddingBottom: 8,
    borderBottom: `0.5pt solid ${COLORS.borderDark}`,
    marginBottom: 14,
  },
  detailGrid: {
    flexDirection: 'row',
    marginBottom: 28,
  },
  detailCol: {
    flex: 1,
    flexDirection: 'column',
    gap: 8,
  },
  detailRow: {
    flexDirection: 'row',
    alignItems: 'baseline',
  },
  detailLabel: {
    width: 60,
    fontSize: 10,
    color: COLORS.textSecondary,
  },
  detailValue: {
    flex: 1,
    fontSize: 11,
    color: COLORS.text,
  },
  detailValueRight: {
    flex: 1,
    fontSize: 11,
    color: COLORS.text,
    textAlign: 'right',
  },

  // 가입담보 표
  coveragesHeaderRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'baseline',
  },
  coveragesTitle: {
    fontSize: 13,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
  },
  coveragesUnit: {
    fontSize: 9,
    color: COLORS.textMuted,
  },

  twoCol: {
    marginTop: 14,
    flexDirection: 'row',
    gap: 14,
  },
  oneCol: {
    flex: 1,
  },

  colHead: {
    flexDirection: 'row',
    backgroundColor: COLORS.primary,
    paddingVertical: 8,
    paddingHorizontal: 12,
  },
  colHeadName: {
    flex: 1,
    fontSize: 10,
    color: COLORS.textOnPrimary,
    fontWeight: FONT.weight.medium,
  },
  colHeadAmount: {
    width: 70,
    fontSize: 10,
    color: COLORS.textOnPrimary,
    fontWeight: FONT.weight.medium,
    textAlign: 'right',
  },

  row: {
    flexDirection: 'row',
    paddingVertical: 8,
    paddingHorizontal: 12,
    borderBottom: `0.5pt solid ${COLORS.border}`,
  },
  rowName: {
    flex: 1,
    fontSize: 10,
    color: COLORS.text,
  },
  rowAmount: {
    width: 70,
    fontSize: 10,
    color: COLORS.text,
    textAlign: 'right',
  },
  rowEmpty: {
    paddingVertical: 8,
    paddingHorizontal: 12,
    backgroundColor: COLORS.primaryLight,
    marginBottom: 4,
    borderRadius: 2,
  },
});

export default function ContractDetailPage({ customer, contract }: Props) {
  const validCoverages = contract.coverages.filter((cv) => cv.name);
  const half = Math.ceil(validCoverages.length / 2);
  const leftCoverages = validCoverages.slice(0, half);
  const rightCoverages = validCoverages.slice(half);

  // 좌/우 길이 맞춤용 placeholder 줄 수
  const padCount = Math.max(0, leftCoverages.length - rightCoverages.length);

  return (
    <Page size="A4" style={styles.page} wrap>
      <SectionHeader titleKo="보험현황 분석" titleEn="Insurance status analysis" />
      <CustomerStrip customer={customer} />

      <View style={styles.body}>
        <Text style={styles.detailTitle}>보험가입현황 상세내용</Text>

        <View style={styles.detailGrid}>
          <View style={styles.detailCol}>
            <View style={styles.detailRow}>
              <Text style={styles.detailLabel}>보험사</Text>
              <Text style={styles.detailValue}>{contract.company ?? '-'}</Text>
            </View>
            <View style={styles.detailRow}>
              <Text style={styles.detailLabel}>상품명</Text>
              <Text style={styles.detailValue}>{contract.insuranceName ?? '-'}</Text>
            </View>
          </View>
          <View style={styles.detailCol}>
            <View style={styles.detailRow}>
              <Text style={styles.detailLabel}>보험기간</Text>
              <Text style={styles.detailValueRight}>
                {formatYm(contract.startDate)}~{formatYm(contract.endDate)}
              </Text>
            </View>
            <View style={styles.detailRow}>
              <Text style={styles.detailLabel}>납입완료</Text>
              <Text style={styles.detailValueRight}>
                {contract.paidPremiumSum != null ? formatPaidPremium(contract.paidPremiumSum) : '-'}
              </Text>
            </View>
            <View style={styles.detailRow}>
              <Text style={styles.detailLabel}>납입주기</Text>
              <Text style={styles.detailValueRight}>
                {contract.paymentCycle === '매월납' || contract.paymentCycle === '월납' ? '월납' : (contract.paymentCycle ?? '-')}
              </Text>
            </View>
            <View style={styles.detailRow}>
              <Text style={styles.detailLabel}>보험료</Text>
              <Text style={styles.detailValueRight}>
                {contract.premium != null ? `${formatNumber(contract.premium)}원` : '-'}
              </Text>
            </View>
          </View>
        </View>

        {/* 가입담보 */}
        <View style={styles.coveragesHeaderRow}>
          <Text style={styles.coveragesTitle}>가입담보명 및 가입 금액</Text>
          <Text style={styles.coveragesUnit}>(단위: 만원)</Text>
        </View>

        <View style={styles.twoCol}>
          <View style={styles.oneCol}>
            <CoverageColumn coverages={leftCoverages} />
          </View>
          <View style={styles.oneCol}>
            <CoverageColumn coverages={rightCoverages} padCount={padCount} />
          </View>
        </View>
      </View>
    </Page>
  );
}

function CoverageColumn({ coverages, padCount = 0 }: { coverages: Coverage[]; padCount?: number }) {
  return (
    <View>
      <View style={styles.colHead}>
        <Text style={styles.colHeadName}>가입담보명</Text>
        <Text style={styles.colHeadAmount}>가입금액</Text>
      </View>
      {coverages.map((cv, i) => (
        <View key={`${cv.coverageCode ?? cv.name ?? ''}-${i}`} style={styles.row}>
          <Text style={styles.rowName}>{cv.name ?? '-'}</Text>
          <Text style={styles.rowAmount}>{formatCoverageAmount(cv.amount)}</Text>
        </View>
      ))}
      {Array.from({ length: padCount }).map((_, i) => (
        <View key={`pad-${i}`} style={styles.rowEmpty} />
      ))}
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

function formatYm(ymd?: string): string {
  if (!ymd || ymd.length < 6) return '-';
  if (/^9{8}$/.test(ymd)) return '종신';
  return `${ymd.slice(0, 4)}.${ymd.slice(4, 6)}`;
}

function formatCoverageAmount(amount?: number | string): string {
  if (amount == null) return '-';
  if (typeof amount === 'string') return amount; // "무한" 등
  // 가입금액은 원 단위. 만원 단위로 절삭 표시
  if (amount === 0) return '0';
  if (amount < 10000) return formatNumber(amount); // 1만 미만 그대로
  return formatNumber(Math.floor(amount / 10000));
}
