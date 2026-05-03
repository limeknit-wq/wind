import { useMemo, useState } from 'react';
import { PDFDownloadLink, PDFViewer } from '@react-pdf/renderer';
import Report from './Report';
import type { InsurageReport } from '../../../types/insurage';

interface Props {
  report: InsurageReport;
}

export default function ReportPreviewPanel({ report }: Props) {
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
        <PDFDownloadLink document={document} fileName={fileName} style={downloadLinkStyle}>
          {({ loading }) => (loading ? 'PDF 생성 중...' : 'PDF 다운로드')}
        </PDFDownloadLink>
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

const viewerWrapperStyle: React.CSSProperties = {
  border: '1px solid var(--border-primary)',
  borderRadius: 8,
  overflow: 'hidden',
  background: 'var(--bg-tertiary)',
};
