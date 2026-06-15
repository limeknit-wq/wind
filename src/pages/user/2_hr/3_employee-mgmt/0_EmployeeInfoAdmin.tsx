import { useState, useCallback, useEffect, useRef } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import FormTable from '../../../../components/shared/FormTable';
import BasicTable from '../../../../components/shared/BasicTable';
import OrgTree from '../../../../components/shared/OrgTree';
import type { OrgTreeEmployee } from '../../../../components/shared/OrgTree';
import { OrgFilter, SelectFilter, TextFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { FormInput, FormSelect, FormCheckbox, FormRadio, FormDate } from '../../../../components/shared/FormField';
import { hrApi } from '../../../../api/2_hr';
import apiClient from '../../../../api/client';
import { useOrgTree, pickMegalifeSubtree } from '../../../../store/orgStore';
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
  const [subTabData, setSubTabData] = useState<any[]>([]);
  const orgTree = useOrgTree();

  // 캐시 기반 사원 트리맵: storeCode → OrgTreeEmployee[] (퇴직자 제외)
  const [filteredEmpMap, setFilteredEmpMap] = useState<Record<string, OrgTreeEmployee[]>>({});

  // 페이지 진입 시 한 번만 로드 (SY_마감_사원마스터 캐시 기반)
  useEffect(() => {
    apiClient.get('/v1/system/generic/employees/tree-map', { skipLoading: true } as any)
      .then((res) => {
        const data = res.data as Record<string, OrgTreeEmployee[]>;
        // 퇴직자 제외한 맵 생성
        const filtered: Record<string, OrgTreeEmployee[]> = {};
        for (const [code, list] of Object.entries(data)) {
          const active = list.filter((e) => e.resignedYn !== 'Y' && e.resignedYn !== 'T');
          if (active.length > 0) filtered[code] = active;
        }
        setFilteredEmpMap(filtered);
      })
      .catch((e) => console.error('사원 트리맵 로드 실패', e));
  }, []);

  // 조직트리 클릭 시 캐시에서 즉시 조회 (API 호출 없음)
  const selectOrgEmployees = useCallback((storeCode: string) => {
    const list = filteredEmpMap[storeCode] ?? [];
    setTotalCount(list.length);
  }, [filteredEmpMap]);

  // 조회 버튼: 필터 조건 적용 (BFS 포함, 기존 API 사용)
  const fetchEmployeesFiltered = useCallback(async () => {
    setLoading(true);
    try {
      const res = await apiClient.get('/v1/hr/employees', {
        params: {
          storeCode: getStoreCode(orgValues),
          employeeName: filterName || undefined,
          employeeCode: filterCode || undefined,
          rankCode: filterRank || undefined,
          positionCode: filterPosition || undefined,
          uniqueNumber: filterUniqueNumber || undefined,
          page: 0,
          size: 200,
          sort: 'positionCode,asc',
        },
        skipLoading: true,
      } as any);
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
      const res = await apiClient.get(`/v1/hr/employees/${employeeCode}`, { skipLoading: true } as any);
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
      const res = await apiClient.get('/v1/hr/agent-codes', { params: { employeeCode, page: 0, size: 100 }, skipLoading: true } as any);
      const data = res.data as any;
      setAgentCodes(data?.content ?? (Array.isArray(data) ? data : []));
    } catch {
      setAgentCodes([]);
    }
  }, []);

  // 서브탭 ↔ API tab 파라미터 매핑
  const SUB_TAB_API_MAP: Record<string, string> = {
    '보험사위촉이력': 'entrust',
    '경력사항': 'career',
    '자격사항': 'qualification',
    '가족사항': 'family',
    'FP정보': 'fp',
    '계좌정보': 'account',
    '상벌사항': 'reward',
    '직책이력': 'position',
    '생보협회보수교육': 'lifeEdu',
    '손보협회보수교육': 'nonLifeEdu',
    '제재이력': 'sanction',
    '불완전판매관리': 'imperfect',
    'VOC/민원': 'voc',
    '첨부파일': 'file',
  };

  // 서브탭 데이터 조회
  const fetchSubTabData = useCallback(async (employeeCode: string, tabName: string) => {
    const apiTab = SUB_TAB_API_MAP[tabName];
    if (!apiTab) return; // 사용인코드 탭은 기존 API 사용
    try {
      const res = await apiClient.get('/v1/hr/generic/employee-detail', { params: { employeeCode, tab: apiTab }, skipLoading: true } as any);
      const data = res.data as any;
      setSubTabData(data?.content ?? (Array.isArray(data) ? data : []));
    } catch {
      setSubTabData([]);
    }
  }, []);

  const handleSearch = () => fetchEmployeesFiltered();

  const handleOrgSelect = (node: OrgTreeNode) => {
    setSelectedOrg(node);
    selectOrgEmployees(node.storeCode);
  };

  const handleEmployeeClick = (emp: Employee) => {
    if (emp.employeeCode) {
      // 선택 표시 먼저
      setSelectedEmployee({ employeeCode: emp.employeeCode } as Employee);
      // API는 백그라운드로
      fetchEmployeeDetail(emp.employeeCode);
      fetchAgentCodes(emp.employeeCode);
      if (activeSubTab !== '사용인코드(사업단)') {
        fetchSubTabData(emp.employeeCode, activeSubTab);
      }
    }
  };

  // 서브탭 변경 시 데이터 로드
  const handleSubTabChange = (tab: string) => {
    setActiveSubTab(tab);
    setSubTabData([]);
    if (selectedEmployee?.employeeCode && tab !== '사용인코드(사업단)') {
      fetchSubTabData(selectedEmployee.employeeCode, tab);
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
      { label: '은행', value: <FormInput value={emp?.bank ?? ''} readOnly width={120} /> },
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
          {/* 조직트리: 메가라이프만 노출 */}
          <OrgTree
            nodes={pickMegalifeSubtree(orgTree ?? [])}
            selectedCode={selectedOrg?.storeCode}
            onSelect={handleOrgSelect}
            employeeMap={filteredEmpMap}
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
                  onClick={() => handleSubTabChange(tab)}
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
                  { key: '보험사명', label: '보험사', width: 100 },
                  { key: 'FP코드', label: 'FP코드(사용인코드)', width: 120 },
                  { key: '위촉일자', label: '위촉일자', width: 100 },
                  { key: '해촉일자', label: '해촉일자', width: 100 },
                  { key: '위촉상태', label: '상태', width: 60 },
                  { key: '대표코드여부', label: '대표', width: 40 },
                  { key: '비고', label: '비고', width: 200 },
                ]}
                data={subTabData}
                totalCount={subTabData.length}
              />
            )}
            {activeSubTab === '경력사항' && (
              <BasicTable
                columns={[
                  { key: '시작년월', label: '시작년월', width: 80 },
                  { key: '종료년월', label: '종료년월', width: 80 },
                  { key: '변경일자', label: '변경일자', width: 80 },
                  { key: '변경구분', label: '변경구분', width: 80 },
                  { key: '채널', label: '채널', width: 80 },
                  { key: '본부', label: '본부', width: 80 },
                  { key: '사업단', label: '사업단', width: 80 },
                  { key: '지사', label: '지사', width: 80 },
                  { key: '지점', label: '지점', width: 80 },
                  { key: '팀', label: '팀', width: 80 },
                  { key: '직급코드', label: '직급', width: 60 },
                  { key: '직책코드', label: '직책', width: 60 },
                  { key: '변경사유', label: '변경사유', width: 150 },
                ]}
                data={subTabData}
                totalCount={subTabData.length}
              />
            )}
            {activeSubTab === '자격사항' && (
              <BasicTable
                columns={[
                  { key: '구분', label: '구분', width: 100 },
                  { key: '시작년월', label: '시작년월', width: 100 },
                  { key: '종료년월', label: '종료년월', width: 100 },
                  { key: '비고', label: '비고', width: 300 },
                ]}
                data={subTabData}
                totalCount={subTabData.length}
              />
            )}
            {activeSubTab === '가족사항' && (
              <BasicTable
                columns={[
                  { key: '가족관계', label: '관계', width: 60 },
                  { key: '가족명', label: '성명', width: 80 },
                  { key: '생년월일', label: '생년월일', width: 100 },
                  { key: '성별', label: '성별', width: 40 },
                  { key: '동거여부', label: '동거', width: 40 },
                  { key: '학력', label: '학력', width: 60 },
                  { key: '직업', label: '직업', width: 100 },
                ]}
                data={subTabData}
                totalCount={subTabData.length}
              />
            )}
            {activeSubTab === 'FP정보' && (
              <BasicTable
                columns={[
                  { key: '보험사명', label: '보험사', width: 100 },
                  { key: 'FP코드', label: 'FP코드', width: 120 },
                  { key: '위촉일자', label: '위촉일자', width: 100 },
                  { key: '해촉일자', label: '해촉일자', width: 100 },
                  { key: '대표코드여부', label: '대표', width: 40 },
                  { key: '정산점포코드', label: '정산점포', width: 100 },
                  { key: '시작일자', label: '시작일', width: 80 },
                  { key: '종료일자', label: '종료일', width: 80 },
                  { key: '비고', label: '비고', width: 150 },
                ]}
                data={subTabData}
                totalCount={subTabData.length}
              />
            )}
            {activeSubTab === '계좌정보' && (
              <BasicTable
                columns={[
                  { key: '계좌구분', label: '구분', width: 60 },
                  { key: '은행명', label: '은행', width: 100 },
                  { key: '계좌번호', label: '계좌번호', width: 150 },
                  { key: '예금주', label: '예금주', width: 80 },
                  { key: '관계', label: '관계', width: 60 },
                  { key: '시작일자', label: '시작일', width: 80 },
                  { key: '종료일자', label: '종료일', width: 80 },
                  { key: '비고', label: '비고', width: 150 },
                ]}
                data={subTabData}
                totalCount={subTabData.length}
              />
            )}
            {activeSubTab === '상벌사항' && (
              <BasicTable
                columns={[
                  { key: '사고명', label: '사고명', width: 200 },
                  { key: '사고시작일', label: '시작일', width: 100 },
                  { key: '사고종료일', label: '종료일', width: 100 },
                  { key: '제재사항', label: '제재사항', width: 100 },
                  { key: '제재일자', label: '제재일자', width: 100 },
                  { key: '비고', label: '비고', width: 200 },
                ]}
                data={subTabData}
                totalCount={subTabData.length}
              />
            )}
            {activeSubTab === '직책이력' && (
              <BasicTable
                columns={[
                  { key: '시작년월', label: '시작년월', width: 80 },
                  { key: '종료년월', label: '종료년월', width: 80 },
                  { key: '변경일자', label: '변경일자', width: 80 },
                  { key: '변경구분', label: '변경구분', width: 80 },
                  { key: '직급코드', label: '직급', width: 60 },
                  { key: '직책코드', label: '직책', width: 60 },
                  { key: '직책위임월', label: '위임월', width: 70 },
                  { key: '변경사유', label: '변경사유', width: 150 },
                  { key: '멘토사원코드', label: '멘토', width: 80 },
                  { key: 'MP사원코드', label: 'MP', width: 80 },
                  { key: 'EP사원코드', label: 'EP', width: 80 },
                ]}
                data={subTabData}
                totalCount={subTabData.length}
              />
            )}
            {activeSubTab === '생보협회보수교육' && (
              <BasicTable
                columns={[
                  { key: '교육구분', label: '교육구분', width: 80 },
                  { key: '교육년월', label: '교육년월', width: 80 },
                  { key: '신청일자', label: '신청일자', width: 100 },
                  { key: '입과일', label: '입과일', width: 100 },
                  { key: '수료일', label: '수료일', width: 100 },
                  { key: '수료여부', label: '수료', width: 50 },
                  { key: '교육취소', label: '취소', width: 50 },
                  { key: '취소사유', label: '취소사유', width: 200 },
                ]}
                data={subTabData}
                totalCount={subTabData.length}
              />
            )}
            {activeSubTab === '손보협회보수교육' && (
              <BasicTable
                columns={[
                  { key: '교육구분', label: '교육구분', width: 80 },
                  { key: '교육년월', label: '교육년월', width: 80 },
                  { key: '신청일자', label: '신청일자', width: 100 },
                  { key: '입과일', label: '입과일', width: 100 },
                  { key: '수료일', label: '수료일', width: 100 },
                  { key: '수료여부', label: '수료', width: 50 },
                  { key: '교육취소', label: '취소', width: 50 },
                  { key: '취소사유', label: '취소사유', width: 200 },
                ]}
                data={subTabData}
                totalCount={subTabData.length}
              />
            )}
            {activeSubTab === '제재이력' && (
              <BasicTable
                columns={[
                  { key: '접수일자', label: '접수일자', width: 80 },
                  { key: '제재기관구분', label: '제재기관', width: 80 },
                  { key: '구분', label: '구분', width: 60 },
                  { key: '제재양정항목', label: '제재양정', width: 80 },
                  { key: '영윤위제재양정항목', label: '영윤위양정', width: 80 },
                  { key: '정지시작일', label: '정지시작', width: 80 },
                  { key: '정지종료일', label: '정지종료', width: 80 },
                  { key: '위반세부', label: '위반세부', width: 150 },
                  { key: '증권번호', label: '증권번호', width: 100 },
                  { key: '비고', label: '비고', width: 150 },
                ]}
                data={subTabData}
                totalCount={subTabData.length}
              />
            )}
            {activeSubTab === '불완전판매관리' && (
              <BasicTable
                columns={[
                  { key: '접수번호', label: '접수번호', width: 60 },
                  { key: '처리일자', label: '처리일자', width: 80 },
                  { key: '보험사명', label: '보험사', width: 80 },
                  { key: '증권번호', label: '증권번호', width: 120 },
                  { key: '불판사유코드', label: '불판사유', width: 80 },
                  { key: '비매칭확정', label: '비매칭확정', width: 70 },
                  { key: '비고', label: '비고', width: 200 },
                ]}
                data={subTabData}
                totalCount={subTabData.length}
              />
            )}
            {activeSubTab === 'VOC/민원' && (
              <BasicTable
                columns={[
                  { key: '접수일', label: '접수일', width: 80 },
                  { key: '민원구분', label: '구분', width: 60 },
                  { key: '민원유형_대분류', label: '대분류', width: 80 },
                  { key: '민원유형_소분류', label: '소분류', width: 80 },
                  { key: '보험사명', label: '보험사', width: 80 },
                  { key: '민원인', label: '민원인', width: 60 },
                  { key: '요청내용', label: '요청내용', width: 200 },
                  { key: '처리결과', label: '처리결과', width: 60 },
                  { key: '종결일자', label: '종결일자', width: 80 },
                ]}
                data={subTabData}
                totalCount={subTabData.length}
              />
            )}
            {activeSubTab === '첨부파일' && (
              <BasicTable
                columns={[
                  { key: '파일명', label: '파일명', width: 250 },
                  { key: '파일사이즈', label: '크기(bytes)', width: 100 },
                  { key: '파일경로', label: '파일경로', width: 200 },
                  { key: '구분', label: '구분', width: 80 },
                ]}
                data={subTabData}
                totalCount={subTabData.length}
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
