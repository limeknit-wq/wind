
import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'requestDate', label: '신청일', width: 90 },
  { key: 'applicationEmployeeCode', label: '신청자코드', width: 90 },
  { key: 'document', label: '서류', width: 100 },
  { key: 'col1Document', label: '서류1', width: 100 },
  { key: 'col2Document', label: '서류2', width: 100 },
  { key: 'issue', label: '발급', width: 70 },
  { key: 'documentAmount', label: '금액', width: 90, align: 'right' as const },
  { key: 'processingStatus', label: '처리상태', width: 80 },
  { key: 'processingDetail', label: '처리내용', width: 120 },
  { key: 'registerEmployeeCode', label: '등록자코드', width: 90 },
  { key: 'registerDate', label: '등록일', width: 90 },
  { key: 'remarks', label: '비고', width: 120 },
];

export default function CorpDocsRequest() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [status, setStatus] = useState('');

  const fetchData = async (page = 0) => {
    try {
      const res = await hrApi.getCorpDocs({
        storeCode: getStoreCode(orgValues), page, size: 20,
        startDate: startDate.replace(/-/g, '') || undefined,
        endDate: endDate.replace(/-/g, '') || undefined,
        status: status && status !== '- 전체 -' ? status : undefined,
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
          <DateRangeFilter label="신청일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <SelectFilter label="처리상태" value={status} onChange={setStatus} options={['- 전체 -', '신청', '처리완료']} width={100} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="법인서류신청"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
