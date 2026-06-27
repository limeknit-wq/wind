import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, SelectFilter, MonthFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: '_no', label: 'NO', width: 40, align: 'center' as const },
  { key: 'paymentMonth', label: '지급월', width: 70, align: 'center' as const },
  { key: 'insuranceCompanyName', label: '보험사', width: 100 },
  { key: 'sichaekType', label: '시책구분', width: 90 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'businessUnitName', label: '사업단', width: 100 },
  { key: 'branchName', label: '지점', width: 90 },
  { key: 'sichaekAmount', label: '시책지급액(원)', width: 110, align: 'right' as const },
  { key: 'deductionAmount', label: '공제액(원)', width: 100, align: 'right' as const },
  { key: 'netPaymentAmount', label: '실지급액(원)', width: 110, align: 'right' as const },
  { key: 'paymentStatus', label: '지급상태', width: 80, align: 'center' as const },
  { key: 'paymentDate', label: '지급일자', width: 90 },
  { key: 'remarks', label: '비고', width: 150 },
];

/* ── 행번호 부여 ── */
function addRowNumbers(rows: any[]): any[] {
  return rows.map((r, i) => ({ ...r, _no: i + 1 }));
}

/* ── 필터 옵션 ── */
const SICHAEK_TYPE_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '정기시책', value: '1' },
  { label: '특별시책', value: '2' },
  { label: '물품시책', value: '3' },
];

const PAYMENT_STATUS_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '지급대기', value: 'W' },
  { label: '지급완료', value: 'P' },
  { label: '보류', value: 'H' },
];

export default function SichaekPayment() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // 필터 상태
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [startMonth, setStartMonth] = useState('');
  const [endMonth, setEndMonth] = useState('');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [sichaekType, setSichaekType] = useState('');
  const [paymentStatus, setPaymentStatus] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const fetchData = () => {
    commissionApi.getSichaekPayment({
      storeCode: getStoreCode(orgValues),
      paymentMonth: startMonth ? startMonth.replace(/-/g, '') : undefined,
      paymentMonthTo: endMonth ? endMonth.replace(/-/g, '') : undefined,
      insuranceCompanyCode: insuranceCompany || undefined,
      sichaekType: sichaekType || undefined,
      paymentStatus: paymentStatus || undefined,
      employeeCode: employeeCode || undefined,
    }).then((res) => {
      const result = res.data as any;
      const list = result.content ?? result;
      setData(Array.isArray(list) ? list : []);
      setTotalCount(result.totalElements ?? (Array.isArray(list) ? list.length : 0));
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <MonthFilter label="지급년월" value={startMonth} onChange={setStartMonth} showQuickButtons />
          <MonthFilter label="~" value={endMonth} onChange={setEndMonth} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="보험사" value={insuranceCompany} onChange={setInsuranceCompany} options={ALL_INSURANCE_OPTIONS} />
          <SelectFilter label="시책구분" value={sichaekType} onChange={setSichaekType} options={SICHAEK_TYPE_OPTIONS} />
          <SelectFilter label="지급상태" value={paymentStatus} onChange={setPaymentStatus} options={PAYMENT_STATUS_OPTIONS} />
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원코드" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={addRowNumbers(data)}
        title="시책 지급 (건별)"
        totalCount={totalCount}
      />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setEmployeeCode(emp.employeeCode);
        }}
        title="사원 선택"
      />
    </div>
  );
}
