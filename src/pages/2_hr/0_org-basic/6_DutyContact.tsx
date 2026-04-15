import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import OrgTree from '../../../components/shared/OrgTree';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';
import { DUTY_TYPE_OPTIONS } from '../../../constants/options';
import { useOrgTree } from '../../../store/orgStore';
import type { OrgTreeNode } from '../../../store/orgStore';

const columns = [
  { key: 'businessUnit', label: '사업단', width: 80 },
  { key: 'headquarters', label: '본부', width: 80 },
  { key: 'branch', label: '지점', width: 100 },
  { key: 'manager', label: '담당자', width: 80 },
  { key: 'rank', label: '직급', width: 60 },
  { key: 'duty', label: '직무', width: 100 },
  { key: 'contact', label: '연락처', width: 110 },
  { key: 'email', label: '이메일', width: 160 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function DutyContact() {
  const [data] = useState<any[]>([]);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [dutyType, setDutyType] = useState('');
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
          <SelectFilter label="직무구분" value={dutyType} onChange={setDutyType} options={DUTY_TYPE_OPTIONS} width={100} />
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
          <DataTable columns={columns} data={data} title="직무담당 연락망" totalCount={0} />
        </div>
      </div>
    </div>
  );
}
