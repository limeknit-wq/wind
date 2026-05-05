import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, RadioFilter , getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'no', label: 'NO', width: 40 },
  { key: 'requestDate', label: '신청일자', width: 90 },
  { key: 'registrationCategory', label: '등록구분', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'storeName', label: '소속', width: 120 },
  { key: 'insuranceCompanyCode', label: '보험사코드', width: 90 },
  { key: 'agentCode', label: '사용인코드', width: 110 },
  { key: 'agentCommissionDate', label: '위촉일자', width: 90 },
  { key: 'agentDismissalDate', label: '해촉일자', width: 90 },
  { key: 'contractCount', label: '계약건수', width: 70 },
  { key: 'transferEmployeeName', label: '이관사원', width: 80 },
  { key: 'businessUnitProcessingStatus', label: '사업단상태', width: 80 },
  { key: 'hqProcessingStatus', label: '본사상태', width: 70 },
];

export default function Dismissal() {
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
    hrApi.getInsuranceDismissals({
      storeCode: getStoreCode(orgValues),
      page,
      size: 20,
      startDate: startDate || undefined,
      endDate: endDate || undefined,
      registrationCategory: statusFilter !== '전체' ? statusFilter : undefined,
      insuranceCompanyCode: insuranceCompany !== '- 전체 -' ? insuranceCompany : undefined,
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
        <button type="button" className="btn btn-primary">해촉신청</button>
        <button type="button" className="btn btn-outline-primary">해촉처리</button>
      </div>
      <DataTable
        columns={columns}
        data={data}
        title="보험사해촉신청"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
