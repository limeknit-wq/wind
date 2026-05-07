import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { SearchIcon } from '../../../../components/shared/icons';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'no', label: 'NO', width: 35 },
  { key: 'registrationCategory', label: '등록구분', width: 60 },
  {
    key: 'targetInfo', label: '해촉대상자 기본정보', children: [
      { key: 'businessUnitName', label: '사업단명', width: 80 },
      { key: 'headquartersName', label: '본부명', width: 80 },
      { key: 'branchName', label: '지점명', width: 90 },
      { key: 'employeeCode', label: '사원코드', width: 75 },
      { key: 'employeeName', label: '사원명', width: 65 },
    ],
  },
  {
    key: 'dismissalInfo', label: '해촉자정보', children: [
      { key: 'associationInsurer', label: '협회보험사', width: 70 },
      { key: 'associationQualification', label: '협회자격', width: 60 },
      { key: 'insuranceCompanyName', label: '보험사', width: 80 },
      { key: 'agentCode', label: '사용인코드', width: 100 },
      { key: 'variableQualification', label: '변액자격', width: 55 },
      { key: 'contractCount', label: '계약건수', width: 55 },
      { key: 'fullTransferYn', label: '전권이관여부', width: 70 },
    ],
  },
  {
    key: 'transferInfo', label: '수금이관자 정보', children: [
      { key: 'transferEmployeeCode', label: '사원코드', width: 75 },
      { key: 'transferEmployeeName', label: '사원명', width: 65 },
      { key: 'transferAgentCode', label: '설계사코드', width: 100 },
      { key: 'transferVariableQualification', label: '변액자격', width: 55 },
    ],
  },
  { key: 'employeeTypeName', label: '사원구분', width: 60 },
  { key: 'rankName', label: '직급', width: 55 },
  { key: 'residentNumber', label: '주민번호', width: 100 },
  { key: 'lastResignDate', label: '최종퇴사일', width: 75 },
  { key: 'requestDate', label: '신청일자', width: 75 },
  {
    key: 'buApproval', label: '사업단승인', children: [
      { key: 'businessUnitProcessingStatus', label: '처리상태', width: 60 },
      { key: 'businessUnitProcessingContent', label: '처리내용', width: 100 },
    ],
  },
  {
    key: 'hqApproval', label: '본사승인', children: [
      { key: 'hqProcessingStatus', label: '처리상태', width: 60 },
      { key: 'hqProcessingContent', label: '처리내용', width: 100 },
    ],
  },
  { key: 'dismissalScheduledDate', label: '해촉예정일', width: 75 },
];

const REGISTRATION_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '해촉대상자', value: '01' },
  { label: '수기등록', value: '02' },
];

export default function Dismissal() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [insuranceCompanyCode, setInsuranceCompanyCode] = useState('');
  const [registrationCategory, setRegistrationCategory] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [hqUnprocessedOnly, setHqUnprocessedOnly] = useState(false);

  const fetchData = () => {
    hrApi.getInsuranceDismissals({
      storeCode: getStoreCode(orgValues),
      page: 0,
      size: 9999,
      startDate: startDate ? startDate.replace(/-/g, '') : undefined,
      endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      registrationCategory: registrationCategory || undefined,
      insuranceCompanyCode: insuranceCompanyCode || undefined,
      employeeCode: employeeCode || undefined,
      buStatus: undefined,
      hqStatus: hqUnprocessedOnly ? '미처리' : undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      const list = Array.isArray(items) ? items : [];
      list.forEach((item: any, i: number) => { item.no = i + 1; });
      setData(list);
      setTotalCount(result.totalElements ?? list.length);
    }).catch((err) => {
      console.error('보험사해촉신청 조회 실패:', err);
    });
  };

  const handleSearch = () => fetchData();

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <label style={{ display: 'inline-flex', alignItems: 'center', gap: 4, marginLeft: 16, fontSize: 12 }}>
            <input type="checkbox" checked={hqUnprocessedOnly} onChange={(e) => setHqUnprocessedOnly(e.target.checked)} />
            본사 미처리 건만 조회
          </label>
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
          <button type="button" className="btn btn-sm" onClick={handleSearch}><SearchIcon /></button>
          <button type="button" className="btn btn-sm">..</button>
          <SelectFilter label="보험사" value={insuranceCompanyCode} onChange={setInsuranceCompanyCode} options={ALL_INSURANCE_OPTIONS} width={120} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter label="신청일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} quickButtons={['당월', '당분기', '전체']} />
          <SelectFilter label="등록구분" value={registrationCategory} onChange={setRegistrationCategory} options={REGISTRATION_OPTIONS} width={90} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="보험사해촉신청"
        totalCount={totalCount}
        scrollable
      />
    </div>
  );
}
