import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter } from '../../../../components/shared/FilterField';

const columns = [
  { key: 'assetType', label: '자산종류', width: 100 },
  { key: 'assetName', label: '자산명', width: 120 },
  { key: 'quantity', label: '수량', width: 60 },
  { key: 'user', label: '사용자', width: 80 },
  { key: 'registrationDate', label: '등록일', width: 100 },
  { key: 'status', label: '상태', width: 80 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function HqItEquipment() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="본사(전산,비품)관리" totalCount={0} />
    </div>
  );
}
