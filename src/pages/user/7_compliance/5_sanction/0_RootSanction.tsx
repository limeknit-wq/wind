
import { useState, useEffect, useCallback} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput , getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import { SANCTION_TYPE_OPTIONS, SANCTION_STATUS_OPTIONS } from '../../../../constants/options';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'serialNumber', label: '일련번호' },
  { key: 'receptionDate', label: '접수일' },
  { key: 'colUnnamed', label: '구분' },
  { key: 'sanctionCategory', label: '제재종류' },
  { key: 'classification', label: '분류' },
  { key: 'detail', label: '상세' },
  { key: 'sanctionDetailType', label: '제재유형상세' },
  { key: 'relatedEmployeeCode', label: '관련사원코드' },
  { key: 'remarks', label: '비고' },
];

export default function RootSanction() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [sanctionType, setSanctionType] = useState('');
  const [sanctionStatus, setSanctionStatus] = useState('');

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const res = await complianceApi.getSanctions({
      storeCode: getStoreCode(orgValues),
        sanctionCategory: sanctionType || undefined,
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
  }, [page, sanctionType]);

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
          <DateRangeFilter label="제재기간" />
          <SelectFilter label="제재종류" options={SANCTION_TYPE_OPTIONS} value={sanctionType} onChange={setSanctionType} />
          <SelectFilter label="상태" options={SANCTION_STATUS_OPTIONS} value={sanctionStatus} onChange={setSanctionStatus} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="루트 제재등록관리" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); }} />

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
