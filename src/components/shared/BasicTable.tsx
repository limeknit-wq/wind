import DataTable from './DataTable';

const DEFAULT_HEIGHT = 320;

interface BasicTableProps {
  columns: { key: string; label: string; width?: number; align?: 'left' | 'center' | 'right'; children?: any[] }[];
  data: any[];
  title?: string;
  height?: number;
  pageSize?: number;
  sortable?: boolean;
  onRowClick?: (row: any, index: number) => void;
  selectedIndex?: number;
  /** 테이블 마지막 합계행 — 컬럼 key에 맞춰 값 전달 */
  footerData?: Record<string, any>;
}

/** 고정 높이 테이블 (데이터 많으면 스크롤, 적어도 높이 유지) + 합계행 */
export default function BasicTable({
  columns,
  data,
  title,
  height = DEFAULT_HEIGHT,
  pageSize = 100,
  sortable = true,
  onRowClick,
  selectedIndex,
  footerData,
}: BasicTableProps) {
  // 컬럼 width 합계로 테이블 최소 너비 고정 — 내용에 따라 컬럼 크기 변동 방지
  const flatCols = columns.flatMap(c => c.children ? c.children : [c]);
  const totalWidth = flatCols.reduce((sum, c) => sum + (c.width || 100), 0);

  return (
    <DataTable
      columns={columns}
      data={data}
      title={title}
      totalCount={data.length}
      pageSize={pageSize}
      sortable={sortable}
      scrollable
      scrollMaxHeight={height}
      style={{ height, paddingBottom: 0, overflow: 'hidden' }}
      tableStyle={{ minWidth: totalWidth, tableLayout: 'fixed' }}
      onRowClick={onRowClick}
      selectedIndex={selectedIndex}
      footerData={footerData}
    />
  );
}
