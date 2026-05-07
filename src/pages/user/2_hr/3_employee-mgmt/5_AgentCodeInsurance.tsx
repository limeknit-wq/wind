import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, RadioFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'employeeCode', label: '사번', width: 80 },
  { key: 'employeeName', label: '성명', width: 70 },
  { key: 'employmentTypeName', label: '재직', width: 60 },
  { key: 'insuranceCompanyName', label: '보험사', width: 100 },
  { key: 'agentCode', label: '사용인코드', width: 100 },
  { key: 'commissionDate', label: '위촉일자', width: 90 },
  { key: 'dismissalDate', label: '해촉일자', width: 90 },
  { key: 'businessUnitName', label: '사업단', width: 90 },
  { key: 'headquartersName', label: '본부', width: 80 },
  { key: 'branchName', label: '지점', width: 80 },
  { key: 'centerName', label: '센터', width: 80 },
  { key: 'teamName', label: '팀', width: 80 },
  { key: 'newOldType', label: '신구구분', width: 70 },
];

export default function AgentCodeInsurance() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [agentCode, setAgentCode] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [codeType, setCodeType] = useState('전체');
  const [insuranceCompany, setInsuranceCompany] = useState('');

  const fetchData = () => {
    const params: any = {
      storeCode: getStoreCode(orgValues),
    };
    if (agentCode) params.agentCode = agentCode;
    if (employeeCode) params.employeeCode = employeeCode;
    if (employeeName) params.employeeName = employeeName;
    if (codeType && codeType !== '전체') params.codeType = codeType;
    if (insuranceCompany) params.insuranceCompanyCode = insuranceCompany;
    hrApi.getAgentCodesBusinessUnit(params).then((res) => {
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
        </FilterRow>
        <FilterRow>
          <span className="filter-label">사용인코드</span>
          <input
            type="text"
            className="filter-input"
            value={agentCode}
            onChange={(e) => setAgentCode(e.target.value)}
            style={{ width: 120 }}
          />
          <span className="filter-label">사원코드</span>
          <input
            type="text"
            className="filter-input"
            value={employeeCode}
            onChange={(e) => setEmployeeCode(e.target.value)}
            style={{ width: 120 }}
          />
          <span className="filter-label">사원명</span>
          <input
            type="text"
            className="filter-input"
            value={employeeName}
            onChange={(e) => setEmployeeName(e.target.value)}
            style={{ width: 120 }}
          />
        </FilterRow>
        <FilterRow>
          <RadioFilter
            label="코드구분"
            value={codeType}
            onChange={setCodeType}
            options={['전체', '신코드(위촉코드)', '구코드(해촉코드)']}
          />
          <SelectFilter
            label="보험사"
            value={insuranceCompany}
            onChange={setInsuranceCompany}
            options={ALL_INSURANCE_OPTIONS}
            width={140}
          />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="사용인코드(보험사)"
        totalCount={totalCount}
        scrollable
      />
    </div>
  );
}
