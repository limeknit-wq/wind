
import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter } from '../../../components/shared/FilterField';
import { complianceApi } from '../../../api/7_compliance';

const columns = [
  { key: 'nmBranch', label: '사업단' },
  { key: 'lifeQuallity', label: '생보건수' },
  { key: 'fireQuallity', label: '손보건수' },
  { key: 'accyymm', label: '합계건수' },
  { key: 'cdBranch', label: '비율' },
];

export default function IncompleteSalesStats() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    complianceApi.getImperfectSalesStats().then((res) => {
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
      </FilterArea>
      <DataTable columns={columns} data={data} title="불완전판매통계" totalCount={totalCount} />
    </div>
  );
}
