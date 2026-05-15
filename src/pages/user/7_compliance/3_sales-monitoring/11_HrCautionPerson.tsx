
import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput , getStoreCode } from '../../../../components/shared/FilterField';
import { HR_CAUTION_STATUS_OPTIONS } from '../../../../constants/options';
import { complianceApi } from '../../../../api/7_compliance';

const columns = [
  { key: 'baseMonth', label: '기준년월' },
  { key: 'employeeCode', label: '사원코드' },
  { key: 'registration', label: '등록사유' },
  { key: 'registrationAlt', label: '사유등록대상년월' },
  { key: 'remarks', label: '비고' },
  { key: 'registerEmployeeCode', label: '등록사원코드' },
  { key: 'registerDate', label: '등록일자' },
  { key: 'modifyEmployeeCode', label: '수정사원코드' },
  { key: 'modifyDate', label: '수정일자' },
];

export default function HrCautionPerson() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = (page = 0) => {
    complianceApi.getHrCautionPerson({
      storeCode: getStoreCode(orgValues), page, size: 20 }).then((res) => {
      const result = res.data as any;
      setData(result.content ?? result);
      setTotalCount(result.totalElements ?? (result.content ?? result).length);
      setTotalPages(Math.ceil((result.totalElements ?? (result.content ?? result).length) / 20));
      setCurrentPage(page);
    });
  };

  const handleSearch = () => { fetchData(0); };
  const handlePageChange = (page: number) => { fetchData(page); };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="등록기간" />
          <SelectFilter label="상태" options={HR_CAUTION_STATUS_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="인사유의자관리" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />
    </div>
  );
}
