import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, RadioFilter, DateRangeFilter, CheckboxFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'businessUnitCode', label: '사업단', width: 80 },
  { key: 'headquartersCode', label: '본부', width: 80 },
  { key: 'subBranchCode', label: '지점', width: 80 },
  { key: 'teamCode', label: '센터(팀)', width: 80 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'rankCode', label: '직급', width: 60 },
  { key: 'joinDate', label: '입사일', width: 90 },
  { key: 'employmentType', label: '재적구분', width: 70 },
  { key: 'resignDate', label: '퇴사일', width: 90 },
];

export default function EmployeeStatus() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [closedIncluded, setClosedIncluded] = useState(false);
  const [employmentType, setEmploymentType] = useState('전체');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');

  const fetchData = (page = 0) => {
    hrApi.getEmployeeStatus({
      storeCode: getStoreCode(orgValues),
      resignedYn: employmentType === '재직' ? 'N' : employmentType === '퇴직' ? 'Y' : undefined,
      dateFrom: startDate ? startDate.replace(/-/g, '') : undefined,
      dateTo: endDate ? endDate.replace(/-/g, '') : undefined,
      page,
      size: 20,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setData(Array.isArray(items) ? items : []);
      setTotalCount(result.totalElements ?? (Array.isArray(items) ? items.length : 0));
      setTotalPages(Math.ceil((result.totalElements ?? (Array.isArray(items) ? items.length : 0)) / 20));
      setCurrentPage(page);
    });
  };

  const handleSearch = () => {
    fetchData(0);
  };

  const handlePageChange = (page: number) => {
    fetchData(page);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <CheckboxFilter label="폐쇄조직포함" checked={closedIncluded} onChange={setClosedIncluded} />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="재적구분" value={employmentType} onChange={setEmploymentType} options={['전체', '재직', '퇴직']} />
          <DateRangeFilter label="입사기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="사원현황조회"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
