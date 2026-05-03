import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';

/**
 * INDEX1 마지막 페이지 (PDF p12) — "보험 현황 분석" 정적 안내문 6개.
 */

const NOTES = [
  '본 보장분석 리포트는 개인(신용)정보 처리에 대한 고객님의 동의를 근거로 한국신용정보원으로부터 제공받은 정보로 작성되었습니다.',
  '본 보장분석 리포트는 한국 신용정보원의 계약정보관리 정책에 따라 (손보) 2002년 12월 이후, (생보) 2000년 4월 이후, (공제/채신) 2009년 10월 이후 계약 건만 조회됩니다. 또한 단독실손보험의 경우 상기 기간 이후에 가입되었다 하더라도 납입주기, 납입 기간, 보험료 등의 정보가 제공되지 않습니다.',
  '본 보장분석 리포트는 고객님의 정보 동의하에 확인된 정보를 바탕으로 작성된 것으로 보험금 지급 근거의 자료가 될 수 없으며 정확한 내용은 반드시 가입한 회사의 약관 및 보험 증권을 확인하시기 바랍니다.',
  '상품에 따라 가입 1년 이내의 경우 50%가 감액되어 보장되거나, 동일 사고에 대해 중복 지급되지 않을 수 있습니다. 보험금에 관한 세부사항은 해당 상품의 약관을 참조하시기 바랍니다.',
  '본 보장분석 리포트 내용 중 납입 보험료의 경우 초회 보험료를 납입 만기까지 계속 납입하는 것을 기준으로 산출된 것으로 중도에 계약이 변경되거나 특약의 납입 기간이 상이할 경우 실제 보험료와의 차이가 발생할 수 있습니다.',
  '본 보장분석 리포트에서 제공되는 종합보장 점수는 총 38개 기준의 담보의 최적 보장 대비 기 가입 현황을 분석한 제안의 참고용 자료이며, 보험가입 적정성의 절대적인 지표가 될 수 없습니다.',
];

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
    paddingTop: 60,
    paddingHorizontal: 60,
    paddingBottom: 50,
  },
  title: {
    fontSize: 14,
    fontWeight: FONT.weight.semibold,
    color: COLORS.textSecondary,
    marginBottom: 22,
  },
  noteRow: {
    flexDirection: 'row',
    marginBottom: 14,
  },
  noteNumber: {
    width: 22,
    fontSize: 10,
    color: COLORS.textSecondary,
    fontWeight: FONT.weight.semibold,
  },
  noteText: {
    flex: 1,
    fontSize: 10,
    color: COLORS.textSecondary,
    lineHeight: 1.7,
  },
});

export default function HoldingsAppendix() {
  return (
    <Page size="A4" style={styles.page}>
      <Text style={styles.title}>보험 현황 분석</Text>
      {NOTES.map((note, i) => (
        <View key={i} style={styles.noteRow}>
          <Text style={styles.noteNumber}>{i + 1}.</Text>
          <Text style={styles.noteText}>{note}</Text>
        </View>
      ))}
    </Page>
  );
}
