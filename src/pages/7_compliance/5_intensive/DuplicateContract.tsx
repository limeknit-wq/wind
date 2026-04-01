
import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { complianceApi } from '../../../api/7_compliance';
import { ALL_INSURANCE_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'baseMonth', label: '사업단' },
  { key: 'Yn', label: '지점' },
  { key: 'relatedEmployeeCode', label: '사원코드' },
  { key: 'registerEmployeeCode', label: '사원명' },
  { key: 'rMSGrade', label: '보험사' },
  { key: 'currentMonth_Count', label: '증권번호' },
  { key: 'currentMonth_Premium', label: '계약자' },
  { key: 'Premium', label: '보험료' },
];

export default function DuplicateContract() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [insuranceCompany, setInsuranceCompany] = useState('');

  const fetchData = () => {
    complianceApi.getDuplicateContracts().then((res) => {
      setData(res.data);
      setTotalCount(res.data.length);
    });
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="조회기간" />
          <SelectFilter label="보험사" options={ALL_INSURANCE_OPTIONS} value={insuranceCompany} onChange={setInsuranceCompany} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" />
          <SearchInput placeholder="계약자" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="동일계약분산계약" totalCount={totalCount} />
    </div>
  );
}
