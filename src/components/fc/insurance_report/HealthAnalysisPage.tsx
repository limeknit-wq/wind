import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader, CustomerStrip } from './PageChrome';
import {
  SCREENING_RULES,
  priorityFromGrade,
  gradeKo,
  type ScreeningRule,
} from './screening-data';
import { summarizeHistory } from './family-history';
import type {
  CustomerInfo,
  InsuranceReport,
  CancerRiskItem,
  DiseaseRiskItem,
  RiskGrade5,
  RiskGrade8,
} from '../../../types/insurance_report';

/**
 * 건강분석 — 정밀 검진 추천 페이지.
 * 위험도 grade(8단계 질병 / 5단계 암)를 기반으로 권장도 자동 결정.
 */

interface Props {
  customer: CustomerInfo;
  report: InsuranceReport;
}

const COL_CATEGORY = 60;
const COL_TARGET = 90;
const COL_TEST = 130;
const COL_CYCLE = 75;
const COL_RISK = 55;
const COL_PRIORITY = 85;

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
    paddingTop: 50,
    paddingBottom: 50,
  },

  body: { marginTop: 22, marginHorizontal: 50 },

  // 안내 박스
  notice: {
    backgroundColor: COLORS.primarySubtle,
    borderLeft: `2pt solid ${COLORS.primary}`,
    paddingVertical: 10,
    paddingHorizontal: 14,
    marginBottom: 14,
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

  // 본인 이력 / 가족력 요약 박스
  historyBox: {
    border: `0.5pt solid ${COLORS.borderDark}`,
    borderRadius: 4,
    paddingVertical: 12,
    paddingHorizontal: 14,
    marginBottom: 16,
  },
  historyTitleRow: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: 8,
  },
  historyTitleBar: {
    width: 3,
    height: 12,
    backgroundColor: COLORS.primary,
    marginRight: 8,
  },
  historyTitle: {
    fontSize: 11,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
  },
  historyRow: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    marginBottom: 5,
  },
  historyLabel: {
    width: 78,
    fontSize: 9.5,
    color: COLORS.textSecondary,
    fontWeight: FONT.weight.semibold,
  },
  historyValue: {
    flex: 1,
    fontSize: 9.5,
    color: COLORS.text,
    lineHeight: 1.5,
  },
  historyValueMuted: {
    flex: 1,
    fontSize: 9.5,
    color: COLORS.textMuted,
  },
  historyTag: {
    fontSize: 9.5,
    color: COLORS.status.danger,
    fontWeight: FONT.weight.semibold,
  },
  historyComment: {
    marginTop: 6,
    fontSize: 8.5,
    color: COLORS.textMuted,
    lineHeight: 1.5,
  },

  // 섹션 타이틀
  sectionLabel: {
    flexDirection: 'row',
    alignItems: 'center',
    marginTop: 14,
    marginBottom: 6,
  },
  sectionLabelBar: { width: 3, height: 14, backgroundColor: COLORS.primary, marginRight: 8 },
  sectionLabelText: { fontSize: 13, fontWeight: FONT.weight.bold, color: COLORS.text },

  // 표
  table: { border: `0.5pt solid ${COLORS.borderDark}` },
  trHead: {
    flexDirection: 'row',
    backgroundColor: COLORS.primary,
    paddingVertical: 6,
  },
  th: {
    fontSize: 9,
    color: COLORS.textOnPrimary,
    fontWeight: FONT.weight.medium,
    textAlign: 'center',
  },
  tr: {
    flexDirection: 'row',
    borderTop: `0.3pt solid ${COLORS.border}`,
    paddingVertical: 6,
    alignItems: 'center',
  },
  tdCategory: {
    width: COL_CATEGORY,
    fontSize: 9,
    color: COLORS.text,
    fontWeight: FONT.weight.semibold,
    paddingLeft: 8,
  },
  tdTarget: {
    width: COL_TARGET,
    fontSize: 9,
    color: COLORS.text,
    paddingLeft: 6,
  },
  tdTest: {
    width: COL_TEST,
    fontSize: 9,
    color: COLORS.text,
    paddingLeft: 6,
  },
  tdNote: {
    fontSize: 7.5,
    color: COLORS.textMuted,
    marginTop: 2,
  },
  tdCycle: {
    width: COL_CYCLE,
    fontSize: 9,
    color: COLORS.text,
    textAlign: 'center',
  },
  tdRisk: {
    width: COL_RISK,
    fontSize: 9,
    fontWeight: FONT.weight.semibold,
    textAlign: 'center',
  },
  tdPriority: {
    width: COL_PRIORITY,
    fontSize: 9,
    fontWeight: FONT.weight.semibold,
    textAlign: 'center',
  },

  footnote: {
    marginTop: 10,
    fontSize: 8,
    color: COLORS.textMuted,
    lineHeight: 1.6,
  },
});

export default function HealthAnalysisPage({ customer, report }: Props) {
  const cancerRows = SCREENING_RULES.filter((r) => r.category === '암');
  const cardiovasRows = SCREENING_RULES.filter((r) => r.category === '심뇌혈관');
  const dementiaRows = SCREENING_RULES.filter((r) => r.category === '치매');
  const { ownDiseases, familyHistory } = summarizeHistory(report.health);
  const hasAnyHistory = ownDiseases.length > 0 || familyHistory.length > 0;

  return (
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo="건강분석" titleEn="Health Analysis" fixed={false} paddingTop={0} />
      <CustomerStrip customer={customer} />

      <View style={styles.body}>
        <View style={styles.notice}>
          <Text style={styles.noticeTitle}>※ 정밀 검진 추천 안내</Text>
          <Text style={styles.noticeText}>{buildNoticeBody(customer)}</Text>
        </View>

        <View style={styles.historyBox}>
          <View style={styles.historyTitleRow}>
            <View style={styles.historyTitleBar} />
            <Text style={styles.historyTitle}>본인 진단 이력 · 가족력</Text>
          </View>
          <View style={styles.historyRow}>
            <Text style={styles.historyLabel}>본인 진단·치료</Text>
            {ownDiseases.length > 0 ? (
              <Text style={styles.historyValue}>
                <Text style={styles.historyTag}>{ownDiseases.join(', ')}</Text>
              </Text>
            ) : (
              <Text style={styles.historyValueMuted}>해당 사항 없음</Text>
            )}
          </View>
          <View style={styles.historyRow}>
            <Text style={styles.historyLabel}>가  족  력</Text>
            {familyHistory.length > 0 ? (
              <Text style={styles.historyValue}>
                <Text style={styles.historyTag}>{familyHistory.join(', ')}</Text>
              </Text>
            ) : (
              <Text style={styles.historyValueMuted}>해당 사항 없음</Text>
            )}
          </View>
          {hasAnyHistory && (
            <Text style={styles.historyComment}>
              ※ 위 항목은 본인 위험도 산출에 반영되며, 관련 정밀 검진의 권장도를 한 단계 상향 고려합니다.
            </Text>
          )}
        </View>

        {/* 암 검진 표 */}
        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>암 정밀 검진 추천</Text>
        </View>
        <ScreeningTable rows={cancerRows} report={report} />

        {/* 심뇌혈관 검진 표 */}
        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>심뇌혈관 정밀 검진 추천</Text>
        </View>
        <ScreeningTable rows={cardiovasRows} report={report} />

        {/* 치매 검진 */}
        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>치매·인지 검진 추천</Text>
        </View>
        <ScreeningTable rows={dementiaRows} report={report} />

        <Text style={styles.footnote}>
          · 권장도는 위험도 등급에 따라 자동 결정 (양호~관심: 일반 검진 / 주의·경계: 권장 / 경고~고위험: 강력 권장).{'\n'}
          · 권장 시작 나이에 도달하지 않았어도 위험도가 경고 이상이면 '강력 권장'으로 표시됩니다.{'\n'}
          · 성별·흡연 조건이 맞지 않으면 '조건 미해당'으로 표시됩니다.
        </Text>
      </View>
    </Page>
  );
}

function ScreeningTable({ rows, report }: { rows: ScreeningRule[]; report: InsuranceReport }) {
  return (
    <View style={styles.table}>
      <View style={styles.trHead}>
        <Text style={[styles.th, { width: COL_CATEGORY, textAlign: 'left', paddingLeft: 8 }]}>분류</Text>
        <Text style={[styles.th, { width: COL_TARGET, textAlign: 'left', paddingLeft: 6 }]}>대상</Text>
        <Text style={[styles.th, { width: COL_TEST, textAlign: 'left', paddingLeft: 6 }]}>권장 검사</Text>
        <Text style={[styles.th, { width: COL_CYCLE }]}>주기</Text>
        <Text style={[styles.th, { width: COL_RISK }]}>위험도</Text>
        <Text style={[styles.th, { width: COL_PRIORITY }]}>권장도</Text>
      </View>
      {rows.map((rule) => (
        <ScreeningRow key={`${rule.category}-${rule.target}`} rule={rule} report={report} />
      ))}
    </View>
  );
}

function ScreeningRow({ rule, report }: { rule: ScreeningRule; report: InsuranceReport }) {
  const grade = resolveGrade(rule, report);
  const { customer, health } = report;

  const genderMismatch = !!(rule.gender && customer.gender && rule.gender !== customer.gender);
  const ageBelow = !!(rule.minAge != null && customer.age != null && customer.age < rule.minAge);
  const isSmoker = health.questions?.smoking?.some((s) => s.tense === '현재') ?? false;
  const smokerMismatch = !!(rule.smokerOnly && !isSmoker);

  // 위험도: 성별 매칭만 체크. 성별 미일치 시 의미 없으므로 숨김.
  const showRisk = !genderMismatch;

  // 권장도 결정 로직
  let priority: string;
  if (genderMismatch || smokerMismatch) {
    priority = '조건 미해당';
  } else if (ageBelow) {
    // 나이 미달이지만 위험도가 경고 이상이면 강력 권장으로 override
    if (isHighRiskGrade(grade)) {
      priority = '강력 권장';
    } else {
      priority = `만 ${rule.minAge}세부터`;
    }
  } else {
    priority = priorityFromGrade(grade);
  }

  const riskColor = colorForGrade(grade);
  const priorityColor = colorForPriority(priority);

  return (
    <View style={styles.tr}>
      <Text style={styles.tdCategory}>{rule.category}</Text>
      <Text style={styles.tdTarget}>{rule.target}</Text>
      <View style={{ width: COL_TEST, paddingLeft: 6 }}>
        <Text style={[styles.tdTest, { width: 'auto', paddingLeft: 0 }]}>{rule.test}</Text>
        {rule.note && <Text style={styles.tdNote}>{rule.note}</Text>}
      </View>
      <Text style={styles.tdCycle}>{rule.cycle}</Text>
      <Text style={[styles.tdRisk, { color: riskColor }]}>
        {showRisk ? gradeKo(grade) : '-'}
      </Text>
      <Text style={[styles.tdPriority, { color: priorityColor }]}>{priority}</Text>
    </View>
  );
}

// ──────────── helpers ────────────

function buildNoticeBody(customer: { name: string; age?: number; gender?: '남' | '여' }): string {
  const age = customer.age;
  if (age == null) {
    return '본 추천은 국가암검진사업·대한심장학회 등 한국 표준 가이드라인을 기반으로 합니다. 정확한 검진 일정·방법은 의료진과 상담 후 결정해 주세요.';
  }
  if (age < 20) {
    return '정밀 검진은 일반적으로 만 20세 이상부터 의미가 있으며, 만 19세 미만은 청소년 학교건강검사 또는 보건소 일반 검진을 활용하세요.';
  }
  if (age < 30) {
    const cervix = customer.gender === '여' ? '여성의 경우 자궁경부암 검진(2년 1회)이 추가됩니다. ' : '';
    return `현재 연령대는 국가 일반 건강검진(2년 1회) 대상입니다. ${cervix}그 외 정밀 검진은 가족력·이상 소견이 있을 때 의료진 상담 후 결정하세요.`;
  }
  if (age < 40) {
    return '대부분 정밀 검진은 만 40세 이후부터 권장됩니다. 단, 가족력이나 검진 이상 소견이 있다면 권장 시작 나이 이전에도 의료진 상담을 권장합니다.';
  }
  return `본 추천은 국가암검진사업·대한심장학회 등 한국 표준 가이드라인을 기반으로 하며, ${customer.name}님의 위험도 등급에 따라 권장도가 자동 산출됩니다. 정확한 검진 일정·방법은 의료진과 상담 후 결정해 주세요.`;
}

function isHighRiskGrade(grade: RiskGrade5 | RiskGrade8 | undefined): boolean {
  return grade === 'warning' || grade === 'danger' || grade === 'critical';
}

function resolveGrade(
  rule: ScreeningRule,
  report: InsuranceReport,
): RiskGrade5 | RiskGrade8 | undefined {
  if (!rule.riskKey || !rule.riskFrom) return undefined;
  if (rule.riskFrom === 'cancer') {
    const item = (report.estimates.cancerRisks as Record<string, CancerRiskItem | undefined> | undefined)?.[
      rule.riskKey
    ];
    return item?.grade;
  } else {
    const item = (report.estimates.diseaseRisks as Record<string, DiseaseRiskItem | undefined> | undefined)?.[
      rule.riskKey
    ];
    return item?.grade;
  }
}

function colorForGrade(grade: RiskGrade5 | RiskGrade8 | undefined): string {
  if (!grade) return COLORS.textMuted;
  switch (grade) {
    case 'safe':
    case 'normal':
      return COLORS.risk.safe;
    case 'interest':
      return COLORS.risk.interest;
    case 'caution':
      return COLORS.risk.caution;
    case 'watch':
      return COLORS.risk.watch;
    case 'warning':
      return COLORS.risk.warning;
    case 'danger':
      return COLORS.risk.danger;
    case 'critical':
      return COLORS.risk.critical;
    default:
      return COLORS.text;
  }
}

function colorForPriority(p: string): string {
  if (p === '강력 권장') return COLORS.status.danger;
  if (p === '권장') return COLORS.status.warning;
  if (p === '일반 검진') return COLORS.status.success;
  // '조건 미해당' / '만 OO세부터' 등은 회색
  return COLORS.textMuted;
}
