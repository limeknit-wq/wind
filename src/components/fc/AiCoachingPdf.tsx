import { Document, Page, StyleSheet, Text, View } from '@react-pdf/renderer';
import { registerFonts } from './insurance_report/fonts';

registerFonts();

export const AI_COACHING_PDF_CATEGORIES = [
  { key: 'voiceTone', label: '목소리 톤' },
  { key: 'contentInsight', label: '대화 내용' },
  { key: 'mood', label: '분위기·라포' },
  { key: 'storyConnection', label: '스토리 연결' },
  { key: 'recommendedScript', label: '추천 멘트' },
] as const;

export type AiCoachingPdfKey = (typeof AI_COACHING_PDF_CATEGORIES)[number]['key'];
export type AiCoachingPdfData = Partial<Record<AiCoachingPdfKey, string>>;

const styles = StyleSheet.create({
  page: {
    fontFamily: 'NanumGothic',
    fontSize: 11,
    color: '#1C1C1C',
    paddingTop: 48,
    paddingHorizontal: 48,
    paddingBottom: 48,
    lineHeight: 1.6,
  },
  header: {
    borderBottom: '2 solid #1C1C1C',
    paddingBottom: 12,
    marginBottom: 20,
  },
  title: {
    fontSize: 22,
    fontWeight: 700,
    marginBottom: 6,
  },
  meta: {
    fontSize: 10,
    color: '#666666',
  },
  metaLine: {
    marginBottom: 2,
  },
  section: {
    marginBottom: 18,
  },
  sectionLabel: {
    fontSize: 13,
    fontWeight: 700,
    color: '#1C1C1C',
    backgroundColor: '#EEF3FF',
    paddingVertical: 6,
    paddingHorizontal: 10,
    borderRadius: 4,
    marginBottom: 8,
  },
  sectionBody: {
    fontSize: 11,
    lineHeight: 1.7,
    color: '#1C1C1C',
    paddingHorizontal: 4,
  },
  footer: {
    position: 'absolute',
    bottom: 24,
    left: 48,
    right: 48,
    fontSize: 8,
    color: '#999999',
    textAlign: 'center',
  },
});

interface Props {
  customerName: string;
  recordedAtLabel?: string;
  generatedAtLabel: string;
  coaching: AiCoachingPdfData;
}

export function AiCoachingPdfDocument({ customerName, recordedAtLabel, generatedAtLabel, coaching }: Props) {
  return (
    <Document title={`AI 코칭 - ${customerName}`}>
      <Page size="A4" style={styles.page} wrap>
        <View style={styles.header}>
          <Text style={styles.title}>AI 코칭 리포트</Text>
          <View style={styles.meta}>
            <Text style={styles.metaLine}>고객: {customerName}</Text>
            {recordedAtLabel ? <Text style={styles.metaLine}>녹음 일시: {recordedAtLabel}</Text> : null}
            <Text style={styles.metaLine}>발급 일시: {generatedAtLabel}</Text>
          </View>
        </View>

        {AI_COACHING_PDF_CATEGORIES.map((cat) => {
          const text = coaching[cat.key];
          if (!text) return null;
          return (
            <View key={cat.key} style={styles.section} wrap={false}>
              <Text style={styles.sectionLabel}>{cat.label}</Text>
              <Text style={styles.sectionBody}>{text}</Text>
            </View>
          );
        })}

        <Text
          style={styles.footer}
          render={({ pageNumber, totalPages }) => `${pageNumber} / ${totalPages}`}
          fixed
        />
      </Page>
    </Document>
  );
}
