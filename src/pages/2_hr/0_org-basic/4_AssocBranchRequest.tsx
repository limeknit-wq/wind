import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import OrgTree from '../../../components/shared/OrgTree';
import { OrgFilter, DateRangeFilter, SelectFilter } from '../../../components/shared/FilterField';
import { ASSOC_REQUEST_TYPE_OPTIONS } from '../../../constants/options';
import { useOrgTree } from '../../../store/orgStore';
import type { OrgTreeNode } from '../../../store/orgStore';

const columns = [
  { key: 'requestType', label: '신청종류', width: 80 },
  { key: 'branchName', label: '지점명', width: 120 },
  { key: 'assocBranchNo', label: '협회지점번호', width: 100 },
  { key: 'branchHead', label: '지점장', width: 80 },
  { key: 'requestDate', label: '신청일', width: 90 },
  { key: 'status', label: '상태', width: 70 },
  { key: 'processDate', label: '처리일', width: 90 },
  { key: 'region', label: '지역', width: 80 },
  { key: 'address', label: '주소', width: 200 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function AssocBranchRequest() {
  const [data] = useState<any[]>([]);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [requestType, setRequestType] = useState('');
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
          <SelectFilter label="신청종류" value={requestType} onChange={setRequestType} options={ASSOC_REQUEST_TYPE_OPTIONS} width={80} />
          <DateRangeFilter label="신청기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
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
          <DataTable columns={columns} data={data} title="협회_개설,변경,폐점 신청" totalCount={0} />
        </div>
      </div>
    </div>
  );
}
