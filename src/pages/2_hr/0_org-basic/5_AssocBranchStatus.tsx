import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import OrgTree from '../../../components/shared/OrgTree';
import { OrgFilter, SelectFilter, CheckboxFilter } from '../../../components/shared/FilterField';
import { ASSOC_BRANCH_STATUS_OPTIONS } from '../../../constants/options';
import { useOrgTree } from '../../../store/orgStore';
import type { OrgTreeNode } from '../../../store/orgStore';

const columns = [
  { key: 'assocCode', label: '협회코드', width: 80 },
  { key: 'branchName', label: '지점명', width: 120 },
  { key: 'branchHead', label: '지점장', width: 80 },
  { key: 'phoneNumber', label: '전화번호', width: 110 },
  { key: 'region', label: '지역', width: 80 },
  { key: 'registrationDate', label: '등록일', width: 90 },
  { key: 'closedDate', label: '폐점일', width: 90 },
  { key: 'status', label: '상태', width: 70 },
  { key: 'address', label: '주소', width: 200 },
];

export default function AssocBranchStatus() {
  const [data] = useState<any[]>([]);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [closedYn, setClosedYn] = useState('');
  const [includeClosed, setIncludeClosed] = useState(false);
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
          <SelectFilter label="지점상태" value={closedYn} onChange={setClosedYn} options={ASSOC_BRANCH_STATUS_OPTIONS} width={90} />
          <CheckboxFilter label="" checked={includeClosed} onChange={setIncludeClosed} text="폐쇄지점포함" />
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
          <DataTable columns={columns} data={data} title="협회_지점현황" totalCount={0} />
        </div>
      </div>
    </div>
  );
}
