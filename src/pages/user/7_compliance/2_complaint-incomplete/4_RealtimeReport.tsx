import { useState } from 'react';

import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter } from '../../../../components/shared/FilterField';
import { MONITORING_ITEM_OPTIONS, MONITORING_STATUS_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'reportDate', label: '보고일' },
  { key: 'reporter', label: '보고자' },
  { key: 'monitoringItem', label: '감시항목' },
  { key: 'content', label: '내용' },
  { key: 'actionItem', label: '조치사항' },
  { key: 'status', label: '상태' },
];

export default function RealtimeReport() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="보고기간" />
          <SelectFilter label="감시항목" options={MONITORING_ITEM_OPTIONS} />
          <SelectFilter label="상태" options={MONITORING_STATUS_OPTIONS} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="상시감시보고" totalCount={0} />
    </div>
  );
}
