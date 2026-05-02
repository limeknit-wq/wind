
import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'registrationCategory', label: '등록구분', width: 80 },
  { key: 'dateValue', label: '일자', width: 90 },
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'channelName', label: '채널명', width: 80 },
  { key: 'category', label: '구분', width: 70 },
  { key: 'documentNumber', label: '문서번호', width: 100 },
  { key: 'item', label: '항목', width: 80 },
  { key: 'detail', label: '상세', width: 120 },
  { key: 'processingStatus', label: '처리상태', width: 80 },
  { key: 'processingDetail', label: '처리내용', width: 120 },
  { key: 'processingEmployeeCode', label: '처리자코드', width: 90 },
  { key: 'processingEmployeeName', label: '처리자', width: 70 },
  { key: 'processDate', label: '처리일', width: 90 },
  { key: 'remarks', label: '비고', width: 120 },
];

export default function SealLedger() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');

  const fetchData = async (page = 0) => {
    try {
      const res = await hrApi.getSealLedger({
        storeCode: getStoreCode(orgValues), page, size: 20,
        startDate: startDate.replace(/-/g, '') || undefined,
        endDate: endDate.replace(/-/g, '') || undefined,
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
        <FilterRow>
          <DateRangeFilter label="사용일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="사용인감대장"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
