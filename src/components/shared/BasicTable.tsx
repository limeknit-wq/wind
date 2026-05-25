import DataTable from './DataTable';

type DataTableProps = React.ComponentProps<typeof DataTable>;

interface BasicTableProps extends Omit<DataTableProps, 'scrollMaxHeight'> {
  /** 고정 높이 (지정 시 자동으로 scrollable 모드) */
  height?: number;
}

const DEFAULT_HEIGHT = 320;

export default function BasicTable({
  columns,
  data,
  height,
  scrollable: scrollableProp,
  pageSize = 100,
  sortable = true,
  style,
  tableStyle,
  ...rest
}: BasicTableProps) {
  const flatCols = columns.flatMap((c: any) => c.children ? c.children : [c]);
  const totalWidth = flatCols.reduce((sum: number, c: any) => sum + (c.width || 100), 0);

  // height가 명시되면 자동 scrollable, 아니면 전달값 존중
  const isScrollable = scrollableProp ?? (height != null);
  const effectiveHeight = height ?? DEFAULT_HEIGHT;

  return (
    <DataTable
      columns={columns}
      data={data}
      pageSize={pageSize}
      sortable={sortable}
      scrollable={isScrollable || undefined}
      scrollMaxHeight={isScrollable ? effectiveHeight : undefined}
      style={{
        ...(isScrollable ? { height: effectiveHeight, paddingBottom: 0, overflow: 'hidden' } : {}),
        ...style,
      }}
      tableStyle={{ minWidth: totalWidth, tableLayout: 'fixed', ...tableStyle }}
      {...rest}
    />
  );
}
