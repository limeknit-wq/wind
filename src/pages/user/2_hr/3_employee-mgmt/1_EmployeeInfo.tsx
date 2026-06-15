import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import FormTable from '../../../../components/shared/FormTable';
import BasicTable from '../../../../components/shared/BasicTable';
import OrgTree from '../../../../components/shared/OrgTree';
import { OrgFilter, SelectFilter, TextFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { FormInput } from '../../../../components/shared/FormField';
import { hrApi } from '../../../../api/2_hr';
import { useOrgTree, pickMegalifeSubtree } from '../../../../store/orgStore';
import type { OrgTreeNode } from '../../../../store/orgStore';
import type { Employee } from '../../../../types';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const SUB_TABS = ['사용인코드', '보험사위촉이력', '경력사항', '자격사항'] as const;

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

export default function EmployeeInfo() {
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
  const [renderError, setRenderError] = useState<string | null>(null);
  const orgTree = useOrgTree();

  // 조직트리 클릭 시 해당 조직 직속 사원만 조회 (directStore 기준, BFS 없이 빠름)
  const fetchEmployeesDirect = useCallback(async (directStoreCode: string) => {
    setLoading(true);
    try {
      const res = await hrApi.getEmployees({
        storeCode: directStoreCode,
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

  // MegaNet 스크린샷 + SAZ 기준 기본항목 폼 레이아웃
  // 사원마스터$$ 테이블에 실제 존재하는 필드만 바인딩
  const basicInfoFields = [
    // Row 1: 소속
    [
      { label: '소속', value: <FormInput value={emp?.storeName ?? ''} readOnly width={300} />, span: 5 },
    ],
    // Row 2: 사원코드 | 유치사원코드
    [
      { label: '사원코드', value: <FormInput value={emp?.employeeCode ?? ''} readOnly width={100} /> },
      { label: '유치사원코드', value: <FormInput value={emp?.introducerEmployeeCode ?? ''} readOnly width={100} /> },
    ],
    // Row 3: 사원명 | 직위(직위코드) | 영문명 | 전화번호(휴대폰)
    [
      { label: '사원명', value: <FormInput value={emp?.employeeName ?? ''} readOnly width={80} /> },
      { label: '직급', value: <FormInput value={emp?.rankName ?? emp?.positionCode ?? ''} readOnly width={80} /> },
      { label: '영문명', value: <FormInput value={emp?.employeeNameEnglish ?? ''} readOnly width={140} /> },
      { label: '전화번호', value: <FormInput value={emp?.mobile ?? ''} readOnly width={120} /> },
    ],
    // Row 4: 주민번호 | 고유번호(협회고유번호) | 직통전화
    [
      { label: '주민번호', value: <FormInput value={emp?.residentNumber ?? ''} readOnly width={120} /> },
      { label: '고유번호', value: <FormInput value={emp?.associationUniqueNumber ?? ''} readOnly width={140} /> },
      { label: '직통전화', value: <FormInput value={emp?.phoneNumber ?? ''} readOnly width={100} /> },
    ],
    // Row 5: 이메일 | 입사일자 | 퇴사일자 | 위촉일자 | 해촉일자
    [
      { label: '이메일', value: <FormInput value={emp?.email ?? ''} readOnly width={140} /> },
      { label: '입사일자', value: <FormInput value={emp?.joinDate ?? ''} readOnly width={80} /> },
      { label: '퇴사일자', value: <FormInput value={emp?.resignDate ?? ''} readOnly width={80} /> },
      { label: '위촉일자', value: <FormInput value={emp?.commissionDate ?? ''} readOnly width={80} /> },
      { label: '해촉일자', value: <FormInput value={emp?.dismissalDate ?? ''} readOnly width={80} /> },
    ],
    // Row 6: 재적구분 | 코드(직책코드) | 비고
    [
      { label: '재적구분', value: <FormInput value={[emp?.employeeType, emp?.employmentType, emp?.employmentDetail, emp?.resignedYn === 'Y' || emp?.resignedYn === 'T' ? '퇴직' : '재직'].filter(Boolean).join(' / ')} readOnly width={200} /> },
      { label: '코드', value: <FormInput value={emp?.positionCode ?? ''} readOnly width={60} /> },
      { label: '비고', value: <FormInput value={emp?.remarks ?? ''} readOnly width={200} /> },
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
    // Row 9: 생보협회 | 유자격 | 경력 | 보험사 | 협회등록일 | 협회말소일
    [
      { label: '생보협회', value: <FormInput value={emp?.lifeQualificationCategory ?? ''} readOnly width={50} /> },
      { label: '경력', value: <FormInput value={emp?.lifeAssociationCareerYn ?? ''} readOnly width={30} /> },
      { label: '협회보험사', value: <FormInput value={emp?.lifeAssociationInsurer ?? ''} readOnly width={60} /> },
      { label: '협회등록일', value: <FormInput value={emp?.lifeAssociationRegistrationDate ?? ''} readOnly width={80} /> },
      { label: '협회말소일', value: <FormInput value={emp?.lifeAssociationCancellationDate ?? ''} readOnly width={80} /> },
    ],
    // Row 10: 손보협회 | 유자격 | 경력 | 보험사 | 협회등록일 | 협회말소일
    [
      { label: '손보협회', value: <FormInput value={emp?.nonLifeQualificationCategory ?? ''} readOnly width={50} /> },
      { label: '경력', value: <FormInput value={emp?.nonLifeAssociationCareerYn ?? ''} readOnly width={30} /> },
      { label: '협회보험사', value: <FormInput value={emp?.nonLifeAssociationInsurer ?? ''} readOnly width={60} /> },
      { label: '협회등록일', value: <FormInput value={emp?.nonLifeAssociationRegistrationDate ?? ''} readOnly width={80} /> },
      { label: '협회말소일', value: <FormInput value={emp?.nonLifeAssociationCancellationDate ?? ''} readOnly width={80} /> },
    ],
    // Row 11: 협회등록지점 | 협회지점명 | 소속협회지점정보 | 로그인
    [
      { label: '협회등록지점', value: <FormInput value={emp?.affiliatedBranchAssociationCode ?? ''} readOnly width={60} /> },
      { label: '소속협회지점', value: <FormInput value={emp?.associationDeclarationName ?? ''} readOnly width={100} /> },
      { label: '로그인', value: <FormInput value={emp?.mlkEmployeeNumber ?? ''} readOnly width={80} /> },
    ],
    // Row 12: 계좌번호 | 은행 | 예금주
    [
      { label: '계좌번호', value: <FormInput value={emp?.accountNumber ?? ''} readOnly width={120} /> },
      { label: '은행', value: <FormInput value={emp?.bank ?? ''} readOnly width={60} /> },
      { label: '예금주', value: <FormInput value={emp?.accountHolder ?? ''} readOnly width={80} /> },
    ],
    // Row 13: 변액유무 | 변액취득일 | 변액자격번호
    [
      { label: '변액유무', value: <FormInput value={emp?.variableQualification ?? ''} readOnly width={40} /> },
      { label: '변액취득일', value: <FormInput value={emp?.variableDate ?? ''} readOnly width={80} /> },
      { label: '변액자격번호', value: <FormInput value={emp?.variableNumber ?? ''} readOnly width={100} /> },
    ],
    // Row 14: 소득구분 | 영업게시일
    [
      { label: '소득구분', value: <FormInput value={emp?.settlementTarget ?? ''} readOnly width={200} /> },
      { label: '영업게시일', value: <FormInput value={emp?.businessStartDate ?? ''} readOnly width={80} /> },
    ],
  ];

  if (renderError) {
    return (
      <div className="page-content" style={{ padding: 20, color: '#ff6b6b' }}>
        <h3>렌더링 오류</h3>
        <pre>{renderError}</pre>
        <button type="button" className="btn btn-sm" onClick={() => setRenderError(null)}>다시 시도</button>
      </div>
    );
  }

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
            employees={employees.map((e) => ({
              employeeCode: e.employeeCode ?? '',
              employeeName: e.employeeName ?? '',
              rankCode: e.rankCode,
              resignedYn: e.resignedYn,
            }))}
            selectedEmployeeCode={selectedEmployee?.employeeCode}
            onEmployeeClick={(emp) => handleEmployeeClick({ employeeCode: emp.employeeCode } as Employee)}
          />
        </div>

        <div className="split-right">
          <FormTable title="◈ 기본항목" fields={basicInfoFields} />

          <div className="mt-2">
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
            {activeSubTab === '사용인코드' && (
              <BasicTable
                columns={agentCodeColumns}
                data={agentCodes}
                totalCount={agentCodes.length}
              />
            )}
            {activeSubTab === '보험사위촉이력' && (
              <BasicTable columns={[]} data={[]} totalCount={0} />
            )}
            {activeSubTab === '경력사항' && (
              <BasicTable columns={[]} data={[]} totalCount={0} />
            )}
            {activeSubTab === '자격사항' && (
              <BasicTable columns={[]} data={[]} totalCount={0} />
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
