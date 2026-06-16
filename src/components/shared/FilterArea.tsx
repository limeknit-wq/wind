import React, { useState } from 'react';

interface FilterAreaProps {
  children: React.ReactNode;
  onSearch?: () => void;
  onReset?: () => void;
  onCsvDownload?: () => void | Promise<void>;
  onExcelDownload?: () => void | Promise<void>;
  showSearch?: boolean;
  /** 조회 버튼 비활성화 (회색 처리, 클릭 불가) */
  searchDisabled?: boolean;
  showCsv?: boolean;
  showExcel?: boolean;
  showReset?: boolean;
  extraButtons?: React.ReactNode;
}

function DownloadButton({
  label,
  className,
  onClick,
}: {
  label: string;
  className: string;
  onClick?: () => void | Promise<void>;
}) {
  const [loading, setLoading] = useState(false);

  const handleClick = async () => {
    if (!onClick || loading) return;
    const result = onClick();
    if (result instanceof Promise) {
      setLoading(true);
      try { await result; } finally { setLoading(false); }
    }
  };

  return (
    <span style={{ position: 'relative', display: 'inline-block' }}>
      <button className={className} type="button" onClick={handleClick} disabled={loading}>
        {label}
      </button>
      {loading && (
        <span style={{
          position: 'absolute', inset: 0,
          display: 'flex', alignItems: 'center', justifyContent: 'center',
          backgroundColor: 'rgba(255,255,255,0.7)',
          borderRadius: 3,
        }}>
          <span style={{
            width: 16, height: 16,
            border: '2px solid #d1d5db',
            borderTop: '2px solid var(--accent)',
            borderRadius: '50%',
            animation: 'dl-spin 0.7s linear infinite',
          }} />
        </span>
      )}
    </span>
  );
}

export default function FilterArea({
  children,
  onSearch,
  onReset,
  onCsvDownload,
  onExcelDownload,
  showSearch = true,
  searchDisabled = false,
  showCsv = false,
  showExcel = false,
  showReset = false,
  extraButtons,
}: FilterAreaProps) {
  return (
    <div className="filter-area-wrap">
      <div className="filter-area">
        {children}
        {(showSearch || showCsv || showExcel) && (
          <div className="page-actions mt-1 mb-0">
            {showReset && (
              <button className="btn" type="button" onClick={onReset}>
                초기화
              </button>
            )}
            {extraButtons}
            {showSearch && (
              <button
                className="btn btn-primary"
                type="button"
                onClick={onSearch}
                disabled={searchDisabled}
                style={searchDisabled ? { opacity: 0.5, cursor: 'not-allowed' } : undefined}
              >
                조회
              </button>
            )}
            {showCsv && (
              <DownloadButton label="CSV" className="btn" onClick={onCsvDownload} />
            )}
            {showExcel && (
              <DownloadButton label="엑셀" className="btn btn-excel" onClick={onExcelDownload} />
            )}
          </div>
        )}
      </div>
      <style>{`@keyframes dl-spin { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }`}</style>
    </div>
  );
}
