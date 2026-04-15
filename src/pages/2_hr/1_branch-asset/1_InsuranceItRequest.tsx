import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'insuranceCompany', label: '보험사', width: 100 },
  { key: 'requestType', label: '신청종류', width: 100 },
  { key: 'requestDate', label: '신청일', width: 100 },
  { key: 'branchName', label: '지점명', width: 120 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'status', label: '상태', width: 80 },
  { key: 'processDate', label: '처리일', width: 100 },
];

export default function InsuranceItRequest() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="보험사전산신청" totalCount={0} />
    </div>
  );
}
