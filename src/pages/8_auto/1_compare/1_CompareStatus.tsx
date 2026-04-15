import { useState, useEffect} from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SearchInput , getStoreCode } from '../../../components/shared/FilterField';
import { autoApi } from '../../../api/8_auto';

const columns = [
  { key: 'Number', label: '견적번호' },
  { key: 'DateValue', label: '작성일' },
  { key: 'insuredName', label: '계약자' },
  { key: 'vehicleNumber', label: '차량번호' },
  { key: 'InsuranceCompany', label: '보험사1' },
  { key: 'vehicleValue', label: '보험료1' },
  { key: 'consent', label: '보험사2' },
  { key: 'Total', label: '보험료2' },
  { key: 'Status', label: '보험사3' },
  { key: 'etc', label: '보험료3' },
];

export default function CompareStatus() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    autoApi.getCompareList({ storeCode: getStoreCode(orgValues) }).then((res) => {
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
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="작성기간" />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="계약자" />
          <SearchInput placeholder="차량번호" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="비교견적 현황" totalCount={totalCount} />
    </div>
  );
}
