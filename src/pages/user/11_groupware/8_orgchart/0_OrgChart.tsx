import { useEffect, useMemo, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { TextFilter } from '../../../../components/shared/FilterField';
import Tree, { type TreeNode } from '../../../../components/shared/Tree';
import { useOrgTree, orgStore, type OrgTreeNode } from '../../../../store/orgStore';
import { hrApi } from '../../../../api/2_hr';
import './orgchart.css';

const columns = [
  { key: '_no', label: 'NO', width: 50, align: 'center' as const },
  { key: 'employeeName', label: '성명', width: 90, align: 'center' as const },
  { key: 'rankName', label: '직급', width: 90, align: 'center' as const },
  { key: 'orgName', label: '소속', width: 180, align: 'left' as const },
  { key: 'mobile', label: '휴대전화', width: 130, align: 'center' as const },
  { key: 'phoneNumber', label: '내선/전화', width: 130, align: 'center' as const },
  { key: 'email', label: '이메일', width: 200, align: 'left' as const },
];

/** orgStore의 OrgTreeNode → 공용 Tree의 TreeNode 로 변환 */
function toTreeNodes(nodes: OrgTreeNode[]): TreeNode[] {
  return nodes.map((n) => ({
    id: n.storeCode,
    name: n.storeName,
    children: n.children && n.children.length > 0 ? toTreeNodes(n.children) : undefined,
  }));
}

export default function OrgChart() {
  const orgTree = useOrgTree();
  const [selectedId, setSelectedId] = useState<string>('');
  const [employeeName, setEmployeeName] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  useEffect(() => {
    orgStore.fetch();
  }, []);

  const treeNodes = useMemo(() => toTreeNodes(orgTree), [orgTree]);

  const fetchEmployees = (storeCode: string, name: string) => {
    if (!storeCode && !name) { setData([]); setTotalCount(0); return; }
    hrApi.getEmployees({
      storeCode: storeCode || undefined,
      employeeName: name || undefined,
      size: 500,
    }).then((res) => {
      const result = res.data as any;
      const list = Array.isArray(result) ? result : (result?.content ?? []);
      setData((Array.isArray(list) ? list : []).map((r: any, i: number) => ({
        ...r,
        _no: i + 1,
        orgName: r.storeName ?? r.teamName ?? r.branchName ?? r.headquartersName ?? '',
      })));
      setTotalCount(result?.totalElements ?? (Array.isArray(list) ? list.length : 0));
    }).catch(() => { setData([]); setTotalCount(0); });
  };

  const handleSelectOrg = (id: string) => {
    setSelectedId(id);
    fetchEmployees(id, employeeName);
  };

  const handleSearch = () => {
    fetchEmployees(selectedId, employeeName);
  };

  return (
    <div className="page-content">
      <div className="split-layout">
        <div className="split-left">
          <div className="section-title"><span>조직도</span></div>
          <div className="orgchart-tree">
            {treeNodes.length === 0 ? (
              <div className="orgchart-tree-empty">조직 정보를 불러오는 중입니다.</div>
            ) : (
              <Tree nodes={treeNodes} selectedId={selectedId} onSelect={handleSelectOrg} />
            )}
          </div>
        </div>

        <div className="split-right">
          <FilterArea onSearch={handleSearch}>
            <FilterRow>
              <TextFilter label="성명" value={employeeName} onChange={setEmployeeName} placeholder="임직원 검색" width={160} />
            </FilterRow>
          </FilterArea>

          <BasicTable
            columns={columns}
            data={data}
            title="임직원 주소록"
            totalCount={totalCount}
            scrollable
          />
        </div>
      </div>
    </div>
  );
}
