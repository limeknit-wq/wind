
import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';
import { hrApi } from '../../../api/2_hr';

const columns = [
  { key: 'insuranceCompanyCode', label: '보험사', width: 100 },
  { key: 'agentCode', label: '사용인코드', width: 100 },
  { key: 'employeeCode', label: '사원명', width: 80 },
  { key: 'settlementStoreCode', label: '사원코드', width: 100 },
  { key: 'commissionDate', label: '위촉일자', width: 100 },
  { key: 'dismissalDate', label: '해촉일자', width: 100 },
];

export default function AgentCodeInsurance() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = (page = 0) => {
    hrApi.getAgentCodes({ page, size: 20 }).then((res) => {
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
        title="사용인코드(보험사)"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
