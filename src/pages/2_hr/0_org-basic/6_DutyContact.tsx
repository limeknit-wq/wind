import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import OrgTree from '../../../components/shared/OrgTree';
import { OrgFilter, SelectFilter, getStoreCode } from '../../../components/shared/FilterField';
import { DUTY_TYPE_OPTIONS } from '../../../constants/options';
import { useOrgTree } from '../../../store/orgStore';
import type { OrgTreeNode } from '../../../store/orgStore';
import { hrApi } from '../../../api/2_hr';

const columns = [
  { key: 'businessUnitName', label: '사업단', width: 80 },
  { key: 'headquartersName', label: '본부', width: 80 },
  { key: 'branchName', label: '지점', width: 100 },
  { key: 'name', label: '담당자', width: 80 },
  { key: 'positionDuty', label: '직책/담당업무', width: 120 },
  { key: 'mobile', label: '휴대폰', width: 110 },
  { key: 'phoneNumber', label: '전화번호', width: 110 },
  { key: 'email', label: '이메일', width: 160 },
  { key: 'fax', label: '팩스', width: 110 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function DutyContact() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [dutyType, setDutyType] = useState('');
  const [selectedOrg, setSelectedOrg] = useState<OrgTreeNode | null>(null);
  const orgTree = useOrgTree();

  const fetchData = () => {
    const storeCode = getStoreCode(orgValues);
    const apiCall = dutyType === '사업단'
      ? hrApi.getBusinessUnitContacts({ storeCode })
      : hrApi.getBranchContacts({ storeCode });

    apiCall.then((res) => {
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
          <DataTable columns={columns} data={data} title="직무담당 연락망" totalCount={totalCount} />
        </div>
      </div>
    </div>
  );
}
