import { useState } from 'react';

import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter } from '../../../../components/shared/FilterField';
import { MONITORING_STATUS_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'indicatorName', label: '지표명' },
  { key: 'standardValue', label: '기준값' },
  { key: 'currentValue', label: '현재값' },
  { key: 'status', label: '상태' },
  { key: 'remark', label: '비고' },
];

export default function RealtimeIndicator() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="조회기간" />
          <SelectFilter label="상태" options={MONITORING_STATUS_OPTIONS} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="상시감시지표" totalCount={0} />
    </div>
  );
}
