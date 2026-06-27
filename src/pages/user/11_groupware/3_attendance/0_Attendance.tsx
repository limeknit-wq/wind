import { useEffect, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, SelectFilter, MonthFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';
import { groupwareApi } from '../../../../api/11_groupware';

const STATUS_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '정상', value: '정상' },
  { label: '지각', value: '지각' },
  { label: '조퇴', value: '조퇴' },
  { label: '결근', value: '결근' },
  { label: '휴가', value: '휴가' },
];

const columns = [
  { key: '_no', label: 'NO', width: 50, align: 'center' as const },
  { key: 'workDate', label: '근무일자', width: 110, align: 'center' as const },
  { key: 'orgName', label: '소속', width: 160, align: 'left' as const },
  { key: 'employeeCode', label: '사원코드', width: 100, align: 'center' as const },
  { key: 'employeeName', label: '사원명', width: 90, align: 'center' as const },
  { key: 'checkIn', label: '출근', width: 90, align: 'center' as const },
  { key: 'checkOut', label: '퇴근', width: 90, align: 'center' as const },
  { key: 'workHours', label: '근무시간', width: 90, align: 'right' as const },
  { key: 'status', label: '근태상태', width: 90, align: 'center' as const },
  { key: 'remarks', label: '비고', width: 200, align: 'left' as const },
];

/** 당월 YYYY-MM */
function currentMonth(): string {
  const d = new Date();
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
}

export default function Attendance() {
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [month, setMonth] = useState(currentMonth());
  const [status, setStatus] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    groupwareApi.getAttendance({
      storeCode: getStoreCode(orgValues),
      month: month ? month.replace(/-/g, '') : undefined,
      status: status || undefined,
      employeeName: employeeName || undefined,
    }).then((res) => {
      const result = res.data as any;
      const list = Array.isArray(result) ? result : (result?.content ?? []);
      setData((Array.isArray(list) ? list : []).map((r: any, i: number) => ({ ...r, _no: i + 1 })));
      setTotalCount(result?.totalElements ?? (Array.isArray(list) ? list.length : 0));
    }).catch(() => { setData([]); setTotalCount(0); });
  };

  useEffect(() => {
    fetchData();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <MonthFilter label="기준월" value={month} onChange={setMonth} showQuickButtons />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="근태상태" value={status} onChange={setStatus} options={STATUS_OPTIONS} />
          <SearchInput value={employeeName} onChange={setEmployeeName} placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={data}
        title="출퇴근 기록"
        totalCount={totalCount}
        scrollable
      />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => setEmployeeName(emp.employeeName)}
        title="사원 선택"
      />
    </div>
  );
}
