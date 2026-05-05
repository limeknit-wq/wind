import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, RadioFilter, DateRangeFilter, CheckboxFilter, SelectFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'businessUnitName', label: '사업단명', width: 90 },
  { key: 'headquartersName', label: '본부명', width: 90 },
  { key: 'branchName', label: '지점명', width: 100 },
  { key: 'centerName', label: '센터명', width: 80 },
  { key: 'teamName', label: '팀명', width: 80 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'rankCode', label: '직급', width: 50 },
  { key: 'employeeType', label: '사원구분', width: 70 },
  { key: 'positionName', label: '직책', width: 60 },
  { key: 'joinDate', label: '입사일', width: 90 },
  { key: 'resignDate', label: '퇴사일', width: 90 },
  { key: 'employmentType', label: '재적구분', width: 70 },
  { key: 'mobile', label: '휴대폰', width: 120 },
];

export default function EmployeeStatus() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [closedIncluded, setClosedIncluded] = useState(false);
  const [employmentType, setEmploymentType] = useState('전체');
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [dateType, setDateType] = useState('join');

  const fetchData = (page = 0) => {
    hrApi.getEmployeeStatus({
      storeCode: getStoreCode(orgValues),
      resignedYn: employmentType === '재직' ? 'N' : employmentType === '퇴직' ? 'Y' : undefined,
      dateFrom: startDate ? startDate.replace(/-/g, '') : undefined,
      dateTo: endDate ? endDate.replace(/-/g, '') : undefined,
      dateType: dateType || undefined,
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
          <SelectFilter label="조회일자구분" value={dateType} onChange={setDateType} options={[{label: '입사일', value: 'join'}, {label: '퇴사일', value: 'resignation'}]} width={100} />
          <DateRangeFilter label="조회기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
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
