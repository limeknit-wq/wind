
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput , getStoreCode } from '../../../../components/shared/FilterField';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';
import { complianceApi } from '../../../../api/7_compliance';

const columns = [
  { key: 'buName', label: '사업단' },
  { key: 'branchName', label: '지점' },
  { key: 'empCode', label: '사원코드' },
  { key: 'empName', label: '사원명' },
  { key: 'insuranceCompany', label: '보험사' },
  { key: 'policyNo', label: '증권번호' },
  { key: 'contractor', label: '계약자' },
  { key: 'interestReason', label: '관심사유' },
  { key: 'registerDate', label: '등록일' },
];

export default function InterestContract() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = async (page: number) => {
    try {
      const res = await complianceApi.getInterestContract({ storeCode: getStoreCode(orgValues), page, size: 20 });
      setData(res.data.content || []);
      setTotalCount(res.data.totalElements || 0);
      setTotalPages(res.data.totalPages || 0);
      setCurrentPage(page);
    } catch (e) {
      console.error(e);
    }
  };

  const handleSearch = () => fetchData(0);
  const handlePageChange = (page: number) => fetchData(page);

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="등록기간" />
          <SelectFilter label="보험사" options={ALL_INSURANCE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" />
          <SearchInput placeholder="계약자" />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="관심계약유지관리"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
