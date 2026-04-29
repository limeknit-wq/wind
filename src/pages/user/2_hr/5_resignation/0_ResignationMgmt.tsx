
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter } from '../../../../components/shared/FilterField';
import { RESIGNATION_STATUS_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'department', label: '소속', width: 120 },
  { key: 'resignationReason', label: '퇴사사유', width: 150 },
  { key: 'requestDate', label: '신청일', width: 100 },
  { key: 'resignationDate', label: '퇴사일', width: 100 },
  { key: 'status', label: '상태', width: 80 },
];

export default function ResignationMgmt() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [status, setStatus] = useState('');

  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter label="퇴사신청일" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <SelectFilter label="상태" options={RESIGNATION_STATUS_OPTIONS} value={status} onChange={setStatus} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="퇴사신청관리" totalCount={0} />
    </div>
  );
}
