import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, RadioFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { SearchIcon } from '../../../../components/shared/icons';
import { hrApi } from '../../../../api/2_hr';
import { INSURANCE_NAME_MAP } from '../../../../constants/options';

// 기본 사원정보 컬럼
const baseColumns = [
  { key: 'businessUnitName', label: '사업단', width: 80 },
  { key: 'headquartersName', label: '본부', width: 80 },
  { key: 'branchName', label: '지점', width: 80 },
  { key: 'centerName', label: '센터', width: 70 },
  { key: 'teamName', label: '팀', width: 70 },
  { key: 'employeeCode', label: '사번', width: 80 },
  { key: 'employeeName', label: '성명', width: 70 },
  { key: 'rankCode', label: '직책', width: 50 },
  { key: 'employmentType', label: '재직', width: 50 },
  { key: 'joinDate', label: '입사일', width: 85 },
  { key: 'commissionDate', label: '위촉일', width: 85 },
  { key: 'dismissalDate', label: '해촉일', width: 85 },
  { key: 'resignDate', label: '퇴사일', width: 85 },
];

// 보험사별 사용인코드 컬럼 — 표시 순서 유지, label은 공통 INSURANCE_NAME_MAP에서 참조
// (INSURANCE_NAME_MAP에 없는 코드는 하드코딩 label을 폴백)
const AGENT_CODE_ISR_ORDER = [
  'ISR101', 'ISR103', 'ISR114', 'ISR112', 'ISR106', 'ISR108', 'ISR111', 'ISR118',
  'ISR120', 'ISR124', 'ISR121', 'ISR117', 'ISR107', 'ISR115', 'ISR104',
  'ISR110', 'ISR109', 'ISR102', 'ISR113', 'ISR119', 'ISR122', 'ISR105', 'ISR116', 'ISR126',
  'ISR212', 'ISR209', 'ISR205', 'ISR210', 'ISR213', 'ISR206', 'ISR208',
  'ISR204', 'ISR202', 'ISR201', 'ISR203', 'ISR211',
];
const insuranceColumns = AGENT_CODE_ISR_ORDER.map((code) => ({
  key: `${code}_CODE`,
  label: INSURANCE_NAME_MAP[code] ?? code,
  width: (INSURANCE_NAME_MAP[code]?.length ?? 0) > 5 ? 95 : 80,
}));

const columns = [...baseColumns, ...insuranceColumns];

export default function AgentCodeEmployee() {
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [agentCodeSearch, setAgentCodeSearch] = useState('');
  const [codeType, setCodeType] = useState('신코드(위촉코드)');

  const fetchData = () => {
    const params: any = {
      storeCode: getStoreCode(orgValues),
    };
    if (employeeCode) params.employeeCode = employeeCode;
    if (employeeName) params.employeeName = employeeName;
    if (agentCodeSearch) params.agentCode = agentCodeSearch;
    if (codeType) params.codeType = codeType;
    hrApi.getAgentCodesByEmployee(params).then((res) => {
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
          <span className="filter-label">사원</span>
          <input
            type="text"
            className="filter-input"
            value={employeeCode}
            onChange={(e) => setEmployeeCode(e.target.value)}
            placeholder="사원코드"
            style={{ width: 100 }}
          />
          <input
            type="text"
            className="filter-input"
            value={employeeName}
            onChange={(e) => setEmployeeName(e.target.value)}
            placeholder="사원명"
            style={{ width: 100 }}
          />
          <button type="button" className="filter-search-btn" onClick={handleSearch}>
            <SearchIcon />
          </button>
          <button type="button" className="filter-search-btn" onClick={() => {}}>
            ...
          </button>
          <span className="filter-label">사용인코드</span>
          <input
            type="text"
            className="filter-input"
            value={agentCodeSearch}
            onChange={(e) => setAgentCodeSearch(e.target.value)}
            style={{ width: 120 }}
          />
          <RadioFilter
            label="코드구분"
            value={codeType}
            onChange={setCodeType}
            options={['신코드(위촉코드)', '구코드(해촉코드)']}
          />
        </FilterRow>
      </FilterArea>
      <BasicTable
        columns={columns}
        data={data}
        title="사용인코드현황"
        totalCount={totalCount}
        scrollable
      />
    </div>
  );
}
