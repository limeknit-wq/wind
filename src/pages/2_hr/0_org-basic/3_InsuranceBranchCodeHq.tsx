import { useState} from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import OrgTree from '../../../components/shared/OrgTree';
import { OrgFilter, SelectFilter , getStoreCode } from '../../../components/shared/FilterField';
import { hrApi } from '../../../api/2_hr';
import { useOrgTree } from '../../../store/orgStore';
import type { OrgTreeNode } from '../../../store/orgStore';

const columns = [
  { key: 'insuranceCompany', label: '보험사', width: 100 },
  { key: 'branchCode', label: '지점코드', width: 80 },
  { key: 'mgmtBranchName', label: '관리지점명', width: 120 },
  { key: 'insuranceBranchName', label: '보험사지점명', width: 120 },
  { key: 'branchHead', label: '지점장', width: 80 },
  { key: 'phoneNumber', label: '지점장연락처', width: 110 },
  { key: 'management', label: '총무', width: 80 },
  { key: 'faxNumber', label: '지점전화', width: 110 },
  { key: 'fax', label: 'FAX', width: 100 },
];

export default function InsuranceBranchCodeHq() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [insuranceType, setInsuranceType] = useState('');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [selectedOrg, setSelectedOrg] = useState<OrgTreeNode | null>(null);
  const orgTree = useOrgTree();

  const fetchData = (page = 0) => {
    hrApi.getInsuranceBranchCodeHq({
      storeCode: getStoreCode(orgValues), page, size: 20 }).then((res) => {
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
        </FilterRow>
        <FilterRow>
          <SelectFilter label="보험사종류" value={insuranceType} onChange={setInsuranceType} options={['- 전체 -', '생명보험사', '손해보험사']} width={100} />
          <SelectFilter label="보험사" value={insuranceCompany} onChange={setInsuranceCompany} options={['- 전체 -']} width={120} />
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
            title="보험사지점코드관리(본사)"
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
