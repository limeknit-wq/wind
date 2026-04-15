import { useState} from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter , getStoreCode } from '../../../components/shared/FilterField';
import { hrApi } from '../../../api/2_hr';

const columns = [
  { key: 'branchName', label: '지점명', width: 120 },
  { key: 'leaseStartDate', label: '임차시작일', width: 100 },
  { key: 'leaseEndDate', label: '임차종료일', width: 100 },
  { key: 'leaseFee', label: '임차료', width: 100 },
  { key: 'deposit', label: '보증금', width: 100 },
  { key: 'maintenanceFee', label: '관리비', width: 100 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function BranchLease() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);

  const fetchData = (page = 0) => {
    hrApi.getRents({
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

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="지점임차관리" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />
    </div>
  );
}
