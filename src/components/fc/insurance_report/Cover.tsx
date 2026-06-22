import { Page, View, Text, Image, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT, SPACE } from './tokens';

export interface ReportMeta {
  customerName: string;
  gender?: string;          // "남" | "여"
  age?: string;             // "34.9세"
  insuredAgeDate?: string;  // "2026년 11월 07일"
  examDate?: string;        // 가장 최근 검진일 "2026년 03월 27일"
  analysisDate?: string;    // 오늘 "2026년 05월 04일"
  managerName?: string;
  branchName?: string;
}

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
  },

  // 좌측 액센트 띠
  accentBar: {
    position: 'absolute',
    left: 0, top: 0, bottom: 0,
    width: 60,
    backgroundColor: COLORS.primary,
  },
  accentDots: {
    position: 'absolute',
    left: 22, top: 60,
    flexDirection: 'column',
    gap: 6,
  },
  accentDot: {
    width: 16, height: 16, borderRadius: 8,
    backgroundColor: COLORS.primaryAccent,
    opacity: 0.9,
  },
  accentDotSmall: {
    width: 8, height: 8, borderRadius: 4,
    backgroundColor: COLORS.primaryLight,
    marginLeft: 4,
  },

  // 정보 박스 (우상단)
  infoBox: {
    position: 'absolute',
    top: 60, right: 50,
    width: 270,
    border: `1pt solid ${COLORS.borderDark}`,
    borderRadius: 2,
    backgroundColor: COLORS.bgPrimary,
  },
  infoRow: {
    flexDirection: 'row',
    paddingVertical: 9,
    paddingHorizontal: 16,
    borderBottom: `0.5pt solid ${COLORS.border}`,
  },
  infoRowLast: { borderBottom: '0' },
  infoLabel: {
    width: 76,
    fontSize: FONT.size.small,
    color: COLORS.textSecondary,
    fontWeight: FONT.weight.regular,
    letterSpacing: 0.5,
  },
  infoValue: {
    flex: 1,
    fontSize: FONT.size.small,
    color: COLORS.text,
    fontWeight: FONT.weight.semibold,
  },

  // 상령일 부연 설명 (정보박스 아래)
  insuredNote: {
    position: 'absolute',
    top: 348, right: 50,
    width: 270,
    paddingTop: 10,
    fontSize: FONT.size.caption,
    color: COLORS.textMuted,
    lineHeight: 1.6,
    textAlign: 'right',
  },
  insuredNoteHeader: {
    color: COLORS.text,
    fontWeight: FONT.weight.semibold,
    marginBottom: 2,
  },

  // SBT 로고 (좌상단)
  logoWrap: {
    position: 'absolute',
    left: 90, top: 60,
    width: 180,
    height: 45,
  },
  logoImage: {
    width: '100%', height: '100%', objectFit: 'contain',
  },

  // 메인 타이틀 영역 (중앙 좌측)
  titleBlock: {
    position: 'absolute',
    left: 90, top: 380,
  },
  titleSub: {
    fontSize: 28,
    fontWeight: FONT.weight.semibold,
    color: COLORS.primary,
    letterSpacing: -0.5,
    lineHeight: 1.2,
    marginBottom: 6,
  },
  titleMain: {
    fontSize: 44,
    fontWeight: FONT.weight.extrabold,
    color: COLORS.text,
    letterSpacing: -1.5,
    lineHeight: 1.1,
  },
  titleMainAccent: {
    color: COLORS.primary,
  },
  catchphrase: {
    marginTop: 18,
    fontSize: FONT.size.bodyLg,
    color: COLORS.textSecondary,
    fontWeight: FONT.weight.regular,
    letterSpacing: 0.5,
  },

  // 캐치 문구 (하단 메인)
  pitch: {
    position: 'absolute',
    left: 90, bottom: 180,
    right: 50,
    fontSize: 16,
    color: COLORS.text,
    fontWeight: FONT.weight.semibold,
    lineHeight: 1.7,
  },

  // 면책 (하단)
  disclaimer: {
    position: 'absolute',
    left: 90, right: 50,
    bottom: 50,
    paddingLeft: 14,
    borderLeft: `2pt solid ${COLORS.primary}`,
    fontSize: FONT.size.caption,
    color: COLORS.textMuted,
    lineHeight: 1.7,
  },

  // 푸터 — 발행 기관
  footer: {
    position: 'absolute',
    left: 90, bottom: 22,
    fontSize: FONT.size.caption,
    color: COLORS.textMuted,
  },
});

export default function Cover({ meta, isAdvanced = false }: { meta: ReportMeta; isAdvanced?: boolean }) {
  return (
    <Page size="A4" style={styles.page}>
      {/* 좌측 액센트 띠 */}
      <View style={styles.accentBar} />
      <View style={styles.accentDots}>
        <View style={styles.accentDot} />
        <View style={styles.accentDot} />
        <View style={styles.accentDotSmall} />
      </View>

      {/* 우상단 정보 박스 */}
      <View style={styles.infoBox}>
        <InfoRow label="성     명" value={meta.customerName || '-'} />
        <InfoRow label="성별/나이" value={`${meta.gender ?? '-'} / ${meta.age ?? '-'}`} />
        <InfoRow label="상  령  일" value={meta.insuredAgeDate ?? '-'} />
        <InfoRow label="검  진  일" value={meta.examDate ?? '-'} />
        <InfoRow label="분  석  일" value={meta.analysisDate ?? '-'} />
        <InfoRow label="담  당  자" value={meta.managerName ?? '-'} />
        <InfoRow label="지  점  명" value={meta.branchName ?? '-'} last />
      </View>

      {/* 상령일 부연 */}
      <View style={styles.insuredNote}>
        <Text style={styles.insuredNoteHeader}>* 상령일이란?</Text>
        <Text>
          보험료 책정 등을 위해 보험사에서 적용하는 나이를 말하며,{'\n'}
          상령일이 지나면 보장성 보험료가 상승할 수 있습니다.
        </Text>
      </View>

      {/* SBT 로고 */}
      <View style={styles.logoWrap}>
        <Image src="/insurance_report/logo_sbt.png" style={styles.logoImage} />
      </View>

      {/* 메인 타이틀 */}
      <View style={styles.titleBlock}>
        <Text style={styles.titleSub}>AI · 빅데이터 기반</Text>
        <Text style={[styles.titleMain, isAdvanced ? { fontSize: 32 } : null]}>
          {isAdvanced ? (
            <>복합융질 <Text style={styles.titleMainAccent}>퍼스널 멘토링 보고서</Text></>
          ) : (
            <>복합융질 <Text style={styles.titleMainAccent}>보장분석 보고서</Text></>
          )}
        </Text>
        <Text style={styles.catchphrase}>
          데이터로 예측하는 당신의 내일을 위한 오늘의 선택
        </Text>
      </View>

      {/* 핵심 메시지 */}
      <Text style={styles.pitch}>
        생체나이 · 건강지표 기반 질병 / 암 발생 위험도 및{'\n'}
        의료비 예측에 따른 최적의 보장을 제안합니다.
      </Text>

      {/* 면책 */}
      <Text style={styles.disclaimer}>
        본 분석은 의학적으로 검증된 지표로 질병과 암 발생 위험도 및 지출 의료비를 예측합니다.{'\n'}
        실제 위험도는 각 개인의 유전적 요인 · 생활습관 · 환경적 요인 등에 의해 달라질 수 있습니다.{'\n'}
        본 검사의 결과는 보험의 가입심사에 적용되지 않으며 의학적 진단을 대신할 수 없습니다.
      </Text>

      <Text style={styles.footer}>
        AI · 빅데이터 기반 복합융질 {isAdvanced ? '퍼스널 멘토링 보고서' : '보장분석 보고서'}
      </Text>
    </Page>
  );
}

function InfoRow({ label, value, last }: { label: string; value: string; last?: boolean }) {
  return (
    <View style={[styles.infoRow, last ? styles.infoRowLast : {}]}>
      <Text style={styles.infoLabel}>{label}</Text>
      <Text style={styles.infoValue}>{value}</Text>
    </View>
  );
}
