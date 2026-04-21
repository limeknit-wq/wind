import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, TextFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';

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
  { key: 'registrationBranchCode', label: '지점코드', width: 90 },
  { key: 'managementSubBranchName', label: '관리지점명', width: 120 },
  { key: 'insuranceCompanySubBranchName', label: '보험사지점명', width: 120 },
  { key: 'managementSubBranchManager', label: '지점장명', width: 100 },
  { key: 'mobile', label: '지점장연락처', width: 120 },
  { key: 'useYn', label: '지점상태', width: 80 },
  { key: 'personInCharge', label: '총무', width: 100 },
  { key: 'contactNumber', label: '지점전화', width: 110 },
  { key: 'fax', label: 'FAX', width: 110 },
  { key: 'userId', label: '아이디', width: 100 },
  { key: 'password', label: '패스워드', width: 100 },
  { key: 'certificationNumber', label: '인증번호', width: 100 },
  { key: 'remarks', label: '비고', width: 150 },
];

const SUB_TABS = ['조회', '업로드'] as const;

export default function InsuranceBranchCodeHq() {
  const [activeTab, setActiveTab] = useState<string>('조회');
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
      closedYn,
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
          <TextFilter label="" value={branchSearchText} onChange={setBranchSearchText} width={160} />
          <SelectFilter label="폐쇄여부" value={closedYn} onChange={setClosedYn} options={CLOSED_OPTIONS} width={100} />
        </FilterRow>
      </FilterArea>
      <div className="sub-tabs">
        {SUB_TABS.map((tab) => (
          <button
            key={tab}
            type="button"
            className={`sub-tab${activeTab === tab ? ' active' : ''}`}
            onClick={() => setActiveTab(tab)}
          >
            {tab}
          </button>
        ))}
      </div>
      {activeTab === '조회' && (
        <DataTable
          columns={columns}
          data={data}
          title="신청현황"
          totalCount={totalCount}
          pageSize={10000}
        />
      )}
      {activeTab === '업로드' && (
        <div className="card">
          <div className="card-body">
            <p style={{ color: 'var(--text-muted)' }}>업로드 기능은 준비 중입니다.</p>
          </div>
        </div>
      )}
    </div>
  );
}
