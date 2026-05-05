import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, TextFilter, RadioFilter , getStoreCode } from '../../../../components/shared/FilterField';
import { INSURANCE_TYPE_OPTIONS } from '../../../../constants/options';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'employeeCode', label: '사원', width: 80 },
  { key: 'employeeName', label: '성명', width: 70 },
  { key: 'rankCode', label: '직급', width: 50 },
  { key: 'agentCode', label: '사용인코드', width: 90 },
  { key: 'commissionDate', label: '위촉일자', width: 90 },
  { key: 'dismissalDate', label: '해촉일자', width: 90 },
  { key: 'businessUnitName', label: '사업단', width: 90 },
  { key: 'settlementStoreCode', label: '정산구분', width: 80 },
  { key: 'channel', label: '채널', width: 50 },
  { key: 'calculationType', label: '산정구분', width: 70 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function AgentCodeBu() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [insuranceType, setInsuranceType] = useState('');
  const [insuranceCompany, setInsuranceCompany] = useState('ISR101');
  const [employmentType, setEmploymentType] = useState('전체');
  const [searchType, setSearchType] = useState('사원명');
  const [searchValue, setSearchValue] = useState('');

  const fetchData = (page = 0) => {
    const params: any = {
      storeCode: getStoreCode(orgValues),
      insuranceCompanyCode: insuranceCompany || undefined,
      page,
      size: 20,
    };
    if (searchValue) {
      if (searchType === '사원명') params.employeeName = searchValue;
      else if (searchType === '사원코드') params.employeeCode = searchValue;
      else if (searchType === '사용인코드') params.agentCode = searchValue;
    }
    if (employmentType && employmentType !== '전체') {
      params.employmentType = employmentType;
    }
    hrApi.getAgentCodes(params).then((res) => {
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
          <SelectFilter label="보험사종류" value={insuranceType} onChange={setInsuranceType} options={INSURANCE_TYPE_OPTIONS} width={80} />
          <SelectFilter label="보험사" value={insuranceCompany} onChange={setInsuranceCompany} options={['- 전체 -']} width={120} />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="코드구분" value={employmentType} onChange={setEmploymentType} options={['전체', '위촉', '보류', '해촉']} />
          <SelectFilter label="검색구분" value={searchType} onChange={setSearchType} options={['사원명', '사원코드', '사용인코드']} width={90} />
          <TextFilter label="" value={searchValue} onChange={setSearchValue} width={120} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="사용인코드_사업단(보험사)"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
