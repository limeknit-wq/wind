
import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SearchInput } from '../../../components/shared/FilterField';
import { complianceApi } from '../../../api/7_compliance';

const columns = [
  { key: 'baseMonth', label: '사업단' },
  { key: 'progressStatus', label: '지점' },
  { key: 'relatedEmployeeCode', label: '사원코드' },
  { key: 'registerEmployeeCode', label: '사원명' },
  { key: 'col3', label: '입사일' },
  { key: 'col6', label: '최종계약일' },
  { key: 'Count_CurrentMonth', label: '비가동기간' },
];

export default function InactiveAgent() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    complianceApi.getInactiveAgents().then((res) => {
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
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="비가동자" totalCount={totalCount} />
    </div>
  );
}
