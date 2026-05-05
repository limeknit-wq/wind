import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, MonthFilter, TextFilter, CheckboxFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { GUARANTEE_STATUS_OPTIONS } from '../../../../constants/options';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'storeName', label: '소속', width: 100 },
  { key: 'insuranceContractStatus', label: '계약상태', width: 80 },
  { key: 'enrollmentMethod', label: '가입방법', width: 80 },
  { key: 'amount', label: '보증금액', width: 100, align: 'right' as const },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'insuranceStartDate', label: '보험시작일', width: 90 },
  { key: 'insuranceEndDate', label: '보험종료일', width: 90 },
  { key: 'contractStartDate', label: '계약시작일', width: 90 },
  { key: 'contractEndDate', label: '계약종료일', width: 90 },
  { key: 'renewalDate', label: '갱신일', width: 90 },
  { key: 'approvedAmount', label: '승인금액', width: 100, align: 'right' as const },
  { key: 'limitAmount', label: '한도금액', width: 100, align: 'right' as const },
  { key: 'reviewStatus', label: '심사상태', width: 80 },
  { key: 'remarks', label: '비고', width: 120 },
];

export default function SeoulGuarantee() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [status, setStatus] = useState('');
  const [renewalTarget, setRenewalTarget] = useState('');
  const [enrollmentMethod, setEnrollmentMethod] = useState('');
  const [remittanceMonth, setRemittanceMonth] = useState('');
  const [remittanceStatus, setRemittanceStatus] = useState('');
  const [category, setCategory] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [billingBaseMonth, setBillingBaseMonth] = useState('');
  const [renewalTargetUse, setRenewalTargetUse] = useState(false);

  const fetchData = (page = 0) => {
    hrApi.getGuarantees({
      storeCode: getStoreCode(orgValues), page, size: 20,
      startDate: startDate.replace(/-/g, '') || undefined,
      endDate: endDate.replace(/-/g, '') || undefined,
      status: status || undefined,
      renewalTarget: renewalTarget ? renewalTarget.replace('-', '') : undefined,
      enrollmentMethod: enrollmentMethod || undefined,
      remittanceMonth: remittanceMonth ? remittanceMonth.replace('-', '') : undefined,
      remittanceStatus: remittanceStatus || undefined,
      category: category || undefined,
      employeeCode: employeeCode || undefined,
      employeeName: employeeName || undefined,
      billingBaseMonth: billingBaseMonth ? billingBaseMonth.replace('-', '') : undefined,
      renewalTargetUse: renewalTargetUse ? 'Y' : undefined,
    }).then((res) => {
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
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="가입방식" value={enrollmentMethod} onChange={setEnrollmentMethod} options={['- 전체 -', '개별', '단체']} width={80} />
          <SelectFilter label="심사상태" value={status} onChange={setStatus} options={GUARANTEE_STATUS_OPTIONS} />
          <MonthFilter label="송금월" value={remittanceMonth} onChange={setRemittanceMonth} />
          <SelectFilter label="송금상태" value={remittanceStatus} onChange={setRemittanceStatus} options={['- 전체 -', '완료', '미완료']} width={80} />
          <SelectFilter label="구분" value={category} onChange={setCategory} options={['- 전체 -', '신규', '갱신']} width={80} />
        </FilterRow>
        <FilterRow>
          <TextFilter label="사원코드" value={employeeCode} onChange={setEmployeeCode} width={100} />
          <TextFilter label="사원명" value={employeeName} onChange={setEmployeeName} width={100} />
          <MonthFilter label="청구기준년월" value={billingBaseMonth} onChange={setBillingBaseMonth} />
          <MonthFilter label="갱신대상" value={renewalTarget} onChange={setRenewalTarget} />
          <CheckboxFilter label="" checked={renewalTargetUse} onChange={setRenewalTargetUse} text="갱신대상사용" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="서울보증보험관리" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />
    </div>
  );
}
