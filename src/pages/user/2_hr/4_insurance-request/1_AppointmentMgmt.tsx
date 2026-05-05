import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, RadioFilter, CheckboxFilter, TextFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const SUB_TABS = ['보험사위촉현황관리', '의결처리결과'] as const;

const appointmentColumns = [
  { key: 'no', label: 'NO', width: 40 },
  { key: 'insuranceCompanyCode', label: '보험사코드', width: 80 },
  { key: 'commission2Name', label: '위촉접수명', width: 150 },
  { key: 'commission2', label: '위촉년월', width: 80 },
  { key: 'commission22', label: '차수', width: 50 },
  { key: 'applicationStartDate', label: '신청시작일', width: 90 },
  { key: 'applicationEndDate', label: '신청종료일', width: 90 },
  { key: 'commissionDate', label: '위촉일자', width: 90 },
  { key: 'remarks', label: '비고', width: 150 },
];

const resultColumns = [
  { key: 'no', label: 'NO', width: 40 },
  { key: 'insuranceCompanyCode', label: '보험사코드', width: 80 },
  { key: 'commission2Name', label: '위촉접수명', width: 150 },
  { key: 'commissionDate', label: '위촉일자', width: 90 },
  { key: 'remarks', label: '비고', width: 200 },
];

export default function AppointmentMgmt() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [statusFilter, setStatusFilter] = useState('전체');
  const [insuranceCompany, setInsuranceCompany] = useState('ISR101');
  const [onlyPending, setOnlyPending] = useState(false);
  const [insurerType, setInsurerType] = useState('전체');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');

  const fetchData = (page = 0) => {
    hrApi.getAppointments({
      storeCode: getStoreCode(orgValues),
      page,
      size: 20,
      insuranceCompanyCode: insuranceCompany && insuranceCompany !== '- 전체 -' ? insuranceCompany : undefined,
      startDate: startDate || undefined,
      endDate: endDate || undefined,
      insurerType: insurerType !== '전체' ? insurerType : undefined,
      employeeCode: employeeCode || undefined,
      employeeName: employeeName || undefined,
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

  const currentColumns = activeSubTab === SUB_TABS[0] ? appointmentColumns : resultColumns;

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="보험사" value={insuranceCompany} onChange={setInsuranceCompany} options={['- 전체 -']} width={120} />
          <RadioFilter label="보험사구분" value={insurerType} onChange={setInsurerType} options={['전체', '생보', '손보']} />
          <RadioFilter label="상태" value={statusFilter} onChange={setStatusFilter} options={['전체', '진행중', '완료', '반려']} />
          <DateRangeFilter label="신청기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <CheckboxFilter label="" checked={onlyPending} onChange={setOnlyPending} text="미처리건만" />
        </FilterRow>
        <FilterRow>
          <TextFilter label="사원코드" value={employeeCode} onChange={setEmployeeCode} width={100} />
          <TextFilter label="사원명" value={employeeName} onChange={setEmployeeName} width={100} />
        </FilterRow>
      </FilterArea>

      <div className="sub-tabs">
        {SUB_TABS.map((tab) => (
          <button
            key={tab}
            type="button"
            className={`sub-tab${activeSubTab === tab ? ' active' : ''}`}
            onClick={() => setActiveSubTab(tab)}
          >
            {tab}
          </button>
        ))}
      </div>

      <div className="page-actions mt-1">
        <button type="button" className="btn btn-primary">위촉처리</button>
        <button type="button" className="btn btn-outline-primary">반려</button>
        <button type="button" className="btn btn-excel">엑셀</button>
      </div>

      <DataTable
        columns={currentColumns}
        data={data}
        title="위촉신청관리(사업단/본사)"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
