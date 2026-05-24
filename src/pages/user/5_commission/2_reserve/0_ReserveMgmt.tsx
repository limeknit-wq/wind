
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
      // SP: 적립일자 내림차순 정렬
      items.sort((a: any, b: any) => (b.accumulationDate || '').localeCompare(a.accumulationDate || ''));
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

      <BasicTable
        columns={summaryColumns}
        data={summaryData}
        title="적립금 내역"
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
        <button className="btn-sm btn-outline-secondary" onClick={() => {
          const sc = getStoreCode(orgValues);
          if (!detailStartDate || !detailEndDate) { alert('기간을 선택해주세요.'); return; }
          commissionApi.getReserveDetail({
            storeCode: sc || undefined,
            startDate: detailStartDate.replace(/-/g, ''),
            endDate: detailEndDate.replace(/-/g, ''),
            page: 0, size: 10000,
          }).then((res) => {
            const result = res.data?.content ?? res.data ?? [];
            const items = Array.isArray(result) ? result : [];
            items.sort((a: any, b: any) => (b.accumulationDate || '').localeCompare(a.accumulationDate || ''));
            setDetailData(items);
            setDetailTotalCount(res.data?.totalElements ?? items.length);
          });
        }}>전체사원조회</button>
        <button className="btn-sm btn-outline-secondary" onClick={() => {
          if (detailData.length > 0) exportToExcel(detailData, detailColumns, '적립금상세');
        }}>엑셀다운로드</button>
      </div>

      <BasicTable
        columns={detailColumns}
        data={detailData}
        title="적립금 상세내역"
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
