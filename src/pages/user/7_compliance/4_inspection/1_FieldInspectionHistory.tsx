
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput , getStoreCode } from '../../../../components/shared/FilterField';
import { INSPECTION_TYPE_OPTIONS } from '../../../../constants/options';
import { complianceApi } from '../../../../api/7_compliance';

const columns = [
  { key: 'serialNumber', label: '일련번호' },
  { key: 'historyRegistration', label: '이력등록' },
  { key: 'progressStatus', label: '진행상태' },
  { key: 'kind', label: '종류' },
  { key: 'subBranchCode', label: '지점코드' },
  { key: 'employeeCode', label: '사원코드' },
  { key: 'employee', label: '사원' },
  { key: 'startDate', label: '시작일' },
  { key: 'endDate', label: '종료일' },
  { key: 'plan', label: '계획' },
  { key: 'matter', label: '사항' },
  { key: 'result', label: '결과' },
  { key: 'documentName', label: '문서명' },
  { key: 'registerDate', label: '등록일' },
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
