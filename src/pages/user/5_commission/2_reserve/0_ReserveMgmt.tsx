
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
  { key: 'centerName', label: '센터(팀)명', width: 90 },
  { key: 'teamName', label: '팀명', width: 75 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'accumulationType', label: '적립구분', width: 65 },
  { key: 'count', label: '건수', width: 55, align: 'right' as const },
  { key: 'previousMonthBalance', label: '전월잔액', width: 95, align: 'right' as const },
  { key: 'currentMonthBalance', label: '당월잔액', width: 95, align: 'right' as const },
];

const detailColumns = [
  { key: 'accumulationDate', label: '적립일자', width: 85 },
  { key: 'repaymentDate', label: '지급일자', width: 85 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'accumulationType', label: '적립구분', width: 65 },
  { key: 'previousMonthBalance', label: '전월잔액', width: 95, align: 'right' as const },
  { key: 'amount', label: '적립금액', width: 95, align: 'right' as const },
  { key: 'currentMonthBalance', label: '당월잔액', width: 95, align: 'right' as const },
  { key: 'remarks', label: '비고', width: 150 },
];

function getToday(): string {
  const d = new Date();
  const yyyy = d.getFullYear();
  const mm = String(d.getMonth() + 1).padStart(2, '0');
  const dd = String(d.getDate()).padStart(2, '0');
  return `${yyyy}-${mm}-${dd}`;
}

function getDatePreset(preset: string): [string, string] {
  const now = new Date();
  const fmt = (d: Date) => {
    return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
  };
  const monthStart = (d: Date) => new Date(d.getFullYear(), d.getMonth(), 1);
  const monthEnd = (d: Date) => new Date(d.getFullYear(), d.getMonth() + 1, 0);

  switch (preset) {
    case '당일': return [fmt(now), fmt(now)];
    case '당월': return [fmt(monthStart(now)), fmt(monthEnd(now))];
    case '전월': {
      const prev = new Date(now.getFullYear(), now.getMonth() - 1, 1);
      return [fmt(prev), fmt(monthEnd(prev))];
    }
    case '전전월': {
      const pprev = new Date(now.getFullYear(), now.getMonth() - 2, 1);
      return [fmt(pprev), fmt(monthEnd(pprev))];
    }
    case '전체': return ['', ''];
    default: return ['', ''];
  }
}

export default function ReserveMgmt() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [summaryData, setSummaryData] = useState<any[]>([]);
  const [summaryTotalCount, setSummaryTotalCount] = useState(0);
  const [detailData, setDetailData] = useState<any[]>([]);
  const [detailTotalCount, setDetailTotalCount] = useState(0);
  const [baseDate, setBaseDate] = useState(getToday());
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  // 상세 필터 상태
  const [detailStartDate, setDetailStartDate] = useState('');
  const [detailEndDate, setDetailEndDate] = useState('');
  const [selectedEmployee, setSelectedEmployee] = useState<{ code: string; type: string } | null>(null);

  const fetchData = () => {
    setDetailData([]);
    setDetailTotalCount(0);
    setSelectedEmployee(null);
    commissionApi.getReserve({
      storeCode: getStoreCode(orgValues),
      accumulationDate: baseDate?.replace(/-/g, '') || undefined,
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

  const fetchDetail = (empCode: string, accType?: string, start?: string, end?: string) => {
    commissionApi.getReserveDetail({
      employeeCode: empCode,
      accumulationType: accType || undefined,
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

  const handleSearch = () => {
    fetchData();
  };

  const handleRowClick = (row: any) => {
    if (!row.employeeCode) return;
    setSelectedEmployee({ code: row.employeeCode, type: row.accumulationType });
    setDetailStartDate('');
    setDetailEndDate('');
    fetchDetail(row.employeeCode, row.accumulationType);
  };

  const handleDetailSearch = () => {
    if (!selectedEmployee) return;
    fetchDetail(selectedEmployee.code, selectedEmployee.type, detailStartDate, detailEndDate);
  };

  const handleDetailPreset = (preset: string) => {
    const [start, end] = getDatePreset(preset);
    setDetailStartDate(start);
    setDetailEndDate(end);
    if (selectedEmployee) {
      fetchDetail(selectedEmployee.code, selectedEmployee.type,
        start?.replace(/-/g, '') ? start : undefined,
        end?.replace(/-/g, '') ? end : undefined);
    }
  };

  // 요약 합계행
  const summaryFooter = useMemo(() => {
    if (summaryData.length === 0) return undefined;
    return {
      headquartersName: '',
      branchName: '',
      subBranchName: '',
      centerName: '',
      teamName: '',
      employeeCode: '',
      employeeName: '',
      accumulationType: '',
      count: summaryData.reduce((sum: number, r: any) => sum + (r.count || 0), 0),
      previousMonthBalance: summaryData.reduce((sum: number, r: any) => sum + (r.previousMonthBalance || 0), 0),
      currentMonthBalance: summaryData.reduce((sum: number, r: any) => sum + (r.currentMonthBalance || 0), 0),
    };
  }, [summaryData]);

  // 상세 합계행
  const detailFooter = useMemo(() => {
    if (detailData.length === 0) return undefined;
    return {
      accumulationDate: '',
      repaymentDate: '',
      employeeCode: '',
      employeeName: '',
      accumulationType: '',
      previousMonthBalance: '',
      amount: detailData.reduce((sum: number, r: any) => sum + (r.amount || 0), 0),
      currentMonthBalance: '',
      remarks: '',
    };
  }, [detailData]);

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv
        onCsvDownload={() => exportToCsv(summaryData, summaryColumns, '적립금관리')}
        onExcelDownload={() => exportToExcel(summaryData, summaryColumns, '적립금관리')}
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateFilter label="기준일자" value={baseDate} onChange={setBaseDate} />
          <span className="filter-label">사원</span>
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원코드" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>

      <p style={{ fontSize: '12px', color: '#666', margin: '4px 0 8px' }}>
        ※ 상세내역 - "전체사원조회"는 상단의 선택한 조직과 하단의 기간을 기준으로 상세내역이 모두 조회됩니다.
      </p>

      <DataTable
        columns={summaryColumns}
        data={summaryData}
        title="적립금 내역"
        totalCount={summaryTotalCount}
        onRowClick={handleRowClick}
        footerData={summaryFooter}
        maxHeight={320}
      />

      {/* 상세 필터 */}
      <div style={{ display: 'flex', alignItems: 'center', gap: '8px', margin: '12px 0 4px', flexWrap: 'wrap' }}>
        <span style={{ fontWeight: 'bold', fontSize: '14px' }}>적립금 상세내역</span>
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
        <button onClick={handleDetailSearch} disabled={!selectedEmployee}
          style={{ padding: '3px 10px', fontSize: '11px', cursor: 'pointer', border: '1px solid #aaa', borderRadius: '3px', background: '#e8e8e8' }}>
          조회
        </button>
        <button onClick={() => {
          if (detailData.length > 0) exportToExcel(detailData, detailColumns, '적립금상세');
        }}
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
