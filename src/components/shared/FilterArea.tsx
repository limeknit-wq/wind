import React from 'react';

interface FilterAreaProps {
  children: React.ReactNode;
  onSearch?: () => void;
  onReset?: () => void;
  onCsvDownload?: () => void;
  onExcelDownload?: () => void;
  showSearch?: boolean;
  showCsv?: boolean;
  showExcel?: boolean;
  showReset?: boolean;
  extraButtons?: React.ReactNode;
}

export default function FilterArea({
  children,
  onSearch,
  onReset,
  onCsvDownload,
  onExcelDownload,
  showSearch = true,
  showCsv = false,
  showExcel = false,
  showReset = false,
  extraButtons,
}: FilterAreaProps) {
  return (
    <div className="filter-area-wrap">
      <div className="filter-area">
        {children}
        {showSearch && (
          <div className="page-actions" style={{ marginTop: 8, marginBottom: 0 }}>
            {showReset && (
              <button className="btn" type="button" onClick={onReset}>
                초기화
              </button>
            )}
            {extraButtons}
            <button className="btn btn-primary" type="button" onClick={onSearch}>
              조회
            </button>
          </div>
        )}
      </div>
      {(showCsv || showExcel) && (
        <div className="page-actions" style={{ marginBottom: 0 }}>
          {showCsv && (
            <button className="btn" type="button" onClick={onCsvDownload}>
              CSV
            </button>
          )}
          {showExcel && (
            <button className="btn btn-excel" type="button" onClick={onExcelDownload}>
              엑셀
            </button>
          )}
        </div>
      )}
    </div>
  );
}
