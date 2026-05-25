
import { useState, useEffect, useCallback} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput , getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import { RMS_GRADE_OPTIONS } from '../../../../constants/options';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'applyMonth', label: '적용년월' },
  { key: 'employeeCode', label: '사원코드' },
  { key: 'employeeName', label: '사원명' },
  { key: 'evaluationGrade', label: 'RMS등급' },
  { key: 'riskTotal', label: '위험총점' },
  { key: 'baseRisk', label: '기본위험' },
  { key: 'residualRisk', label: '잔여위험' },
  { key: 'termWholeLife', label: '정기/종신' },
  { key: 'lifeNonLifeTotal', label: '생손보합계' },
  { key: 'overdueRate', label: '연체율' },
  { key: 'overdue', label: '연체' },
  { key: 'nonMaintenanceTotal', label: '비유지합계' },
  { key: 'nonMaintenanceRateWeight', label: '비유지율가중치' },
  { key: 'endDateRatio', label: '소멸율' },
  { key: 'endDateWeight', label: '소멸가중치' },
  { key: 'tenureMonths', label: '재직개월' },
  { key: 'tenureMonthWeight', label: '재직가중치' },
  { key: 'guaranteeAmount', label: '보증금액' },
  { key: 'previousMonthManagementYn', label: '전월관리여부' },
];

export default function Result() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [rmsGrade, setRmsGrade] = useState('');

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const res = await complianceApi.getRmsResults({
      storeCode: getStoreCode(orgValues),
        page: fetchPage ?? page,
        size: 20,
      });
      const result = res.data as any;
      const content = result?.content ?? [];
      setData(content);
      setTotalCount(result?.totalElements ?? content.length);
      setTotalPages(result?.totalPages ?? 1);
    } catch {
      setData([]);
      setTotalCount(0);
      setTotalPages(0);
    }
  }, [page]);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  const handleSearch = () => {
    setPage(0);
    fetchData(0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="평가기간" />
          <SelectFilter label="RMS등급" options={RMS_GRADE_OPTIONS} value={rmsGrade} onChange={setRmsGrade} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="결과조회" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); }} />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setEmployeeCode(emp.employeeCode);
          setEmployeeName(emp.employeeName);
        }}
        title="사원 선택"
      />
    </div>
  );
}
