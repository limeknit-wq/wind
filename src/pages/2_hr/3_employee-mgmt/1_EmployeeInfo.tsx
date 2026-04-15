import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import OrgTree from '../../../components/shared/OrgTree';
import { OrgFilter, SelectFilter, TextFilter, RadioFilter } from '../../../components/shared/FilterField';
import { hrApi } from '../../../api/2_hr';
import { useOrgTree } from '../../../store/orgStore';
import type { OrgTreeNode } from '../../../store/orgStore';
import { EMPLOYEE_RANK_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'rankCode', label: '직급', width: 60 },
  { key: 'storeCode', label: '소속코드', width: 80 },
  { key: 'storeName', label: '소속명', width: 120 },
  { key: 'joinDate', label: '입사일', width: 90 },
  { key: 'employmentType', label: '재적구분', width: 70 },
  { key: 'mobile', label: '연락처', width: 110 },
  { key: 'email', label: '이메일', width: 160 },
];

export default function EmployeeInfo() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [employmentType, setEmploymentType] = useState('재직');
  const [rankCode, setRankCode] = useState('');
  const [searchType, setSearchType] = useState('사원명');
  const [searchValue, setSearchValue] = useState('');
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [selectedOrg, setSelectedOrg] = useState<OrgTreeNode | null>(null);
  const orgTree = useOrgTree();

  const fetchData = (page = 0) => {
    const storeCode = orgValues[3] || orgValues[2] || orgValues[1] || orgValues[0] || selectedOrg?.storeCode;
    hrApi.getEmployees({
      storeCode,
      employmentType: employmentType === '전체' ? undefined : employmentType,
      rankCode: rankCode || undefined,
      employeeName: searchType === '사원명' ? searchValue : undefined,
      employeeCode: searchType === '사원코드' ? searchValue : undefined,
      page,
      size: 20,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setData(items);
      setTotalCount(result.totalElements ?? items.length);
      setTotalPages(Math.ceil((result.totalElements ?? items.length) / 20));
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
          <SelectFilter label="사원등급" value={rankCode} onChange={setRankCode} options={EMPLOYEE_RANK_OPTIONS} width={80} />
          <RadioFilter label="재적구분" value={employmentType} onChange={setEmploymentType} options={['전체', '재직', '퇴직']} />
          <SelectFilter label="검색구분" value={searchType} onChange={setSearchType} options={['사원명', '사원코드']} width={80} />
          <TextFilter label="" value={searchValue} onChange={setSearchValue} width={120} />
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
            title="사원정보"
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
