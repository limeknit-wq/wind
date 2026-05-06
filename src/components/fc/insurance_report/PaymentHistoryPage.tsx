import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader, CustomerStrip } from './PageChrome';
import type { CustomerInfo, PaymentRecord } from '../../../types/insurance_report';

/**
 * 청구 지급 내역 페이지 — 보험현황 분석(ContractDetailPage) 다음.
 * 출처: credit4u (보험개발원) `resActualLossPaymentList`.
 * 실손형 청구 지급만 들어옴 — 정액형(진단비/사망보험금/일당 등)은 미포함.
 */

interface Props {
  customer: CustomerInfo;
  payments: PaymentRecord[];
}

const COL_OCCUR = 50;
const COL_PAID_DATE = 50;
const COL_COMPANY = 65;
const COL_PRODUCT = 125;
const COL_REASON = 105;
const COL_JUDGE = 35;
const COL_AMOUNT = 65;

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
    paddingBottom: 50,
  },

  body: {
    marginTop: 24,
    marginHorizontal: 50,
  },

  // 안내 박스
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

  // 요약줄
  summaryRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'baseline',
    paddingBottom: 8,
    borderBottom: `0.5pt solid ${COLORS.borderDark}`,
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

  // 표
  table: { marginTop: 4 },
  trHead: {
    flexDirection: 'row',
    backgroundColor: COLORS.primary,
    paddingVertical: 7,
    marginTop: 18,
  },
  th: {
    fontSize: 9,
    color: COLORS.textOnPrimary,
    fontWeight: FONT.weight.medium,
    textAlign: 'center',
  },
  tr: {
    flexDirection: 'row',
    paddingVertical: 8,
    borderBottom: `0.5pt solid ${COLORS.border}`,
    alignItems: 'flex-start',
  },
  td: {
    fontSize: 9,
    color: COLORS.text,
    textAlign: 'center',
    paddingHorizontal: 4,
  },
  tdLeft: {
    fontSize: 9,
    color: COLORS.text,
    textAlign: 'left',
    paddingHorizontal: 4,
  },
  tdRight: {
    fontSize: 9,
    color: COLORS.text,
    textAlign: 'right',
    paddingHorizontal: 4,
    fontWeight: FONT.weight.semibold,
  },
  tdJudgeOk: {
    fontSize: 9,
    color: COLORS.status.success,
    fontWeight: FONT.weight.semibold,
    textAlign: 'center',
  },
  tdJudgeNg: {
    fontSize: 9,
    color: COLORS.status.danger,
    fontWeight: FONT.weight.semibold,
    textAlign: 'center',
  },

  empty: {
    paddingVertical: 30,
    alignItems: 'center',
  },
  emptyText: {
    fontSize: 11,
    color: COLORS.textMuted,
  },
});

interface FlatPayment {
  occurDate?: string;
  paymentDate?: string;
  company?: string;
  insuranceName?: string;
  reason?: string;
  judgeResult?: string;
  paidAmount?: number;
}

export default function PaymentHistoryPage({ customer, payments }: Props) {
  const flat = flattenPayments(payments);
  const totalPaid = flat.reduce((acc, p) => acc + (p.paidAmount ?? 0), 0);

  return (
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo="청구 지급 내역" titleEn="Insurance Claim & Payment History" />
      <CustomerStrip customer={customer} />

      <View style={styles.body}>
        <View style={styles.notice}>
          <Text style={styles.noticeTitle}>※ 청구 지급 내역 안내</Text>
          <Text style={styles.noticeText}>
            본 청구 지급 내역은 보험개발원이 제공하는 실손형 보험의 지급 정보를 기준으로 합니다.
            정액형 보험(암 진단비 · 사망보험금 · 입원일당 등)의 지급 내역은 포함되지 않으므로,
            정확한 전체 청구 이력은 가입하신 보험사에 별도 문의가 필요합니다.
          </Text>
        </View>

        <View style={styles.summaryRow}>
          <Text style={styles.summaryTitle}>실손 청구 지급 내역</Text>
          <Text style={styles.summaryStat}>
            총 <Text style={styles.summaryStatAccent}>{flat.length}</Text>건 / 누적 지급{' '}
            <Text style={styles.summaryStatAccent}>{formatNumber(totalPaid)}</Text>원
          </Text>
        </View>

        {flat.length === 0 ? (
          <View style={styles.empty}>
            <Text style={styles.emptyText}>조회된 청구 지급 내역이 없습니다.</Text>
          </View>
        ) : (
          <View style={styles.table}>
            <View style={styles.trHead} fixed>
              <Text style={[styles.th, { width: COL_OCCUR }]}>사고일자</Text>
              <Text style={[styles.th, { width: COL_PAID_DATE }]}>지급일</Text>
              <Text style={[styles.th, { width: COL_COMPANY }]}>보험사</Text>
              <Text style={[styles.th, { width: COL_PRODUCT, textAlign: 'left', paddingLeft: 4 }]}>상품명</Text>
              <Text style={[styles.th, { width: COL_REASON, textAlign: 'left', paddingLeft: 4 }]}>청구 사유</Text>
              <Text style={[styles.th, { width: COL_JUDGE }]}>판정</Text>
              <Text style={[styles.th, { width: COL_AMOUNT, textAlign: 'right', paddingRight: 8 }]}>지급액</Text>
            </View>

            {flat.map((p, i) => (
              <View key={i} style={styles.tr} wrap={false}>
                <Text style={[styles.td, { width: COL_OCCUR }]}>{formatYmd(p.occurDate)}</Text>
                <Text style={[styles.td, { width: COL_PAID_DATE }]}>{formatYmd(p.paymentDate)}</Text>
                <Text style={[styles.tdLeft, { width: COL_COMPANY }]}>{p.company ?? '-'}</Text>
                <Text style={[styles.tdLeft, { width: COL_PRODUCT }]}>{p.insuranceName ?? '-'}</Text>
                <Text style={[styles.tdLeft, { width: COL_REASON }]}>{p.reason ?? '-'}</Text>
                <Text
                  style={[
                    p.judgeResult === '지급' ? styles.tdJudgeOk : styles.tdJudgeNg,
                    { width: COL_JUDGE },
                  ]}
                >
                  {p.judgeResult ?? '-'}
                </Text>
                <Text style={[styles.tdRight, { width: COL_AMOUNT, paddingRight: 8 }]}>
                  {p.paidAmount != null ? `${formatNumber(p.paidAmount)}원` : '-'}
                </Text>
              </View>
            ))}
          </View>
        )}
      </View>
    </Page>
  );
}

// ──────────── helpers ────────────

function flattenPayments(payments: PaymentRecord[]): FlatPayment[] {
  const flat: FlatPayment[] = [];
  for (const p of payments) {
    const occurDate = p.occurDateTime?.slice(0, 8);
    if (!p.details || p.details.length === 0) {
      flat.push({
        occurDate,
        company: p.company,
        insuranceName: p.insuranceName,
      });
      continue;
    }
    for (const d of p.details) {
      flat.push({
        occurDate,
        paymentDate: d.paymentDate,
        company: p.company,
        insuranceName: p.insuranceName,
        reason: d.reason,
        judgeResult: d.judgeResult,
        paidAmount: d.paidAmount,
      });
    }
  }
  // 최근 발생일 우선
  flat.sort((a, b) => (b.occurDate ?? '').localeCompare(a.occurDate ?? ''));
  return flat;
}

function formatYmd(ymd?: string): string {
  if (!ymd || ymd.length < 8) return '-';
  return `${ymd.slice(2, 4)}.${ymd.slice(4, 6)}.${ymd.slice(6, 8)}`;
}

function formatNumber(n: number): string {
  return n.toLocaleString('en-US');
}
