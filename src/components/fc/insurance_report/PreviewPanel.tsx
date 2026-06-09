import { useMemo } from 'react';
import { PDFViewer } from '@react-pdf/renderer';
import Report, { type ReportSectionKey } from './Report';
import type { InsuranceReport } from '../../../types/insurance_report';

interface Props {
  report: InsuranceReport;
  /** 사주풀이 등 비동기 enrichment가 진행 중일 때 true */
  enriching?: boolean;
  /** 보고서에 포함할 INDEX 섹션 — 미지정 시 전체 포함 */
  enabledSections?: ReadonlySet<ReportSectionKey> | ReportSectionKey[];
}

export default function ReportPreviewPanel({ report, enriching = false, enabledSections }: Props) {
  const document = useMemo(
    () => <Report report={report} enabledSections={enabledSections} />,
    [report, enabledSections],
  );

  if (enriching) {
    return (
      <div className="fcir-pdf-wrap">
        <div style={enrichingStyle}>사주풀이 분석 중...</div>
      </div>
    );
  }

  return (
    <div className="fcir-pdf-wrap">
      <PDFViewer width="100%" height="100%" showToolbar style={{ border: 'none', background: '#DADADA' }}>
        {document}
      </PDFViewer>
    </div>
  );
}

const enrichingStyle: React.CSSProperties = {
  padding: 48,
  textAlign: 'center',
  color: 'var(--text-muted)',
  fontSize: 13,
};
