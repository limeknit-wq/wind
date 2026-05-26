import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import FormTable from '../../../../components/shared/FormTable';
import BasicTable from '../../../../components/shared/BasicTable';
import OrgTree from '../../../../components/shared/OrgTree';
import { OrgFilter, SelectFilter, TextFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { FormInput, FormSelect, FormCheckbox, FormRadio, FormDate } from '../../../../components/shared/FormField';
import { hrApi } from '../../../../api/2_hr';
import { useOrgTree } from '../../../../store/orgStore';
import type { OrgTreeNode } from '../../../../store/orgStore';
import type { Employee } from '../../../../types';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

// ── 하단 탭 정의 ──
const SUB_TABS = [
  '사용인코드(사업단)',
  '보험사위촉이력',
  '경력사항',
  '자격사항',
  '가족사항',
  'FP정보',
  '계좌정보',
  '상벌사항',
  '직책이력',
  '생보협회보수교육',
  '손보협회보수교육',
  '제재이력',
  '불완전판매관리',
  'VOC/민원',
  '첨부파일',
] as const;

const agentCodeColumns = [
  { key: 'insuranceCompanyCode', label: '보험사', width: 80 },
  { key: 'agentCode', label: '사용인코드', width: 100 },
  { key: 'commissionDate', label: '위촉일자', width: 100 },
  { key: 'dismissalDate', label: '해촉일자', width: 100 },
  { key: 'agentCodeStatus', label: '위촉상태', width: 80 },
  { key: 'remarks', label: '비고', width: 150 },
];

// 직급 (직위코드) 드롭다운 — 공용코드 테이블 비어있어 하드코딩
const RANK_FILTER_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '대표이사', value: '대표이사' },
  { label: '전무', value: '전무' },
  { label: '상무', value: '상무' },
  { label: '이사', value: '이사' },
  { label: '부장', value: '부장' },
  { label: '차장', value: '차장' },
  { label: '과장', value: '과장' },
  { label: '대리', value: '대리' },
  { label: '주임', value: '주임' },
  { label: '사원', value: '사원' },
  { label: '사업단장', value: '사업단장' },
  { label: '본부장', value: '본부장' },
  { label: '지점장', value: '지점장' },
  { label: '지점장(A)', value: '지점장(A)' },
  { label: '센터장', value: '센터장' },
  { label: '팀장', value: '팀장' },
  { label: 'FC', value: 'FC' },
  { label: '팀장(A)', value: '팀장(A)' },
  { label: 'FC(리더)', value: 'FC(리더)' },
];

// 직책 (직책코드) 드롭다운
const POSITION_FILTER_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '본사_전체', value: '본사_전체' },
  { label: '본사_인사', value: '본사_인사' },
  { label: '본사_회계', value: '본사_회계' },
  { label: '본사_계약', value: '본사_계약' },
  { label: 'admin', value: 'admin' },
  { label: '본사_수수료', value: '본사_수수료' },
  { label: '본사_준법', value: '본사_준법' },
  { label: '사업단장', value: '사업단장' },
  { label: '사업단스텝', value: '사업단스텝' },
  { label: '사업단_회계', value: '사업단_회계' },
  { label: '사업단_인사', value: '사업단_인사' },
  { label: '사업단_계약', value: '사업단_계약' },
  { label: '사업단_수수료', value: '사업단_수수료' },
  { label: '사업단_준법', value: '사업단_준법' },
  { label: '본부장', value: '본부장' },
  { label: '본부스텝', value: '본부스텝' },
  { label: '본부장_계약', value: '본부장_계약' },
  { label: '본부장_수수료X', value: '본부장_수수료X' },
  { label: '센터(팀)장', value: '센터(팀)장' },
  { label: '센터(팀)스텝', value: '센터(팀)스텝' },
  { label: '센터(팀)장_계약', value: '센터(팀)장_계약' },
  { label: '센터장_수수료X', value: '센터장_수수료X' },
  { label: '팀장', value: '팀장' },
  { label: '팀스텝', value: '팀스텝' },
  { label: '팀장_계약', value: '팀장_계약' },
  { label: '팀장_수수료X', value: '팀장_수수료X' },
  { label: 'FC', value: 'FC' },
  { label: '후보자', value: '후보자' },
];

// 기본항목 폼 내 직급 드롭다운 옵션
const RANK_FORM_OPTIONS = [
  { label: '-', value: '' },
  { label: '대표이사', value: 'A00' }, { label: '부사장', value: 'A01' },
  { label: '전무', value: 'A02' }, { label: '상무', value: 'A03' },
  { label: '이사', value: 'A04' }, { label: '부장', value: 'B00' },
  { label: '차장', value: 'B01' }, { label: '과장', value: 'B02' },
  { label: '대리', value: 'C00' }, { label: '주임', value: 'C01' },
  { label: '사원', value: 'D00' },
  { label: '사업단장', value: 'E01' }, { label: '본부장', value: 'E02' },
  { label: '지점장', value: 'E03' }, { label: '지점장(A)', value: 'E04' },
  { label: '센터장', value: 'F00' }, { label: '팀장', value: 'F01' },
  { label: 'FC', value: 'E00' }, { label: '수습', value: 'E05' },
  { label: '팀장(A)', value: 'F02' }, { label: 'FC(리더)', value: 'E06' },
];

// 권한(조직) 드롭다운 옵션
const AUTH_OPTIONS = [
  { label: '-', value: '' },
  { label: '본사_전체', value: '본사_전체' },
  { label: '본사_인사', value: '본사_인사' },
  { label: '본사_회계', value: '본사_회계' },
  { label: '본사_계약', value: '본사_계약' },
  { label: 'admin', value: 'admin' },
  { label: '사업단장', value: '사업단장' },
  { label: '사업단스텝', value: '사업단스텝' },
  { label: '본부장', value: '본부장' },
  { label: '본부스텝', value: '본부스텝' },
  { label: '센터(팀)장', value: '센터(팀)장' },
  { label: '센터(팀)스텝', value: '센터(팀)스텝' },
  { label: '팀장', value: '팀장' },
  { label: '팀스텝', value: '팀스텝' },
  { label: 'FC', value: 'FC' },
  { label: '후보자', value: '후보자' },
];

// 사원구분 드롭다운
const EMPLOYEE_TYPE_OPTIONS = [
  { label: '영업사원', value: '001' },
  { label: '임직원', value: '002' },
];

// 재직구분 드롭다운
const EMPLOYMENT_TYPE_OPTIONS = [
  { label: '위촉', value: '001' },
  { label: '해촉', value: '002' },
  { label: '후보자', value: '003' },
  { label: '재직', value: '100' },
  { label: '퇴직', value: '101' },
];

// 자격증종류 드롭다운
const CERT_TYPE_OPTIONS = [
  { label: '-', value: '' },
  { label: '변액보험판매관리사', value: '변액보험판매관리사' },
  { label: '투자권유대행인', value: '투자권유대행인' },
];

// 생보/손보 협회 자격 드롭다운
const QUALIFICATION_OPTIONS = [
  { label: '-', value: '' },
  { label: '유자격', value: 'Y' },
  { label: '무자격', value: 'N' },
];

// 경력 드롭다운
const CAREER_OPTIONS = [
  { label: '-', value: '' },
  { label: '유', value: 'Y' },
  { label: '무', value: 'N' },
];

// 보험사 드롭다운 (생보/손보 공통)
const INSURER_OPTIONS = [
  { label: '-', value: '' },
  { label: '둘다', value: '99' },
  { label: '생보', value: '01' },
  { label: '손보', value: '02' },
];

export default function EmployeeInfoAdmin() {
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [filterName, setFilterName] = useState('');
  const [filterCode, setFilterCode] = useState('');
  const [filterRank, setFilterRank] = useState('');
  const [filterPosition, setFilterPosition] = useState('');
  const [filterUniqueNumber, setFilterUniqueNumber] = useState('');
  const [selectedOrg, setSelectedOrg] = useState<OrgTreeNode | null>(null);
  const [employees, setEmployees] = useState<Employee[]>([]);
  const [selectedEmployee, setSelectedEmployee] = useState<Employee | null>(null);
  const [totalCount, setTotalCount] = useState(0);
  const [loading, setLoading] = useState(false);
  const [agentCodes, setAgentCodes] = useState<any[]>([]);
  const orgTree = useOrgTree();

  // 조직트리 클릭 시 해당 조직 직속 사원만 조회 (directStore 기준, BFS 없이 빠름)
  const fetchEmployeesDirect = useCallback(async (directStoreCode: string) => {
    setLoading(true);
    try {
      const res = await hrApi.getEmployees({
        storeCode: directStoreCode,
        directOnly: 'true',
        page: 0,
        size: 200,
        sort: 'positionCode,asc',
      });
      const data = res.data as any;
      const list = data?.content ?? [];
      setEmployees(list);
      setTotalCount(data?.totalElements ?? list.length);
    } catch (e) {
      console.error('사원 목록 조회 실패', e);
      setEmployees([]);
      setTotalCount(0);
    } finally {
      setLoading(false);
    }
  }, []);

  // 조회 버튼: 필터 조건 적용 (BFS 포함)
  const fetchEmployeesFiltered = useCallback(async () => {
    setLoading(true);
    try {
      const res = await hrApi.getEmployees({
        storeCode: getStoreCode(orgValues),
        employeeName: filterName || undefined,
        employeeCode: filterCode || undefined,
        rankCode: filterRank || undefined,
        positionCode: filterPosition || undefined,
        uniqueNumber: filterUniqueNumber || undefined,
        page: 0,
        size: 200,
        sort: 'positionCode,asc',
      });
      const data = res.data as any;
      const list = data?.content ?? [];
      setEmployees(list);
      setTotalCount(data?.totalElements ?? list.length);
    } catch (e) {
      console.error('사원 목록 조회 실패', e);
      setEmployees([]);
      setTotalCount(0);
    } finally {
      setLoading(false);
    }
  }, [orgValues, filterName, filterCode, filterRank, filterPosition, filterUniqueNumber]);

  // 사원 상세 조회
  const fetchEmployeeDetail = useCallback(async (employeeCode: string) => {
    try {
      const res = await hrApi.getEmployee(employeeCode);
      const data = res.data as any;
      if (data?.content) setSelectedEmployee(data.content);
      else if (data?.employeeCode) setSelectedEmployee(data);
    } catch (e) {
      console.error('사원 상세 조회 실패', e);
    }
  }, []);

  // 사용인코드 조회
  const fetchAgentCodes = useCallback(async (employeeCode: string) => {
    try {
      const res = await hrApi.getAgentCodes({ employeeCode, page: 0, size: 100 });
      const data = res.data as any;
      setAgentCodes(data?.content ?? (Array.isArray(data) ? data : []));
    } catch {
      setAgentCodes([]);
    }
  }, []);

  const handleSearch = () => fetchEmployeesFiltered();

  const handleOrgSelect = (node: OrgTreeNode) => {
    setSelectedOrg(node);
    fetchEmployeesDirect(node.storeCode);
  };

  const handleEmployeeClick = (emp: Employee) => {
    if (emp.employeeCode) {
      fetchEmployeeDetail(emp.employeeCode);
      fetchAgentCodes(emp.employeeCode);
    }
  };

  const emp = selectedEmployee;

  // ── 기본항목 폼 레이아웃 (MegaNet 스크린샷 기준) ──
  const basicInfoFields = [
    // Row 1: 소속 (상위조직 전체)
    [
      { label: '소속', value: <FormInput value={emp?.storeName ?? ''} readOnly width={400} />, span: 5 },
    ],
    // Row 2: 사원코드 | 유치사원코드 | 사원명 | 영문명
    [
      { label: '사원코드', value: <FormInput value={emp?.employeeCode ?? ''} readOnly width={100} /> },
      { label: '유치사원코드', value: <FormInput value={emp?.introducerEmployeeCode ?? ''} readOnly width={100} /> },
      { label: '사원명', value: <FormInput value={emp?.employeeName ?? ''} readOnly width={80} /> },
      { label: '영문명', value: <FormInput value={emp?.employeeNameEnglish ?? ''} readOnly width={140} /> },
    ],
    // Row 3: 주민번호 | 고유번호 | 전화번호(휴대폰)
    [
      { label: '주민번호', value: <FormInput value={emp?.residentNumber ?? ''} readOnly width={140} /> },
      { label: '고유번호', value: <FormInput value={emp?.associationUniqueNumber ?? ''} readOnly width={140} /> },
      { label: '휴대폰', value: <FormInput value={emp?.mobile ?? ''} readOnly width={120} /> },
    ],
    // Row 4: 이메일 | 입사일자 | 퇴사일자 | 위촉일자 | 해촉일자
    [
      { label: '이메일', value: <FormInput value={emp?.email ?? ''} readOnly width={140} /> },
      { label: '입사일자', value: <FormInput value={emp?.joinDate ?? ''} readOnly width={80} /> },
      { label: '퇴사일자', value: <FormInput value={emp?.resignDate ?? ''} readOnly width={80} /> },
      { label: '위촉일자', value: <FormInput value={emp?.commissionDate ?? ''} readOnly width={80} /> },
      { label: '해촉일자', value: <FormInput value={emp?.dismissalDate ?? ''} readOnly width={80} /> },
    ],
    // Row 5: 재직구분 — 드롭다운: 사원구분(영업사원/임직원) + 재직구분(위촉/해촉/재직 등)
    [
      { label: '재직구분', value: (
        <div className="flex-row" style={{ gap: 4 }}>
          <FormSelect value={emp?.employeeType ?? ''} options={EMPLOYEE_TYPE_OPTIONS} width={100} disabled />
          <FormSelect value={emp?.employmentType ?? ''} options={EMPLOYMENT_TYPE_OPTIONS} width={80} disabled />
        </div>
      ), span: 2 },
    ],
    // Row 6: 직급 드롭다운 | 일자 | 권한(조직) 드롭다운
    [
      { label: '직급', value: <FormSelect value={emp?.positionCode ?? ''} options={RANK_FORM_OPTIONS} width={100} disabled /> },
      { label: '일자', value: <FormInput value={emp?.commissionDate ?? ''} readOnly width={80} /> },
      { label: '권한(조직)', value: <FormSelect value={emp?.dutyCode ?? ''} options={AUTH_OPTIONS} width={120} disabled /> },
    ],
    // Row 7: 주소 (full width)
    [
      { label: '주소', value: <FormInput value={[emp?.currentZipCode, emp?.currentAddress1, emp?.currentAddress2].filter(Boolean).join(' ')} readOnly width={500} />, span: 5 },
    ],
    // Row 8: 협회등록여부 | 생보수금인 | 손보수금인
    [
      { label: '협회등록여부', value: <FormInput value={emp?.associationRegistrationStatus ?? ''} readOnly width={40} /> },
      { label: '생보수금인', value: <FormInput value={emp?.lifeInsuranceCompany ?? ''} readOnly width={80} /> },
      { label: '손보수금인', value: <FormInput value={emp?.nonLifeInsuranceCompany ?? ''} readOnly width={80} /> },
    ],
    // Row 9: 생보협회 — 자격 드롭다운 | 경력 드롭다운 | 보험사 드롭다운 | 등록일 | 말소일
    [
      { label: '생보협회', value: (
        <div className="flex-row" style={{ gap: 4, alignItems: 'center' }}>
          <FormSelect value={emp?.lifeQualificationCategory ?? ''} options={QUALIFICATION_OPTIONS} width={60} disabled />
          <span style={{ fontSize: 11 }}>경력</span>
          <FormSelect value={emp?.lifeAssociationCareerYn ?? ''} options={CAREER_OPTIONS} width={40} disabled />
          <span style={{ fontSize: 11 }}>보험사</span>
          <FormSelect value={emp?.lifeAssociationInsurer ?? ''} options={INSURER_OPTIONS} width={60} disabled />
          <span style={{ fontSize: 11 }}>등록일</span>
          <FormInput value={emp?.lifeAssociationRegistrationDate ?? ''} readOnly width={80} />
          <span style={{ fontSize: 11 }}>말소일</span>
          <FormInput value={emp?.lifeAssociationCancellationDate ?? ''} readOnly width={80} />
        </div>
      ), span: 5 },
    ],
    // Row 10: 손보협회 — 자격 드롭다운 | 경력 드롭다운 | 보험사 드롭다운 | 등록일 | 말소일
    [
      { label: '손보협회', value: (
        <div className="flex-row" style={{ gap: 4, alignItems: 'center' }}>
          <FormSelect value={emp?.nonLifeQualificationCategory ?? ''} options={QUALIFICATION_OPTIONS} width={60} disabled />
          <span style={{ fontSize: 11 }}>경력</span>
          <FormSelect value={emp?.nonLifeAssociationCareerYn ?? ''} options={CAREER_OPTIONS} width={40} disabled />
          <span style={{ fontSize: 11 }}>보험사</span>
          <FormSelect value={emp?.nonLifeAssociationInsurer ?? ''} options={INSURER_OPTIONS} width={60} disabled />
          <span style={{ fontSize: 11 }}>등록일</span>
          <FormInput value={emp?.nonLifeAssociationRegistrationDate ?? ''} readOnly width={80} />
          <span style={{ fontSize: 11 }}>말소일</span>
          <FormInput value={emp?.nonLifeAssociationCancellationDate ?? ''} readOnly width={80} />
        </div>
      ), span: 5 },
    ],
    // Row 11: 협회등록지점 | 소속협회지점 | 로그인 (가능/불가 라디오) | 저장 버튼
    [
      { label: '협회등록지점', value: <FormInput value={emp?.affiliatedBranchAssociationCode ?? ''} readOnly width={60} /> },
      { label: '소속협회지점', value: <FormInput value={emp?.associationDeclarationName ?? ''} readOnly width={100} /> },
      { label: '로그인', value: (
        <div className="flex-row" style={{ gap: 4, alignItems: 'center' }}>
          <FormRadio
            name="loginAccess"
            value={emp?.activeYn === 'Y' ? 'Y' : 'N'}
            options={[{ label: '가능', value: 'Y' }, { label: '불가', value: 'N' }]}
          />
          <button type="button" className="btn btn-sm" style={{ padding: '1px 8px', fontSize: 11 }}
            onClick={() => alert('저장 기능은 준비 중입니다.')}>저장</button>
        </div>
      ) },
    ],
    // Row 12: 은행 | 계좌번호 | 예금주
    [
      { label: '은행', value: <FormInput value={emp?.bank ?? ''} readOnly width={80} /> },
      { label: '계좌번호', value: <FormInput value={emp?.accountNumber ?? ''} readOnly width={140} /> },
      { label: '예금주', value: <FormInput value={emp?.accountHolder ?? ''} readOnly width={80} /> },
    ],
    // Row 13: 변액유무 | 변액취득일 | 변액자격번호 | 자격증종류 드롭다운
    [
      { label: '변액유무', value: <FormInput value={emp?.variableQualification ?? ''} readOnly width={40} /> },
      { label: '변액취득일', value: <FormInput value={emp?.variableDate ?? ''} readOnly width={80} /> },
      { label: '변액자격번호', value: <FormInput value={emp?.variableNumber ?? ''} readOnly width={100} /> },
      { label: '자격증종류', value: <FormSelect value={emp?.variableCertificateType ?? ''} options={CERT_TYPE_OPTIONS} width={140} disabled /> },
    ],
    // Row 14: 소득구분 (체크박스) | 영업게시일
    [
      { label: '소득구분', value: (
        <div className="flex-row" style={{ gap: 8, alignItems: 'center' }}>
          <FormCheckbox checked={emp?.incomeTypeEmployment === 'Y'} text="근로소득" disabled />
          <FormCheckbox checked={emp?.incomeTypeBusiness === 'Y'} text="사업소득" disabled />
          <FormCheckbox checked={emp?.incomeTypeOther === 'Y'} text="기타소득" disabled />
        </div>
      ), span: 2 },
      { label: '영업게시일', value: <FormInput value={emp?.businessStartDate ?? ''} readOnly width={80} /> },
    ],
  ];

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <SearchInput value={filterName} onChange={setFilterName} placeholder="사원" onSearch={() => setEmployeeDialogOpen(true)} />
          <SearchInput value={filterCode} onChange={setFilterCode} placeholder="사번" onSearch={() => setEmployeeDialogOpen(true)} />
          <SelectFilter label="직급" value={filterRank} onChange={setFilterRank} options={RANK_FILTER_OPTIONS} width={100} />
          <SelectFilter label="직책" value={filterPosition} onChange={setFilterPosition} options={POSITION_FILTER_OPTIONS} width={120} />
          <TextFilter label="고유번호" value={filterUniqueNumber} onChange={setFilterUniqueNumber} width={120} />
        </FilterRow>
      </FilterArea>

      <div className="split-layout">
        <div className="split-left">
          <OrgTree
            nodes={orgTree ?? []}
            selectedCode={selectedOrg?.storeCode}
            onSelect={handleOrgSelect}
            employees={employees.map((e) => ({
              employeeCode: e.employeeCode ?? '',
              employeeName: e.employeeName ?? '',
              rankCode: e.rankCode,
              rankName: e.rankName,
              resignedYn: e.resignedYn,
            }))}
            selectedEmployeeCode={selectedEmployee?.employeeCode}
            onEmployeeClick={(emp) => handleEmployeeClick({ employeeCode: emp.employeeCode } as Employee)}
          />
        </div>

        <div className="split-right">
          <FormTable title="◈ 기본항목" fields={basicInfoFields} />

          <div className="mt-2">
            <div className="sub-tabs" style={{ flexWrap: 'wrap' }}>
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
            {activeSubTab === '사용인코드(사업단)' && (
              <BasicTable
                columns={agentCodeColumns}
                data={agentCodes}
                totalCount={agentCodes.length}
              />
            )}
            {activeSubTab === '보험사위촉이력' && (
              <BasicTable
                columns={[
                  { key: 'insuranceCompanyCode', label: '보험사코드', width: 80 },
                  { key: 'commissionDate', label: '위촉일자', width: 100 },
                  { key: 'dismissalDate', label: '해촉일자', width: 100 },
                  { key: 'statusName', label: '상태', width: 80 },
                  { key: 'remarks', label: '비고', width: 200 },
                ]}
                data={[]}
                totalCount={0}
              />
            )}
            {activeSubTab === '경력사항' && (
              <BasicTable
                columns={[
                  { key: 'companyName', label: '회사명', width: 120 },
                  { key: 'startDate', label: '시작일', width: 100 },
                  { key: 'endDate', label: '종료일', width: 100 },
                  { key: 'department', label: '부서', width: 100 },
                  { key: 'position', label: '직위', width: 80 },
                  { key: 'duty', label: '담당업무', width: 150 },
                ]}
                data={[]}
                totalCount={0}
              />
            )}
            {activeSubTab === '자격사항' && (
              <BasicTable
                columns={[
                  { key: 'certName', label: '자격증명', width: 150 },
                  { key: 'issueDate', label: '취득일', width: 100 },
                  { key: 'issuer', label: '발급기관', width: 120 },
                  { key: 'certNumber', label: '자격증번호', width: 120 },
                ]}
                data={[]}
                totalCount={0}
              />
            )}
            {activeSubTab === '가족사항' && (
              <BasicTable
                columns={[
                  { key: 'relation', label: '관계', width: 60 },
                  { key: 'name', label: '성명', width: 80 },
                  { key: 'residentNumber', label: '주민번호', width: 120 },
                  { key: 'birthDate', label: '생년월일', width: 100 },
                  { key: 'remarks', label: '비고', width: 200 },
                ]}
                data={[]}
                totalCount={0}
              />
            )}
            {activeSubTab === 'FP정보' && (
              <BasicTable
                columns={[
                  { key: 'fpCode', label: 'FP코드', width: 100 },
                  { key: 'fpName', label: 'FP명', width: 100 },
                  { key: 'startDate', label: '시작일', width: 100 },
                  { key: 'endDate', label: '종료일', width: 100 },
                  { key: 'status', label: '상태', width: 80 },
                ]}
                data={[]}
                totalCount={0}
              />
            )}
            {activeSubTab === '계좌정보' && (
              <BasicTable
                columns={[
                  { key: 'bankName', label: '은행', width: 100 },
                  { key: 'accountNumber', label: '계좌번호', width: 150 },
                  { key: 'accountHolder', label: '예금주', width: 80 },
                  { key: 'startDate', label: '시작일', width: 100 },
                  { key: 'endDate', label: '종료일', width: 100 },
                  { key: 'remarks', label: '비고', width: 150 },
                ]}
                data={[]}
                totalCount={0}
              />
            )}
            {activeSubTab === '상벌사항' && (
              <BasicTable
                columns={[
                  { key: 'date', label: '일자', width: 100 },
                  { key: 'type', label: '구분', width: 60 },
                  { key: 'content', label: '내용', width: 250 },
                  { key: 'remarks', label: '비고', width: 200 },
                ]}
                data={[]}
                totalCount={0}
              />
            )}
            {activeSubTab === '직책이력' && (
              <BasicTable
                columns={[
                  { key: 'changeDate', label: '변경일자', width: 100 },
                  { key: 'positionBefore', label: '변경전 직책', width: 100 },
                  { key: 'positionAfter', label: '변경후 직책', width: 100 },
                  { key: 'reason', label: '사유', width: 200 },
                ]}
                data={[]}
                totalCount={0}
              />
            )}
            {activeSubTab === '생보협회보수교육' && (
              <BasicTable
                columns={[
                  { key: 'educationYear', label: '교육년도', width: 80 },
                  { key: 'educationName', label: '교육명', width: 200 },
                  { key: 'completedYn', label: '이수여부', width: 60 },
                  { key: 'startDate', label: '시작일', width: 100 },
                  { key: 'endDate', label: '종료일', width: 100 },
                ]}
                data={[]}
                totalCount={0}
              />
            )}
            {activeSubTab === '손보협회보수교육' && (
              <BasicTable
                columns={[
                  { key: 'educationYear', label: '교육년도', width: 80 },
                  { key: 'educationName', label: '교육명', width: 200 },
                  { key: 'completedYn', label: '이수여부', width: 60 },
                  { key: 'startDate', label: '시작일', width: 100 },
                  { key: 'endDate', label: '종료일', width: 100 },
                ]}
                data={[]}
                totalCount={0}
              />
            )}
            {activeSubTab === '제재이력' && (
              <BasicTable
                columns={[
                  { key: 'sanctionDate', label: '제재일자', width: 100 },
                  { key: 'sanctionType', label: '제재유형', width: 100 },
                  { key: 'content', label: '내용', width: 250 },
                  { key: 'period', label: '기간', width: 100 },
                ]}
                data={[]}
                totalCount={0}
              />
            )}
            {activeSubTab === '불완전판매관리' && (
              <BasicTable
                columns={[
                  { key: 'registDate', label: '등록일자', width: 100 },
                  { key: 'insurerName', label: '보험사', width: 100 },
                  { key: 'policyNumber', label: '증권번호', width: 120 },
                  { key: 'content', label: '내용', width: 250 },
                ]}
                data={[]}
                totalCount={0}
              />
            )}
            {activeSubTab === 'VOC/민원' && (
              <BasicTable
                columns={[
                  { key: 'receiveDate', label: '접수일자', width: 100 },
                  { key: 'vocType', label: '구분', width: 80 },
                  { key: 'insurerName', label: '보험사', width: 100 },
                  { key: 'content', label: '내용', width: 250 },
                  { key: 'status', label: '처리상태', width: 80 },
                ]}
                data={[]}
                totalCount={0}
              />
            )}
            {activeSubTab === '첨부파일' && (
              <BasicTable
                columns={[
                  { key: 'fileName', label: '파일명', width: 200 },
                  { key: 'fileSize', label: '크기', width: 80 },
                  { key: 'uploadDate', label: '등록일', width: 100 },
                  { key: 'remarks', label: '비고', width: 200 },
                ]}
                data={[]}
                totalCount={0}
              />
            )}
          </div>
        </div>
      </div>

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setFilterCode(emp.employeeCode);
          setFilterName(emp.employeeName);
        }}
        title="사원 선택"
      />
    </div>
  );
}
