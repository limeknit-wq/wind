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
}: DataTableProps) {
  const safeData: any[] = Array.isArray(data) ? data : (data as any)?.content ?? [];
  const count = totalCount !== undefined ? totalCount : safeData.length;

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

  // Determine if we have any grouped headers
  const hasGroupedHeaders = columns.some((col) => col.children && col.children.length > 0);

  const renderHeaderRows = () => {
    if (!hasGroupedHeaders) {
      // Single header row
      return (
        <tr>
          {columns.map((col) => (
            <th key={col.key} style={col.width ? { width: col.width } : undefined}>
              {col.label}
              {col.subLabel && (
                <>
                  <br />
                  <span style={{ fontWeight: 400, fontSize: '10.5px', color: 'var(--text-secondary)' }}>
                    {col.subLabel}
                  </span>
                </>
              )}
            </th>
          ))}
        </tr>
      );
    }

    // Two header rows for grouped columns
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
                      <span style={{ fontWeight: 400, fontSize: '10.5px', color: 'var(--text-secondary)' }}>
                        {col.subLabel}
                      </span>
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
                    <span style={{ fontWeight: 400, fontSize: '10.5px', color: 'var(--text-secondary)' }}>
                      {col.subLabel}
                    </span>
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

  return (
    <div className="data-table-section">
      {(title || count !== undefined) && (
        <div className="section-title">
          {title && <span>{title}</span>}
          <span className="record-count">[총 {(count ?? 0).toLocaleString()} 건]</span>
        </div>
      )}
      <div className="data-table-wrapper">
        <table className="data-table">
          <thead>{renderHeaderRows()}</thead>
          <tbody>
            {safeData.length === 0 ? (
              <tr>
                <td colSpan={leafColumns.length}>
                  <div className="no-data">{noDataText}</div>
                </td>
              </tr>
            ) : (
              safeData.map((row, rowIndex) => (
                <tr
                  key={rowIndex}
                  className={selectedIndex === rowIndex ? 'selected' : undefined}
                  onClick={() => onRowClick?.(row, rowIndex)}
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
                      {row[col.key] !== undefined && row[col.key] !== null
                        ? String(row[col.key])
                        : ''}
                    </td>
                  ))}
                </tr>
              ))
            )}
          </tbody>
          {footerData && safeData.length > 0 && (
            <tfoot>
              <tr>
                {leafColumns.map((col) => (
                  <td key={col.key}>
                    {footerData[col.key] !== undefined && footerData[col.key] !== null
                      ? String(footerData[col.key])
                      : ''}
                  </td>
                ))}
              </tr>
            </tfoot>
          )}
        </table>
      </div>
    </div>
  );
}
