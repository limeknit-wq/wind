
import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';
import { hrApi } from '../../../api/2_hr';

const columns = [
  { key: 'businessUnitCode', label: '사업단', width: 100 },
  { key: 'headquartersCode', label: '본부', width: 100 },
  { key: 'subBranchCode', label: '지점', width: 100 },
  { key: 'storeCode', label: '센터(팀)', width: 100 },
  { key: 'teamCode', label: '팀', width: 80 },
  { key: 'storeName', label: '사원명', width: 80 },
  { key: 'storeClassification', label: '직급', width: 80 },
  { key: 'useYn', label: '재적구분', width: 80 },
  { key: 'openDate', label: '입사일', width: 100 },
  { key: 'channel', label: '위촉일', width: 100 },
];

export default function OrgStatus() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = (page = 0) => {
    hrApi.getStores({ page, size: 20 }).then((res) => {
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
          <OrgFilter />
        </FilterRow>
      </FilterArea>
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
  );
}
