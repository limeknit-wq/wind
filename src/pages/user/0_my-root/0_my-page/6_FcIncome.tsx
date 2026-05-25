import { useState } from 'react';
import { mypageApi } from '../../../../api/0_mypage';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import { OrgFilter, DateRangeFilter, SearchInput , getStoreCode } from '../../../../components/shared/FilterField';
import BasicTable from '../../../../components/shared/BasicTable';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'bizUnit', label: '사업단', width: 80 },
  { key: 'hq', label: '본부', width: 80 },
  { key: 'branch', label: '지점', width: 80 },
  { key: 'centerTeam', label: '센터(팀)', width: 80 },
  { key: 'team', label: '팀', width: 80 },
  { key: 'empCode', label: '사원코드', width: 90 },
  { key: 'empName', label: '사원명', width: 80 },
  { key: 'attrMonth', label: '귀속년월', width: 90 },
  { key: 'taxBase', label: '과표', width: 100 },
  { key: 'incomeTax', label: '소득세', width: 100 },
  { key: 'localTax', label: '지방세', width: 100 },
  { key: 'taxTotal', label: '세액계', width: 100 },
];

export default function FcIncome() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [empSearch, setEmpSearch] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = async () => {
    try {
      const res = await mypageApi.getCommission({ storeCode: getStoreCode(orgValues) });
      const result = res.data?.content ?? res.data ?? [];
      setData(Array.isArray(result) ? result : []);
      setTotalCount(res.data?.totalElements ?? (Array.isArray(result) ? result.length : 0));
    } catch (error) {
      console.error('Failed to fetch FC income:', error);
    }
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea
        onSearch={handleSearch}
        extraButtons={
          <button type="button" className="btn btn-outline-primary">
            사업소득원천징수영수증 출력
          </button>
        }
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="귀속년월"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            showQuickButtons
          />
        </FilterRow>
        <FilterRow>
          <span className="filter-label">사원</span>
          <span style={{ fontSize: 13, color: 'var(--text-primary)', marginRight: 8 }}>COCEO, 공동대표</span>
          <SearchInput
            value={empSearch}
            onChange={setEmpSearch}
            placeholder="사원 검색"
            width={140}
          onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={data}
        title="사업소득신고"
        totalCount={totalCount}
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
