import { useState, useMemo } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, getStoreCode } from '../../../components/shared/FilterField';
import { hrApi } from '../../../api/2_hr';
import {
  ALL_INSURANCE_OPTIONS,
} from '../../../constants/options';

const CLOSED_OPTIONS = [
  { label: '유지지점', value: 'N' },
  { label: '폐쇄지점', value: 'Y' },
  { label: '전체', value: 'T' },
];

const BRANCH_SEARCH_OPTIONS = [
  { label: '지점명', value: 'branchName' },
  { label: '지점코드', value: 'branchCode' },
];

const columns = [
  { key: 'businessUnitName', label: '사업단', width: 100 },
  { key: 'headquartersName', label: '본부', width: 100 },
  { key: 'branchName', label: '지점', width: 100 },
  { key: 'associationBranchNumber', label: '협회지점코드', width: 100 },
  { key: 'insuranceCompanyName', label: '보험사', width: 100 },
  { key: 'registrationBranchCode', label: '지점코드', width: 100 },
  { key: 'managementSubBranchName', label: '관리지점명', width: 120 },
  { key: 'insuranceCompanySubBranchName', label: '보험사지점명', width: 120 },
  { key: 'managementSubBranchManager', label: '지점장명', width: 80 },
  { key: 'mobile', label: '지점장연락처', width: 120 },
  { key: 'designManager', label: '총무', width: 80 },
  { key: 'contactNumber', label: '지점전화', width: 120 },
  { key: 'fax', label: 'FAX', width: 120 },
  { key: 'useYn', label: '지점상태', width: 80 },
  { key: 'userId', label: '아이디', width: 100 },
  { key: 'password', label: '패스워드', width: 100 },
  { key: 'certificationNumber', label: '인증번호', width: 100 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function InsuranceBranchCode() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [branchSearchType, setBranchSearchType] = useState('branchName');
  const [branchSearchText, setBranchSearchText] = useState('');
  const [closedYn, setClosedYn] = useState('N');

  const fetchData = () => {
    hrApi.getInsuranceBranchCodes({
      storeCode: getStoreCode(orgValues),
      closedYn: closedYn === 'N' ? 'F' : 'T',
      insuranceCompanyCode: insuranceCompany || undefined,
      page: 0,
      size: 10000,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setData(Array.isArray(items) ? items : []);
      setTotalCount(result.totalElements ?? (Array.isArray(items) ? items.length : 0));
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <SelectFilter label="보험사" value={insuranceCompany} onChange={setInsuranceCompany} options={ALL_INSURANCE_OPTIONS} width={140} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="지점구분" value={branchSearchType} onChange={setBranchSearchType} options={BRANCH_SEARCH_OPTIONS} width={100} />
          <input
            type="text"
            value={branchSearchText}
            onChange={(e) => setBranchSearchText(e.target.value)}
            style={{ width: 160, height: 24, border: '1px solid #bbb', fontSize: 12, padding: '0 4px' }}
          />
          <SelectFilter label="폐쇄여부" value={closedYn} onChange={setClosedYn} options={CLOSED_OPTIONS} width={100} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="신청현황"
        totalCount={totalCount}
        pageSize={10000}
      />
    </div>
  );
}
