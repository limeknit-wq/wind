import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, TextFilter, SelectFilter, MonthFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

/* ── 상단 그리드: 위촉 사원 리스트 ── */
const employeeColumns = [
  { key: 'businessUnitName', label: '사업단', width: 80 },
  { key: 'headquartersName', label: '본부', width: 80 },
  { key: 'branchName', label: '지점', width: 80 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'employeeType', label: '재직구분', width: 60 },
  { key: 'assocGroup', label: '협회등록관련', children: [
    { key: 'lifeRegistrationYn', label: '등록보험사', width: 80 },
    { key: 'associationUniqueNumber', label: '협회등록일', width: 90 },
  ]},
  { key: 'personalGroup', label: '사원기본정보', children: [
    { key: 'residentNumber', label: '주민번호', width: 110 },
    { key: 'mobile', label: '휴대폰', width: 110 },
    { key: 'currentZipCode', label: '우편번호', width: 70 },
    { key: 'currentAddress1', label: '주소', width: 200 },
    { key: 'currentAddress2', label: '상세주소', width: 150 },
    { key: 'email', label: '이메일', width: 150 },
    { key: 'foreignerYn', label: '내외국인', width: 70 },
    { key: 'nationality', label: '국적', width: 70 },
    { key: 'employeeNameEnglish', label: '영문명', width: 100 },
    { key: 'insuranceCareer', label: '경력구분', width: 70 },
    { key: 'qualificationTypes', label: '자격구분', width: 100 },
  ]},
  { key: 'variableGroup', label: '변액자격', children: [
    { key: 'variableQualification', label: '변액유무', width: 70 },
    { key: 'variableDate', label: '취득일', width: 80 },
    { key: 'variableNumber', label: '자격번호', width: 100 },
    { key: 'variableCertificateType', label: '자격증종류', width: 80 },
  ]},
];

/* ── 하단 그리드: 위촉 신청 리스트 ── */
const detailColumns = [
  { key: 'no', label: 'NO', width: 40 },
  { key: 'appointGroup', label: '위촉신청차수', children: [
    { key: 'insuranceCompanyName', label: '보험사', width: 100 },
    { key: 'commission2', label: '위촉년월', width: 80 },
    { key: 'commission22', label: '차수', width: 50 },
    { key: 'commissionDate', label: '위촉일', width: 90 },
  ]},
  { key: 'insuranceCompanySubBranchCode', label: '보험사지점코드', width: 100 },
  { key: 'subBranchCodeCode', label: '보험사지점명', width: 100 },
  { key: 'associationRequestYn', label: '협회신청유무', width: 90 },
  { key: 'applicationQualification', label: '신청자격', width: 80 },
  { key: 'variableRequestYn', label: '변액신청', width: 70 },
  { key: 'careerCertSubmissionYn', label: '경력증명서제출여부', width: 120 },
  { key: 'buGroup', label: '사업단', children: [
    { key: 'buProcessingStatusCode', label: '처리상태', width: 70 },
    { key: 'buProcessingContent', label: '처리내용', width: 120 },
  ]},
  { key: 'hqGroup', label: '본사', children: [
    { key: 'hqProcessingStatusCode', label: '처리상태', width: 70 },
    { key: 'hqProcessingContent', label: '처리내용', width: 120 },
  ]},
];

export default function AppointmentBranch() {
  /* ── 필터 state ── */
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [employeeName, setEmployeeName] = useState('');
  const [insuranceCompanyCode, setInsuranceCompanyCode] = useState('');
  const [startMonth, setStartMonth] = useState('2022-01');
  const [endMonth, setEndMonth] = useState('2022-01');
  const [commission2Name, setCommission2Name] = useState('');

  /* ── 데이터 state ── */
  const [employees, setEmployees] = useState<any[]>([]);
  const [details, setDetails] = useState<any[]>([]);
  const [selectedIndex, setSelectedIndex] = useState<number | undefined>(undefined);
  const [selectedEmployeeCode, setSelectedEmployeeCode] = useState<string | null>(null);

  /* ── 상단 그리드 조회 ── */
  const handleSearch = () => {
    setDetails([]);
    setSelectedIndex(undefined);
    setSelectedEmployeeCode(null);

    const sm = startMonth ? startMonth.replace('-', '') : undefined;
    const em = endMonth ? endMonth.replace('-', '') : undefined;

    hrApi.getAppointmentEmployees({
      storeCode: getStoreCode(orgValues),
      startMonth: sm,
      endMonth: em,
      insuranceCompanyCode: insuranceCompanyCode || undefined,
      employeeCode: employeeCode || undefined,
      employeeName: employeeName || undefined,
    }).then((res) => {
      const result = res.data as any;
      let items: any[] = result.content ?? result;

      // 위촉접수명 프론트 필터링 (백엔드 미지원)
      if (commission2Name) {
        items = items.filter((r: any) =>
          r.commission2Name && r.commission2Name.includes(commission2Name)
        );
      }

      // 사원코드 기준 중복 제거 (상단 그리드는 사원 단위)
      const seen = new Set<string>();
      const unique: any[] = [];
      for (const row of items) {
        const ec = row.employeeCode;
        if (ec && !seen.has(ec)) {
          seen.add(ec);
          unique.push(row);
        }
      }
      setEmployees(unique);
    });
  };

  /* ── 사원 행 클릭 → 하단 상세 조회 ── */
  const handleRowClick = (row: any, index: number) => {
    const ec = row.employeeCode;
    if (!ec) return;
    setSelectedIndex(index);
    setSelectedEmployeeCode(ec);

    hrApi.getAppointmentEmployeeDetail({ employeeCode: ec }).then((res) => {
      const result = res.data as any;
      const items: any[] = result.content ?? result;
      setDetails(items.map((d: any, i: number) => ({ ...d, no: i + 1 })));
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} maxLevel={3} />
        </FilterRow>
        <FilterRow>
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원코드" onSearch={() => setEmployeeDialogOpen(true)} />
          <SearchInput value={employeeName} onChange={setEmployeeName} placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
          <SelectFilter label="보험사" value={insuranceCompanyCode} onChange={setInsuranceCompanyCode} options={ALL_INSURANCE_OPTIONS} width={150} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="위촉년월(시작)" value={startMonth} onChange={setStartMonth} />
          <MonthFilter label="위촉년월(종료)" value={endMonth} onChange={setEndMonth} />
          <TextFilter label="위촉접수명" value={commission2Name} onChange={setCommission2Name} width={150} />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={employeeColumns}
        data={employees}
        title="위촉 사원 리스트"
        totalCount={employees.length}
        onRowClick={handleRowClick}
        selectedIndex={selectedIndex}
      />

      <div className="mt-2">
        <DataTable
          columns={detailColumns}
          data={details}
          title={`위촉 신청 리스트${selectedEmployeeCode ? ` (${selectedEmployeeCode})` : ''}`}
          totalCount={details.length}
        />
      </div>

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
