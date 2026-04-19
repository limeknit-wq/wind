import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import OrgTree from '../../../components/shared/OrgTree';
import { OrgFilter, SelectFilter, CheckboxFilter, getStoreCode } from '../../../components/shared/FilterField';
import { ASSOC_BRANCH_STATUS_OPTIONS } from '../../../constants/options';
import { useOrgTree } from '../../../store/orgStore';
import type { OrgTreeNode } from '../../../store/orgStore';
import { hrApi } from '../../../api/2_hr';

const columns = [
  { key: 'associationBranchNumber', label: '협회지점번호', width: 100 },
  { key: 'branchName', label: '지점명', width: 120 },
  { key: 'associationBranchManagerName', label: '지점장', width: 80 },
  { key: 'phoneNumber', label: '전화번호', width: 110 },
  { key: 'regionName', label: '지역', width: 80 },
  { key: 'associationDeclarationDate', label: '등록일', width: 90 },
  { key: 'associationCloseDate', label: '폐쇄일', width: 90 },
  { key: 'associationRegistrationYn', label: '상태', width: 70 },
  { key: 'address', label: '주소', width: 200 },
];

export default function AssocBranchStatus() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [closedYn, setClosedYn] = useState('');
  const [includeClosed, setIncludeClosed] = useState(false);
  const [selectedOrg, setSelectedOrg] = useState<OrgTreeNode | null>(null);
  const orgTree = useOrgTree();

  const fetchData = () => {
    hrApi.getAssociationBranches({
      storeCode: getStoreCode(orgValues),
      associationRegisteredYn: includeClosed ? undefined : 'T',
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setData(Array.isArray(items) ? items : []);
      setTotalCount(result.totalElements ?? (Array.isArray(items) ? items.length : 0));
    });
  };

  const handleSearch = () => {
    fetchData();
  };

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
          <DataTable columns={columns} data={data} title="협회_지점현황" totalCount={totalCount} />
        </div>
      </div>
    </div>
  );
}
