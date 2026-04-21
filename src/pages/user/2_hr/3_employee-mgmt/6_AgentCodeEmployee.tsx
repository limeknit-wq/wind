import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, TextFilter, RadioFilter , getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'rankCode', label: '직급', width: 60 },
  { key: 'storeName', label: '소속', width: 120 },
  { key: 'insuranceCompanyCode', label: '보험사', width: 80 },
  { key: 'agentCode', label: '사용인코드', width: 90 },
  { key: 'commissionDate', label: '위촉일자', width: 90 },
  { key: 'dismissalDate', label: '해촉일자', width: 90 },
  { key: 'status', label: '상태', width: 60 },
];

export default function AgentCodeEmployee() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [employmentType, setEmploymentType] = useState('재직');
  const [searchType, setSearchType] = useState('사원명');
  const [searchValue, setSearchValue] = useState('');

  const fetchData = (page = 0) => {
    hrApi.getAgentCodes({
      storeCode: getStoreCode(orgValues),
      employeeCode: searchType === '사원코드' ? searchValue : undefined,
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
          <RadioFilter label="재적" value={employmentType} onChange={setEmploymentType} options={['전체', '재직', '퇴직']} />
          <SelectFilter label="검색구분" value={searchType} onChange={setSearchType} options={['사원명', '사원코드']} width={80} />
          <TextFilter label="" value={searchValue} onChange={setSearchValue} width={120} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="사용인코드(사원)"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
