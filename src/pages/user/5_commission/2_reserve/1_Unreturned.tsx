
import { useState } from 'react';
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
  { key: 'unrecoveredDate', label: '미환수일자', width: 80 },
  { key: 'previousDayAmount', label: '전일금액', width: 85, align: 'right' as const },
  { key: 'refundAmount', label: '환수금액', width: 85, align: 'right' as const },
  { key: 'currentDayAmount', label: '당일금액', width: 85, align: 'right' as const },
  { key: 'remarks', label: '비고', width: 120 },
];

const detailColumns = [
  { key: 'unrecoveredDate', label: '미환수일자', width: 80 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'businessType', label: '업무구분', width: 65 },
  { key: 'previousDayAmount', label: '전일금액', width: 80, align: 'right' as const },
  { key: 'refundAmount', label: '환수금액', width: 80, align: 'right' as const },
  { key: 'currentDayAmount', label: '당일금액', width: 80, align: 'right' as const },
  { key: 'remarks', label: '비고', width: 120 },
];

export default function Unreturned() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [summaryData, setSummaryData] = useState<any[]>([]);
  const [summaryTotalCount, setSummaryTotalCount] = useState(0);
  const [detailData, setDetailData] = useState<any[]>([]);
  const [detailTotalCount, setDetailTotalCount] = useState(0);
  const [baseDate, setBaseDate] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const fetchData = () => {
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

  const handleSearch = () => {
    setDetailData([]);
    setDetailTotalCount(0);
    fetchData();
  };

  const handleRowClick = (row: any) => {
    if (!row.employeeCode) return;
    commissionApi.getUnreturned({
      employeeCode: row.employeeCode,
      page: 0,
      size: 10000,
    }).then((res) => {
      const result = res.data?.content ?? res.data ?? [];
      const items = Array.isArray(result) ? result : [];
      setDetailData(items);
      setDetailTotalCount(items.length);
    });
  };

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
      <DataTable columns={summaryColumns} data={summaryData} title="미환수관리(요약)" totalCount={summaryTotalCount} onRowClick={handleRowClick} />
      <DataTable columns={detailColumns} data={detailData} title="미환수관리(상세)" totalCount={detailTotalCount} />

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
