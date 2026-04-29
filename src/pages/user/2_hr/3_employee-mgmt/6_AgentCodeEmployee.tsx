import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, TextFilter, RadioFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'businessUnitName', label: '사업단명', width: 80 },
  { key: 'headquartersName', label: '본부', width: 80 },
  { key: 'branchName', label: '지점명', width: 100 },
  { key: 'centerName', label: '센터', width: 70 },
  { key: 'teamName', label: '팀', width: 70 },
  { key: 'employeeCode', label: '사원', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'gender', label: '성별', width: 40 },
  { key: 'rankCode', label: '직급', width: 50 },
  { key: 'channel', label: '채널', width: 50 },
  { key: 'joinDate', label: '입사일', width: 90 },
  { key: 'resignDate', label: '퇴직일', width: 90 },
];

export default function AgentCodeEmployee() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [searchValue, setSearchValue] = useState('');
  const [agentCodeSearch, setAgentCodeSearch] = useState('');
  const [codeType, setCodeType] = useState('전체');

  const fetchData = (page = 0) => {
    hrApi.getAgentCodes({
      storeCode: getStoreCode(orgValues),
      employeeCode: searchValue || undefined,
      page,
      size: 20,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setData(items);
      setTotalCount(result.totalElements ?? items.length);
      setTotalPages(Math.ceil((result.totalElements ?? items.length) / 20));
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
          <TextFilter label="사원" value={searchValue} onChange={setSearchValue} width={120} />
          <TextFilter label="사용인코드" value={agentCodeSearch} onChange={setAgentCodeSearch} width={120} />
          <RadioFilter label="구분코드" value={codeType} onChange={setCodeType} options={['전체', '위촉', '해촉']} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="사용인코드현황"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
