import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, TextFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'businessUnitName', label: '사업단', width: 90 },
  { key: 'headquartersName', label: '본부', width: 90 },
  { key: 'branchName', label: '지점', width: 100 },
  { key: 'centerTeamName', label: '센터(팀)', width: 80 },
  { key: 'teamName', label: '팀', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'attributionMonth', label: '귀속년월', width: 80 },
  { key: 'taxBase', label: '과표', width: 110, align: 'right' as const },
  { key: 'incomeTax', label: '소득세', width: 100, align: 'right' as const },
  { key: 'residentTax', label: '지방세', width: 100, align: 'right' as const },
  { key: 'taxTotal', label: '세액계', width: 100, align: 'right' as const },
];

export default function FcIncomeList() {
  const [data, setData] = useState<any[]>([]);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [startMonth, setStartMonth] = useState('2022-01');
  const [endMonth, setEndMonth] = useState('2022-01');
  const [employeeSearch, setEmployeeSearch] = useState('');

  const handleQuick = (type: string) => {
    const now = new Date();
    let y = now.getFullYear();
    let m = now.getMonth() + 1;
    if (type === '전월') { m -= 1; if (m < 1) { m = 12; y -= 1; } }
    else if (type === '전전월') { m -= 2; if (m < 1) { m += 12; y -= 1; } }
    else if (type === '전체') { setStartMonth(''); setEndMonth(''); return; }
    const val = `${y}-${String(m).padStart(2, '0')}`;
    setStartMonth(val);
    setEndMonth(val);
  };

  const fetchData = async () => {
    try {
      const res = await hrApi.getFcIncomeReport({
        storeCode: getStoreCode(orgValues),
        startDate: startMonth ? startMonth.replace('-', '') : undefined,
        endDate: endMonth ? endMonth.replace('-', '') : undefined,
      });
      const result = res.data as any;
      const items = result.content ?? result;
      const list = Array.isArray(items) ? items : [];
      setData(list);
      setTotalCount(result.totalElements ?? list.length);
    } catch (e) {
      console.error(e);
    }
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <span className="filter-label">귀속년월</span>
          <input
            type="month"
            className="filter-date"
            value={startMonth}
            max="9999-12"
            onChange={(e) => setStartMonth(e.target.value)}
          />
          <span style={{ margin: '0 4px' }}>~</span>
          <input
            type="month"
            className="filter-date"
            value={endMonth}
            max="9999-12"
            onChange={(e) => setEndMonth(e.target.value)}
          />
          <div className="quick-buttons" style={{ display: 'inline-flex', gap: 2, marginLeft: 8 }}>
            {['당월', '전월', '전전월', '전체'].map((btn) => (
              <button key={btn} type="button" className="btn-quick" onClick={() => handleQuick(btn)}>{btn}</button>
            ))}
          </div>
          <SearchInput value={employeeSearch} onChange={setEmployeeSearch} placeholder="사원" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="사업소득신고"
        totalCount={totalCount}
        scrollable
      />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setEmployeeCode(emp.employeeCode);
          setEmployeeName(emp.employeeName);
        }}
        title="사원 선택"
      />
    </div>
  );
}
