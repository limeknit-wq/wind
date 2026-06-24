import { Document, Page, View, Text, Image, StyleSheet } from '@react-pdf/renderer';
import { registerFonts } from '../fc/insurance_report/fonts';
import { PLEDGE_DOC, MARKETING_DOC, SAFETY_CHECK_ITEMS } from '../../constants/signupTerms';

registerFonts();

export interface SignupIdentity {
  name: string;
  birthDate: string;
  recruitCode: string;
  phone: string;
  date: string;
  dateLabel: string;
}

interface Props {
  docType: 'pledge' | 'marketing';
  identity: SignupIdentity;
  /** 서약서일 때만 — 안전조치 6항목 체크 결과 */
  safety?: Record<string, boolean>;
  /** 손글씨 서명 (base64 PNG dataURL) */
  signature: string;
}

const C = {
  ink: '#1C1C1C',
  body: '#444444',
  muted: '#888888',
  line: '#E3E3E3',
  boxBg: '#F6F6F6',
};

const s = StyleSheet.create({
  page: { fontFamily: 'NanumGothic', fontSize: 9.5, color: C.ink, paddingTop: 42, paddingHorizontal: 44, paddingBottom: 56, lineHeight: 1.6 },
  title: { fontSize: 18, fontWeight: 800, marginBottom: 4 },
  meta: { fontSize: 8.5, color: C.muted, lineHeight: 1.5, paddingBottom: 10, marginBottom: 14, borderBottom: `1 solid ${C.line}` },
  h: { fontSize: 12, fontWeight: 700, marginTop: 14, marginBottom: 5 },
  p: { fontSize: 9.5, color: C.body, lineHeight: 1.7, marginBottom: 4 },
  note: { fontSize: 8.5, color: C.muted, marginBottom: 6 },
  liRow: { flexDirection: 'row', marginBottom: 3 },
  liNum: { width: 16, fontSize: 9.5, color: C.muted },
  liText: { flex: 1, fontSize: 9.5, color: C.body, lineHeight: 1.6 },
  bold: { fontWeight: 700, color: C.ink },
  safetyBox: { border: `1 solid ${C.line}`, borderRadius: 5, padding: 10, marginTop: 2 },
  safetyRow: { flexDirection: 'row', marginBottom: 6 },
  chk: { width: 9, height: 9, backgroundColor: C.ink, borderRadius: 2, marginRight: 7, marginTop: 1.5 },
  safetyCol: { flex: 1 },
  safetyLabel: { fontSize: 9.5, fontWeight: 700, color: C.ink },
  safetyDesc: { fontSize: 8.5, color: C.body, lineHeight: 1.5 },
  identTable: { marginTop: 12, border: `1 solid ${C.line}`, borderRadius: 5 },
  identRow: { flexDirection: 'row', borderBottom: `1 solid ${C.line}` },
  identRowLast: { flexDirection: 'row' },
  identLabel: { width: 96, fontSize: 9, color: C.muted, backgroundColor: C.boxBg, paddingVertical: 6, paddingHorizontal: 10 },
  identValue: { flex: 1, fontSize: 9.5, color: C.ink, fontWeight: 700, paddingVertical: 6, paddingHorizontal: 10 },
  signWrap: { marginTop: 16, flexDirection: 'row', justifyContent: 'flex-end', alignItems: 'flex-end' },
  signLabel: { fontSize: 9, color: C.muted, marginRight: 10, marginBottom: 6 },
  signImg: { width: 150, height: 64, objectFit: 'contain' },
  footer: { position: 'absolute', bottom: 26, left: 44, right: 44, fontSize: 8, color: C.muted, textAlign: 'center', borderTop: `1 solid ${C.line}`, paddingTop: 8 },
});

export default function SignupSignedDocPdf({ docType, identity, safety, signature }: Props) {
  const doc = docType === 'pledge' ? PLEDGE_DOC : MARKETING_DOC;

  return (
    <Document>
      <Page size="A4" style={s.page} wrap>
        <Text style={s.title}>{doc.title}</Text>
        <View style={s.meta}>
          {doc.meta.map((m, i) => <Text key={i}>{m}</Text>)}
        </View>

        {docType === 'pledge' ? (
          <>
            <Text style={s.h}>서약 전문</Text>
            <Text style={s.p}>{PLEDGE_DOC.preamble}</Text>

            <Text style={s.h}>서약 사항</Text>
            {PLEDGE_DOC.items.map((it, i) => (
              <View key={i} style={s.liRow}>
                <Text style={s.liNum}>{i + 1}.</Text>
                <Text style={s.liText}><Text style={s.bold}>{it.label}</Text> — {it.body}</Text>
              </View>
            ))}

            <Text style={s.h}>안전조치 이행 확약</Text>
            <Text style={s.note}>아래 항목을 모두 확인·동의함 (개인정보의 안전성 확보조치 기준 기반)</Text>
            <View style={s.safetyBox}>
              {SAFETY_CHECK_ITEMS.map((item) => (
                <View key={item.key} style={s.safetyRow}>
                  {safety?.[item.key] ? <View style={s.chk} /> : <View style={[s.chk, { backgroundColor: '#FFFFFF', border: `1 solid ${C.ink}` }]} />}
                  <View style={s.safetyCol}>
                    <Text style={s.safetyLabel}>{item.label}</Text>
                    <Text style={s.safetyDesc}>{item.desc}</Text>
                  </View>
                </View>
              ))}
            </View>

            <Text style={s.h}>위반 시 벌칙 고지</Text>
            <Text style={s.p}>{PLEDGE_DOC.penalty}</Text>

            <Text style={s.h}>서약 및 서명</Text>
            <Text style={s.p}>{PLEDGE_DOC.consent}</Text>
          </>
        ) : (
          <>
            <Text style={s.p}>{MARKETING_DOC.preamble}</Text>
            <Text style={s.h}>약정 내용</Text>
            {MARKETING_DOC.articles.map((a, i) => (
              <View key={i} style={{ marginBottom: 6 }}>
                <Text style={[s.p, s.bold, { marginBottom: 2 }]}>{a.no}</Text>
                <Text style={s.p}>{a.body}</Text>
              </View>
            ))}
            <Text style={s.h}>동의 및 서명</Text>
            <Text style={s.p}>{MARKETING_DOC.consent}</Text>
          </>
        )}

        {/* 식별정보 (서명 시점 스냅샷) */}
        <View style={s.identTable}>
          <View style={s.identRow}><Text style={s.identLabel}>성명</Text><Text style={s.identValue}>{identity.name || '-'}</Text></View>
          <View style={s.identRow}><Text style={s.identLabel}>생년월일</Text><Text style={s.identValue}>{identity.birthDate || '-'}</Text></View>
          <View style={s.identRow}><Text style={s.identLabel}>위촉코드</Text><Text style={s.identValue}>{identity.recruitCode || '-'}</Text></View>
          <View style={s.identRow}><Text style={s.identLabel}>연락처</Text><Text style={s.identValue}>{identity.phone || '-'}</Text></View>
          <View style={s.identRowLast}><Text style={s.identLabel}>{identity.dateLabel}</Text><Text style={s.identValue}>{identity.date}</Text></View>
        </View>

        {/* 전자서명 */}
        <View style={s.signWrap}>
          <Text style={s.signLabel}>전자서명</Text>
          <Image style={s.signImg} src={signature} />
        </View>

        <Text style={s.footer} fixed>주식회사 에스비티(SBT) · ROOT SYSTEM · 전자서명 보관용 문서</Text>
      </Page>
    </Document>
  );
}
