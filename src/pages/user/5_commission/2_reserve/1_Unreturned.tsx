
import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const summaryColumns = [
  { key: 'headquartersName', label: '사업단명', width: 90 },
  { key: 'branchName', label: '본부명', width: 90 },
  { key: 'subBranchName', label: '지점명', width: 90 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'businessType', label: '업무구분', width: 65 },
  { key: 'count', label: '건수', width: 55, align: 'right' as const },
  { key: 'previousDayAmount', label: '전월금액', width: 95, align: 'right' as const },
  { key: 'refundAmount', label: '당월환수금액', width: 105, align: 'right' as const },
  { key: 'currentDayAmount', label: '당월미환수잔액', width: 115, align: 'right' as const },
];

const detailColumns = [
  { key: 'unrecoveredDate', label: '미환수일자', width: 85 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'businessType', label: '업무구분', width: 65 },
  { key: 'previousDayAmount', label: '전일금액', width: 90, align: 'right' as const },
  { key: 'refundAmount', label: '환수금액', width: 90, align: 'right' as const },
  { key: 'currentDayAmount', label: '당일금액', width: 90, align: 'right' as const },
  { key: 'remarks', label: '비고', width: 150 },
];

function getToday(): string {
  const d = new Date();
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
}

function getDatePreset(preset: string): [string, string] {
  const now = new Date();
  const fmt = (d: Date) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
  const monthStart = (d: Date) => new Date(d.getFullYear(), d.getMonth(), 1);
  const monthEnd = (d: Date) => new Date(d.getFullYear(), d.getMonth() + 1, 0);
  switch (preset) {
    case '당일': return [fmt(now), fmt(now)];
    case '당월': return [fmt(monthStart(now)), fmt(monthEnd(now))];
    case '전월': { const p = new Date(now.getFullYear(), now.getMonth() - 1, 1); return [fmt(p), fmt(monthEnd(p))]; }
    case '전전월': { const pp = new Date(now.getFullYear(), now.getMonth() - 2, 1); return [fmt(pp), fmt(monthEnd(pp))]; }
    case '전체': return ['', ''];
    default: return ['', ''];
  }
}

export default function Unreturned() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [summaryData, setSummaryData] = useState<any[]>([]);
  const [summaryTotalCount, setSummaryTotalCount] = useState(0);
  const [detailData, setDetailData] = useState<any[]>([]);
  const [detailTotalCount, setDetailTotalCount] = useState(0);
  const [baseDate, setBaseDate] = useState(getToday());
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const [detailStartDate, setDetailStartDate] = useState('');
  const [detailEndDate, setDetailEndDate] = useState('');
  const [selectedEmployeeCode, setSelectedEmployeeCode] = useState<string | null>(null);

  const fetchData = () => {
    setDetailData([]);
    setDetailTotalCount(0);
    setSelectedEmployeeCode(null);
    commissionApi.getUnreturned({
      storeCode: getStoreCode(orgValues),
      unrecoveredDate: baseDate?.replace(/-/g, '') || undefined,
      employeeCode: employeeCode || undefined,
      page: 0,
      size: 10000,
    }).then((res) => {
      const result = res.data?.content ?? res.data ?? [];
      const items = Array.isArray(result) ? result : [];
      setSummaryData(items);
      setSummaryTotalCount(res.data?.totalElements ?? items.length);
    });
  };

  const fetchDetail = (empCode: string, start?: string, end?: string) => {
    commissionApi.getUnreturnedDetail({
      employeeCode: empCode,
      startDate: start?.replace(/-/g, '') || undefined,
      endDate: end?.replace(/-/g, '') || undefined,
      page: 0,
      size: 10000,
    }).then((res) => {
      const result = res.data?.content ?? res.data ?? [];
      const items = Array.isArray(result) ? result : [];
      setDetailData(items);
      setDetailTotalCount(res.data?.totalElements ?? items.length);
    });
  };

  const handleSearch = () => fetchData();

  const handleRowClick = (row: any) => {
    if (!row.employeeCode) return;
    setSelectedEmployeeCode(row.employeeCode);
    setDetailStartDate('');
    setDetailEndDate('');
    fetchDetail(row.employeeCode);
  };

  const handleDetailSearch = () => {
    if (!selectedEmployeeCode) return;
    fetchDetail(selectedEmployeeCode, detailStartDate, detailEndDate);
  };

  const handleDetailPreset = (preset: string) => {
    const [start, end] = getDatePreset(preset);
    setDetailStartDate(start);
    setDetailEndDate(end);
    if (selectedEmployeeCode) {
      fetchDetail(selectedEmployeeCode, start || undefined, end || undefined);
    }
  };

  const summaryFooter = useMemo(() => {
    if (summaryData.length === 0) return undefined;
    return {
      headquartersName: '', branchName: '', subBranchName: '',
      employeeCode: '', employeeName: '', businessType: '',
      count: summaryData.reduce((s: number, r: any) => s + (r.count || 0), 0),
      previousDayAmount: summaryData.reduce((s: number, r: any) => s + (r.previousDayAmount || 0), 0),
      refundAmount: summaryData.reduce((s: number, r: any) => s + (r.refundAmount || 0), 0),
      currentDayAmount: summaryData.reduce((s: number, r: any) => s + (r.currentDayAmount || 0), 0),
    };
  }, [summaryData]);

  const detailFooter = useMemo(() => {
    if (detailData.length === 0) return undefined;
    return {
      unrecoveredDate: '', employeeCode: '', employeeName: '', businessType: '',
      previousDayAmount: detailData.reduce((s: number, r: any) => s + (r.previousDayAmount || 0), 0),
      refundAmount: detailData.reduce((s: number, r: any) => s + (r.refundAmount || 0), 0),
      currentDayAmount: detailData.reduce((s: number, r: any) => s + (r.currentDayAmount || 0), 0),
      remarks: '',
    };
  }, [detailData]);

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv
        onCsvDownload={() => exportToCsv(summaryData, summaryColumns, '미환수관리')}
        onExcelDownload={() => exportToExcel(summaryData, summaryColumns, '미환수관리')}
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateFilter label="기준일자" value={baseDate} onChange={setBaseDate} />
          <span className="filter-label">사원</span>
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원코드" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={summaryColumns}
        data={summaryData}
        title="미환수 내역"
        totalCount={summaryTotalCount}
        onRowClick={handleRowClick}
        footerData={summaryFooter}
        maxHeight={320}
      />

      {/* 상세 필터 */}
      <div style={{ display: 'flex', alignItems: 'center', gap: '8px', margin: '12px 0 4px', flexWrap: 'wrap' }}>
        <span style={{ fontWeight: 'bold', fontSize: '14px' }}>미환수 상세내역</span>
        <span style={{ fontSize: '12px', color: '#666' }}>[총 {detailTotalCount} 건]</span>
        <div style={{ flex: 1 }} />
        <input type="date" value={detailStartDate} onChange={(e) => setDetailStartDate(e.target.value)}
          style={{ padding: '4px 6px', fontSize: '12px', border: '1px solid #ccc', borderRadius: '3px' }} />
        <span>~</span>
        <input type="date" value={detailEndDate} onChange={(e) => setDetailEndDate(e.target.value)}
          style={{ padding: '4px 6px', fontSize: '12px', border: '1px solid #ccc', borderRadius: '3px' }} />
        {['당일', '당월', '전월', '전전월', '전체'].map((preset) => (
          <button key={preset} onClick={() => handleDetailPreset(preset)}
            style={{ padding: '3px 8px', fontSize: '11px', cursor: 'pointer', border: '1px solid #aaa', borderRadius: '3px', background: '#f5f5f5' }}>
            {preset}
          </button>
        ))}
        <button onClick={handleDetailSearch} disabled={!selectedEmployeeCode}
          style={{ padding: '3px 10px', fontSize: '11px', cursor: 'pointer', border: '1px solid #aaa', borderRadius: '3px', background: '#e8e8e8' }}>
          조회
        </button>
        <button onClick={() => { if (detailData.length > 0) exportToExcel(detailData, detailColumns, '미환수상세'); }}
          style={{ padding: '3px 10px', fontSize: '11px', cursor: 'pointer', border: '1px solid #aaa', borderRadius: '3px', background: '#f5f5f5' }}>
          엑셀다운로드
        </button>
      </div>

      <DataTable
        columns={detailColumns}
        data={detailData}
        totalCount={detailTotalCount}
        footerData={detailFooter}
      />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setEmployeeCode(emp.employeeCode);
        }}
        title="사원 선택"
      />
    </div>
  );
}
