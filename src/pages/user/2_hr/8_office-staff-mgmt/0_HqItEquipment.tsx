import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { SelectFilter, MonthFilter } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const CATEGORY_OPTIONS = ['전체', '전산', '비품'];
const CATEGORY_DETAIL_OPTIONS = ['전체', '본사', '사업단'];

const columns = [
  { key: 'category', label: '구분', width: 70 },
  { key: 'categoryDetail', label: '구분상세', width: 80 },
  { key: 'categoryDetail2', label: '구분상세2', width: 80 },
  { key: 'item', label: '품목', width: 70 },
  { key: 'assetNumber', label: '자산번호', width: 150 },
  { key: 'purchaseMonth', label: '구매월', width: 80 },
  { key: 'department', label: '부서', width: 90 },
  { key: 'useEmployeeCode', label: '사용자코드', width: 90 },
  { key: 'useEmployeeName', label: '사용자명', width: 70 },
  { key: 'status', label: '상태', width: 70 },
  { key: 'managerEmployeeCode', label: '관리자코드', width: 90 },
  { key: 'managerEmployeeName', label: '관리자명', width: 70 },
  { key: 'remarks', label: '비고', width: 120 },
];

export default function HqItEquipment() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [category, setCategory] = useState('');
  const [categoryDetail, setCategoryDetail] = useState('');
  const [startMonth, setStartMonth] = useState('');
  const [endMonth, setEndMonth] = useState('');

  const fetchData = async () => {
    try {
      const res = await hrApi.getHqEquipment({
        category: category || undefined,
        categoryDetail: categoryDetail || undefined,
        startDate: startMonth ? startMonth.replace('-', '') : undefined,
        endDate: endMonth ? endMonth.replace('-', '') : undefined,
      });
      const result = res.data as any;
      const list = result.content ?? result;
      setData(Array.isArray(list) ? list : []);
      setTotalCount(Array.isArray(list) ? list.length : 0);
    } catch (e) {
      console.error(e);
    }
  };

  const handleSearch = () => fetchData();

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <SelectFilter label="구분" value={category} onChange={setCategory} options={CATEGORY_OPTIONS} />
          <SelectFilter label="구분상세" value={categoryDetail} onChange={setCategoryDetail} options={CATEGORY_DETAIL_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="구입년월(시작)" value={startMonth} onChange={setStartMonth} />
          <MonthFilter label="구입년월(종료)" value={endMonth} onChange={setEndMonth} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="본사(전산,비품)관리" totalCount={totalCount} />
    </div>
  );
}
