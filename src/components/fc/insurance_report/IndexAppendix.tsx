import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader } from './PageChrome';

/**
 * INDEX6 부록 — 통계지수, 항암제 비용, 최첨단 치료, 실손 변천사.
 * PDF p44~p47 참고. 정적 콘텐츠.
 */

const styles = StyleSheet.create({
  page: { backgroundColor: COLORS.bgPrimary, fontFamily: FONT.family, color: COLORS.text },
  body: { marginTop: 32, marginHorizontal: 50 },
  sectionLabel: { flexDirection: 'row', alignItems: 'center', marginBottom: 14, marginTop: 32 },
  sectionLabelFirst: { flexDirection: 'row', alignItems: 'center', marginBottom: 14, marginTop: 0 },
  sectionLabelBar: { width: 3, height: 16, backgroundColor: COLORS.primary, marginRight: 8 },
  sectionLabelText: { fontSize: 14, fontWeight: FONT.weight.bold, color: COLORS.text },

  bodyText: { fontSize: 11, color: COLORS.textSecondary, lineHeight: 1.8, marginBottom: 8 },

  table: { border: `0.5pt solid ${COLORS.borderDark}`, borderRadius: 2 },
  tableHeader: { flexDirection: 'row', backgroundColor: COLORS.primary, paddingVertical: 10 },
  th: { fontSize: 11, color: COLORS.textOnPrimary, fontWeight: FONT.weight.medium, textAlign: 'center', flex: 1 },
  tr: { flexDirection: 'row', borderTop: `0.3pt solid ${COLORS.border}`, paddingVertical: 11 },
  td: { fontSize: 10.5, color: COLORS.text, textAlign: 'center', flex: 1 },
  tdLeft: { fontSize: 10.5, color: COLORS.text, paddingLeft: 12 },
});

// ────── 통계지수 + 항암제 비용 ──────

export function AppendixStatsAndAnticancer() {
  return (
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo="부록 — 통계지수 & 항암제 비용" titleEn="Appendix _ Statistics & Anticancer Cost" />
      <View style={styles.body}>
        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>한국인 사망원인 통계 (통계청 2024)</Text>
        </View>
        <View style={styles.table}>
          <View style={styles.tableHeader}>
            <Text style={[styles.th, { flex: 0.6 }]}>순위</Text>
            <Text style={[styles.th, { flex: 2 }]}>사망원인</Text>
            <Text style={styles.th}>10만명당</Text>
            <Text style={styles.th}>비율</Text>
          </View>
          {[
            ['1위', '악성 신생물 (암)', '161.1', '26.0%'],
            ['2위', '심장 질환', '65.3', '10.5%'],
            ['3위', '폐렴', '57.5', '9.3%'],
            ['4위', '뇌혈관 질환', '47.0', '7.6%'],
            ['5위', '고의적 자해 (자살)', '25.2', '4.1%'],
          ].map((row, i) => (
            <View key={i} style={styles.tr}>
              <Text style={[styles.td, { flex: 0.6 }]}>{row[0]}</Text>
              <Text style={[styles.tdLeft, { flex: 2 }]}>{row[1]}</Text>
              <Text style={styles.td}>{row[2]}</Text>
              <Text style={styles.td}>{row[3]}</Text>
            </View>
          ))}
        </View>

        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>주요 항암제 비용 (비급여, 본인부담 추정)</Text>
        </View>
        <View style={styles.table}>
          <View style={styles.tableHeader}>
            <Text style={[styles.th, { flex: 1.5 }]}>약제명</Text>
            <Text style={[styles.th, { flex: 2 }]}>적응증</Text>
            <Text style={styles.th}>월 비용</Text>
            <Text style={styles.th}>치료기간</Text>
          </View>
          {[
            ['키트루다', '폐암/흑색종/위암 등', '600만원', '6개월~수년'],
            ['옵디보', '폐암/신장암/흑색종', '500만원', '6개월~수년'],
            ['타그리소', 'EGFR 변이 폐암', '700만원', '평균 18개월'],
            ['카보메틱스', '신장암/간암', '450만원', '6개월~수년'],
            ['린파자', 'BRCA 변이 난소·유방암', '550만원', '평균 12개월'],
          ].map((row, i) => (
            <View key={i} style={styles.tr}>
              <Text style={[styles.tdLeft, { flex: 1.5 }]}>{row[0]}</Text>
              <Text style={[styles.tdLeft, { flex: 2 }]}>{row[1]}</Text>
              <Text style={styles.td}>{row[2]}</Text>
              <Text style={styles.td}>{row[3]}</Text>
            </View>
          ))}
        </View>
        <Text style={[styles.bodyText, { marginTop: 14, fontSize: 10 }]}>
          ※ 비급여 본인부담 약제는 보험사 가입 약관에 따라 보장 가능. 표적치료비·면역항암제 특약 보유 시 일부 환급.
        </Text>
      </View>
    <View style={{ flexGrow: 1 }} />
    </Page>
  );
}

// ────── 최첨단 치료 + 실손 변천사 ──────

export function AppendixAdvancedAndActualLoss() {
  return (
    <Page size="A4" style={styles.page}>
      <SectionHeader titleKo="부록 — 최첨단 치료 & 실손 변천사" titleEn="Appendix _ Advanced Treatment & Actual Loss History" />
      <View style={styles.body}>
        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>최첨단 치료 평균 비용 (비급여)</Text>
        </View>
        <View style={styles.table}>
          <View style={styles.tableHeader}>
            <Text style={[styles.th, { flex: 1.5 }]}>치료법</Text>
            <Text style={[styles.th, { flex: 2 }]}>주요 적응증</Text>
            <Text style={styles.th}>1회 비용</Text>
          </View>
          {[
            ['중입자 치료', '간암·췌장암·전립선암 등', '5,000만원~1억원'],
            ['양성자 치료', '소아암·뇌종양·간암 등', '3,000~5,000만원'],
            ['CAR-T 세포치료', '백혈병·림프종', '4억~5억원'],
            ['로봇수술 (다빈치)', '전립선·자궁·대장 수술', '500~1,500만원'],
            ['감마나이프', '뇌종양·뇌혈관기형', '1,000~2,500만원'],
          ].map((row, i) => (
            <View key={i} style={styles.tr}>
              <Text style={[styles.tdLeft, { flex: 1.5 }]}>{row[0]}</Text>
              <Text style={[styles.tdLeft, { flex: 2 }]}>{row[1]}</Text>
              <Text style={styles.td}>{row[2]}</Text>
            </View>
          ))}
        </View>

        <View style={styles.sectionLabel}>
          <View style={styles.sectionLabelBar} />
          <Text style={styles.sectionLabelText}>실손의료보험 변천사</Text>
        </View>
        <View style={styles.table}>
          <View style={styles.tableHeader}>
            <Text style={[styles.th, { flex: 0.8 }]}>세대</Text>
            <Text style={[styles.th, { flex: 1.5 }]}>판매시기</Text>
            <Text style={[styles.th, { flex: 1.5 }]}>본인부담</Text>
            <Text style={[styles.th, { flex: 2 }]}>특징</Text>
          </View>
          {[
            ['1세대', '~2009.09', '0~10%', '표준화 전, 보장 두꺼움'],
            ['2세대', '2009.10~2017.03', '10~20%', '표준화 시작'],
            ['3세대', '2017.04~2021.06', '10~30%', '비급여 분리 (도수치료/MRI)'],
            ['4세대', '2021.07~', '20~30%', '비급여 자기부담 ↑, 보험료 갱신 폭 ↑'],
            ['5세대 (예정)', '2026~', '미정', '비급여 본인부담 추가 강화 예상'],
          ].map((row, i) => (
            <View key={i} style={styles.tr}>
              <Text style={[styles.td, { flex: 0.8 }]}>{row[0]}</Text>
              <Text style={[styles.td, { flex: 1.5 }]}>{row[1]}</Text>
              <Text style={[styles.td, { flex: 1.5 }]}>{row[2]}</Text>
              <Text style={[styles.tdLeft, { flex: 2 }]}>{row[3]}</Text>
            </View>
          ))}
        </View>
        <Text style={[styles.bodyText, { marginTop: 14, fontSize: 10 }]}>
          ※ 본인이 가입한 실손이 어느 세대인지 확인 후, 비급여 보장 공백을 정액형 진단비·수술비로 보완하는 것을 권장합니다.
        </Text>
      </View>
    <View style={{ flexGrow: 1 }} />
    </Page>
  );
}
