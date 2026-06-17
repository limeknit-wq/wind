import { Document, Page, StyleSheet, Text, View } from '@react-pdf/renderer';
import { registerFonts } from '../insurance_report/fonts';
import type {
  KniaCleanAgentInfo,
  KniaCleanRatioRow,
  KniaCleanIndustryAverage,
} from '../../../types';

registerFonts();

/**
 * e-클린 보험설계사 정보 조회 PDF.
 *
 * <p>원본 PDF(이클린서비스_{이름}.pdf) 디자인을 톤만 맞춰 재현. 자동화 가능한 데이터(기본정보 + 신뢰도)
 * 만 포함 — 모집실적/교육정보는 본인인증 흐름이 필요해 자동화 불가 → 의도적으로 제외.
 */

const HEADER_BG = '#E0EEF7';
const HEADER_ACCENT = '#1469B5';
const TABLE_HEAD_BG = '#E8F0F8';
const TABLE_BORDER = '#9FB2C7';
const ROW_TOTAL_BG = '#FCF3CF';
const NEUTRAL = '#1C1C1C';
const MUTED = '#6B7280';

const styles = StyleSheet.create({
  page: {
    fontFamily: 'NanumGothic',
    fontSize: 9,
    color: NEUTRAL,
    paddingTop: 0,
    paddingHorizontal: 36,
    paddingBottom: 28,
    lineHeight: 1.4,
  },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    paddingVertical: 22,
    marginHorizontal: -36,
    marginBottom: 18,
    backgroundColor: HEADER_BG,
  },
  headerTitle: {
    fontSize: 18,
    fontWeight: 700,
    color: HEADER_ACCENT,
  },
  sectionTitleRow: {
    flexDirection: 'row',
    justifyContent: 'center',
    paddingVertical: 6,
    marginBottom: 8,
  },
  sectionTitle: {
    fontSize: 13,
    fontWeight: 700,
    color: HEADER_ACCENT,
  },
  blockHead: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'flex-end',
    marginTop: 10,
    marginBottom: 4,
  },
  blockTitle: {
    fontSize: 10,
    fontWeight: 700,
    color: HEADER_ACCENT,
  },
  blockSub: {
    fontSize: 8,
    color: MUTED,
  },
  table: {
    borderTopWidth: 0.7,
    borderLeftWidth: 0.7,
    borderColor: TABLE_BORDER,
  },
  tr: {
    flexDirection: 'row',
  },
  th: {
    backgroundColor: TABLE_HEAD_BG,
    color: NEUTRAL,
    fontWeight: 700,
    fontSize: 9,
    paddingVertical: 6,
    paddingHorizontal: 6,
    borderRightWidth: 0.7,
    borderBottomWidth: 0.7,
    borderColor: TABLE_BORDER,
    textAlign: 'center',
  },
  td: {
    paddingVertical: 5,
    paddingHorizontal: 6,
    borderRightWidth: 0.7,
    borderBottomWidth: 0.7,
    borderColor: TABLE_BORDER,
    fontSize: 9,
  },
  tdCenter: { textAlign: 'center' },
  tdRight: { textAlign: 'right' },
  noteBlock: {
    marginTop: 14,
    fontSize: 8,
    color: NEUTRAL,
    lineHeight: 1.5,
  },
  noteLine: { marginBottom: 2 },
  caption: {
    fontSize: 8,
    color: MUTED,
    marginTop: 4,
    marginBottom: 4,
  },
  footer: {
    position: 'absolute',
    bottom: 16,
    left: 36,
    right: 36,
    fontSize: 7,
    color: MUTED,
    textAlign: 'center',
  },
});

/** 이름 뒤에 "(고유번호)" 가 같이 박혀 들어오는 케이스 정리. */
function shortName(name: string): string {
  if (!name) return '';
  const i = name.indexOf('(');
  return (i > 0 ? name.slice(0, i) : name).trim();
}

interface Cell { text: string; flex: number; align?: 'left' | 'center' | 'right'; bg?: string; }

function TableHead({ cells }: { cells: Cell[] }) {
  return (
    <View style={styles.tr}>
      {cells.map((c, i) => (
        <Text key={i} style={[styles.th, { flex: c.flex }]}>{c.text}</Text>
      ))}
    </View>
  );
}

function Row({ cells, bg }: { cells: Cell[]; bg?: string }) {
  return (
    <View style={styles.tr}>
      {cells.map((c, i) => (
        <Text
          key={i}
          style={[
            styles.td,
            { flex: c.flex, backgroundColor: bg ?? c.bg ?? 'transparent' },
            c.align === 'center' ? styles.tdCenter : c.align === 'right' ? styles.tdRight : {},
          ]}
        >
          {c.text}
        </Text>
      ))}
    </View>
  );
}

function BasicInfoBlock({ info }: { info: KniaCleanAgentInfo }) {
  return (
    <View>
      <View style={styles.blockHead}>
        <Text style={styles.blockTitle}>기본정보</Text>
        <Text style={styles.blockSub}>({info.asOfDate}일자 기준)</Text>
      </View>
      <View style={styles.table}>
        <View style={styles.tr}>
          <Text style={[styles.th, { flex: 1 }]}>성명</Text>
          <Text style={[styles.td, { flex: 3 }]}>{info.name}</Text>
        </View>
        <View style={styles.tr}>
          <Text style={[styles.th, { flex: 1 }]}>현소속사</Text>
          <Text style={[styles.td, { flex: 3 }]}>{info.corpName || '-'}</Text>
        </View>
      </View>
    </View>
  );
}

function CareerBlock({ info }: { info: KniaCleanAgentInfo }) {
  const rows = info.careers;
  return (
    <View>
      <View style={styles.blockHead}><Text style={styles.blockTitle}>경력</Text></View>
      <View style={styles.table}>
        <TableHead cells={[
          { text: '기간', flex: 2, align: 'center' },
          { text: '소속', flex: 3, align: 'center' },
        ]} />
        {rows.length === 0 && (
          <View style={styles.tr}>
            <Text style={[styles.td, { flex: 5, textAlign: 'center' }]}>경력없음</Text>
          </View>
        )}
        {rows.map((r, i) => (
          <Row key={i} cells={[
            { text: r.period ?? '-', flex: 2, align: 'center' },
            { text: r.corpName ?? '-', flex: 3, align: 'center' },
          ]} />
        ))}
      </View>
    </View>
  );
}

function SanctionBlock({ info }: { info: KniaCleanAgentInfo }) {
  const rows = info.sanctions;
  const empty = rows.length === 0 || rows.every(r => !!r.emptyMessage);
  return (
    <View>
      <View style={styles.blockHead}><Text style={styles.blockTitle}>제재이력</Text></View>
      <View style={styles.table}>
        <TableHead cells={[
          { text: '제재기간', flex: 1, align: 'center' },
          { text: '제재내역', flex: 1, align: 'center' },
        ]} />
        {empty ? (
          <View style={styles.tr}>
            <Text style={[styles.td, { flex: 2, textAlign: 'center' }]}>
              {rows[0]?.emptyMessage ?? '제재이력 없음'}
            </Text>
          </View>
        ) : rows.map((r, i) => (
          <Row key={i} cells={[
            { text: r.period ?? '-', flex: 1, align: 'center' },
            { text: r.content ?? '-', flex: 1, align: 'center' },
          ]} />
        ))}
      </View>
    </View>
  );
}

function FraudSanctionBlock({ info }: { info: KniaCleanAgentInfo }) {
  const rows = info.fraudSanctions;
  const empty = rows.length === 0 || rows.every(r => !!r.emptyMessage);
  return (
    <View>
      <View style={styles.blockHead}><Text style={styles.blockTitle}>보험사기 관련 소속사 자체제재이력</Text></View>
      <View style={styles.table}>
        <TableHead cells={[
          { text: '제재일자', flex: 1, align: 'center' },
          { text: '징계회사', flex: 1, align: 'center' },
          { text: '징계유형', flex: 1, align: 'center' },
          { text: '편취금액', flex: 1, align: 'center' },
          { text: '제재시작일', flex: 1, align: 'center' },
          { text: '제재종료일', flex: 1, align: 'center' },
        ]} />
        {empty ? (
          <View style={styles.tr}>
            <Text style={[styles.td, { flex: 6, textAlign: 'center' }]}>
              {rows[0]?.emptyMessage ?? '제재이력 없음'}
            </Text>
          </View>
        ) : rows.map((r, i) => (
          <Row key={i} cells={[
            { text: r.reportedDate ?? '-', flex: 1, align: 'center' },
            { text: r.company ?? '-', flex: 1, align: 'center' },
            { text: r.type ?? '-', flex: 1, align: 'center' },
            { text: r.amount ?? '-', flex: 1, align: 'right' },
            { text: r.startDate ?? '-', flex: 1, align: 'center' },
            { text: r.endDate ?? '-', flex: 1, align: 'center' },
          ]} />
        ))}
      </View>
    </View>
  );
}

function ExcellenceBlock({ info }: { info: KniaCleanAgentInfo }) {
  const rows = info.excellences;
  const empty = rows.length === 0 || rows.every(r => !!r.emptyMessage);
  return (
    <View>
      <View style={styles.blockHead}><Text style={styles.blockTitle}>우수설계사인증</Text></View>
      <View style={styles.table}>
        <TableHead cells={[
          { text: '연도', flex: 1, align: 'center' },
          { text: '소속', flex: 2, align: 'center' },
          { text: '구분', flex: 1, align: 'center' },
          { text: '인증번호', flex: 2, align: 'center' },
        ]} />
        {empty ? (
          <View style={styles.tr}>
            <Text style={[styles.td, { flex: 6, textAlign: 'center' }]}>
              {rows[0]?.emptyMessage ?? '당해년도 미해당'}
            </Text>
          </View>
        ) : rows.map((r, i) => (
          <Row key={i} cells={[
            { text: r.year ?? '-', flex: 1, align: 'center' },
            { text: r.corpName ?? '-', flex: 2, align: 'center' },
            { text: r.type ?? '-', flex: 1, align: 'center' },
            { text: r.certNo ?? '-', flex: 2, align: 'center' },
          ]} />
        ))}
      </View>
    </View>
  );
}

function ExcellenceNotice() {
  return (
    <View style={styles.noteBlock}>
      <Text style={styles.noteLine}>※ e-클린보험서비스에 집적된 정보를 토대로, 동일회사 등록기간이 3년 이상인 보험설계사(개인보험대리점) 중 보험업법에 따른 제재이력이 없고, 불완전판매율이 0%이며, 계약유지율이 "13회차 90% 이상 및 25회차 80% 이상"인 요건 등을 충족하는 자를 우수보험설계사로 선정</Text>
      <Text style={styles.noteLine}>※ 선정기간은 매년 4월 1일부터 1년간이며, 당해년도 선정내용만 게재됨</Text>
      <Text style={styles.noteLine}>※ 생명보험협회ㆍ손해보험협회ㆍ한국보험대리점협회가 선정하는 우수인증보험설계사는 동 홈페이지에서는 조회되지 않으므로 아래의 홈페이지에서 조회하시기 바랍니다.</Text>
      <Text style={styles.noteLine}>  - 생명보험협회 우수인증설계사 홈페이지 : cic.insure.or.kr</Text>
      <Text style={styles.noteLine}>  - 손해보험협회 우수인증설계사 홈페이지 : best.knia.or.kr</Text>
      <Text style={styles.noteLine}>  - 한국보험대리점협회 우수인증설계사 홈페이지 : starclub.iaa.or.kr</Text>
    </View>
  );
}

function BadSalesTable({ rows, asOfDate }: { rows: KniaCleanRatioRow[]; asOfDate: string }) {
  return (
    <View>
      <View style={styles.blockHead}>
        <Text style={styles.blockTitle}>불완전 판매율</Text>
        <Text style={styles.blockSub}>({asOfDate}일자 기준) (단위 : %)</Text>
      </View>
      <Text style={styles.caption}>
        불완전판매율이란 모집인의 상품판매건 중 자필서명 미이행, 약관 및 청약서 미교부, 상품설명 의무 위반 등의 사유로 해지 또는 무효처리된 계약 건의 비율을 뜻합니다.
      </Text>
      <View style={styles.table}>
        <TableHead cells={[
          { text: '대상월', flex: 1, align: 'center' },
          { text: '생보', flex: 1, align: 'center' },
          { text: '손보', flex: 1, align: 'center' },
          { text: '합계', flex: 1, align: 'center' },
        ]} />
        {rows.length === 0 ? (
          <View style={styles.tr}>
            <Text style={[styles.td, { flex: 4, textAlign: 'center' }]}>
              해당 설계사가 정보 공개에 동의하지 않았습니다.
            </Text>
          </View>
        ) : rows.map((r, i) => (
          <Row key={i} bg={r.isYearTotal ? ROW_TOTAL_BG : undefined} cells={[
            { text: r.pefoYm, flex: 1, align: 'center' },
            { text: r.life13 ?? '-', flex: 1, align: 'right' },
            { text: r.nonLife13 ?? '-', flex: 1, align: 'right' },
            { text: r.total ?? '-', flex: 1, align: 'right' },
          ]} />
        ))}
      </View>
      <Text style={styles.caption}>주) 보험업감독업무시행세칙(별표 1의1)의 산출기준을 준용</Text>
    </View>
  );
}

function RetentionTable({ rows, asOfDate }: { rows: KniaCleanRatioRow[]; asOfDate: string }) {
  return (
    <View>
      <View style={styles.blockHead}>
        <Text style={styles.blockTitle}>보험계약유지율</Text>
        <Text style={styles.blockSub}>({asOfDate}일자 기준) (단위 : %)</Text>
      </View>
      <Text style={styles.caption}>보험계약유지율이란 최초 체결된 보험계약이 일정기간이 경과한 후에도 유지되는 비율을 의미합니다.</Text>
      <View style={styles.table}>
        <View style={styles.tr}>
          <Text style={[styles.th, { flex: 1 }]}>구분</Text>
          <Text style={[styles.th, { flex: 2 }]}>13차월(%)</Text>
          <Text style={[styles.th, { flex: 2 }]}>25차월(%)</Text>
        </View>
        <View style={styles.tr}>
          <Text style={[styles.th, { flex: 1 }]}>　</Text>
          <Text style={[styles.th, { flex: 1 }]}>생보</Text>
          <Text style={[styles.th, { flex: 1 }]}>손보</Text>
          <Text style={[styles.th, { flex: 1 }]}>생보</Text>
          <Text style={[styles.th, { flex: 1 }]}>손보</Text>
        </View>
        {rows.length === 0 ? (
          <View style={styles.tr}>
            <Text style={[styles.td, { flex: 5, textAlign: 'center' }]}>
              해당 설계사가 정보 공개에 동의하지 않았습니다.
            </Text>
          </View>
        ) : rows.map((r, i) => (
          <Row key={i} bg={r.isYearTotal ? ROW_TOTAL_BG : undefined} cells={[
            { text: r.pefoYm, flex: 1, align: 'center' },
            { text: r.life13 ?? '-', flex: 1, align: 'right' },
            { text: r.nonLife13 ?? '-', flex: 1, align: 'right' },
            { text: r.life25 ?? '-', flex: 1, align: 'right' },
            { text: r.nonLife25 ?? '-', flex: 1, align: 'right' },
          ]} />
        ))}
      </View>
      <Text style={styles.caption}>주) 보험업감독업무시행세칙(별지26)의 산출기준을 준용</Text>
    </View>
  );
}

/** 평균 표 공용 — 셀 높이 고정. */
const AVG_HEAD_H = 22;
const AVG_DATA_H = 22;

function AvgHeaderCell({ text, height, borderRight = true, borderBottom = true }:
  { text: string; height: number; borderRight?: boolean; borderBottom?: boolean }) {
  return (
    <View style={{
      height,
      backgroundColor: TABLE_HEAD_BG,
      alignItems: 'center',
      justifyContent: 'center',
      borderRightWidth: borderRight ? 0.7 : 0,
      borderBottomWidth: borderBottom ? 0.7 : 0,
      borderColor: TABLE_BORDER,
    }}>
      <Text style={{ fontSize: 9, fontWeight: 700 }}>{text}</Text>
    </View>
  );
}

function AvgDataCell({ text, align = 'center', borderRight = true }:
  { text: string; align?: 'left' | 'center' | 'right'; borderRight?: boolean }) {
  return (
    <View style={{
      height: AVG_DATA_H,
      alignItems: align === 'center' ? 'center' : align === 'right' ? 'flex-end' : 'flex-start',
      justifyContent: 'center',
      paddingHorizontal: 6,
      borderRightWidth: borderRight ? 0.7 : 0,
      borderBottomWidth: 0.7,
      borderColor: TABLE_BORDER,
    }}>
      <Text style={{ fontSize: 9 }}>{text}</Text>
    </View>
  );
}

function AvgBadSalesTable({ rows }: { rows: KniaCleanIndustryAverage[] }) {
  if (rows.length === 0) return null;
  return (
    <View>
      <View style={styles.blockHead}>
        <Text style={styles.blockTitle}>(참고) 보험업권 평균 불완전판매율</Text>
        <Text style={styles.blockSub}>(단위 : %)</Text>
      </View>
      <View style={{
        flexDirection: 'row',
        borderTopWidth: 0.7,
        borderLeftWidth: 0.7,
        borderColor: TABLE_BORDER,
      }}>
        {/* col: 구분 (헤더 2행 통합) */}
        <View style={{ flex: 1 }}>
          <AvgHeaderCell text="구분" height={AVG_HEAD_H * 2} />
          {rows.map((r, i) => (
            <View key={i} style={{
              height: AVG_DATA_H, alignItems: 'center', justifyContent: 'center',
              borderRightWidth: 0.7, borderBottomWidth: 0.7, borderColor: TABLE_BORDER,
            }}>
              <Text style={{ fontSize: 9 }}>{r.year}</Text>
            </View>
          ))}
        </View>
        {/* col: 생명보험 */}
        <View style={{ flex: 1 }}>
          <AvgHeaderCell text="생명보험" height={AVG_HEAD_H * 2} />
          {rows.map((r, i) => <AvgDataCell key={i} text={r.lifeBadSales ?? '-'} align="right" />)}
        </View>
        {/* col: 손해보험 */}
        <View style={{ flex: 1 }}>
          <AvgHeaderCell text="손해보험" height={AVG_HEAD_H * 2} borderRight={false} />
          {rows.map((r, i) => <AvgDataCell key={i} text={r.nonLifeBadSales ?? '-'} align="right" borderRight={false} />)}
        </View>
      </View>
      <Text style={styles.caption}>주) 보험업감독업무시행세칙(별표 1의1)의 산출기준을 준용</Text>
    </View>
  );
}

function AvgRetentionTable({ rows }: { rows: KniaCleanIndustryAverage[] }) {
  if (rows.length === 0) return null;
  return (
    <View>
      <View style={styles.blockHead}>
        <Text style={styles.blockTitle}>(참고) 보험업권 평균 보험계약유지율</Text>
        <Text style={styles.blockSub}>(단위 : %)</Text>
      </View>
      <View style={{
        flexDirection: 'row',
        borderTopWidth: 0.7,
        borderLeftWidth: 0.7,
        borderColor: TABLE_BORDER,
      }}>
        {/* col 1: 구분 — rowspan 2 */}
        <View style={{ flex: 1 }}>
          <AvgHeaderCell text="구분" height={AVG_HEAD_H * 2} />
          {rows.map((r, i) => (
            <View key={i} style={{
              height: AVG_DATA_H, alignItems: 'center', justifyContent: 'center',
              borderRightWidth: 0.7, borderBottomWidth: 0.7, borderColor: TABLE_BORDER,
            }}>
              <Text style={{ fontSize: 9 }}>{r.year}</Text>
            </View>
          ))}
        </View>
        {/* col 2 group: 생명보험 (13회차 / 25회차) */}
        <View style={{ flex: 2 }}>
          <AvgHeaderCell text="생명보험" height={AVG_HEAD_H} />
          <View style={{ flexDirection: 'row' }}>
            <View style={{ flex: 1 }}>
              <AvgHeaderCell text="13회차" height={AVG_HEAD_H} />
              {rows.map((r, i) => <AvgDataCell key={i} text={r.life13Retention ?? '-'} align="right" />)}
            </View>
            <View style={{ flex: 1 }}>
              <AvgHeaderCell text="25회차" height={AVG_HEAD_H} />
              {rows.map((r, i) => <AvgDataCell key={i} text={r.life25Retention ?? '-'} align="right" />)}
            </View>
          </View>
        </View>
        {/* col 3 group: 손해보험 (13회차 / 25회차) */}
        <View style={{ flex: 2 }}>
          <AvgHeaderCell text="손해보험" height={AVG_HEAD_H} borderRight={false} />
          <View style={{ flexDirection: 'row' }}>
            <View style={{ flex: 1 }}>
              <AvgHeaderCell text="13회차" height={AVG_HEAD_H} />
              {rows.map((r, i) => <AvgDataCell key={i} text={r.nonLife13Retention ?? '-'} align="right" />)}
            </View>
            <View style={{ flex: 1 }}>
              <AvgHeaderCell text="25회차" height={AVG_HEAD_H} borderRight={false} />
              {rows.map((r, i) => <AvgDataCell key={i} text={r.nonLife25Retention ?? '-'} align="right" borderRight={false} />)}
            </View>
          </View>
        </View>
      </View>
      <Text style={styles.caption}>주) 금융감독원 보험계약유지율 공시자료등을 준용</Text>
    </View>
  );
}

function PageFooter() {
  return (
    <Text style={styles.footer} fixed>
      ※ 자동화 가능한 정보만 조회되며 모집실적·교육정보는 본인 인증이 필요해 미수록.
    </Text>
  );
}

export function EcleanReport({ info }: { info: KniaCleanAgentInfo }) {
  const name = shortName(info.name);
  return (
    <Document title={`이클린서비스_${name}`}>
      {/* Page 1 — 기본정보 */}
      <Page size="A4" style={styles.page} wrap>
        <View style={styles.header}>
          <Text style={styles.headerTitle}>설계사 정보 조회</Text>
        </View>
        <View style={styles.sectionTitleRow}>
          <Text style={styles.sectionTitle}>기본정보</Text>
        </View>
        <BasicInfoBlock info={info} />
        <CareerBlock info={info} />
        <SanctionBlock info={info} />
        <FraudSanctionBlock info={info} />
        <ExcellenceBlock info={info} />
        <ExcellenceNotice />
        <PageFooter />
      </Page>

      {/* Page 2 — 신뢰도 정보 */}
      <Page size="A4" style={styles.page} wrap>
        <View style={styles.sectionTitleRow}>
          <Text style={styles.sectionTitle}>신뢰도 정보</Text>
        </View>
        <BadSalesTable rows={info.badSalesRates} asOfDate={info.asOfDate} />
        <AvgBadSalesTable rows={info.industryAverages} />
        <RetentionTable rows={info.retentionRates} asOfDate={info.asOfDate} />
        <AvgRetentionTable rows={info.industryAverages} />
        <PageFooter />
      </Page>
    </Document>
  );
}
