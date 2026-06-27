import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, SelectFilter, DateRangeFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { accountingApi } from '../../../../api/6_accounting';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: '_no', label: 'NO', width: 40, align: 'center' as const },
  { key: 'expenseDate', label: '지출일자', width: 100 },
  { key: 'businessUnitName', label: '사업단', width: 100 },
  { key: 'branchName', label: '지점', width: 90 },
  { key: 'expenseType', label: '지출구분', width: 90 },
  { key: 'accountSubject', label: '계정과목', width: 100 },
  { key: 'summary', label: '적요', width: 180 },
  { key: 'expenseAmount', label: '지출금액(원)', width: 110, align: 'right' as const },
  { key: 'deductionType', label: '공제구분', width: 90 },
  { key: 'deductionAmount', label: '공제금액(원)', width: 110, align: 'right' as const },
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'remarks', label: '비고', width: 150 },
];

/* ── 행번호 부여 ── */
function addRowNumbers(rows: any[]): any[] {
  return rows.map((r, i) => ({ ...r, _no: i + 1 }));
}

/* ── 필터 옵션 ── */
const EXPENSE_TYPE_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '경비', value: '1' },
  { label: '비품', value: '2' },
  { label: '기타', value: '9' },
];

const DEDUCTION_TYPE_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '공제', value: 'Y' },
  { label: '비공제', value: 'N' },
];

export default function Expense() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // 필터 상태
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [expenseType, setExpenseType] = useState('');
  const [deductionType, setDeductionType] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const fetchData = () => {
    accountingApi.getExpenses({
      storeCode: getStoreCode(orgValues),
      startDate: startDate ? startDate.replace(/-/g, '') : undefined,
      endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      expenseType: expenseType || undefined,
      deductionType: deductionType || undefined,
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
          <DateRangeFilter label="지출일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="지출구분" value={expenseType} onChange={setExpenseType} options={EXPENSE_TYPE_OPTIONS} />
          <SelectFilter label="공제구분" value={deductionType} onChange={setDeductionType} options={DEDUCTION_TYPE_OPTIONS} />
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원코드" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={addRowNumbers(data)}
        title="지출/공제 내역"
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
