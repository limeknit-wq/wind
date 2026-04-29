import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, RadioFilter , getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'no', label: 'NO', width: 40 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'rankCode', label: '직급', width: 60 },
  { key: 'storeName', label: '소속', width: 100 },
  { key: 'prevBranch', label: '이동전지점', width: 120 },
  { key: 'newBranch', label: '이동후지점', width: 120 },
  { key: 'requestDate', label: '신청일', width: 90 },
  { key: 'moveType', label: '이동구분', width: 70 },
  { key: 'progressStatus', label: '상태', width: 60 },
  { key: 'businessUnitProcessDate', label: '사업단처리일', width: 90 },
  { key: 'headOfficeProcessDate', label: '본사처리일', width: 90 },
  { key: 'holdReason', label: '비고', width: 150 },
];

export default function Transfer() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [statusFilter, setStatusFilter] = useState('전체');

  const fetchData = (page = 0) => {
    hrApi.getTransfers({
      storeCode: getStoreCode(orgValues),
      page,
      size: 20,
      progressStatus: statusFilter !== '전체' ? statusFilter : undefined,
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
