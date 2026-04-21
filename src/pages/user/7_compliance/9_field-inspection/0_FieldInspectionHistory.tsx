
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput , getStoreCode } from '../../../../components/shared/FilterField';
import { INSPECTION_TYPE_OPTIONS } from '../../../../constants/options';
import { complianceApi } from '../../../../api/7_compliance';

const columns = [
  { key: 'inspectionDate', label: '점검일' },
  { key: 'buName', label: '사업단' },
  { key: 'branchName', label: '지점' },
  { key: 'inspector', label: '점검자' },
  { key: 'inspectionType', label: '점검유형' },
  { key: 'findings', label: '지적사항' },
  { key: 'actionStatus', label: '조치현황' },
];

export default function FieldInspectionHistory() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = async (page: number) => {
    try {
      const res = await complianceApi.getFieldInspectionHistory({ storeCode: getStoreCode(orgValues), page, size: 20 });
      setData(res.data.content || []);
      setTotalCount(res.data.totalElements || 0);
      setTotalPages(res.data.totalPages || 0);
      setCurrentPage(page);
    } catch (e) {
      console.error(e);
    }
  };

  const handleSearch = () => fetchData(0);
  const handlePageChange = (page: number) => fetchData(page);

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="점검기간" />
          <SelectFilter label="점검유형" options={INSPECTION_TYPE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="점검자" />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="현장점검이력관리"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
