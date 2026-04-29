import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter } from '../../../../components/shared/FilterField';

const columns = [
  { key: 'businessUnit', label: '사업단', width: 100 },
  { key: 'system', label: '시스템', width: 120 },
  { key: 'userId', label: '아이디', width: 100 },
  { key: 'lastChangeDate', label: '최종변경일', width: 100 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function BuPassword() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="사업단비번관리" totalCount={0} />
    </div>
  );
}
