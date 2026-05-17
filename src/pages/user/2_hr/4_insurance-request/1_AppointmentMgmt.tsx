import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, TextFilter, SelectFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';
import { hrApi } from '../../../../api/2_hr';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

/* ========== 상단: 위촉 관리 리스트 컬럼 ========== */
const managementColumns = [
  { key: 'commission2', label: '위촉년월', width: 80 },
  { key: 'insuranceCompanyName', label: '보험사', width: 80 },
  { key: 'commission22', label: '차수', width: 40 },
  { key: 'commission2Name', label: '위촉접수명', width: 180 },
  { key: 'commissionDate', label: '위촉일', width: 90 },
  {
    key: 'grp_applicationPeriod', label: '신청기간',
    children: [
      { key: 'applicationStartDate', label: '시작일자', width: 90 },
      { key: 'applicationEndDate', label: '종료일자', width: 90 },
    ],
  },
  { key: 'remarks', label: '비고', width: 200 },
  { key: 'totalApplications', label: '신청', width: 50 },
  { key: 'buApprovedCount', label: '사업단승인', width: 70 },
  { key: 'buRejectedCount', label: '사업단반려', width: 70 },
  { key: 'totalReceived', label: '총접수건', width: 60 },
];

/* ========== 하단: 위촉 신청 리스트 컬럼 (그룹 헤더) ========== */
const applicationColumns = [
  { key: 'no', label: 'NO', width: 40 },
  {
    key: 'grp_affiliation', label: '소속정보',
    children: [
      { key: 'businessUnitName', label: '사업단', width: 80 },
      { key: 'headquartersName', label: '본부', width: 80 },
      { key: 'branchName', label: '지점', width: 80 },
      { key: 'employeeCode', label: '사원코드', width: 80 },
      { key: 'employeeName', label: '사원명', width: 70 },
      { key: 'employmentTypeName', label: '재직구분', width: 60 },
    ],
  },
  {
    key: 'grp_commission', label: '위촉신청차수',
    children: [
      { key: 'insuranceCompanyName', label: '보험사', width: 80 },
      { key: 'commission2', label: '위촉년월', width: 80 },
      { key: 'commission22', label: '차수', width: 40 },
      { key: 'masterCommissionDate', label: '위촉일', width: 80 },
      { key: 'englishName', label: '영문명', width: 100 },
      { key: 'careerCertSubmissionYn', label: '경력증명서\n제출여부', width: 70 },
    ],
  },
  {
    key: 'grp_association', label: '협회등록정보',
    children: [
      { key: 'associationRequestYn', label: '협회신청\n유무', width: 60 },
      { key: 'registeredInsuranceCompany', label: '등록보험사', width: 80 },
      { key: 'associationRegistrationDate', label: '협회등록일', width: 80 },
    ],
  },
  {
    key: 'grp_bu', label: '사업단',
    children: [
      { key: 'buProcessingStatusCode', label: '처리상태', width: 70 },
      { key: 'buProcessingContent', label: '처리내용', width: 100 },
    ],
  },
  {
    key: 'grp_hq', label: '본사',
    children: [
      { key: 'hqProcessingStatusCode', label: '처리상태', width: 70 },
      { key: 'hqProcessingContent', label: '처리내용', width: 100 },
    ],
  },
];

export default function AppointmentMgmt() {
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [employeeSearch, setEmployeeSearch] = useState('');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [startMonth, setStartMonth] = useState('2022-01');
  const [endMonth, setEndMonth] = useState('2022-01');
  const [commissionName, setCommissionName] = useState('');

  const [mgmtData, setMgmtData] = useState<any[]>([]);
  const [mgmtCount, setMgmtCount] = useState(0);
  const [appData, setAppData] = useState<any[]>([]);
  const [appCount, setAppCount] = useState(0);
  const [selectedMgmtIndex, setSelectedMgmtIndex] = useState<number | undefined>(undefined);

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

  const fetchData = () => {
    hrApi.getAppointments({
      storeCode: getStoreCode(orgValues),
      insuranceCompanyCode: insuranceCompany || undefined,
      startDate: startMonth ? startMonth.replace('-', '') : undefined,
      endDate: endMonth ? endMonth.replace('-', '') : undefined,
      size: 9999,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setMgmtData(Array.isArray(items) ? items : []);
      setMgmtCount(result.totalElements ?? (Array.isArray(items) ? items.length : 0));
    }).catch(() => {
      setMgmtData([]);
      setMgmtCount(0);
    });
    setAppData([]);
    setAppCount(0);
    setSelectedMgmtIndex(undefined);
  };

  const handleMgmtRowClick = (row: any, index: number) => {
    setSelectedMgmtIndex(index);
    const sn = row.serialNumber;
    if (sn == null) return;
    hrApi.getAppointmentDetail({
      serialNumber: sn,
      storeCode: getStoreCode(orgValues) || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      const list = Array.isArray(items) ? items : [];
      setAppData(list.map((item: any, i: number) => ({ ...item, no: i + 1 })));
      setAppCount(list.length);
    }).catch(() => {
      setAppData([]);
      setAppCount(0);
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <SearchInput value={employeeSearch} onChange={setEmployeeSearch} placeholder="사원" onSearch={() => setEmployeeDialogOpen(true)} />
          <SelectFilter
            label="보험사"
            value={insuranceCompany}
            onChange={setInsuranceCompany}
            options={ALL_INSURANCE_OPTIONS}
            width={140}
          />
        </FilterRow>
        <FilterRow>
          <span className="filter-label">위촉년월</span>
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
          <TextFilter label="위촉접수명" value={commissionName} onChange={setCommissionName} width={140} />
        </FilterRow>
      </FilterArea>

      {/* 상단 그리드: 위촉 관리 리스트 */}
      <DataTable
        columns={managementColumns}
        data={mgmtData}
        title="위촉 관리 리스트"
        totalCount={mgmtCount}
        scrollable
        onRowClick={handleMgmtRowClick}
        selectedIndex={selectedMgmtIndex}
      />

      {/* 하단 그리드: 위촉 신청 리스트 */}
      <DataTable
        columns={applicationColumns}
        data={appData}
        title="위촉 신청 리스트"
        totalCount={appCount}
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
