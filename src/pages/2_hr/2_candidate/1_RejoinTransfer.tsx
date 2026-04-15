import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import OrgTree from '../../../components/shared/OrgTree';
import { OrgFilter, SelectFilter, DateRangeFilter, TextFilter } from '../../../components/shared/FilterField';
import { useOrgTree } from '../../../store/orgStore';
import type { OrgTreeNode } from '../../../store/orgStore';
import { REJOIN_TYPE_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'no', label: 'NO', width: 40 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'requestType', label: '신청종류', width: 80 },
  { key: 'prevBranch', label: '전소속', width: 120 },
  { key: 'newBranch', label: '신소속', width: 120 },
  { key: 'requestDate', label: '신청일', width: 90 },
  { key: 'processDate', label: '처리일', width: 90 },
  { key: 'status', label: '상태', width: 70 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function RejoinTransfer() {
  const [data] = useState<any[]>([]);
  const [totalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [requestType, setRequestType] = useState('');
  const [searchName, setSearchName] = useState('');
  const [selectedOrg, setSelectedOrg] = useState<OrgTreeNode | null>(null);
  const orgTree = useOrgTree();

  const handleSearch = () => {};

  const handleOrgSelect = (node: OrgTreeNode) => {
    setSelectedOrg(node);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="신청종류" value={requestType} onChange={setRequestType} options={REJOIN_TYPE_OPTIONS} width={80} />
          <DateRangeFilter label="신청기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <TextFilter label="사원명" value={searchName} onChange={setSearchName} width={120} />
        </FilterRow>
      </FilterArea>
      <div className="split-layout">
        <div className="split-left">
          <OrgTree
            nodes={orgTree}
            selectedCode={selectedOrg?.storeCode}
            onSelect={handleOrgSelect}
          />
        </div>
        <div className="split-right">
          <DataTable columns={columns} data={data} title="재입사(전출입)신청" totalCount={totalCount} />
        </div>
      </div>
    </div>
  );
}
