import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, TextFilter } from '../../../components/shared/FilterField';
import { hrApi } from '../../../api/2_hr';

const columns = [
  { key: 'businessUnitCode', label: '사업단', width: 100 },
  { key: 'headquartersCode', label: '본부', width: 100 },
  { key: 'branchCode', label: '지점', width: 100 },
  { key: 'associationBranchNumber', label: '협회지점코드', width: 100 },
  { key: 'insuranceCompanyCode', label: '보험사', width: 100 },
  { key: 'registrationBranchCode', label: '지점코드', width: 100 },
  { key: 'managementSubBranchName', label: '관리지점명', width: 120 },
  { key: 'insuranceCompanySubBranchName', label: '보험사지점명', width: 120 },
  { key: 'representativeName', label: '지점장', width: 80 },
  { key: 'phoneNumber', label: '지점장연락처', width: 110 },
  { key: 'closedStoreYn', label: '지점상태', width: 80 },
  { key: 'management', label: '총무', width: 80 },
  { key: 'faxNumber', label: '지점전화', width: 110 },
  { key: 'fax', label: 'FAX', width: 100 },
  { key: 'userId', label: '아이디', width: 100 },
  { key: 'password', label: '패스워드', width: 100 },
];

export default function InsuranceBranchCode() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [branchType, setBranchType] = useState('지점명');
  const [branchSearch, setBranchSearch] = useState('');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [closedYn, setClosedYn] = useState('유지지점');

  const fetchData = (page = 0) => {
    hrApi.getInsuranceBranchCodes({ page, size: 20 }).then((res) => {
      const result = res.data as any;
      setData(result.content ?? result);
      setTotalCount(result.totalElements ?? (result.content ?? result).length);
      setTotalPages(Math.ceil((result.totalElements ?? (result.content ?? result).length) / 20));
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
          <OrgFilter />
          <SelectFilter label="보험사" value={insuranceCompany} onChange={setInsuranceCompany} options={['- 전체 -']} width={100} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="지점구분" value={branchType} onChange={setBranchType} options={['지점명']} width={80} />
          <TextFilter value={branchSearch} onChange={setBranchSearch} label="" />
          <SelectFilter label="폐쇄여부" value={closedYn} onChange={setClosedYn} options={['유지지점', '폐쇄지점', '전체']} width={90} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="보험사지점코드"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
