
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput , getStoreCode } from '../../../../components/shared/FilterField';
import { EDUCATION_TYPE_OPTIONS, COMPLETION_STATUS_OPTIONS } from '../../../../constants/options';
import { hrApi } from '../../../../api/2_hr';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'empCode', label: '사원코드' },
  { key: 'empName', label: '사원명' },
  { key: 'buName', label: '사업단' },
  { key: 'eduType', label: '교육종류' },
  { key: 'isCompleted', label: '이수여부' },
  { key: 'completionDate', label: '이수일' },
];

export default function AgentMandatoryEdu() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = async (page: number) => {
    try {
      const res = await hrApi.getMandatoryEducation({ storeCode: getStoreCode(orgValues), page, size: 20 });
      setData(res.data.content || []);
      setTotalCount(res.data.totalElements || 0);
      setTotalPages(res.data.totalPages || 0);
      setCurrentPage(page);
    } catch (e) {
      console.error(e);
    }
  };

  const handleSearch = () => fetchData(0);
  const handlePageChange = (page: number) => fetchData(page);

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="조회기간" />
          <SelectFilter label="교육종류" options={EDUCATION_TYPE_OPTIONS} />
          <SelectFilter label="이수여부" options={COMPLETION_STATUS_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>
      <BasicTable
        columns={columns}
        data={data}
        title="설계사대상의무교육 추가교육"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />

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
