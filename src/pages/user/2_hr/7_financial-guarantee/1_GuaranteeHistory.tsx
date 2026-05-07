import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, CheckboxFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { SearchIcon } from '../../../../components/shared/icons';
import { hrApi } from '../../../../api/2_hr';

// ─── 월 유틸 ───
function formatMonth(date: Date): string {
  const y = date.getFullYear();
  const m = String(date.getMonth() + 1).padStart(2, '0');
  return `${y}-${m}`;
}

function getQuickMonth(offset: number): string {
  const now = new Date();
  return formatMonth(new Date(now.getFullYear(), now.getMonth() + offset, 1));
}

// ─── 필터 옵션 ───
const CONTRACT_STATUS_OPTIONS = [
  { value: '', label: '전체' },
  { value: '유효', label: '유효' },
  { value: '만료', label: '만료' },
  { value: '해지', label: '해지' },
];

const ENROLLMENT_METHOD_OPTIONS = [
  { value: '', label: '전체' },
  { value: '보증보험', label: '보증보험' },
  { value: '보험지원(정착)', label: '보험지원(정착)' },
  { value: '약속어음', label: '약속어음' },
  { value: '근저당', label: '근저당' },
  { value: '기타보증', label: '기타보증' },
  { value: '분급', label: '분급' },
  { value: '예치', label: '예치' },
  { value: '질권', label: '질권' },
  { value: '금전소비대차', label: '금전소비대차' },
];

// ─── 테이블 컬럼 ───
const columns = [
  { key: 'no', label: 'NO', width: 45 },
  { key: 'insuranceContractStatus', label: '계약상태', width: 60 },
  { key: 'businessUnitName', label: '사업단명', width: 80 },
  { key: 'headquartersName', label: '본부명', width: 90 },
  { key: 'branchName', label: '지점명', width: 80 },
  { key: 'centerName', label: '센터명', width: 80 },
  { key: 'teamName', label: '팀명', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 75 },
  { key: 'employeeName', label: '사원명', width: 60 },
  { key: 'position', label: '직책', width: 40 },
  { key: 'employmentTypeName', label: '재직', width: 40 },
  { key: 'birthDate', label: '생년월일', width: 65 },
  { key: 'enrollmentMethod', label: '가입방식', width: 80 },
  { key: 'amount', label: '가입금액(천)', width: 85, align: 'right' as const },
  { key: 'approvedAmount', label: '인정금액', width: 70, align: 'right' as const },
  { key: 'limitAmount', label: '적립금(한도)', width: 85, align: 'right' as const },
  { key: 'policyNumber', label: '증권번호', width: 160 },
  { key: 'contractStartDate', label: '계약시작일', width: 80 },
  { key: 'contractEndDate', label: '계약종료일', width: 80 },
  { key: 'renewalDate', label: '갱신일자', width: 80 },
  { key: 'insuranceStartDate', label: '보험시작일', width: 80 },
  { key: 'insuranceEndDate', label: '보험종료일', width: 80 },
  { key: 'increaseDate', label: '증액일자', width: 80 },
  { key: 'increaseAmount', label: '증액금액', width: 70, align: 'right' as const },
  { key: 'decreaseDate', label: '감액일자', width: 80 },
  { key: 'decreaseAmount', label: '감액금액', width: 70, align: 'right' as const },
  { key: 'guarantor1', label: '보증인1', width: 60 },
  { key: 'guarantor1Relation', label: '관계', width: 40 },
  { key: 'guarantor1Content', label: '내용', width: 50 },
  { key: 'guarantor2', label: '보증인2', width: 60 },
  { key: 'guarantor2Relation', label: '관계', width: 40 },
  { key: 'guarantor2Content', label: '내용', width: 50 },
  { key: 'guarantor3', label: '보증인3', width: 60 },
  { key: 'guarantor3Relation', label: '관계', width: 40 },
  { key: 'guarantor3Content', label: '내용', width: 50 },
  { key: 'accumulationRate', label: '적립율', width: 50, align: 'right' as const },
  { key: 'claimYn', label: '청구여부', width: 55 },
  { key: 'lastClaimDate', label: '최종청구일', width: 80 },
  { key: 'firstOccurrenceMonth', label: '최초발생년월', width: 85 },
  { key: 'unrecoveredAmount', label: '미환수금액', width: 80, align: 'right' as const },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function GuaranteeHistory() {
  // ─── 필터 상태 ───
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [renewalTarget, setRenewalTarget] = useState('2022-01');
  const [activeQuick, setActiveQuick] = useState('');
  const [contractStatus, setContractStatus] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [includeNoHistory, setIncludeNoHistory] = useState(false);
  const [enrollmentMethod, setEnrollmentMethod] = useState('');

  // ─── 데이터 ───
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const handleQuick = (type: string) => {
    setActiveQuick(type);
    if (type === '전체') {
      setRenewalTarget('');
      return;
    }
    const offset = type === '당월' ? 0 : type === '전월' ? -1 : -2;
    const val = getQuickMonth(offset);
    setRenewalTarget(val);
  };

  const fetchData = async () => {
    try {
      const res = await hrApi.getGuaranteeHistory({
        storeCode: getStoreCode(orgValues),
        renewalTarget: renewalTarget ? renewalTarget.replace('-', '') : undefined,
        contractStatus: contractStatus || undefined,
        enrollmentMethod: enrollmentMethod || undefined,
        employeeName: employeeName || undefined,
      });
      const result = res.data as any;
      const items = result.content ?? result;
      const arr = Array.isArray(items) ? items : [];
      setData(arr.map((d: any, i: number) => ({ ...d, no: i + 1 })));
      setTotalCount(result.totalElements ?? arr.length);
    } catch (e) {
      console.error(e);
    }
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <span className="filter-label">갱신대상</span>
          <input
            type="month"
            className="filter-date"
            value={renewalTarget}
            max="9999-12"
            onChange={(e) => { setActiveQuick(''); setRenewalTarget(e.target.value); }}
          />
          <div className="filter-quick-btns">
            {['당월', '전월', '전전월', '전체'].map((btn) => (
              <button
                key={btn}
                type="button"
                className={`filter-quick-btn${activeQuick === btn ? ' active' : ''}`}
                onClick={() => handleQuick(btn)}
              >
                {btn}
              </button>
            ))}
          </div>
          <CheckboxFilter label="갱신대상 사용여부" checked={false} onChange={() => {}} />
          <SelectFilter label="계약상태" value={contractStatus} onChange={setContractStatus} options={CONTRACT_STATUS_OPTIONS} width={100} />
        </FilterRow>
        <FilterRow>
          <span className="filter-label">사원명</span>
          <input
            type="text"
            className="filter-input"
            style={{ width: 80 }}
            value={employeeName}
            onChange={(e) => setEmployeeName(e.target.value)}
          />
          <button type="button" className="filter-search-btn" onClick={() => {}}>
            <SearchIcon />
          </button>
          <button type="button" className="filter-search-btn" onClick={() => {}}>...</button>
          <CheckboxFilter label="보증이력 미존재 사원 포함" checked={includeNoHistory} onChange={setIncludeNoHistory} />
          <SelectFilter label="가입방식" value={enrollmentMethod} onChange={setEnrollmentMethod} options={ENROLLMENT_METHOD_OPTIONS} width={130} />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={data}
        title="재정보증이력조회"
        totalCount={totalCount}
        scrollable
      />
    </div>
  );
}
