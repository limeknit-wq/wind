import { useState } from 'react';

import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter } from '../../../../components/shared/FilterField';
import { INSPECTION_ITEM_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'buName', label: '사업단' },
  { key: 'inspectionItem', label: '점검항목' },
  { key: 'conforming', label: '적합' },
  { key: 'nonConforming', label: '부적합' },
  { key: 'notSubmitted', label: '미제출' },
  { key: 'total', label: '합계' },
];

export default function WrittenStats() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="점검기간" />
          <SelectFilter label="점검항목" options={INSPECTION_ITEM_OPTIONS} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="서면점검통계" totalCount={0} />
    </div>
  );
}
