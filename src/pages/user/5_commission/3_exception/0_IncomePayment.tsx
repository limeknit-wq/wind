
import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import {
  OrgFilter, MonthFilter, InsurerFilter, RadioFilter, ComboFilter, SearchInput, DateRangeFilter, getStoreCode,
} from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const EXCEPTION_TYPE_OPTIONS = [
  { label: '전체', value: '' },
  { label: '수입', value: '수입' },
  { label: '지급', value: '지급' },
];

const DEDUCTION_ITEM_OPTIONS = [
  { label: '-전체-', value: '' },
  '위험적립금','본사운영비','생손보장기공제금','친목회비','세무용역비용','메가오토',
  '메가ERP(구시스템)','메가넷(신시스템)','본사임차(집기/비품)','본사임차','콜비용','약속공증',
  '산재보험','인감&등기등본','지점설치','보장분석','지원금상환(이자포함)','교보연금',
  '원천세(당월)','원천세(익월)','기타환수(테스트)','대출수수료','대출상환','수익/퇴직',
  '등록/응시/변액','GA관리수수료','행낭환수','2차재정산환수','운영지원환수',
  '타GA유지계약/오버/퀄리티','사무지원','운영지원','성과환수','시책환수','임차환수','임차지원',
  '기타지급','분할상환','기타환수','선지급회수재지급','기타공제','사업단유치','협회비용',
  '운영비상한선차감액','AIG수수료','경조비','세무조정료','법인세','연말정산','유치공제',
  '휴먼라이프','FC당월미환수정산','예치금','기본성과수당(생보)','기본성과수당(손보)','기타정산',
  '시책(현금)','관리자수수료','기본성과수당','수수료-지급','수수료-환수','수수료-임차환수',
  '수수료-임차지급','기타지급','기타환수','기타공제','추가','■대여금[실지급]','수수료-공제',
  'FC당월환입정산','수수료-지급','기타정산','기타수수료','시책(현금)','증원수당',
].map(v => typeof v === 'string' ? { label: v, value: v } : v);

const columns = [
  { key: 'performanceMonth', label: '업적년월', width: 70 },
  { key: 'exceptionType', label: '예외구분', width: 65 },
  { key: 'employeeCode', label: '수금사원코드', width: 85 },
  { key: 'employeeName', label: '수금사원명', width: 70 },
  { key: 'branchManagerCode', label: '사업단장코드', width: 85 },
  { key: 'branchManagerName', label: '사업단장명', width: 70 },
  { key: 'amount', label: '지급액', width: 80, align: 'right' as const },
  { key: 'deductionAmount', label: '공제액', width: 80, align: 'right' as const },
  { key: 'taxBaseYn', label: '과표여부', width: 55 },
  { key: 'previousPaymentDeductionYn', label: '기지급공제여부', width: 85 },
  { key: 'withholdingTaxDeductionYn', label: '원천세(기)공제여부', width: 105 },
  { key: 'paymentDeductionItem', label: '지급공제항목', width: 85 },
  { key: 'remarks', label: '비고', width: 120 },
  { key: 'directReflection', label: '해당사원직접반영', width: 95 },
  { key: 'contributionReflectionYn', label: '분담금반영여부', width: 85 },
  { key: 'policyYn', label: '시책여부', width: 55 },
  { key: 'policyNumber', label: '증권번호', width: 115 },
  { key: 'insuranceCompanyName', label: '보험사', width: 85 },
  { key: 'headquartersName', label: '사업단', width: 80 },
  { key: 'branchName', label: '본부', width: 80 },
  { key: 'subBranchName', label: '지점', width: 80 },
  { key: 'centerName', label: '센터(팀)', width: 80 },
  { key: 'teamName', label: '팀', width: 80 },
  { key: 'registerEmployeeName', label: '등록사원', width: 70 },
  { key: 'registerDate', label: '작업일', width: 80 },
];

function getLastMonth(): string {
  const d = new Date();
  d.setMonth(d.getMonth() - 1);
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
}

export default function IncomePayment() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  // [1] 업적년월 기본값 = 전월
  const [performanceMonth, setPerformanceMonth] = useState(getLastMonth);
  const [exceptionType, setExceptionType] = useState('');
  const [insurerType, setInsurerType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const [collectionEmployee, setCollectionEmployee] = useState('');
  const [processingEmployee, setProcessingEmployee] = useState('');
  const [paymentDeductionItem, setPaymentDeductionItem] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [processingDialogOpen, setProcessingDialogOpen] = useState(false);

  // 구간조회
  const [rangeStartDate, setRangeStartDate] = useState('');
  const [rangeEndDate, setRangeEndDate] = useState('');

  const handleSearch = () => {
    const resolvedInsurer = insurerCode || (insurerType === '생보' ? 'ISR1' : insurerType === '손보' ? 'ISR2' : '');
    commissionApi.getException({
      performanceMonth: performanceMonth?.replace(/-/g, '') || undefined,
      storeCode: getStoreCode(orgValues) || undefined,
      collectionEmployee: collectionEmployee || undefined,
      processingEmployee: processingEmployee || undefined,
      insuranceCompanyCode: resolvedInsurer || undefined,
      paymentDeductionItem: paymentDeductionItem || undefined,
      exceptionType: exceptionType || undefined,
    }).then((res) => {
      const raw = res.data as any;
      const items = raw?.content ?? raw ?? [];
      const list = Array.isArray(items) ? items : [];
      setData(list);
      setTotalCount(raw?.totalElements ?? list.length);
    });
  };

  // 구간조회
  const handleRangeSearch = () => {
    if (!rangeStartDate || !rangeEndDate) { alert('구간조회 기간을 선택해주세요.'); return; }
    const emp = collectionEmployee || processingEmployee;
    if (!emp) { alert('수금사원 또는 처리사원을 선택 후 구간조회해주세요.'); return; }
    commissionApi.getException({
      performanceMonth: rangeStartDate?.replace(/-/g, '') || undefined,
      performanceMonthTo: rangeEndDate?.replace(/-/g, '') || undefined,
      storeCode: getStoreCode(orgValues) || undefined,
      collectionEmployee: collectionEmployee || undefined,
      processingEmployee: processingEmployee || undefined,
      insuranceCompanyCode: insurerCode || undefined,
      paymentDeductionItem: paymentDeductionItem || undefined,
      exceptionType: exceptionType || undefined,
    }).then((res) => {
      const raw = res.data as any;
      const items = raw?.content ?? raw ?? [];
      const list = Array.isArray(items) ? items : [];
      setData(list);
      setTotalCount(raw?.totalElements ?? list.length);
    });
  };

  // 합계
  const footerData = useMemo(() => {
    if (data.length === 0) return undefined;
    return {
      performanceMonth: '합계', exceptionType: '', employeeCode: '', employeeName: '',
      branchManagerCode: '', branchManagerName: '',
      amount: data.reduce((s: number, r: any) => s + (Number(r.amount) || 0), 0),
      deductionAmount: data.reduce((s: number, r: any) => s + (Number(r.deductionAmount) || 0), 0),
    };
  }, [data]);

  return (
    <div className="page-content">
      <div style={{ position: 'relative' }}>
        <button type="button" className="btn" style={{
          position: 'absolute', top: 8, right: 8, zIndex: 10,
          padding: '10px 14px', whiteSpace: 'nowrap', fontSize: 13,
          display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 2,
          border: '1px solid var(--border-color, #d1d5db)', borderRadius: 4,
        }}>
          <span style={{ fontSize: 20 }}>&#x1F4CA;</span>
          수수료집계
        </button>
      <FilterArea onSearch={handleSearch} showExcel showCsv
        onCsvDownload={() => exportToCsv(data, columns, '예외처리_수입_지급')}
        onExcelDownload={() => exportToExcel(data, columns, '예외처리_수입_지급')}
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} maxLevel={4} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} showQuickButtons />
          <span className="filter-label">수금사원</span>
          <SearchInput value={collectionEmployee} onChange={setCollectionEmployee} placeholder="사원코드" onSearch={() => setEmployeeDialogOpen(true)} />
          <span className="filter-label">처리사원</span>
          <SearchInput value={processingEmployee} onChange={setProcessingEmployee} placeholder="사원코드" onSearch={() => setProcessingDialogOpen(true)} />
        </FilterRow>
        <FilterRow>
          <InsurerFilter typeValue={insurerType} companyValue={insurerCode}
            onTypeChange={setInsurerType} onCompanyChange={setInsurerCode} />
          <ComboFilter label="공제항목" value={paymentDeductionItem} onChange={setPaymentDeductionItem} options={DEDUCTION_ITEM_OPTIONS} width={200} />
          <RadioFilter label="예외구분" name="exceptionType" value={exceptionType} onChange={setExceptionType} options={EXCEPTION_TYPE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <span className="filter-label">구간조회년월</span>
          <DateRangeFilter
            startDate={rangeStartDate} endDate={rangeEndDate}
            onStartDateChange={setRangeStartDate} onEndDateChange={setRangeEndDate}
            quickButtons={['당월', '전월', '전전월', '전체']}
          />
          <button type="button" className="btn btn-sm" onClick={handleRangeSearch}>(사원)구간조회</button>
        </FilterRow>
      </FilterArea>
      </div>

      <p style={{ fontSize: '11px', color: '#999', margin: '2px 0 6px 4px' }}>
        ※ 구간조회가 필요한 경우 수금사원 또는 처리사원 선택 후 [(사원)구간조회] 버튼을 클릭 바랍니다.
      </p>

      <BasicTable columns={columns} data={data} title="예외처리[수입_지급]" totalCount={totalCount} footerData={footerData} />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => setCollectionEmployee(emp.employeeCode)}
        title="수금사원 선택"
      />
      <EmployeeSearchDialog
        open={processingDialogOpen}
        onClose={() => setProcessingDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => setProcessingEmployee(emp.employeeCode)}
        title="처리사원 선택"
      />
    </div>
  );
}
