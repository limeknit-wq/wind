
import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, DateFilter, DateRangeFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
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

export default function Unreturned() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [summaryData, setSummaryData] = useState<any[]>([]);
  const [allDetails, setAllDetails] = useState<any[]>([]); // summary와 함께 받아온 전체 상세 row
  const [baseDate, setBaseDate] = useState(getToday());
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const [detailStartDate, setDetailStartDate] = useState('');
  const [detailEndDate, setDetailEndDate] = useState('');
  const [selectedEmployeeCode, setSelectedEmployeeCode] = useState<string | null>(null);

  const fetchData = () => {
    setSelectedEmployeeCode(null);
    commissionApi.getUnreturned({
      storeCode: getStoreCode(orgValues),
      unrecoveredDate: baseDate?.replace(/-/g, '') || undefined,
      employeeCode: employeeCode || undefined,
      page: 0,
      size: 10000,
    }).then((res) => {
      const data = res.data as any;
      const items = Array.isArray(data?.content) ? data.content : Array.isArray(data) ? data : [];
      setSummaryData(items);
      // 상세 row도 함께 저장
      console.log('[미환수] res.data keys:', Object.keys(data || {}));
      console.log('[미환수] res.data.details type:', typeof data?.details, 'isArray:', Array.isArray(data?.details), 'length:', data?.details?.length);
      const details = Array.isArray(data?.details) ? data.details : [];
      console.log('[미환수] summary:', items.length, '건, details:', details.length, '건');
      setAllDetails(details);
    });
  };

  const handleSearch = () => fetchData();

  const handleRowClick = (row: any) => {
    console.log('[미환수] 행 클릭:', row.employeeCode, row.employeeName, 'allDetails:', allDetails.length);
    if (!row.employeeCode) return;
    setSelectedEmployeeCode(row.employeeCode);
    setDetailStartDate('');
    setDetailEndDate('');
  };

  // 사원 클릭 또는 기간 필터에 따라 상세 데이터 필터링 (API 호출 없음)
  const detailData = useMemo(() => {
    console.log('[미환수] detailData 계산 - selected:', selectedEmployeeCode, 'allDetails:', allDetails.length);
    if (!selectedEmployeeCode && !detailStartDate) return [];
    let filtered = allDetails;
    if (selectedEmployeeCode) {
      filtered = filtered.filter((r: any) => r.employeeCode === selectedEmployeeCode);
    }
    if (detailStartDate) {
      const start = detailStartDate.replace(/-/g, '');
      filtered = filtered.filter((r: any) => (r.unrecoveredDate || '') >= start);
    }
    if (detailEndDate) {
      const end = detailEndDate.replace(/-/g, '');
      filtered = filtered.filter((r: any) => (r.unrecoveredDate || '') <= end);
    }
    return filtered;
  }, [allDetails, selectedEmployeeCode, detailStartDate, detailEndDate]);

  // 요약 합계
  const summaryFooter = useMemo(() => {
    if (summaryData.length === 0) return undefined;
    return {
      headquartersName: '', branchName: '', subBranchName: '',
      employeeCode: '합계', employeeName: '', businessType: '',
      count: summaryData.reduce((s: number, r: any) => s + (r.count || 0), 0),
      previousDayAmount: summaryData.reduce((s: number, r: any) => s + (r.previousDayAmount || 0), 0),
      refundAmount: summaryData.reduce((s: number, r: any) => s + (r.refundAmount || 0), 0),
      currentDayAmount: summaryData.reduce((s: number, r: any) => s + (r.currentDayAmount || 0), 0),
    };
  }, [summaryData]);

  // 상세 합계
  const detailFooter = useMemo(() => {
    if (detailData.length === 0) return undefined;
    return {
      unrecoveredDate: '합계', employeeCode: '', employeeName: '', businessType: '',
      previousDayAmount: detailData.reduce((s: number, r: any) => s + (r.previousDayAmount || 0), 0),
      refundAmount: detailData.reduce((s: number, r: any) => s + (r.refundAmount || 0), 0),
      currentDayAmount: detailData.reduce((s: number, r: any) => s + (r.currentDayAmount || 0), 0),
      remarks: '',
    };
  }, [detailData]);

  // 전체사원조회: 선택 해제 + 기간 필터만 적용
  const handleAllEmployeeSearch = () => {
    if (!detailStartDate || !detailEndDate) { alert('기간을 선택해주세요.'); return; }
    setSelectedEmployeeCode(null);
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

      <BasicTable
        columns={summaryColumns}
        data={summaryData}
        title="미환수 내역"
        height={200}
        onRowClick={handleRowClick}
        footerData={summaryFooter}
      />

      <div className="filter-area" style={{ display: 'flex', alignItems: 'center', gap: '6px', flexWrap: 'wrap', padding: '8px 12px', marginTop: '12px' }}>
        <DateRangeFilter
          startDate={detailStartDate}
          endDate={detailEndDate}
          onStartDateChange={setDetailStartDate}
          onEndDateChange={setDetailEndDate}
          quickButtons={['당일', '당월', '전월', '전전월', '전체']}
        />
        <div style={{ flex: 1 }} />
        <button className="btn-sm btn-outline-secondary" onClick={handleAllEmployeeSearch}>전체사원조회</button>
        <button className="btn-sm btn-outline-secondary" onClick={() => {
          if (detailData.length > 0) exportToExcel(detailData, detailColumns, '미환수상세');
        }}>엑셀다운로드</button>
      </div>

      <BasicTable
        columns={detailColumns}
        data={detailData}
        title="미환수 상세내역"
        height={300}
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
