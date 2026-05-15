import { useState } from 'react';

import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter } from '../../../../components/shared/FilterField';

const columns = [
  { key: 'buName', label: '사업단' },
  { key: 'gradeA', label: 'A등급' },
  { key: 'gradeB', label: 'B등급' },
  { key: 'gradeC', label: 'C등급' },
  { key: 'gradeD', label: 'D등급' },
  { key: 'gradeE', label: 'E등급' },
  { key: 'total', label: '합계' },
];

export default function BuDistribution() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="기준년월" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="사업단별분포(월별)" totalCount={0} />
    </div>
  );
}
