import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, RadioFilter , getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'no', label: 'NO', width: 40 },
  { key: 'serialNumber', label: '일련번호', width: 70 },
  { key: 'scheduleMonth', label: '일정년월', width: 80 },
  { key: 'insuranceCompanyCode', label: '보험사코드', width: 90 },
  { key: 'order', label: '차수', width: 50 },
  { key: 'acceptanceName', label: '접수명', width: 150 },
  { key: 'applicationStartDate', label: '신청시작일', width: 90 },
  { key: 'applicationEndDate', label: '신청종료일', width: 90 },
  { key: 'processingDate', label: '처리일자', width: 90 },
  { key: 'remarks', label: '비고', width: 200 },
];

export default function Transfer() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [insuranceCompany, setInsuranceCompany] = useState('ISR101');
  const [statusFilter, setStatusFilter] = useState('전체');

  const fetchData = (page = 0) => {
    hrApi.getInsuranceTransfers({
      storeCode: getStoreCode(orgValues),
      page,
      size: 20,
      insuranceCompanyCode: insuranceCompany !== '- 전체 -' ? insuranceCompany : undefined,
      startDate: startDate || undefined,
      endDate: endDate || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setData(items);
      setTotalCount(result.totalElements ?? items.length);
      setTotalPages(Math.ceil((result.totalElements ?? items.length) / 20));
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
        <FilterRow>
          <SelectFilter label="보험사" value={insuranceCompany} onChange={setInsuranceCompany} options={['- 전체 -']} width={120} />
          <DateRangeFilter label="신청기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <RadioFilter label="상태" value={statusFilter} onChange={setStatusFilter} options={['전체', '신청', '처리완료']} />
        </FilterRow>
      </FilterArea>
      <div className="page-actions">
        <button type="button" className="btn btn-primary">소속이동신청</button>
        <button type="button" className="btn btn-outline-primary">소속이동처리</button>
      </div>
      <DataTable
        columns={columns}
        data={data}
        title="보험사소속이동신청"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
