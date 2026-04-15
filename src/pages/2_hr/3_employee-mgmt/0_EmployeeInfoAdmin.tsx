
import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';
import { hrApi } from '../../../api/2_hr';

const columns = [
  { key: 'lifeInsuranceCompany', label: '보험사', width: 100 },
  { key: 'associationUniqueNumber', label: '사용연코드', width: 100 },
  { key: 'commissionDate', label: '위촉일자', width: 100 },
  { key: 'dismissalDate', label: '해촉일자', width: 100 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function EmployeeInfoAdmin() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = (page = 0) => {
    hrApi.getEmployees({ page, size: 20 }).then((res) => {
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
        title="사원정보(관리자)"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
