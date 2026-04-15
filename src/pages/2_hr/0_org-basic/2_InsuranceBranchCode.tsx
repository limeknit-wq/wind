import { useState, useMemo} from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, CheckboxFilter , getStoreCode } from '../../../components/shared/FilterField';
import { hrApi } from '../../../api/2_hr';
import {
  INSURANCE_TYPE_OPTIONS,
  BRANCH_TYPE_OPTIONS,
  LIFE_INSURANCE_OPTIONS,
  NON_LIFE_INSURANCE_OPTIONS,
  ALL_INSURANCE_OPTIONS,
} from '../../../constants/options';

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
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [branchType, setBranchType] = useState('');
  const [closedIncluded, setClosedIncluded] = useState(false);
  const [insuranceType, setInsuranceType] = useState('');
  const [insuranceCompany, setInsuranceCompany] = useState('');

  const insuranceCompanyOptions = useMemo(() => {
    if (insuranceType === '생보') return [{ label: '-전체-', value: '' }, ...LIFE_INSURANCE_OPTIONS];
    if (insuranceType === '손보') return [{ label: '-전체-', value: '' }, ...NON_LIFE_INSURANCE_OPTIONS];
    return ALL_INSURANCE_OPTIONS;
  }, [insuranceType]);

  const handleInsuranceTypeChange = (value: string) => {
    setInsuranceType(value);
    setInsuranceCompany('');
  };

  const fetchData = (page = 0) => {
    hrApi.getInsuranceBranchCodes({
      storeCode: getStoreCode(orgValues), page, size: 20 }).then((res) => {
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
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <SelectFilter label="지점구분" value={branchType} onChange={setBranchType} options={BRANCH_TYPE_OPTIONS} width={100} />
          <CheckboxFilter label="폐쇄조직포함" checked={closedIncluded} onChange={setClosedIncluded} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="보험사종류" value={insuranceType} onChange={handleInsuranceTypeChange} options={INSURANCE_TYPE_OPTIONS} width={100} />
          <SelectFilter label="보험사" value={insuranceCompany} onChange={setInsuranceCompany} options={insuranceCompanyOptions} width={140} />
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
