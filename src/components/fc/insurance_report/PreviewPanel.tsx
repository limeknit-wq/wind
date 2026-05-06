import { useMemo, useState } from 'react';
import { PDFDownloadLink, PDFViewer } from '@react-pdf/renderer';
import Report from './Report';
import type { InsuranceReport } from '../../../types/insurance_report';

interface Props {
  report: InsuranceReport;
  /** 사주풀이 등 비동기 enrichment가 진행 중일 때 true */
  enriching?: boolean;
}

export default function ReportPreviewPanel({ report, enriching = false }: Props) {
  const [showPreview, setShowPreview] = useState(true);
  const fileName = useMemo(
    () => `보장분석_${report.customer.name || 'report'}_${new Date().toISOString().slice(0, 10).replace(/-/g, '')}.pdf`,
    [report.customer.name],
  );
  const document = useMemo(() => <Report report={report} />, [report]);

  return (
    <div>
      <div style={toolbarStyle}>
        <button
          type="button"
          style={btnSecondary}
          onClick={() => setShowPreview((s) => !s)}
        >
          {showPreview ? '미리보기 숨기기' : '미리보기 보기'}
        </button>
        {enriching ? (
          <span style={downloadDisabledStyle}>사주풀이 분석 중...</span>
        ) : (
          <PDFDownloadLink document={document} fileName={fileName} style={downloadLinkStyle}>
            {({ loading }) => (loading ? 'PDF 생성 중...' : 'PDF 다운로드')}
          </PDFDownloadLink>
        )}
      </div>

      {showPreview && (
        <div style={viewerWrapperStyle}>
          <PDFViewer width="100%" height={900} showToolbar={false} style={{ border: 'none' }}>
            {document}
          </PDFViewer>
        </div>
      )}
    </div>
  );
}

const toolbarStyle: React.CSSProperties = {
  display: 'flex',
  gap: 8,
  marginBottom: 12,
  flexWrap: 'wrap',
};

const btnSecondary: React.CSSProperties = {
  height: 36,
  padding: '0 16px',
  fontSize: 13,
  background: 'transparent',
  color: 'var(--text-secondary)',
  border: '1px solid var(--border-primary)',
  borderRadius: 6,
  cursor: 'pointer',
};

const downloadLinkStyle: React.CSSProperties = {
  height: 36,
  padding: '0 20px',
  fontSize: 13,
  fontWeight: 600,
  background: 'var(--accent)',
  color: 'var(--text-on-accent)',
  border: 'none',
  borderRadius: 6,
  textDecoration: 'none',
  display: 'inline-flex',
  alignItems: 'center',
};

const downloadDisabledStyle: React.CSSProperties = {
  height: 36,
  padding: '0 20px',
  fontSize: 13,
  fontWeight: 600,
  background: 'var(--bg-tertiary)',
  color: 'var(--text-muted)',
  border: '1px solid var(--border-primary)',
  borderRadius: 6,
  display: 'inline-flex',
  alignItems: 'center',
  cursor: 'wait',
};

const viewerWrapperStyle: React.CSSProperties = {
  border: '1px solid var(--border-primary)',
  borderRadius: 8,
  overflow: 'hidden',
  background: 'var(--bg-tertiary)',
};
