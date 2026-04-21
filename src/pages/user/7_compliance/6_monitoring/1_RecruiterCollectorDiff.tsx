
import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput , getStoreCode } from '../../../../components/shared/FilterField';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';
import { complianceApi } from '../../../../api/7_compliance';

const columns = [
  { key: 'buName', label: '사업단' },
  { key: 'branchName', label: '지점' },
  { key: 'recruiterName', label: '모집사원' },
  { key: 'collectorName', label: '수금사원' },
  { key: 'insuranceCompany', label: '보험사' },
  { key: 'policyNo', label: '증권번호' },
  { key: 'premium', label: '보험료' },
];

export default function RecruiterCollectorDiff() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = (page = 0) => {
    complianceApi.getDuplicateContracts({
      storeCode: getStoreCode(orgValues), page, size: 20 }).then((res) => {
      const result = res.data as any;
      setData(result.content ?? result);
      setTotalCount(result.totalElements ?? (result.content ?? result).length);
      setTotalPages(Math.ceil((result.totalElements ?? (result.content ?? result).length) / 20));
      setCurrentPage(page);
    });
  };

  const handleSearch = () => { fetchData(0); };
  const handlePageChange = (page: number) => { fetchData(page); };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="조회기간" />
          <SelectFilter label="보험사" options={ALL_INSURANCE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="모집사원" />
          <SearchInput placeholder="수금사원" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="모집자수금자상이" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />
    </div>
  );
}
