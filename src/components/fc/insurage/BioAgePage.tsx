import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader } from './PageChrome';
import { BioAgeDonut } from './visual/RiskGauges';
import { HeartIcon, KidneyIcon, LiverIcon, PancreasIcon, WaistIcon, PillIcon } from './visual/OrganIcons';
import type { AgeGrade, InsurageReport, NhisHealthAge, OrganAgeItem } from '../../../types/insurage';

/**
 * INDEX2 — 생체나이 분석 본문 (PDF p14).
 *  - 좌: 생체나이 큰 도넛
 *  - 우: 5장기 카드 (심/신/간/췌/체형)
 *  - 하단 메시지 박스
 *  - 투약분석 4카드
 */

interface Props {
  report: InsurageReport;
}

const GRADE_COLOR: Record<AgeGrade, string> = {
  good: COLORS.primary,
  normal: COLORS.risk.normal,
  bad: COLORS.risk.warning,
  veryBad: COLORS.risk.danger,
};

const GRADE_LABEL: Record<AgeGrade, string> = {
  good: '좋음', normal: '보통', bad: '나쁨', veryBad: '매우나쁨',
};

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
  },
  body: {
    marginTop: 24,
    marginHorizontal: 50,
  },
  sectionLabel: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: 14,
  },
  sectionLabelBar: {
    width: 3, height: 14, backgroundColor: COLORS.primary, marginRight: 8,
  },
  sectionLabelText: {
    fontSize: 13, fontWeight: FONT.weight.bold, color: COLORS.text,
  },
  sectionDivider: {
    height: 0.5,
    backgroundColor: COLORS.borderDark,
    marginBottom: 14,
    marginTop: -8,
  },

  // 측정결과: 좌(도넛) + 우(장기 카드들)
  resultRow: {
    flexDirection: 'row',
    gap: 20,
    marginBottom: 16,
  },
  donutCol: {
    width: 280,
    alignItems: 'center',
    justifyContent: 'center',
  },
  organCol: {
    flex: 1,
    flexDirection: 'column',
    gap: 6,
  },

  // 5장기 카드
  organCard: {
    flexDirection: 'row',
    alignItems: 'center',
    border: `0.7pt solid ${COLORS.borderDark}`,
    borderRadius: 6,
    paddingVertical: 6,
    paddingHorizontal: 10,
    height: 38,
  },
  organIconWrap: {
    width: 40,
    alignItems: 'center',
  },
  organInfo: {
    flex: 1,
    marginLeft: 6,
  },
  organLabel: {
    fontSize: 9,
    color: COLORS.textSecondary,
  },
  organAge: {
    fontSize: 13,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
    marginTop: 1,
  },
  organAgeUnit: {
    fontSize: 9,
    fontWeight: FONT.weight.regular,
    color: COLORS.textSecondary,
  },
  gradeBadge: {
    paddingHorizontal: 8,
    paddingVertical: 3,
    borderRadius: 4,
    marginLeft: 6,
  },
  gradeBadgeText: {
    fontSize: 9,
    fontWeight: FONT.weight.bold,
    color: COLORS.textOnPrimary,
  },
  pillWrap: {
    marginLeft: 6,
  },

  // 메시지 박스
  messageBox: {
    backgroundColor: COLORS.bgSecondary,
    borderRadius: 6,
    paddingVertical: 12,
    paddingHorizontal: 14,
    marginBottom: 16,
  },
  messageText: {
    fontSize: 10,
    color: COLORS.textSecondary,
    lineHeight: 1.7,
  },
  messageStrong: {
    fontWeight: FONT.weight.semibold,
    color: COLORS.text,
  },

  // 투약분석 4카드 (2 × 2)
  medRow: {
    flexDirection: 'row',
    gap: 8,
    marginBottom: 8,
  },
  medCard: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    border: `0.7pt solid ${COLORS.border}`,
    borderRadius: 6,
    paddingVertical: 12,
    paddingHorizontal: 14,
    backgroundColor: COLORS.bgPrimary,
  },
  medIcon: {
    width: 30,
    alignItems: 'center',
    marginRight: 10,
  },
  medText: {
    fontSize: 10,
    color: COLORS.textSecondary,
  },
});

function GradeBadge({ grade }: { grade: AgeGrade }) {
  return (
    <View style={[styles.gradeBadge, { backgroundColor: GRADE_COLOR[grade] }]}>
      <Text style={styles.gradeBadgeText}>{GRADE_LABEL[grade]}</Text>
    </View>
  );
}

function OrganCard({ icon, label, item }: { icon: React.ReactNode; label: string; item?: OrganAgeItem }) {
  if (!item) return null;
  return (
    <View style={styles.organCard}>
      <View style={styles.organIconWrap}>{icon}</View>
      <View style={styles.organInfo}>
        <Text style={styles.organLabel}>{label}</Text>
        <Text style={styles.organAge}>
          {item.age}<Text style={styles.organAgeUnit}> 세</Text>
        </Text>
      </View>
      <GradeBadge grade={item.grade} />
      {item.medicated && (
        <View style={styles.pillWrap}>
          <PillIcon size={16} on />
        </View>
      )}
    </View>
  );
}

function MedicationCard({ icon, label, on }: { icon: React.ReactNode; label: string; on: boolean }) {
  return (
    <View style={[styles.medCard, !on ? { backgroundColor: COLORS.bgSecondary } : {}]}>
      <View style={styles.medIcon}>{icon}</View>
      <Text style={styles.medText}>
        {on ? `복용중인 ${label}이 있습니다.` : `복용중인 ${label}이 없습니다.`}
      </Text>
    </View>
  );
}

export default function BioAgePage({ report }: Props) {
  const e = report.estimates;
  const c = report.customer;
  const ba = e.bioAge;
  const o = e.organAges;

  if (!ba || !o) return null;

  // 메시지 결정
  const baLess = ba.difference < -0.5;
  const baMore = ba.difference > 0.5;
  const message = baLess
    ? `${c.name}님의 생체나이는 주민등록나이에 비해 적습니다.\n생체나이가 적다는 것은 주민등록나이가 같은 사람들에 비해 전반적인 건강 상태가 좋고 노화가 느리게 진행되고 있다는 의미입니다.`
    : baMore
      ? `${c.name}님의 생체나이는 주민등록나이에 비해 많습니다.\n생체나이가 많다는 것은 주민등록나이가 같은 사람들에 비해 전반적인 건강 상태나 노화가 빠르게 진행되고 있다는 의미입니다.`
      : `${c.name}님의 생체나이는 주민등록나이와 비슷합니다.\n동년배의 평균과 비슷한 건강·노화 상태입니다.`;

  const nhis = e.nhisHealthAge;

  // 투약 (질환력 약물치료 여부에서 도출)
  const diseases = report.health.questions?.diseases ?? [];
  const medBP = diseases.some((d) => (d.disease === '고혈압' || d.disease.includes('심장')) && d.medicated);
  const medLipid = diseases.some((d) => d.disease === '이상지질혈증' && d.medicated);
  const medDM = diseases.some((d) => d.disease === '당뇨병' && d.medicated);
  const medLiver = diseases.some((d) => (d.disease.includes('간') || d.disease.includes('B형') || d.disease.includes('C형')) && d.medicated);

  return (
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo="생체나이 분석" titleEn="Biological Age Analysis" />

      <View style={styles.body}>
        {/* 측정결과 */}
        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>측정결과</Text>
        </View>
        <View style={styles.sectionDivider} />

        <View style={styles.resultRow}>
          <View style={styles.donutCol}>
            <BioAgeDonut
              biologicalAge={ba.biologicalAge}
              chronologicalAge={ba.chronologicalAge}
              difference={ba.difference}
              size={260}
            />
          </View>
          <View style={styles.organCol}>
            <OrganCard icon={<HeartIcon size={28} />} label="심장나이" item={o.heart} />
            <OrganCard icon={<KidneyIcon size={28} />} label="신장나이" item={o.kidney} />
            <OrganCard icon={<LiverIcon size={28} />} label="간나이" item={o.liver} />
            <OrganCard icon={<PancreasIcon size={28} />} label="췌장나이" item={o.pancreas} />
            <OrganCard icon={<WaistIcon size={28} />} label="비만체형나이" item={o.body} />
          </View>
        </View>

        {/* 메시지 박스 */}
        <View style={styles.messageBox}>
          <Text style={styles.messageText}>{message}</Text>
        </View>

        {/* 투약분석 */}
        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>투약분석</Text>
        </View>
        <View style={styles.sectionDivider} />

        <View style={styles.medRow}>
          <MedicationCard icon={<HeartIcon size={26} />} label="혈압약, 심장약" on={medBP} />
          <MedicationCard icon={<PancreasIcon size={26} />} label="고지혈증약" on={medLipid} />
        </View>
        <View style={styles.medRow}>
          <MedicationCard icon={<PancreasIcon size={26} />} label="당뇨병용제" on={medDM} />
          <MedicationCard icon={<LiverIcon size={26} />} label="간장약" on={medLiver} />
        </View>

        {/* NHIS 공식 건강나이 박스 — 보고서에서 제외 (데이터·매퍼·NhisBox 컴포넌트는 유지, 향후 재사용 가능) */}
        {/* {nhis && <NhisBox nhis={nhis} />} */}
        {void nhis}

        <View style={{ height: 40 }} />
      </View>
    <View style={{ flexGrow: 1 }} />
    </Page>
  );
}

// ────── NHIS 공식 건강나이 박스 (옵션) ──────

const nhisStyles = StyleSheet.create({
  wrap: {
    marginTop: 16,
    border: `0.7pt solid ${COLORS.borderDark}`,
    borderRadius: 6,
    padding: 12,
    backgroundColor: COLORS.bgSecondary,
  },
  header: {
    flexDirection: 'row',
    alignItems: 'baseline',
    justifyContent: 'space-between',
    marginBottom: 8,
  },
  title: {
    fontSize: 11,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
  },
  source: {
    fontSize: 8,
    color: COLORS.textMuted,
  },
  topRow: {
    flexDirection: 'row',
    alignItems: 'baseline',
    gap: 16,
    marginBottom: 6,
  },
  ageBig: {
    fontSize: 18,
    fontWeight: FONT.weight.extrabold,
    color: COLORS.primary,
  },
  ageUnit: { fontSize: 10, fontWeight: FONT.weight.semibold, color: COLORS.textSecondary },
  caption: { fontSize: 9, color: COLORS.textSecondary },
  diff: {
    fontSize: 10,
    fontWeight: FONT.weight.bold,
  },
  note: {
    fontSize: 9,
    color: COLORS.textSecondary,
    marginBottom: 6,
    lineHeight: 1.5,
  },
  table: { marginTop: 4 },
  tr: {
    flexDirection: 'row',
    paddingVertical: 3,
    borderTop: `0.3pt solid ${COLORS.border}`,
  },
  th: {
    flexDirection: 'row',
    paddingVertical: 4,
    backgroundColor: COLORS.primary,
    paddingHorizontal: 6,
  },
  thCell: { fontSize: 8.5, fontWeight: FONT.weight.medium, color: COLORS.textOnPrimary },
  td: { fontSize: 8.5, color: COLORS.text, paddingHorizontal: 6 },
  tdMuted: { fontSize: 8.5, color: COLORS.textMuted, paddingHorizontal: 6 },
});

function NhisBox({ nhis }: { nhis: NhisHealthAge }) {
  const positiveDiff = nhis.difference >= 0;
  const diffColor = positiveDiff ? COLORS.risk.danger : COLORS.primary;
  return (
    <View style={nhisStyles.wrap}>
      <View style={nhisStyles.header}>
        <Text style={nhisStyles.title}>NHIS 공식 건강나이 (참고)</Text>
        <Text style={nhisStyles.source}>출처: 국민건강보험공단 건강iN</Text>
      </View>

      <View style={nhisStyles.topRow}>
        <View>
          <Text style={nhisStyles.caption}>건강나이</Text>
          <Text style={nhisStyles.ageBig}>{nhis.age}<Text style={nhisStyles.ageUnit}> 세</Text></Text>
        </View>
        <View>
          <Text style={nhisStyles.caption}>실제나이</Text>
          <Text style={[nhisStyles.ageBig, { color: COLORS.text }]}>
            {nhis.chronologicalAge}<Text style={nhisStyles.ageUnit}> 세</Text>
          </Text>
        </View>
        <Text style={[nhisStyles.diff, { color: diffColor }]}>
          {positiveDiff ? '+' : ''}{nhis.difference}세
        </Text>
      </View>

      {nhis.note && <Text style={nhisStyles.note}>{nhis.note}</Text>}
      {nhis.changeAfter && (
        <Text style={[nhisStyles.note, { color: COLORS.primary, fontWeight: FONT.weight.semibold }]}>
          ※ {nhis.changeAfter}
        </Text>
      )}

      {nhis.riskFactors.length > 0 && (
        <View style={nhisStyles.table}>
          <View style={nhisStyles.th}>
            <Text style={[nhisStyles.thCell, { width: 90 }]}>위험요인</Text>
            <Text style={[nhisStyles.thCell, { width: 50 }]}>현재</Text>
            <Text style={[nhisStyles.thCell, { flex: 1 }]}>권장 행동 / 권장값</Text>
          </View>
          {nhis.riskFactors.map((r, i) => (
            <View key={i} style={nhisStyles.tr}>
              <Text style={[nhisStyles.td, { width: 90, fontWeight: FONT.weight.semibold }]}>{r.factor}</Text>
              <Text style={[nhisStyles.td, { width: 50 }]}>{r.state}</Text>
              <Text style={[nhisStyles.tdMuted, { flex: 1 }]}>
                {r.type}{r.recommendValue ? ` — ${r.recommendValue}` : ''}
              </Text>
            </View>
          ))}
        </View>
      )}
    </View>
  );
}
