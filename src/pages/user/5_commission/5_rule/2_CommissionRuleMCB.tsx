import { useState, useCallback, useEffect } from 'react';
import { commissionApi } from '../../../../api/5_commission';
import { systemApi } from '../../../../api/9_system';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import {
  OrgFilter,
  InsurerFilter,
  RadioFilter,
  SelectFilter,
  SearchInput,
  getStoreCode,
} from '../../../../components/shared/FilterField';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

/* 지급규정등록 탭 컬럼 — 60회차 */
const buildRuleRegColumns = (onDelete: (seq: number) => void) => [
  {
    key: 'ruleDelete', label: '규정삭제', width: 60, align: 'center' as const,
    render: (_: any, row: any) => (
      <button
        type="button"
        onClick={() => onDelete(row.seq)}
        style={{
          background: 'none', border: 'none', color: '#ef4444',
          cursor: 'pointer', fontSize: 13, padding: '2px 6px', lineHeight: 1,
        }}
        title="규정삭제"
      >
        X
      </button>
    ),
  },
  { key: 'paymentDateValue', label: '지급제한일자', width: 90 },
  { key: 'inputDate', label: '입력일자', width: 80 },
  { key: 'headquartersName', label: '사업단', width: 80 },
  { key: 'branchName', label: '본부', width: 80 },
  { key: 'subBranchName', label: '지점', width: 80 },
  { key: 'centerName', label: '센터(팀)', width: 80 },
  { key: 'teamName', label: '팀', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'commissionPositionGrade', label: '직급', width: 60 },
  { key: 'resignedStatus', label: '재직구분', width: 65 },
  { key: 'insuranceCompanyType', label: '보험사구분', width: 75 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 90 },
  { key: 'advancePaymentMonth', label: '선지급월', width: 65 },
  { key: 'totalPaymentInstallment', label: '총지급회차', width: 75 },
  { key: 'productInsuranceType', label: '상품보종', width: 70 },
  { key: 'startDate', label: '시작일자', width: 80 },
  { key: 'endDate', label: '종료일자', width: 80 },
  ...Array.from({ length: 60 }, (_, i) => ({
    key: `installment${i + 1}`,
    label: `${i + 1}회차`,
    width: 55,
  })),
];

/* 규정조회 탭 컬럼 — 60회차 */
const ruleSearchColumns = [
  { key: 'productInsuranceType', label: '상품보종', width: 70 },
  { key: 'startDate', label: '시작일자', width: 85 },
  { key: 'endDate', label: '종료일자', width: 85 },
  { key: 'advancePaymentMonth', label: '선지급월', width: 65 },
  { key: 'totalPaymentInstallment', label: '총지급회차', width: 75 },
  ...Array.from({ length: 60 }, (_, i) => ({
    key: `installment${i + 1}`,
    label: `${i + 1}회차`,
    width: 55,
  })),
];

export default function CommissionRuleMCB() {
  const [activeTab, setActiveTab] = useState<'register' | 'search'>('register');

  /* 지급규정등록 탭 상태 */
  const [regData, setRegData] = useState<any[]>([]);
  const [regTotalCount, setRegTotalCount] = useState(0);
  const [regOrgValues, setRegOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [regInsurerType, setRegInsurerType] = useState('생보');
  const [regInsurerCode, setRegInsurerCode] = useState('');
  const [regProductType, setRegProductType] = useState('');
  const [regSearchType, setRegSearchType] = useState('현재규정');
  const [regEmployeeCode, setRegEmployeeCode] = useState('');
  const [regEmployeeDialogOpen, setRegEmployeeDialogOpen] = useState(false);

  /* 규정조회 탭 상태 */
  const [searchData, setSearchData] = useState<any[]>([]);
  const [searchTotalCount, setSearchTotalCount] = useState(0);
  const [searchOrgValues, setSearchOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [searchInsurerType, setSearchInsurerType] = useState('생보');
  const [searchPosition, setSearchPosition] = useState('');

  /* 직책코드 옵션 (SY_HRCODE IS10) */
  const [positionOptions, setPositionOptions] = useState<{ label: string; value: string }[]>([]);

  const ALLOWED_POSITIONS = ['사업단장','본부장','지점장','지점장(A)','센터장','팀장','FC','팀장(A)','FC(리더)'];

  useEffect(() => {
    systemApi.getHrCodes('IS10').then(res => {
      const items = Array.isArray(res.data) ? res.data : [];
      const opts = items
        .filter(item => ALLOWED_POSITIONS.includes(item.name || item.code))
        .map(item => ({
          label: item.name || item.code,
          value: item.code,
        }));
      setPositionOptions(opts);
      if (opts.length > 0 && !searchPosition) {
        setSearchPosition(opts[0].value);
      }
    }).catch(() => {});
  }, []);

  const fetchRegData = useCallback(async () => {
    try {
      const res = await commissionApi.getRegulationMcbRegister({
        storeCode: getStoreCode(regOrgValues),
        insuranceCompanyType: regInsurerType,
        insuranceCompanyCode: regInsurerCode || undefined,
        productInsuranceType: regProductType || undefined,
        employeeCode: regEmployeeCode || undefined,
        includeEnded: regSearchType === '전체규정',
      });
      const d = res.data;
      const items = Array.isArray(d) ? d : d.content ?? [];
      const mapped = items.map((r: any) => {
        const row: any = {
          seq: r.seq,
          paymentDateValue: r.paymentDateValue,
          inputDate: r.inputDate,
          headquartersName: r.headquartersName,
          branchName: r.branchName,
          subBranchName: r.subBranchName,
          centerName: r.centerName,
          teamName: r.teamName,
          employeeCode: r.employeeCode,
          employeeName: r.employeeName,
          commissionPositionGrade: r.commissionPositionGrade,
          resignedStatus: r.resignedStatus,
          insuranceCompanyType: r.insuranceCompanyType,
          insuranceCompanyName: r.insuranceCompanyName,
          advancePaymentMonth: r.advancePaymentMonth,
          totalPaymentInstallment: r.totalPaymentInstallment,
          productInsuranceType: r.productInsuranceType,
          startDate: r.startDate,
          endDate: r.endDate,
        };
        for (let i = 1; i <= 60; i++) {
          const k = `payRate${String(i).padStart(2, '0')}`;
          row[`installment${i}`] = r[k];
        }
        return row;
      });
      setRegData(mapped);
      setRegTotalCount(d.totalElements ?? mapped.length);
    } catch (e) { console.error('MCB 규정 조회 실패', e); }
  }, [regOrgValues, regInsurerType, regInsurerCode, regProductType, regSearchType, regEmployeeCode]);

  const handleDelete = useCallback(async (seq: number) => {
    if (!confirm(`SEQ ${seq} 규정을 삭제하시겠습니까?`)) return;
    try {
      const res = await commissionApi.deleteRegulationMcb(seq);
      if (res.data?.result) {
        setRegData(prev => prev.filter(r => r.seq !== seq));
        setRegTotalCount(prev => prev - 1);
      } else {
        alert(res.data?.message || '삭제 실패');
      }
    } catch (e: any) {
      alert(e?.message || '삭제 실패');
    }
  }, []);

  const fetchSearchData = useCallback(async () => {
    try {
      const res = await commissionApi.getRegulationMcbView({
        storeCode: getStoreCode(searchOrgValues),
        insuranceCompanyType: searchInsurerType,
        positionCode: searchPosition,
      });
      const d = res.data;
      const items2 = Array.isArray(d) ? d : d.content ?? [];
      const mapped = items2.map((r: any) => {
        const row: any = {
          productInsuranceType: r.productInsuranceType,
          startDate: r.startDate,
          endDate: r.endDate,
          advancePaymentMonth: r.advancePaymentMonth,
          totalPaymentInstallment: r.totalPaymentInstallment,
        };
        for (let i = 1; i <= 60; i++) {
          const k = `payRate${String(i).padStart(2, '0')}`;
          row[`installment${i}`] = r[k];
        }
        return row;
      });
      setSearchData(mapped);
      setSearchTotalCount(d.totalElements ?? mapped.length);
    } catch (e) { console.error('MCB 규정조회 실패', e); }
  }, [searchOrgValues, searchInsurerType, searchPosition]);

  const ruleRegColumns = buildRuleRegColumns(handleDelete);

  return (
    <div className="page-content">
      {/* 탭 */}
      <div className="tab-bar" style={{ marginBottom: 8 }}>
        <button
          type="button"
          className={`tab-item${activeTab === 'register' ? ' active' : ''}`}
          onClick={() => setActiveTab('register')}
        >
          지급규정등록
        </button>
        <button
          type="button"
          className={`tab-item${activeTab === 'search' ? ' active' : ''}`}
          onClick={() => setActiveTab('search')}
        >
          규정조회
        </button>
      </div>

      {/* 지급규정등록 탭 */}
      {activeTab === 'register' && (
        <>
          <FilterArea onSearch={fetchRegData}>
            <FilterRow>
              <OrgFilter values={regOrgValues} onChange={setRegOrgValues} />
            </FilterRow>
            <FilterRow>
              <InsurerFilter
                typeValue={regInsurerType}
                companyValue={regInsurerCode}
                onTypeChange={setRegInsurerType}
                onCompanyChange={setRegInsurerCode}
              />
              <SelectFilter
                label="·보종"
                value={regProductType}
                onChange={setRegProductType}
                options={[
                  { label: '전체', value: '' },
                  { label: '장기', value: '장기' },
                  { label: '자동차', value: '자동차' },
                  { label: '일반', value: '일반' },
                ]}
                width={100}
              />
              <RadioFilter
                label="·조회구분"
                name="regSearchType"
                value={regSearchType}
                onChange={setRegSearchType}
                options={[
                  { label: '현재규정', value: '현재규정' },
                  { label: '전체규정', value: '전체규정' },
                ]}
              />
            </FilterRow>
            <FilterRow>
              <span style={{ fontSize: 12, fontWeight: 600, color: 'var(--text-primary)', marginRight: 4 }}>·사원</span>
              <SearchInput
                value={regEmployeeCode}
                onChange={setRegEmployeeCode}
                placeholder="사원코드"
                onSearch={() => setRegEmployeeDialogOpen(true)}
              />
            </FilterRow>
          </FilterArea>

          <BasicTable
            columns={ruleRegColumns}
            data={regData}
            totalCount={regTotalCount}
            title="수수료규정등록(MCB) 지급규정등록"
            pageSize={20}
          />

          <EmployeeSearchDialog
            open={regEmployeeDialogOpen}
            onClose={() => setRegEmployeeDialogOpen(false)}
            onSelect={(emp: EmployeeSearchResult) => {
              setRegEmployeeCode(emp.employeeCode);
            }}
            title="사원 선택"
          />
        </>
      )}

      {/* 규정조회 탭 */}
      {activeTab === 'search' && (
        <>
          <FilterArea onSearch={fetchSearchData}>
            <FilterRow>
              <OrgFilter values={searchOrgValues} onChange={setSearchOrgValues} />
            </FilterRow>
            <FilterRow>
              <RadioFilter
                label="·보험사"
                name="searchInsurerType"
                value={searchInsurerType}
                onChange={setSearchInsurerType}
                options={[
                  { label: '생보', value: '생보' },
                  { label: '손보', value: '손보' },
                ]}
              />
              <SelectFilter
                label="·직책"
                value={searchPosition}
                onChange={setSearchPosition}
                options={positionOptions}
                width={120}
              />
            </FilterRow>
          </FilterArea>

          <BasicTable
            columns={ruleSearchColumns}
            data={searchData}
            totalCount={searchTotalCount}
            title="수수료규정등록(MCB) 규정조회"
            pageSize={20}
          />
        </>
      )}
    </div>
  );
}
