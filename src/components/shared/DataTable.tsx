import { useState, useEffect } from 'react';

/** 숫자 값을 콤마 포맷으로 변환 (number 타입만) */
function formatCellValue(value: any): string {
  if (value === undefined || value === null || value === '') return '';
  if (typeof value === 'number') {
    return value.toLocaleString();
  }
  return String(value);
}

interface DataTableColumn {
  key: string;
  label: string;
  subLabel?: string;
  width?: number;
  align?: 'left' | 'center' | 'right';
  children?: { key: string; label: string; width?: number; align?: 'left' | 'center' | 'right' }[];
}

interface DataTableProps {
  columns: DataTableColumn[];
  data: any[];
  footerData?: Record<string, any>;
  noDataText?: string;
  totalCount?: number;
  title?: string;
  onRowClick?: (row: any, index: number) => void;
  selectedIndex?: number;
  pageSize?: number;
  /** 스크롤 모드: 페이지네이션 대신 그리드 영역을 스크롤 (CSS max-height) */
  scrollable?: boolean;
  // Server-side pagination props
  currentPage?: number;
  totalPages?: number;
  onPageChange?: (page: number) => void;
}

export default function DataTable({
  columns,
  data,
  footerData,
  noDataText = '조회된 데이터가 없습니다.',
  totalCount,
  title,
  onRowClick,
  selectedIndex,
  pageSize = 20,
  scrollable,
  currentPage: serverPage,
  totalPages: serverTotalPages,
  onPageChange,
}: DataTableProps) {
  const safeData: any[] = Array.isArray(data) ? data : (data as any)?.content ?? [];
  const count = totalCount !== undefined ? totalCount : safeData.length;

  // Server-side pagination mode when onPageChange is provided
  const isServerPagination = !!onPageChange;

  // Client-side pagination state
  const [clientPage, setClientPage] = useState(1);
  const clientTotalPages = Math.max(1, Math.ceil(safeData.length / pageSize));

  useEffect(() => {
    setClientPage(1);
  }, [data]);

  // Determine which pagination to use
  const displayCurrentPage = isServerPagination ? (serverPage ?? 0) : clientPage - 1;
  const displayTotalPages = isServerPagination ? (serverTotalPages ?? 1) : clientTotalPages;

  // For client-side, slice the data; for server-side, use data as-is (already paginated)
  // scrollable 모드에서는 전체 데이터 표시
  const startIdx = scrollable ? 0 : (isServerPagination ? 0 : (clientPage - 1) * pageSize);
  const displayData = scrollable ? safeData : (isServerPagination ? safeData : safeData.slice(startIdx, startIdx + pageSize));

  const handlePageChange = (page: number) => {
    if (isServerPagination) {
      onPageChange!(page);
    } else {
      setClientPage(page + 1);
    }
  };

  // Flatten columns to get all leaf columns (for tbody/tfoot rendering)
  const leafColumns: { key: string; width?: number; align?: 'left' | 'center' | 'right' }[] = [];
  columns.forEach((col) => {
    if (col.children && col.children.length > 0) {
      col.children.forEach((child) => {
        leafColumns.push({ key: child.key, width: child.width, align: child.align });
      });
    } else {
      leafColumns.push({ key: col.key, width: col.width, align: col.align });
    }
  });

  // Auto-compute footer sums: footerData 값이 '0' 또는 0인 컬럼은 data에서 합산
  const computedFooter = (() => {
    if (!footerData || safeData.length === 0) return footerData;
    const result = { ...footerData };
    for (const col of leafColumns) {
      if (result[col.key] === '0' || result[col.key] === 0) {
        let sum = 0;
        for (const row of safeData) {
          const val = row[col.key];
          sum += typeof val === 'number' ? val : (parseFloat(val) || 0);
        }
        result[col.key] = sum;
      }
    }
    return result;
  })();

  const hasGroupedHeaders = columns.some((col) => col.children && col.children.length > 0);

  const renderHeaderRows = () => {
    if (!hasGroupedHeaders) {
      return (
        <tr>
          {columns.map((col) => (
            <th key={col.key} style={col.width ? { width: col.width } : undefined}>
              {col.label}
              {col.subLabel && (
                <>
                  <br />
                  <span className="table-sublabel">{col.subLabel}</span>
                </>
              )}
            </th>
          ))}
        </tr>
      );
    }

    return (
      <>
        <tr>
          {columns.map((col) => {
            if (col.children && col.children.length > 0) {
              return (
                <th key={col.key} colSpan={col.children.length}>
                  {col.label}
                  {col.subLabel && (
                    <>
                      <br />
                      <span className="table-sublabel">{col.subLabel}</span>
                    </>
                  )}
                </th>
              );
            }
            return (
              <th key={col.key} rowSpan={2} style={col.width ? { width: col.width } : undefined}>
                {col.label}
                {col.subLabel && (
                  <>
                    <br />
                    <span className="table-sublabel">{col.subLabel}</span>
                  </>
                )}
              </th>
            );
          })}
        </tr>
        <tr>
          {columns.map((col) => {
            if (col.children && col.children.length > 0) {
              return col.children.map((child) => (
                <th key={child.key} style={child.width ? { width: child.width } : undefined}>
                  {child.label}
                </th>
              ));
            }
            return null;
          })}
        </tr>
      </>
    );
  };

  const showPagination = !scrollable && displayTotalPages > 1;

  return (
    <div className="data-table-section">
      {(title || count !== undefined) && (
        <div className="section-title">
          {title && <span>{title}</span>}
          <span className="record-count">[총 {(count ?? 0).toLocaleString()} 건]</span>
        </div>
      )}
      <div className="data-table-wrapper" style={scrollable ? { maxHeight: 'calc(100vh - 260px)', overflow: 'auto' } : undefined}>
        <table className="data-table" style={scrollable ? { position: 'relative' } : undefined}>
          <thead style={scrollable ? { position: 'sticky', top: 0, zIndex: 1 } : undefined}>{renderHeaderRows()}</thead>
          <tbody>
            {displayData.length === 0 ? (
              <tr>
                <td colSpan={leafColumns.length}>
                  <div className="no-data">{noDataText}</div>
                </td>
              </tr>
            ) : (
              displayData.map((row, rowIndex) => {
                const globalIndex = startIdx + rowIndex;
                return (
                  <tr
                    key={globalIndex}
                    className={selectedIndex === globalIndex ? 'selected' : undefined}
                    onClick={() => onRowClick?.(row, globalIndex)}
                    style={onRowClick ? { cursor: 'pointer' } : undefined}
                  >
                    {leafColumns.map((col) => (
                      <td
                        key={col.key}
                        style={{
                          width: col.width || undefined,
                          textAlign: col.align || 'center',
                        }}
                      >
                        {formatCellValue(row[col.key])}
                      </td>
                    ))}
                  </tr>
                );
              })
            )}
          </tbody>
          {computedFooter && safeData.length > 0 && (
            <tfoot style={scrollable ? { position: 'sticky', bottom: 0, zIndex: 1 } : undefined}>
              <tr>
                {leafColumns.map((col) => (
                  <td key={col.key}>
                    {formatCellValue(computedFooter[col.key])}
                  </td>
                ))}
              </tr>
            </tfoot>
          )}
        </table>
      </div>
      {showPagination && (
        <div className="pagination">
          <button
            className="pagination-btn"
            onClick={() => handlePageChange(0)}
            disabled={displayCurrentPage === 0}
          >
            {'<<'}
          </button>
          <button
            className="pagination-btn"
            onClick={() => handlePageChange(displayCurrentPage - 1)}
            disabled={displayCurrentPage === 0}
          >
            {'<'}
          </button>
          {(() => {
            const pages: number[] = [];
            const startP = Math.max(0, displayCurrentPage - 4);
            const endP = Math.min(displayTotalPages - 1, startP + 9);
            for (let i = startP; i <= endP; i++) pages.push(i);
            return pages.map((p) => (
              <button
                key={p}
                className={`pagination-btn ${p === displayCurrentPage ? 'active' : ''}`}
                onClick={() => handlePageChange(p)}
              >
                {p + 1}
              </button>
            ));
          })()}
          <button
            className="pagination-btn"
            onClick={() => handlePageChange(displayCurrentPage + 1)}
            disabled={displayCurrentPage >= displayTotalPages - 1}
          >
            {'>'}
          </button>
          <button
            className="pagination-btn"
            onClick={() => handlePageChange(displayTotalPages - 1)}
            disabled={displayCurrentPage >= displayTotalPages - 1}
          >
            {'>>'}
          </button>
        </div>
      )}
    </div>
  );
}
