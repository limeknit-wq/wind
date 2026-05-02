import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'businessUnitName', label: '사업단명', width: 120 },
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'managerName', label: '담당자명', width: 80 },
  { key: 'password', label: '비밀번호', width: 100 },
  { key: 'previousPassword', label: '이전비밀번호', width: 100 },
  { key: 'useYn', label: '사용여부', width: 70 },
  { key: 'passwordChangeDate', label: '비번변경일', width: 150 },
  { key: 'lastModifier', label: '최종수정자', width: 80 },
];

export default function BuPassword() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);

  const fetchData = async (page = 0) => {
    try {
      const res = await hrApi.getBuPasswords({
        storeCode: getStoreCode(orgValues), page, size: 20,
      });
      const result = res.data as any;
      setData(result.content ?? result);
      setTotalCount(result.totalElements ?? (result.content ?? result).length);
      setTotalPages(Math.ceil((result.totalElements ?? (result.content ?? result).length) / 20));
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
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="사업단비번관리" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />
    </div>
  );
}
