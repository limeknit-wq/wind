import { useState } from 'react';

import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter } from '../../../../components/shared/FilterField';
import { INSPECTION_RESULT_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'checkItem', label: '점검항목' },
  { key: 'checkResult', label: '점검결과' },
  { key: 'findings', label: '지적사항' },
  { key: 'actionStatus', label: '조치현황' },
];

export default function InternalControlCheck() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="점검기간" />
          <SelectFilter label="점검결과" options={INSPECTION_RESULT_OPTIONS} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="내부통제기준준수여부점검실적" totalCount={0} />
    </div>
  );
}
