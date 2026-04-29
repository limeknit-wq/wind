import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'businessUnitName', label: '사업단', width: 80 },
  { key: 'headquartersName', label: '본부', width: 100 },
  { key: 'branchName', label: '지점', width: 100 },
  { key: 'managerName', label: '지점장', width: 80 },
  { key: 'designerCount', label: '소속설계사수', width: 80, align: 'right' as const },
  { key: 'deposit', label: '보증금', width: 90, align: 'right' as const },
  { key: 'leaseFee', label: '임차료', width: 90, align: 'right' as const },
  { key: 'maintenanceFee', label: '정액관리비', width: 80, align: 'right' as const },
  { key: 'contractStartDate', label: '계약시작일', width: 90 },
  { key: 'contractEndDate', label: '계약종료일', width: 90 },
  { key: 'bondConservation', label: '채권보전', width: 80 },
  { key: 'contractArea', label: '계약면적', width: 70, align: 'right' as const },
  { key: 'exclusiveArea', label: '전용면적', width: 70, align: 'right' as const },
  { key: 'landlord', label: '임대인', width: 100 },
  { key: 'buildingName', label: '건물명', width: 100 },
  { key: 'address', label: '주소', width: 200 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function BranchLease() {
  const [data, setData] = useState<any[]>([]);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');

  const fetchData = () => {
    hrApi.getRents({
      storeCode: getStoreCode(orgValues),
      startDate: startDate || undefined,
      endDate: endDate || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setData(Array.isArray(items) ? items : []);
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} maxLevel={3} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter label="계약기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} showQuickButtons={false} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="지점임차관리" totalCount={data.length} pageSize={9999} />
    </div>
  );
}
