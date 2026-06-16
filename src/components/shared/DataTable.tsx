import { useState, useEffect, useMemo, useCallback, useRef } from 'react';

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
  children?: DataTableColumn[];
  render?: (value: any, row: any, rowIndex: number) => React.ReactNode;
}

/** 컬럼 트리의 최대 깊이 계산 */
function getMaxDepth(cols: DataTableColumn[]): number {
  let max = 1;
  for (const col of cols) {
    if (col.children && col.children.length > 0) {
      max = Math.max(max, 1 + getMaxDepth(col.children));
    }
  }
  return max;
}

/** 컬럼의 리프(말단) 자식 수 계산 */
function getLeafCount(col: DataTableColumn): number {
  if (!col.children || col.children.length === 0) return 1;
  return col.children.reduce((sum, c) => sum + getLeafCount(c), 0);
}

/** 컬럼 트리에서 모든 리프 컬럼 추출 (재귀) */
function getLeafColumnsFromTree(cols: DataTableColumn[]): { key: string; width?: number; align?: 'left' | 'center' | 'right'; render?: (value: any, row: any, rowIndex: number) => React.ReactNode }[] {
  const result: { key: string; width?: number; align?: 'left' | 'center' | 'right'; render?: (value: any, row: any, rowIndex: number) => React.ReactNode }[] = [];
  for (const col of cols) {
    if (col.children && col.children.length > 0) {
      result.push(...getLeafColumnsFromTree(col.children));
    } else {
      result.push({ key: col.key, width: col.width, align: col.align, render: col.render });
    }
  }
  return result;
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
  /** scrollable 모드에서 테이블 본문 영역 최대 높이 (기본: calc(100vh - 260px)) */
  scrollMaxHeight?: number | string;
  // Server-side pagination props
  currentPage?: number;
  totalPages?: number;
  onPageChange?: (page: number) => void;
  /** 체크박스 선택 모드 */
  selectable?: boolean;
  selectedRows?: number[];
  onSelectedRowsChange?: (indices: number[]) => void;
  /** 행추가/행삭제 버튼 표시 */
  showRowActions?: boolean;
  onAddRow?: () => void;
  onDeleteRows?: (indices: number[]) => void;
  /** 컬럼 헤더 클릭 정렬 활성화 */
  sortable?: boolean;
  /** 루트 div에 적용할 인라인 스타일 */
  style?: React.CSSProperties;
  /** table 태그에 적용할 인라인 스타일 */
  tableStyle?: React.CSSProperties;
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
  scrollMaxHeight,
  currentPage: serverPage,
  totalPages: serverTotalPages,
  onPageChange,
  selectable,
  selectedRows: externalSelectedRows,
  onSelectedRowsChange,
  showRowActions,
  onAddRow,
  onDeleteRows,
  sortable,
  style,
  tableStyle,
}: DataTableProps) {
  const safeData: any[] = Array.isArray(data) ? data : (data as any)?.content ?? [];

  // Sort state
  const [sortKey, setSortKey] = useState<string | null>(null);
  const [sortDir, setSortDir] = useState<'asc' | 'desc' | null>(null);

  // Reset sort when data changes
  useEffect(() => {
    setSortKey(null);
    setSortDir(null);
  }, [data]);

  const handleSort = (key: string) => {
    if (!sortable) return;
    if (sortKey === key) {
      if (sortDir === 'asc') setSortDir('desc');
      else if (sortDir === 'desc') { setSortKey(null); setSortDir(null); }
      else setSortDir('asc');
    } else {
      setSortKey(key);
      setSortDir('asc');
    }
  };

  const sortedData = useMemo(() => {
    if (!sortable || !sortKey || !sortDir) return safeData;
    return [...safeData].sort((a, b) => {
      const va = a[sortKey];
      const vb = b[sortKey];
      if (va == null && vb == null) return 0;
      if (va == null) return 1;
      if (vb == null) return -1;
      if (typeof va === 'number' && typeof vb === 'number') {
        return sortDir === 'asc' ? va - vb : vb - va;
      }
      const sa = String(va);
      const sb = String(vb);
      return sortDir === 'asc' ? sa.localeCompare(sb, 'ko') : sb.localeCompare(sa, 'ko');
    });
  }, [safeData, sortKey, sortDir, sortable]);

  const count = totalCount !== undefined ? totalCount : safeData.length;

  // Cell double-click copy toast
  const [toastVisible, setToastVisible] = useState(false);
  const toastTimer = useRef<ReturnType<typeof setTimeout>>();
  const handleCellDoubleClick = useCallback((val: any) => {
    const text = formatCellValue(val);
    if (!text) return;
    navigator.clipboard.writeText(text);
    clearTimeout(toastTimer.current);
    setToastVisible(true);
    toastTimer.current = setTimeout(() => setToastVisible(false), 1500);
  }, []);

  // Checkbox selection state
  const [internalSelected, setInternalSelected] = useState<number[]>([]);
  const checkedRows = externalSelectedRows ?? internalSelected;
  const setCheckedRows = onSelectedRowsChange ?? setInternalSelected;

  const handleToggleRow = (idx: number) => {
    const next = checkedRows.includes(idx)
      ? checkedRows.filter((i) => i !== idx)
      : [...checkedRows, idx];
    setCheckedRows(next);
  };

  const handleToggleAll = () => {
    if (checkedRows.length === sortedData.length) {
      setCheckedRows([]);
    } else {
      setCheckedRows(sortedData.map((_, i) => i));
    }
  };

  // Server-side pagination mode when onPageChange is provided
  const isServerPagination = !!onPageChange;

  // Client-side pagination state
  const [clientPage, setClientPage] = useState(1);
  const clientTotalPages = Math.max(1, Math.ceil(sortedData.length / pageSize));

  useEffect(() => {
    setClientPage(1);
  }, [data]);

  // Determine which pagination to use
  const displayCurrentPage = isServerPagination ? (serverPage ?? 0) : clientPage - 1;
  const displayTotalPages = isServerPagination ? (serverTotalPages ?? 1) : clientTotalPages;

  // For client-side, slice the data; for server-side, use data as-is (already paginated)
  // scrollable 모드에서는 전체 데이터 표시
  const startIdx = scrollable ? 0 : (isServerPagination ? 0 : (clientPage - 1) * pageSize);
  const displayData = scrollable ? sortedData : (isServerPagination ? sortedData : sortedData.slice(startIdx, startIdx + pageSize));

  const handlePageChange = (page: number) => {
    if (isServerPagination) {
      onPageChange!(page);
    } else {
      setClientPage(page + 1);
    }
  };

  // Flatten columns to get all leaf columns (for tbody/tfoot rendering)
  const leafColumns = getLeafColumnsFromTree(columns);

  // footerData를 그대로 사용 (합계는 호출측에서 계산해서 전달)
  const computedFooter = footerData ?? undefined;

  const renderHeaderRows = () => {
    const maxDepth = getMaxDepth(columns);

    const sortIndicator = (key: string) => {
      if (!sortable) return null;
      if (sortKey !== key) return <span style={{ opacity: 0.3, marginLeft: 2 }}>↕</span>;
      return <span style={{ marginLeft: 2 }}>{sortDir === 'asc' ? '▲' : '▼'}</span>;
    };

    const leafThStyle = (col: { key: string; width?: number }): React.CSSProperties => ({
      ...(col.width ? { width: col.width } : {}),
      ...(sortable ? { cursor: 'pointer', userSelect: 'none' as const } : {}),
    });

    // Simple case: no grouping at all
    if (maxDepth === 1) {
      return (
        <tr>
          {selectable && (
            <th style={{ width: 36 }}>
              <input type="checkbox" checked={sortedData.length > 0 && checkedRows.length === sortedData.length} onChange={handleToggleAll} />
            </th>
          )}
          {columns.map((col) => (
            <th key={col.key} style={leafThStyle(col)} onClick={() => handleSort(col.key)}>
              {col.label}
              {sortIndicator(col.key)}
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

    // Generic multi-level header: gather cells for each row
    type HeaderCell = { key: string; label: string; subLabel?: string; colSpan: number; rowSpan: number; width?: number; isLeaf: boolean };
    const headerRows: HeaderCell[][] = Array.from({ length: maxDepth }, () => []);

    function traverse(col: DataTableColumn, depth: number) {
      if (!col.children || col.children.length === 0) {
        // Leaf node: span remaining rows
        headerRows[depth].push({
          key: col.key,
          label: col.label,
          subLabel: col.subLabel,
          colSpan: 1,
          rowSpan: maxDepth - depth,
          width: col.width,
          isLeaf: true,
        });
      } else {
        // Non-leaf node: span across leaf children
        headerRows[depth].push({
          key: col.key,
          label: col.label,
          subLabel: col.subLabel,
          colSpan: getLeafCount(col),
          rowSpan: 1,
          isLeaf: false,
        });
        for (const child of col.children) {
          traverse(child, depth + 1);
        }
      }
    }

    for (const col of columns) {
      traverse(col, 0);
    }

    return (
      <>
        {headerRows.map((cells, rowIdx) => (
          <tr key={rowIdx}>
            {selectable && rowIdx === 0 && (
              <th style={{ width: 36 }} rowSpan={maxDepth}>
                <input type="checkbox" checked={sortedData.length > 0 && checkedRows.length === sortedData.length} onChange={handleToggleAll} />
              </th>
            )}
            {cells.map((cell) => (
              <th
                key={cell.key}
                colSpan={cell.colSpan > 1 ? cell.colSpan : undefined}
                rowSpan={cell.rowSpan > 1 ? cell.rowSpan : undefined}
                style={cell.isLeaf ? leafThStyle(cell) : (cell.width ? { width: cell.width } : undefined)}
                onClick={cell.isLeaf ? () => handleSort(cell.key) : undefined}
              >
                {cell.label}
                {cell.isLeaf && sortIndicator(cell.key)}
                {cell.subLabel && (
                  <>
                    <br />
                    <span className="table-sublabel">{cell.subLabel}</span>
                  </>
                )}
              </th>
            ))}
          </tr>
        ))}
      </>
    );
  };

  const showPagination = !scrollable && displayTotalPages > 1;

  return (
    <div className="data-table-section" style={style}>
      {(title || count !== undefined || showRowActions) && (
        <div className="section-title">
          <div>
            {title && <span>{title}</span>}
            <span className="record-count">[총 {(count ?? 0).toLocaleString()} 건]</span>
          </div>
          {showRowActions && (
            <div style={{ display: 'flex', gap: 4 }}>
              <button type="button" className="btn btn-primary btn-sm" onClick={onAddRow}>행추가</button>
              <button type="button" className="btn btn-danger btn-sm" onClick={() => onDeleteRows?.(checkedRows)}>행삭제</button>
            </div>
          )}
        </div>
      )}
      <div className="data-table-wrapper" style={scrollable ? { maxHeight: scrollMaxHeight ?? 'calc(100vh - 260px)', overflow: 'auto' } : undefined}>
        <table className="data-table" style={{ ...(scrollable ? { position: 'relative' } : {}), ...tableStyle }}>
          <thead style={scrollable ? { position: 'sticky', top: 0, zIndex: 1 } : undefined}>{renderHeaderRows()}</thead>
          <tbody>
            {displayData.length === 0 ? (
              <tr>
                <td colSpan={leafColumns.length + (selectable ? 1 : 0)}>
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
                    {selectable && (
                      <td style={{ width: 36, textAlign: 'center' }}>
                        <input type="checkbox" checked={checkedRows.includes(globalIndex)} onChange={() => handleToggleRow(globalIndex)} />
                      </td>
                    )}
                    {leafColumns.map((col) => {
                      const val = row[col.key];
                      const isNeg = typeof val === 'number' && val < 0;
                      const cellText = formatCellValue(val);
                      return (
                        <td
                          key={col.key}
                          onDoubleClick={() => handleCellDoubleClick(val)}
                          title={col.render ? undefined : cellText}
                          style={{
                            width: col.width || undefined,
                            maxWidth: col.width || undefined,
                            textAlign: col.align || 'center',
                            // 칸을 넘는 데이터는 ...으로 표기 (table-layout:fixed 기준)
                            overflow: 'hidden',
                            textOverflow: 'ellipsis',
                            whiteSpace: 'nowrap',
                            ...(isNeg ? { color: '#e53935' } : {}),
                          }}
                        >
                          {col.render ? col.render(val, row, globalIndex) : cellText}
                        </td>
                      );
                    })}
                  </tr>
                );
              })
            )}
          </tbody>
          {computedFooter && safeData.length > 0 && (
            <tfoot style={scrollable ? { position: 'sticky', bottom: -2, zIndex: 1 } : undefined}>
              <tr>
                {selectable && <td style={{ width: 36 }} />}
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
      {toastVisible && (
        <div style={{
          position: 'fixed', bottom: 32, left: '50%', transform: 'translateX(-50%)',
          background: '#323232', color: '#fff', padding: '8px 20px',
          borderRadius: 6, fontSize: 13, zIndex: 9999, pointerEvents: 'none',
        }}>
          복사되었습니다
        </div>
      )}
    </div>
  );
}
