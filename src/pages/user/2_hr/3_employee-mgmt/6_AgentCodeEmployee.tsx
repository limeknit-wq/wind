import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, RadioFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { SearchIcon } from '../../../../components/shared/icons';
import { hrApi } from '../../../../api/2_hr';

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

// 보험사별 사용인코드 컬럼 (ISR코드 → 보험사명 순서)
const insuranceColumns = [
  { key: 'ISR101_CODE', label: '교보생명', width: 90 },
  { key: 'ISR103_CODE', label: '동양생명', width: 90 },
  { key: 'ISR114_CODE', label: '라이나생명', width: 90 },
  { key: 'ISR112_CODE', label: '메트라이프', width: 90 },
  { key: 'ISR106_CODE', label: '미래에셋생명', width: 95 },
  { key: 'ISR108_CODE', label: '삼성생명', width: 90 },
  { key: 'ISR111_CODE', label: '(구)신한생명', width: 95 },
  { key: 'ISR118_CODE', label: '신한라이프', width: 90 },
  { key: 'ISR120_CODE', label: '처브라이프', width: 90 },
  { key: 'ISR124_CODE', label: '카디프생명', width: 90 },
  { key: 'ISR121_CODE', label: '푸르덴셜생명', width: 95 },
  { key: 'ISR117_CODE', label: '푸본현대생명', width: 95 },
  { key: 'ISR107_CODE', label: '한화생명', width: 90 },
  { key: 'ISR115_CODE', label: '휴먼라이프', width: 90 },
  { key: 'ISR104_CODE', label: '흥국생명', width: 90 },
  { key: 'ISR110_CODE', label: 'ABL생명', width: 80 },
  { key: 'ISR109_CODE', label: 'AIA생명', width: 80 },
  { key: 'ISR102_CODE', label: 'DB생명', width: 80 },
  { key: 'ISR113_CODE', label: 'iM라이프', width: 80 },
  { key: 'ISR119_CODE', label: 'KB생명', width: 80 },
  { key: 'ISR122_CODE', label: 'IBK연금', width: 80 },
  { key: 'ISR105_CODE', label: 'KDB생명', width: 80 },
  { key: 'ISR116_CODE', label: 'NH생명', width: 80 },
  { key: 'ISR126_CODE', label: '하나생명', width: 80 },
  { key: 'ISR212_CODE', label: '농협손보', width: 80 },
  { key: 'ISR209_CODE', label: '롯데손보', width: 80 },
  { key: 'ISR205_CODE', label: '메리츠화재', width: 90 },
  { key: 'ISR210_CODE', label: '삼성화재', width: 80 },
  { key: 'ISR213_CODE', label: '라이나손보', width: 90 },
  { key: 'ISR206_CODE', label: '한화손보', width: 80 },
  { key: 'ISR208_CODE', label: '흥국화재', width: 80 },
  { key: 'ISR204_CODE', label: 'AIG손보', width: 80 },
  { key: 'ISR202_CODE', label: 'DB손보', width: 80 },
  { key: 'ISR201_CODE', label: 'KB손보', width: 80 },
  { key: 'ISR203_CODE', label: 'MG손보', width: 80 },
  { key: 'ISR211_CODE', label: '하나손보', width: 80 },
];

const columns = [...baseColumns, ...insuranceColumns];

export default function AgentCodeEmployee() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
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
      <DataTable
        columns={columns}
        data={data}
        title="사용인코드현황"
        totalCount={totalCount}
        scrollable
      />
    </div>
  );
}
