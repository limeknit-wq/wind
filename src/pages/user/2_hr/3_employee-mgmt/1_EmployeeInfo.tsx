import { useState, useCallback, useEffect } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import FormTable from '../../../../components/shared/FormTable';
import DataTable from '../../../../components/shared/DataTable';
import OrgTree from '../../../../components/shared/OrgTree';
import { OrgFilter, SelectFilter, TextFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { FormInput, FormCheckbox, FormSearchField } from '../../../../components/shared/FormField';
import { hrApi } from '../../../../api/2_hr';
import { commonApi } from '../../../../api/common';
import { useOrgTree } from '../../../../store/orgStore';
import type { OrgTreeNode } from '../../../../store/orgStore';
import type { Employee } from '../../../../types';

/** 직급 표시용 — DB 공용코드(R0001)에서 동적 로드, 실패 시 폴백 */
const RANK_FALLBACK: Record<string, string> = {
  '01': '대표이사', '02': '전무', '03': '상무', '04': '이사', '05': '부장',
  '06': '차장', '07': '과장', '08': '대리', '09': '주임', '10': '사원',
  '11': '사업단장', '12': '본부장', '13': '지점장', '14': '지점장(A)',
  '15': '센터장', '16': '팀장', '17': 'FC', '18': '팀장(A)', '19': 'FC(리더)',
};

/** 사용인코드 그리드 컬럼 */
const agentCodeColumns = [
  { key: 'insuranceCompanyCode', label: '보험사', width: 80 },
  { key: 'agentCode', label: '사용인코드', width: 100 },
  { key: 'commissionDate', label: '위촉일자', width: 100 },
  { key: 'dismissalDate', label: '해촉일자', width: 100 },
  { key: 'agentCodeStatus', label: '위촉상태', width: 80 },
  { key: 'remarks', label: '비고', width: 150 },
];

const SUB_TABS = ['사용인코드', '보험사위촉이력', '경력사항', '자격사항'] as const;

export default function EmployeeInfo() {
  // 필터 상태
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [employeeName, setEmployeeName] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [rankCode, setRankCode] = useState('');
  const [positionCode, setPositionCode] = useState('');

  // 드롭다운 옵션 (공용코드 테이블에서 로드)
  const [rankOptions, setRankOptions] = useState<{ label: string; value: string }[]>([{ label: '-전체-', value: '' }]);
  const [positionOptions, setPositionOptions] = useState<{ label: string; value: string }[]>([{ label: '-전체-', value: '' }]);

  // 데이터 상태
  const [selectedOrg, setSelectedOrg] = useState<OrgTreeNode | null>(null);
  const [employees, setEmployees] = useState<Employee[]>([]);
  const [selectedEmployee, setSelectedEmployee] = useState<Employee | null>(null);
  const [totalCount, setTotalCount] = useState(0);
  const [loading, setLoading] = useState(false);
  const [agentCodes, setAgentCodes] = useState<any[]>([]);
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const orgTree = useOrgTree();

  // 공용코드 로드: 직급(R0001), 직책(A0001)
  useEffect(() => {
    commonApi.getDetailCodes('R0001').then((res) => {
      const data = (res.data as any)?.content ?? (res.data as any) ?? [];
      if (Array.isArray(data) && data.length > 0) {
        setRankOptions([
          { label: '-전체-', value: '' },
          ...data.map((c: any) => ({ label: c.detailName ?? c.상세명칭 ?? '', value: c.detailCode ?? c.상세코드 ?? '' })),
        ]);
      }
    }).catch(() => { /* 폴백 유지 */ });

    commonApi.getDetailCodes('A0001').then((res) => {
      const data = (res.data as any)?.content ?? (res.data as any) ?? [];
      if (Array.isArray(data) && data.length > 0) {
        setPositionOptions([
          { label: '-전체-', value: '' },
          ...data.map((c: any) => ({ label: c.detailName ?? c.상세명칭 ?? '', value: c.detailCode ?? c.상세코드 ?? '' })),
        ]);
      }
    }).catch(() => { /* 폴백 유지 */ });
  }, []);

  // 조직트리 클릭 시 해당 조직 직속 사원 조회
  const fetchEmployeesDirect = useCallback(async (directStoreCode: string) => {
    setLoading(true);
    try {
      const res = await hrApi.getEmployees({
        storeCode: directStoreCode,
        page: 0,
        size: 200,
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

  // 조회 버튼: 필터 조건 적용
  const fetchEmployeesFiltered = useCallback(async () => {
    setLoading(true);
    try {
      const res = await hrApi.getEmployees({
        storeCode: getStoreCode(orgValues),
        employeeName: employeeName || undefined,
        employeeCode: employeeCode || undefined,
        rankCode: rankCode || undefined,
        page: 0,
        size: 200,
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
  }, [orgValues, employeeName, employeeCode, rankCode]);

  // 사원 상세 조회
  const fetchEmployeeDetail = useCallback(async (empCode: string) => {
    try {
      const res = await hrApi.getEmployee(empCode);
      const data = res.data as any;
      if (data?.content) {
        setSelectedEmployee(data.content);
      } else if (data?.employeeCode) {
        setSelectedEmployee(data);
      }
    } catch (e) {
      console.error('사원 상세 조회 실패', e);
    }
  }, []);

  // 사용인코드 조회
  const fetchAgentCodes = useCallback(async (empCode: string) => {
    try {
      const res = await hrApi.getAgentCodes({ employeeCode: empCode, page: 0, size: 100 });
      const data = res.data as any;
      setAgentCodes(data?.content ?? (Array.isArray(data) ? data : []));
    } catch {
      setAgentCodes([]);
    }
  }, []);

  const handleSearch = () => {
    fetchEmployeesFiltered();
  };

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

  const basicInfoFields = [
    // Row 1: 소속
    [
      { label: '소속', value: <FormInput value={emp?.storeName ?? ''} readOnly width={300} />, span: 5 },
    ],
    // Row 2: 사원코드 | 유치사원
    [
      { label: '사원코드', value: <FormInput value={emp?.employeeCode ?? ''} readOnly width={100} /> },
      { label: '유치사원', value: <FormSearchField codeValue={emp?.introducerEmployeeCode ?? ''} codeWidth={100} showName={false} /> },
    ],
    // Row 3: 사원명 | 영문 | 휴대폰
    [
      { label: '사원명', value: <FormInput value={emp?.employeeName ?? ''} readOnly width={80} /> },
      { label: '영문', value: <FormInput value={emp?.employeeNameEnglish ?? ''} readOnly width={140} /> },
      { label: '휴대폰', value: <FormInput value={emp?.mobile ?? ''} readOnly width={120} /> },
    ],
    // Row 4: 주민번호 | 고유번호 | 직통전화
    [
      { label: '주민번호', value: <FormInput value={emp?.residentNumber ?? ''} readOnly width={120} /> },
      { label: '고유번호', value: <FormInput value={emp?.associationUniqueNumber ?? ''} readOnly width={140} /> },
      { label: '직통전화', value: <FormInput value={emp?.phoneNumber ?? ''} readOnly width={100} /> },
    ],
    // Row 5: 이메일 | 입사일자 | 퇴사일자
    [
      { label: '이메일', value: <FormInput value={emp?.email ?? ''} readOnly width={140} /> },
      { label: '입사일자', value: <FormInput value={emp?.joinDate ?? ''} readOnly width={80} /> },
      { label: '퇴사일자', value: <FormInput value={emp?.resignDate ?? ''} readOnly width={80} /> },
    ],
    // Row 6: 재적구분 | 직급
    [
      { label: '재적구분', value: (
        <div className="flex-row gap-2">
          <FormInput value={emp?.employeeType ?? ''} readOnly width={60} />
          <FormInput value={emp?.employmentType ?? ''} readOnly width={40} />
        </div>
      ) },
      { label: '직급', value: <FormInput value={RANK_FALLBACK[emp?.rankCode ?? ''] ?? emp?.rankCode ?? ''} readOnly width={80} /> },
    ],
    // Row 7: 주소
    [
      { label: '주소', value: (
        <div className="flex-row gap-2">
          <FormInput value={emp?.currentZipCode ?? ''} readOnly width={60} />
          <FormInput value={emp?.currentAddress1 ?? ''} readOnly width={240} />
          <FormInput value={emp?.currentAddress2 ?? ''} readOnly width={200} />
        </div>
      ), span: 5 },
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
      { label: '', value: <FormInput value={emp?.lifeAssociationInsurer ?? ''} readOnly width={80} /> },
      { label: '협회등록일', value: <FormInput value={emp?.lifeAssociationRegistrationDate ?? ''} readOnly width={80} /> },
      { label: '협회말소일', value: <FormInput value={emp?.lifeAssociationCancellationDate ?? ''} readOnly width={80} /> },
    ],
    // Row 10: 손보협회 | 유자격 | 경력 | 보험사 | 협회등록일 | 협회말소일
    [
      { label: '손보협회', value: <FormInput value={emp?.nonLifeQualificationCategory ?? ''} readOnly width={50} /> },
      { label: '경력', value: <FormInput value={emp?.nonLifeAssociationCareerYn ?? ''} readOnly width={30} /> },
      { label: '', value: <FormInput value={emp?.nonLifeAssociationInsurer ?? ''} readOnly width={80} /> },
      { label: '협회등록일', value: <FormInput value={emp?.nonLifeAssociationRegistrationDate ?? ''} readOnly width={80} /> },
      { label: '협회말소일', value: <FormInput value={emp?.nonLifeAssociationCancellationDate ?? ''} readOnly width={80} /> },
    ],
    // Row 11: 협회등록지점
    [
      { label: '협회등록지점', value: (
        <div className="flex-row gap-2">
          <FormInput value={emp?.affiliatedBranchAssociationCode ?? ''} readOnly width={60} />
          <FormInput value={emp?.associationDeclarationName ?? ''} readOnly width={120} />
          <span style={{ fontSize: 11, color: 'var(--accent)', cursor: 'pointer' }}>▶ 소속협회지점정보</span>
        </div>
      ), span: 5 },
    ],
    // Row 12: 계좌번호 | 은행 | 예금주
    [
      { label: '계좌번호', value: <FormInput value={emp?.accountNumber ?? ''} readOnly width={120} /> },
      { label: '은행', value: <FormInput value={emp?.bank ?? ''} readOnly width={80} /> },
      { label: '예금주', value: <FormInput value={emp?.accountHolder ?? ''} readOnly width={80} /> },
    ],
    // Row 13: 변액유무 | 변액취득일 | 변액자격번호 | 자격증종류
    [
      { label: '변액유무', value: <FormInput value={emp?.variableQualification ?? ''} readOnly width={40} /> },
      { label: '변액취득일', value: <FormInput value={emp?.variableDate ?? ''} readOnly width={80} /> },
      { label: '변액자격번호', value: <FormInput value={emp?.variableNumber ?? ''} readOnly width={100} /> },
      { label: '자격증종류', value: <FormInput value={emp?.variableCertificateType ?? ''} readOnly width={80} /> },
    ],
    // Row 14: 소득구분 (체크박스)
    [
      { label: '소득구분', value: (
        <div className="flex-row gap-4">
          <FormCheckbox checked={emp?.incomeTypeEmployment === '1' || emp?.incomeTypeEmployment === 'Y'} text="근로소득" disabled />
          <FormCheckbox checked={emp?.incomeTypeBusiness === '1' || emp?.incomeTypeBusiness === 'Y'} text="사업소득" disabled />
          <span style={{ fontSize: 12, color: 'var(--text-secondary)' }}>기타소득</span>
          <FormInput value={emp?.incomeTypeInput ?? ''} readOnly width={40} />
        </div>
      ), span: 5 },
    ],
  ];

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <TextFilter label="사원" value={employeeName} onChange={setEmployeeName} width={100} />
          <TextFilter label="사번" value={employeeCode} onChange={setEmployeeCode} width={100} />
          <SelectFilter label="직급" value={rankCode} onChange={setRankCode} options={rankOptions} width={100} />
          <SelectFilter label="직책" value={positionCode} onChange={setPositionCode} options={positionOptions} width={120} />
        </FilterRow>
      </FilterArea>

      <div className="split-layout">
        <div className="split-left">
          <OrgTree
            nodes={orgTree}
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
          {/* 기본항목: 항상 표시 (사원 미선택 시 빈칸) */}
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
              <DataTable
                columns={agentCodeColumns}
                data={agentCodes}
                totalCount={agentCodes.length}
              />
            )}
            {activeSubTab === '보험사위촉이력' && (
              <DataTable columns={[]} data={[]} totalCount={0} />
            )}
            {activeSubTab === '경력사항' && (
              <DataTable columns={[]} data={[]} totalCount={0} />
            )}
            {activeSubTab === '자격사항' && (
              <DataTable columns={[]} data={[]} totalCount={0} />
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
