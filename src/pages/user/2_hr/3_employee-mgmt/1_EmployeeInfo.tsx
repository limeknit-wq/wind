import { useState, useCallback, useEffect } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import FormTable from '../../../../components/shared/FormTable';
import DataTable from '../../../../components/shared/DataTable';
import OrgTree from '../../../../components/shared/OrgTree';
import { OrgFilter, SelectFilter, TextFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { FormInput } from '../../../../components/shared/FormField';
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
    [
      { label: '소속', value: <FormInput value={emp?.storeName ?? ''} readOnly width={200} />, span: 3 },
    ],
    [
      { label: '사원코드', value: <FormInput value={emp?.employeeCode ?? ''} readOnly width={120} /> },
      { label: '유치사원', value: <FormInput value={emp?.introducerEmployeeCode ?? ''} readOnly width={120} /> },
    ],
    [
      { label: '사원명', value: <FormInput value={emp?.employeeName ?? ''} readOnly width={120} /> },
      { label: '영문', value: <FormInput value={emp?.employeeNameEnglish ?? ''} readOnly width={160} /> },
    ],
    [
      { label: '휴대폰', value: <FormInput value={emp?.mobile ?? ''} readOnly width={140} /> },
      { label: '직통전화', value: <FormInput value={emp?.phoneNumber ?? ''} readOnly width={140} /> },
    ],
    [
      { label: '주민번호', value: <FormInput value={emp?.residentNumber ?? ''} readOnly width={140} /> },
      { label: '고유번호', value: <FormInput value={emp?.uniqueNumber ?? ''} readOnly width={120} /> },
    ],
    [
      { label: '이메일', value: <FormInput value={emp?.email ?? ''} readOnly width={200} />, span: 3 },
    ],
    [
      { label: '입사일자', value: <FormInput value={emp?.joinDate ?? ''} readOnly width={100} /> },
      { label: '퇴사일자', value: <FormInput value={emp?.resignDate ?? ''} readOnly width={100} /> },
    ],
    [
      { label: '재직구분', value: <FormInput value={emp?.employmentType ?? ''} readOnly width={80} /> },
      { label: '직급', value: <FormInput value={RANK_FALLBACK[emp?.rankCode ?? ''] ?? emp?.rankCode ?? ''} readOnly width={80} /> },
    ],
    [
      { label: '주소', value: <FormInput value={[emp?.currentZipCode, emp?.currentAddress1, emp?.currentAddress2].filter(Boolean).join(' ')} readOnly width={340} />, span: 3 },
    ],
    [
      { label: '협회등록여부', value: <FormInput value={emp?.associationRegistrationStatus ?? ''} readOnly width={80} /> },
    ],
    [
      { label: '생보수금인', value: <FormInput value={(emp as any)?.lifeCollector ?? ''} readOnly width={120} /> },
      { label: '손보수금인', value: <FormInput value={(emp as any)?.nonLifeCollector ?? ''} readOnly width={120} /> },
    ],
    [
      { label: '생보협회', value: <FormInput value={(emp as any)?.lifeAssociation ?? ''} readOnly width={100} /> },
      { label: '협회등록일', value: <FormInput value={(emp as any)?.lifeAssociationRegDate ?? ''} readOnly width={100} /> },
      { label: '협회말소일', value: <FormInput value={(emp as any)?.lifeAssociationCancelDate ?? ''} readOnly width={100} /> },
    ],
    [
      { label: '손보협회', value: <FormInput value={(emp as any)?.nonLifeAssociation ?? ''} readOnly width={100} /> },
      { label: '협회등록일', value: <FormInput value={(emp as any)?.nonLifeAssociationRegDate ?? ''} readOnly width={100} /> },
      { label: '협회말소일', value: <FormInput value={(emp as any)?.nonLifeAssociationCancelDate ?? ''} readOnly width={100} /> },
    ],
    [
      { label: '협회등록지점', value: <FormInput value={(emp as any)?.associationBranchName ?? ''} readOnly width={160} />, span: 3 },
    ],
    [
      { label: '계좌번호', value: <FormInput value={emp?.accountNumber ?? ''} readOnly width={160} /> },
      { label: '은행', value: <FormInput value={emp?.bank ?? ''} readOnly width={100} /> },
      { label: '예금주', value: <FormInput value={emp?.accountHolder ?? ''} readOnly width={80} /> },
    ],
    [
      { label: '변액유무', value: <FormInput value={(emp as any)?.variableInsurance ?? ''} readOnly width={60} /> },
      { label: '변액취득일', value: <FormInput value={(emp as any)?.variableInsuranceDate ?? ''} readOnly width={100} /> },
    ],
    [
      { label: '변액자격번호', value: <FormInput value={(emp as any)?.variableInsuranceNumber ?? ''} readOnly width={140} /> },
      { label: '자격증종류', value: <FormInput value={(emp as any)?.variableInsuranceCert ?? ''} readOnly width={120} /> },
    ],
    [
      { label: '소득구분', value: <FormInput value={(emp as any)?.incomeCategory ?? ''} readOnly width={100} /> },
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
          />
          {/* 사원 목록 */}
          <div style={{ marginTop: 4, borderTop: '1px solid #ccc' }}>
            <div style={{ padding: '4px 8px', fontSize: 11, color: '#666', background: '#f5f5f5' }}>
              사원목록 [{totalCount}건] {loading && '조회중...'}
            </div>
            <div style={{ maxHeight: 300, overflowY: 'auto' }}>
              {employees.map((e) => (
                <div
                  key={e.employeeCode}
                  onClick={() => handleEmployeeClick(e)}
                  style={{
                    padding: '3px 8px',
                    cursor: 'pointer',
                    fontSize: 12,
                    background: selectedEmployee?.employeeCode === e.employeeCode ? '#d0e8ff' : undefined,
                    borderBottom: '1px solid #eee',
                  }}
                >
                  <span style={{ fontWeight: 500 }}>{e.employeeName}</span>
                  <span style={{ color: '#888', marginLeft: 4, fontSize: 11 }}>
                    [{RANK_FALLBACK[e.rankCode ?? ''] ?? e.rankCode ?? ''}]
                  </span>
                  <span style={{ color: '#aaa', marginLeft: 4, fontSize: 10 }}>{e.employeeCode}</span>
                  {e.resignedYn === 'Y' && <span style={{ color: 'red', marginLeft: 4, fontSize: 10 }}>퇴</span>}
                </div>
              ))}
              {!loading && employees.length === 0 && (
                <div style={{ padding: '20px 0', textAlign: 'center', color: '#999', fontSize: 12 }}>사원 없음</div>
              )}
            </div>
          </div>
        </div>

        <div className="split-right">
          {emp ? (
            <FormTable title="◈ 기본항목" fields={basicInfoFields} />
          ) : (
            <div style={{ padding: '40px 0', textAlign: 'center', color: '#999' }}>
              좌측 사원 목록에서 사원을 선택하세요
            </div>
          )}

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
