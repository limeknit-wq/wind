import { useState } from 'react';

import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter } from '../../../../components/shared/FilterField';
import { RMS_GRADE_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'buName', label: '사업단' },
  { key: 'branchName', label: '지점' },
  { key: 'residualRisk', label: '잔존리스크' },
  { key: 'grade', label: '등급' },
  { key: 'remark', label: '비고' },
];

export default function OrgResidualRisk() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="기준기간" />
          <SelectFilter label="등급" options={RMS_GRADE_OPTIONS} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="조직별잔존리스크" totalCount={0} />
    </div>
  );
}
