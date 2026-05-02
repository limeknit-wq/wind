import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'receptionDate', label: '접수일', width: 90 },
  { key: 'businessUnitName', label: '사업단', width: 100 },
  { key: 'receiverCode', label: '수신자코드', width: 90 },
  { key: 'receiverName', label: '수신자', width: 70 },
  { key: 'caseNumber', label: '사건번호', width: 130 },
  { key: 'creditor', label: '채권자', width: 80 },
  { key: 'debtor', label: '채무자', width: 80 },
  { key: 'content', label: '내용', width: 150 },
  { key: 'seizureDate', label: '압류일', width: 90 },
  { key: 'seizureReleaseDate', label: '압류해제일', width: 90 },
  { key: 'category', label: '구분', width: 70 },
  { key: 'sender', label: '발송처', width: 80 },
  { key: 'amount', label: '금액', width: 100, align: 'right' as const },
  { key: 'remarks', label: '비고', width: 120 },
];

export default function CourtDocs() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');

  const fetchData = async (page = 0) => {
    try {
      const res = await hrApi.getCourtDocs({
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
          <DateRangeFilter label="접수일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="법원서류관리"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
