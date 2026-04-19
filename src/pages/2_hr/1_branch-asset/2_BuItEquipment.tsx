import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, getStoreCode } from '../../../components/shared/FilterField';
import { hrApi } from '../../../api/2_hr';

const columns = [
  { key: 'affiliatedBusinessUnit', label: '사업단', width: 100 },
  { key: 'category', label: '자산종류', width: 100 },
  { key: 'categoryDetail', label: '자산상세', width: 100 },
  { key: 'item', label: '자산명', width: 120 },
  { key: 'assetNumber', label: '자산번호', width: 100 },
  { key: 'colUnnamed', label: '구입년월', width: 100 },
  { key: 'status', label: '상태', width: 80 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function BuItEquipment() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);

  const fetchData = () => {
    hrApi.getEquipment({
      storeCode: getStoreCode(orgValues),
    }).then((res) => {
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
      </FilterArea>
      <DataTable columns={columns} data={data} title="사업단(전산,비품)관리" totalCount={totalCount} />
    </div>
  );
}
