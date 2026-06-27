import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter, TextFilter, DateRangeFilter } from '../../../../components/shared/FilterField';
import { systemApi, type ExcelLog } from '../../../../api/9_system';
import './admin-system.css';

/* ── 작업구분 ── */
const JOB_TYPE_OPTIONS = [
  { value: '', label: '전체' },
  { value: '업로드', label: '업로드' },
  { value: '다운로드', label: '다운로드' },
];

/* ── 처리상태 ── */
const STATUS_OPTIONS = [
  { value: '', label: '전체' },
  { value: '성공', label: '성공' },
  { value: '실패', label: '실패' },
  { value: '처리중', label: '처리중' },
];

function statusBadgeClass(status: string): string {
  switch (status) {
    case '성공': return 'sys-badge sys-badge--success';
    case '처리중': return 'sys-badge sys-badge--warning';
    case '실패': return 'sys-badge sys-badge--danger';
    default: return 'sys-badge sys-badge--neutral';
  }
}

const columns = [
  { key: 'jobDate', label: '작업일시', width: 150 },
  { key: 'jobType', label: '구분', width: 80 },
  { key: 'menuName', label: '메뉴/기능', width: 180, align: 'left' as const },
  { key: 'fileName', label: '파일명', width: 220, align: 'left' as const },
  { key: 'rowCount', label: '처리건수', width: 90, align: 'right' as const },
  {
    key: 'status',
    label: '상태',
    width: 80,
    render: (v: string) => <span className={statusBadgeClass(v)}>{v || '-'}</span>,
  },
  { key: 'userName', label: '사용자', width: 90 },
  { key: 'storeName', label: '소속', width: 120 },
  { key: 'message', label: '결과메시지', width: 220, align: 'left' as const },
];

export default function ExcelLog() {
  const [jobType, setJobType] = useState('');
  const [status, setStatus] = useState('');
  const [keyword, setKeyword] = useState('');
  const [startDate, setStartDate] = useState('2000-01-01');
  const [endDate, setEndDate] = useState('9999-12-31');

  const [data, setData] = useState<ExcelLog[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = useCallback(async () => {
    try {
      const res = await systemApi.getExcelLogs({
        jobType: jobType || undefined,
        status: status || undefined,
        keyword: keyword || undefined,
        startDate: startDate || undefined,
        endDate: endDate || undefined,
      });
      const list = Array.isArray(res.data) ? res.data : [];
      setData(list);
      setTotalCount(list.length);
    } catch {
      setData([]);
      setTotalCount(0);
    }
  }, [jobType, status, keyword, startDate, endDate]);

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <SelectFilter label="작업구분" options={JOB_TYPE_OPTIONS} value={jobType} onChange={setJobType} />
          <SelectFilter label="상태" options={STATUS_OPTIONS} value={status} onChange={setStatus} />
          <TextFilter label="검색어" value={keyword} onChange={setKeyword} placeholder="파일명/사용자" />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="작업일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={data}
        title="엑셀 업로드/다운로드 이력"
        totalCount={totalCount}
      />
    </div>
  );
}
