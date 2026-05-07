import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, DateRangeFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { SearchIcon } from '../../../../components/shared/icons';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'birthDate', label: '생년월일', width: 80 },
  { key: 'associationUniqueNumber', label: '고유번호', width: 90 },
  { key: 'joinDate', label: '입사일자', width: 80 },
  { key: 'resignDate', label: '퇴사일자', width: 80 },
  { key: 'employeeType', label: '사원구분', width: 70 },
  { key: 'employmentType', label: '재직구분', width: 70 },
  { key: 'rankName', label: '직급명', width: 70 },
  { key: 'mobile', label: '핸드폰', width: 110 },
  { key: 'businessUnitName', label: '사업단', width: 80 },
  { key: 'headquartersName', label: '본부명', width: 80 },
  { key: 'branchName', label: '지점명', width: 80 },
  { key: 'centerName', label: '센터(팀)', width: 70 },
  { key: 'teamName', label: '팀명', width: 70 },
  { key: 'associationDeclarationName', label: '협회지점명', width: 90 },
  { key: 'affiliatedBranchAssociationCode', label: '협회코드', width: 70 },
  { key: 'lifeQualificationCategory', label: '생보협회자격', width: 80 },
  { key: 'lifeAssociationRegistrationDate', label: '생보등록일', width: 80 },
  { key: 'lifeAssociationCancellationDate', label: '생보말소일', width: 80 },
  { key: 'nonLifeAssociationRegistrationDate', label: '손보등록일', width: 80 },
  { key: 'nonLifeAssociationCancellationDate', label: '손보말소일', width: 80 },
  { key: 'variableQualification', label: '변액유무', width: 60 },
  { key: 'businessStartDate', label: '영업게시일', width: 80 },
  { key: 'introducerEmployeeName', label: '유치사원명', width: 70 },
  { key: 'introducerEmployeeCode', label: '유치사원코드', width: 80 },
  { key: 'remarks', label: '비고', width: 100 },
];

export default function EmployeeStatus() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [employmentType, setEmploymentType] = useState('');
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [dateType, setDateType] = useState('join');

  const fetchData = (page = 0) => {
    hrApi.getEmployeeStatus({
      storeCode: getStoreCode(orgValues),
      employeeCode: employeeCode || undefined,
      employeeName: employeeName || undefined,
      employmentType: employmentType || undefined,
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
        </FilterRow>
        <FilterRow>
          <span className="filter-label">사원</span>
          <input
            type="text"
            className="filter-input"
            value={employeeCode}
            onChange={(e) => setEmployeeCode(e.target.value)}
            style={{ width: 80 }}
          />
          <input
            type="text"
            className="filter-input"
            value={employeeName}
            onChange={(e) => setEmployeeName(e.target.value)}
            style={{ width: 100 }}
          />
          <button type="button" className="btn btn-sm" onClick={handleSearch}>
            <SearchIcon />
          </button>
          <button type="button" className="btn btn-sm">..</button>
          <select
            className="filter-select"
            value={dateType}
            onChange={(e) => setDateType(e.target.value)}
            style={{ width: 80 }}
          >
            <option value="join">입사일자</option>
            <option value="resignation">퇴사일자</option>
          </select>
          <DateRangeFilter
            label=""
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당일', '당월', '전월', '전전월', '전체']}
          />
        </FilterRow>
        <FilterRow>
          <SelectFilter
            label="재직구분"
            value={employmentType}
            onChange={setEmploymentType}
            options={[
              { label: '- 전체 -', value: '' },
              { label: '위촉', value: '001' },
              { label: '해촉', value: '002' },
              { label: '후보자', value: '003' },
              { label: '재직', value: '100' },
              { label: '퇴직', value: '101' },
            ]}
            width={80}
          />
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
