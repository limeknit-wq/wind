import { useState } from 'react';

import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter } from '../../../../components/shared/FilterField';
import { ACTION_TYPE_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'actionDate', label: '조치일' },
  { key: 'actionType', label: '조치유형' },
  { key: 'targetPerson', label: '대상자' },
  { key: 'actionContent', label: '조치내용' },
  { key: 'remark', label: '비고' },
];

export default function SelfActionResult() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="조치기간" />
          <SelectFilter label="조치유형" options={ACTION_TYPE_OPTIONS} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="자체조치실적" totalCount={0} />
    </div>
  );
}
