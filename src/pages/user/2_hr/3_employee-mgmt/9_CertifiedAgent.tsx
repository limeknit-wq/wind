import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, SelectFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const SUB_TABS = ['인증현황', '등록대상'] as const;

const columns = [
  { key: '_no', label: 'NO', width: 40, align: 'center' as const },
  { key: 'certificationYear', label: '인증연도', width: 80, align: 'center' as const },
  { key: 'businessUnitName', label: '사업단', width: 100 },
  { key: 'branchName', label: '지점', width: 90 },
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'rankCode', label: '직급', width: 60 },
  { key: 'certificationGrade', label: '인증등급', width: 90, align: 'center' as const },
  { key: 'careerYears', label: '경력(년)', width: 80, align: 'right' as const },
  { key: 'completedEducation', label: '교육이수', width: 80, align: 'center' as const },
  { key: 'certificationStatus', label: '인증상태', width: 80, align: 'center' as const },
  { key: 'certificationDate', label: '인증일자', width: 100 },
  { key: 'expiryDate', label: '만료일자', width: 100 },
  { key: 'remarks', label: '비고', width: 150 },
];

/* ── 행번호 부여 ── */
function addRowNumbers(rows: any[]): any[] {
  return rows.map((r, i) => ({ ...r, _no: i + 1 }));
}

/* ── 필터 옵션 ── */
const YEAR_OPTIONS = (() => {
  const thisYear = new Date().getFullYear();
  const opts = [{ label: '- 전체 -', value: '' }];
  for (let y = thisYear; y >= thisYear - 5; y--) {
    opts.push({ label: `${y}`, value: `${y}` });
  }
  return opts;
})();

const GRADE_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '우수', value: '1' },
  { label: '최우수', value: '2' },
  { label: '명인', value: '3' },
];

export default function CertifiedAgent() {
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // 필터 상태
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [certificationYear, setCertificationYear] = useState('');
  const [certificationGrade, setCertificationGrade] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const getStatusByTab = () => (activeSubTab === '인증현황' ? 'C' : 'T');

  const fetchData = () => {
    hrApi.getCertifiedAgents({
      storeCode: getStoreCode(orgValues),
      certificationYear: certificationYear || undefined,
      certificationGrade: certificationGrade || undefined,
      certificationStatus: getStatusByTab(),
      employeeName: employeeName || undefined,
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
          <SelectFilter label="인증연도" value={certificationYear} onChange={setCertificationYear} options={YEAR_OPTIONS} />
          <SelectFilter label="인증등급" value={certificationGrade} onChange={setCertificationGrade} options={GRADE_OPTIONS} />
          <SearchInput value={employeeName} onChange={setEmployeeName} placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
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

      <div className="mt-1">
        <BasicTable
          columns={columns}
          data={addRowNumbers(data)}
          title={`우수인증설계사 ${activeSubTab}`}
          totalCount={totalCount}
        />
      </div>

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setEmployeeName(emp.employeeName);
        }}
        title="사원 선택"
      />
    </div>
  );
}
