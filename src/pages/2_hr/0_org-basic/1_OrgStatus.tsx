import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import OrgTree from '../../../components/shared/OrgTree';
import { OrgFilter, CheckboxFilter , getStoreCode } from '../../../components/shared/FilterField';
import { hrApi } from '../../../api/2_hr';
import { useOrgTree } from '../../../store/orgStore';
import type { OrgTreeNode } from '../../../store/orgStore';

const columns = [
  { key: 'businessUnitCode', label: '사업단', width: 80 },
  { key: 'headquartersCode', label: '본부', width: 80 },
  { key: 'branchCode', label: '지점', width: 80 },
  { key: 'storeCode', label: '센터(팀)', width: 80 },
  { key: 'teamCode', label: '팀', width: 60 },
  { key: 'storeName', label: '사원명', width: 80 },
  { key: 'storeClassification', label: '직급', width: 60 },
  { key: 'useYn', label: '재적구분', width: 70 },
  { key: 'openDate', label: '입사일', width: 90 },
  { key: 'channel', label: '위촉일', width: 90 },
];

export default function OrgStatus() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [includeClosed, setIncludeClosed] = useState(false);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [selectedOrg, setSelectedOrg] = useState<OrgTreeNode | null>(null);
  const orgTree = useOrgTree();

  const fetchData = (page = 0) => {
    hrApi.getStores({
      storeCode: getStoreCode(orgValues),
      useYn: includeClosed ? undefined : 'Y',
      page,
      size: 20,
    }).then((res) => {
      const result = res.data as any;
      setData(result.content ?? result);
      setTotalCount(result.totalElements ?? (result.content ?? result).length);
      setTotalPages(Math.ceil((result.totalElements ?? (result.content ?? result).length) / 20));
      setCurrentPage(page);
    });
  };

  const handleSearch = () => {
    fetchData(0);
  };

  const handlePageChange = (page: number) => {
    fetchData(page);
  };

  const handleOrgSelect = (node: OrgTreeNode) => {
    setSelectedOrg(node);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <CheckboxFilter label="" checked={includeClosed} onChange={setIncludeClosed} text="폐쇄조직포함" />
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
          <DataTable
            columns={columns}
            data={data}
            title="조직현황"
            totalCount={totalCount}
            currentPage={currentPage}
            totalPages={totalPages}
            onPageChange={handlePageChange}
          />
        </div>
      </div>
    </div>
  );
}
