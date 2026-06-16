
import { useState, useMemo, useRef } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import {
  OrgFilter, MonthFilter, InsurerFilter, RadioFilter, ComboFilter, SearchInput, DateRangeFilter, getStoreCode,
} from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToExcelMultiSheet, exportToCsv } from '../../../../utils/exportUtils';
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

const uploadTestColumns = [
  { key: 'performanceMonth', label: '업적년월', width: 70 },
  { key: 'exceptionType', label: '예외구분', width: 65 },
  { key: 'collectionEmployee', label: '수금사원코드', width: 85 },
  { key: 'branchManagerCode', label: '사업단장코드', width: 85 },
  { key: 'paymentAmount', label: '지급액', width: 80, align: 'right' as const },
  { key: 'deductionAmount', label: '공제액', width: 80, align: 'right' as const },
  { key: 'taxBaseYn', label: '과표여부', width: 55 },
  { key: 'previousPaymentDeductionYn', label: '기지급공제여부', width: 85 },
  { key: 'withholdingTaxDeductionYn', label: '원천세공제여부', width: 85 },
  { key: 'paymentDeductionItem', label: '지급공제항목', width: 120 },
  { key: 'remarks', label: '비고', width: 120 },
  { key: 'directReflection', label: '해당사원직접반영', width: 95 },
  { key: 'contributionReflectionYn', label: '분담금반영여부', width: 85 },
  { key: 'policyYn', label: '시책여부', width: 55 },
  { key: 'policyNumber', label: '증권번호', width: 115 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 85 },
  { key: 'registerEmployeeCode', label: '등록사원코드', width: 85 },
  { key: 'registerDate', label: '등록일자', width: 130 },
];

function getLastMonth(): string {
  const d = new Date();
  d.setMonth(d.getMonth() - 1);
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
}

export default function IncomePayment() {
  // ── 조회 state ──
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState(getLastMonth);
  const [exceptionType, setExceptionType] = useState('지급');
  const [insurerType, setInsurerType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const [collectionEmployee, setCollectionEmployee] = useState('');
  const [processingEmployee, setProcessingEmployee] = useState('');
  const [paymentDeductionItem, setPaymentDeductionItem] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [processingDialogOpen, setProcessingDialogOpen] = useState(false);
  const [rangeStartDate, setRangeStartDate] = useState('');
  const [rangeEndDate, setRangeEndDate] = useState('');

  // ── 업로드 ──
  const [uploading, setUploading] = useState(false);
  const quickUploadRef = useRef<HTMLInputElement>(null);

  // ── 수수료집계 다이얼로그 ──
  const [calcDialogOpen, setCalcDialogOpen] = useState(false);
  const [calcLoading, setCalcLoading] = useState(false);
  const [calcResult, setCalcResult] = useState<any>(null);
  const [calcMonth, setCalcMonth] = useState(getLastMonth);
  const [calcHqCode, setCalcHqCode] = useState('0000000010');


  // ── 테스트 예외처리 조회 (메인 테이블에 표시) ──
  const [isTestView, setIsTestView] = useState(false);

  // ── 업로드 후 테스트 조회 ──
  const [testData, setTestData] = useState<any[]>([]);
  const [testTotalCount, setTestTotalCount] = useState(0);

  // ── 조회탭 빠른 업로드 핸들러 (여러 파일 선택 → 순차 누적 INSERT) ──
  const handleQuickUpload = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = e.target.files;
    if (!files || files.length === 0) return;
    const month = performanceMonth?.replace(/-/g, '') || '';
    const excType = exceptionType || '수입';
    const fileNames = Array.from(files).map(f => f.name).join('\n  ');
    if (!window.confirm(
      `[예외처리 업로드 — 누적]\n업적년월: ${performanceMonth}\n예외구분: ${excType}\n파일 ${files.length}개:\n  ${fileNames}\n\n기존 데이터에 누적 추가됩니다. 계속하시겠습니까?`
    )) { e.target.value = ''; return; }
    setUploading(true);
    let totalSuccess = 0;
    let totalSkip = 0;
    const errors: string[] = [];
    try {
      for (let i = 0; i < files.length; i++) {
        const file = files[i];
        const formData = new FormData();
        formData.append('file', file);
        formData.append('applyMonth', month);
        formData.append('uploadType', '추가');
        formData.append('exceptionType', excType);
        try {
          const res = await commissionApi.uploadExceptionExcel(formData);
          const raw = res.data as any;
          if (raw?.result) {
            totalSuccess += (raw.successCount || 0);
            totalSkip += (raw.skipCount || 0);
          } else {
            errors.push(`${file.name}: ${raw?.message || '실패'}`);
          }
        } catch (err: any) {
          errors.push(`${file.name}: ${err?.response?.data?.message || err?.message || '서버 오류'}`);
        }
      }
      const msg = `업로드 완료: 성공 ${totalSuccess}건, 스킵 ${totalSkip}건 (${files.length}개 파일)` +
        (errors.length > 0 ? `\n\n실패:\n${errors.join('\n')}` : '');
      alert(msg);
      handleExTestClick();
    } finally {
      setUploading(false);
      e.target.value = '';
    }
  };

  // ── 일괄 삭제 핸들러 ──
  const handleBulkDelete = async () => {
    const month = performanceMonth?.replace(/-/g, '') || '';
    if (!window.confirm(
      `[일괄 삭제]\n대상: TEST_Pay_수수료_예외처리2\n\n테이블의 모든 데이터가 삭제됩니다. 계속하시겠습니까?`
    )) return;
    try {
      const res = await commissionApi.bulkDeleteException();
      const raw = res.data as any;
      alert(raw?.message || '삭제 완료');
      handleExTestClick(); // 삭제 후 자동으로 테스트 조회
    } catch (err: any) {
      alert('삭제 실패: ' + (err?.response?.data?.message || err?.message || '서버 오류'));
    }
  };

  // ── 수수료집계 실행 핸들러 ──
  const handleCalcClick = () => {
    setCalcDialogOpen(true);
    setCalcResult(null);
  };

  // ── 비교 조회 ──
  const [compareResult, setCompareResult] = useState<any>(null);
  const [excelDownloading, setExcelDownloading] = useState<string | null>(null);
  const [expandedEmp, setExpandedEmp] = useState<string | null>(null);
  const [empDetailRows, setEmpDetailRows] = useState<any[]>([]);
  const [empDetailLoading, setEmpDetailLoading] = useState(false);
  const [hideOffsetRows, setHideOffsetRows] = useState(true);

  const handleEmpClick = async (empCode: string) => {
    if (expandedEmp === empCode) { setExpandedEmp(null); return; }
    setExpandedEmp(empCode);
    setEmpDetailLoading(true);
    setEmpDetailRows([]);
    try {
      const res = await commissionApi.queryCompareEmployeeDetail({
        performanceMonth: calcMonth.replace(/-/g, ''),
        employeeCode: empCode,
      });
      const raw = res.data as any;
      setEmpDetailRows(raw?.content ?? []);
    } catch { setEmpDetailRows([]); }
    finally { setEmpDetailLoading(false); }
  };

  // 상쇄 건 필터링: (증권번호, 회차) 그룹별 지급액차이 합계가 0이면 숨김
  const filteredEmpDetailRows = (() => {
    if (!hideOffsetRows || empDetailRows.length === 0) return empDetailRows;
    const groupSums = new Map<string, number>();
    for (const d of empDetailRows) {
      const key = `${d['증권번호']}|${d['회차']}`;
      groupSums.set(key, (groupSums.get(key) || 0) + Number(d['지급액차이'] || 0));
    }
    return empDetailRows.filter(d => {
      const key = `${d['증권번호']}|${d['회차']}`;
      return Math.abs(groupSums.get(key) || 0) >= 1; // 합계 ≠ 0인 그룹만
    });
  })();
  const offsetCount = empDetailRows.length - filteredEmpDetailRows.length;

  const empDetailTable = (
    empDetailLoading ? <div style={{ padding: 8, fontSize: 12, color: 'var(--accent)' }}>조회 중...</div> :
    empDetailRows.length === 0 ? <div style={{ padding: 8, fontSize: 12, color: '#888' }}>차이 없음</div> :
    <div style={{ margin: '4px 0 4px 20px' }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 4 }}>
        <label style={{ fontSize: 11, cursor: 'pointer', display: 'flex', alignItems: 'center', gap: 3 }}>
          <input type="checkbox" checked={hideOffsetRows} onChange={e => setHideOffsetRows(e.target.checked)} />
          상쇄 건 숨기기
        </label>
        {hideOffsetRows && offsetCount > 0 && (
          <span style={{ fontSize: 10, color: '#888' }}>({offsetCount}건 숨김 / 전체 {empDetailRows.length}건)</span>
        )}
      </div>
      {filteredEmpDetailRows.length === 0 ? (
        <div style={{ padding: 8, fontSize: 12, color: '#166534' }}>모두 상쇄 — 실질 차이 없음</div>
      ) : (
        <div style={{ maxHeight: 300, overflow: 'auto', border: '1px solid #e5e7eb', borderRadius: 4 }}>
          <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: 11 }}>
            <thead>
              <tr style={{ borderBottom: '1px solid #ddd', backgroundColor: '#f9fafb' }}>
                <th style={{ textAlign: 'left', padding: '3px 4px' }}>사원</th>
                <th style={{ textAlign: 'left', padding: '3px 4px' }}>수금사원</th>
                <th style={{ textAlign: 'left', padding: '3px 4px' }}>보험사</th>
                <th style={{ textAlign: 'left', padding: '3px 4px' }}>증권번호</th>
                <th style={{ textAlign: 'center', padding: '3px 4px' }}>회차</th>
                <th style={{ textAlign: 'left', padding: '3px 4px' }}>계약일자</th>
                <th style={{ textAlign: 'left', padding: '3px 4px' }}>구분</th>
                <th style={{ textAlign: 'left', padding: '3px 4px' }}>구분명</th>
                <th style={{ textAlign: 'right', padding: '3px 4px' }}>신규</th>
                <th style={{ textAlign: 'right', padding: '3px 4px' }}>기존</th>
                <th style={{ textAlign: 'right', padding: '3px 4px' }}>차이</th>
                <th style={{ textAlign: 'center', padding: '3px 4px' }}>존재</th>
                <th style={{ textAlign: 'center', padding: '3px 4px' }}>정률SEQ</th>
              </tr>
            </thead>
            <tbody>
              {filteredEmpDetailRows.map((d: any, i: number) => (
                <tr key={i} style={{ borderBottom: '1px solid #f0f0f0', backgroundColor: d['존재구분'] !== '양쪽' ? '#fef3c7' : undefined }}>
                  <td style={{ padding: '2px 4px' }}>{d['사원코드']}{d['사원명'] ? `(${d['사원명']})` : ''}</td>
                  <td style={{ padding: '2px 4px' }}>{d['수금사원코드']}{d['수금사원명'] ? `(${d['수금사원명']})` : ''}</td>
                  <td style={{ padding: '2px 4px', fontSize: 10 }}>{d['보험사코드']}{d['보험사명'] ? `(${d['보험사명']})` : ''}</td>
                  <td style={{ padding: '2px 4px' }}>{d['증권번호']}</td>
                  <td style={{ padding: '2px 4px', textAlign: 'center' }}>{d['회차']}</td>
                  <td style={{ padding: '2px 4px', fontSize: 10 }}>{d['계약일자']}</td>
                  <td style={{ padding: '2px 4px' }}>{d['수수료구분']}</td>
                  <td style={{ padding: '2px 4px' }}>{d['수수료구분명']}</td>
                  <td style={{ padding: '2px 4px', textAlign: 'right' }}>{d['신규지급액'] != null ? Number(d['신규지급액']).toLocaleString() : '-'}</td>
                  <td style={{ padding: '2px 4px', textAlign: 'right' }}>{d['기존지급액'] != null ? Number(d['기존지급액']).toLocaleString() : '-'}</td>
                  <td style={{ padding: '2px 4px', textAlign: 'right', color: '#dc2626', fontWeight: 600 }}>{Number(d['지급액차이']).toLocaleString()}</td>
                  <td style={{ padding: '2px 4px', textAlign: 'center', color: d['존재구분'] !== '양쪽' ? '#7c3aed' : undefined }}>{d['존재구분']}</td>
                  <td style={{ padding: '2px 4px', textAlign: 'center', fontSize: 10 }}>{d['정률규정SEQ'] || ''}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );

  const summaryTestColumns = [
    { key: 'performanceMonth', label: '업적년월' },
    { key: 'employeeCode', label: '사원코드' },
    { key: 'employeeName', label: '사원명' },
    { key: 'employmentStatus', label: '재직구분' },
    { key: 'headquartersCode', label: '본부코드' },
    { key: 'branchCode', label: '지사코드' },
    { key: 'subBranchCode', label: '지점코드' },
    { key: 'centerCode', label: '센터코드' },
    { key: 'teamCode', label: '팀코드' },
    { key: 'paymentType', label: '지급구분' },
    { key: 'newContractCount', label: '신계약건수' },
    { key: 'newContractPremium', label: '신계약보험료' },
    { key: 'maintenanceContractCount', label: '유지계약건수' },
    { key: 'maintenanceContractPremium', label: '유지계약보험료' },
    { key: 'cancellationCount', label: '해약건수' },
    { key: 'paidCommission', label: '지급수수료' },
    { key: 'refundCommission', label: '환수수수료' },
    { key: 'preTaxPayment', label: '세전지급액' },
    { key: 'incomeTax', label: '소득세' },
    { key: 'residentTax', label: '주민세' },
    { key: 'afterTaxPayment', label: '세후지급액' },
    { key: 'otherPaymentAfterTax', label: '기타지급세후' },
    { key: 'otherDeductionAfterTax', label: '기타공제세후' },
    { key: 'holdPayment', label: '지급보류액' },
    { key: 'heldPayment', label: '보류지급액' },
    { key: 'actualPayment', label: '실지급액' },
    { key: 'previousMonthUnrecoveredBalance', label: '전월미환수잔액' },
    { key: 'currentMonthRefundAmount', label: '당월환수금액' },
    { key: 'currentMonthUnrecoveredBalance', label: '당월미환수잔액' },
  ];

  const handleSummaryExcelDownload = async () => {
    setExcelDownloading('집계');
    try {
      const month = calcMonth?.replace(/-/g, '') || '';
      const [resNew, resLegacy] = await Promise.all([
        commissionApi.getCommissionSummaryTest({ performanceMonth: month || undefined }),
        commissionApi.getCommissionSummaryTest({ performanceMonth: month || undefined, mode: '기존' }),
      ]);
      const newItems = (resNew.data as any)?.content ?? [];
      const legacyItems = (resLegacy.data as any)?.content ?? [];
      if (!newItems.length && !legacyItems.length) { alert('데이터가 없습니다.'); return; }
      exportToExcelMultiSheet([
        { name: '현재(상세)', data: newItems, columns: summaryTestColumns },
        { name: '비교(복사)', data: legacyItems, columns: summaryTestColumns },
      ], `수수료집계_사원_${month}`);
    } catch (err: any) {
      alert('엑셀 다운로드 실패: ' + (err?.response?.data?.message || err?.message || '알 수 없는 오류'));
    } finally {
      setExcelDownloading(null);
    }
  };

  const detailPivotColumns = [
    { key: '사원코드', label: '사원코드' },
    { key: '사원명', label: '사원명' },
    { key: '보험사', label: '보험사' },
    { key: '증권번호', label: '증권번호' },
    { key: '계약일자', label: '계약일자' },
    { key: '상품명', label: '상품명' },
    { key: '보험료', label: '보험료' },
    { key: '환산보험료', label: '환산보험료' },
    { key: '지급회차', label: '지급회차' },
    { key: '지급수수료', label: '지급수수료' },
    { key: '사업단장코드', label: '사업단장코드' },
    { key: '사업단장명', label: '사업단장명' },
    { key: '지사장코드', label: '지사장코드' },
    { key: '지사장명', label: '지사장명' },
    { key: '지점장코드', label: '지점장코드' },
    { key: '지점장명', label: '지점장명' },
    { key: '팀장코드', label: '팀장코드' },
    { key: '팀장명', label: '팀장명' },
    { key: '사업단장수수료', label: '사업단장수수료' },
    { key: '지사장수수료', label: '지사장수수료' },
    { key: '지점장수수료', label: '지점장수수료' },
    { key: '팀장수수료', label: '팀장수수료' },
    { key: '계약자명', label: '계약자명' },
    { key: '상품종류', label: '상품종류' },
    { key: '구분', label: '구분' },
    { key: '상태', label: '상태' },
    { key: '비고', label: '비고' },
    { key: '본부', label: '본부' },
    { key: '지점', label: '지점' },
    { key: '팀', label: '팀' },
  ];

  const handleDetailExcelDownload = async () => {
    setExcelDownloading('상세');
    try {
      const month = calcMonth?.replace(/-/g, '') || '';
      const [resNew, resLegacy] = await Promise.all([
        commissionApi.getCommissionDetailPivot({ performanceMonth: month || undefined }),
        commissionApi.getCommissionDetailPivot({ performanceMonth: month || undefined, mode: '기존' }),
      ]);
      const newItems = (resNew.data as any)?.content ?? [];
      const legacyItems = (resLegacy.data as any)?.content ?? [];
      if (!newItems.length && !legacyItems.length) { alert('데이터가 없습니다.'); return; }
      exportToExcelMultiSheet([
        { name: '신규', data: newItems, columns: detailPivotColumns },
        { name: '기존', data: legacyItems, columns: detailPivotColumns },
      ], `수수료상세_사원_${month}`);
    } catch (err: any) {
      alert('엑셀 다운로드 실패: ' + (err?.response?.data?.message || err?.message || '알 수 없는 오류'));
    } finally {
      setExcelDownloading(null);
    }
  };

  const handleQueryCompare = async () => {
    if (!calcMonth) { alert('마감일자를 선택해주세요.'); return; }
    setCompareResult(null);
    try {
      const res = await commissionApi.queryCompareResult({ performanceMonth: calcMonth.replace(/-/g, '') });
      setCompareResult(res.data);
    } catch (err: any) {
      setCompareResult({ result: false, message: '비교 조회 실패: ' + (err?.response?.data?.message || err?.message || '알 수 없는 오류') });
    }
  };

  const handleCalcExecute = async (mode: '' | '기존') => {
    if (!calcMonth) { alert('마감일자를 선택해주세요.'); return; }
    const modeLabel = mode === '기존' ? '기존(차감 OV)' : '신규(정률 OV)';
    const confirmed = window.confirm(
      `수수료집계를 실행합니다.\n\n마감일자: ${calcMonth}\n본부코드: ${calcHqCode}\n방식: ${modeLabel}\n\nSP 실행에 시간이 소요됩니다. 계속하시겠습니까?`
    );
    if (!confirmed) return;

    setCalcLoading(true);
    setCalcResult(null);
    try {
      const res = await commissionApi.executeCommissionCalc({
        closingDate: calcMonth.replace(/-/g, ''),
        headquartersCode: calcHqCode,
        mode: mode || undefined,
      });
      setCalcResult(res.data);
    } catch (err: any) {
      setCalcResult({ result: false, message: '실행 실패: ' + (err?.message || '알 수 없는 오류') });
    } finally {
      setCalcLoading(false);
    }
  };


  // ── 테스트 예외처리 조회 핸들러 (메인 테이블에 직접 표시) ──
  const handleExTestClick = async () => {
    const month = performanceMonth?.replace(/-/g, '') || '';
    console.log('[테스트조회] 요청 month:', month);
    try {
      const res = await commissionApi.getExceptionUploadTest({
        applyMonth: month || undefined,
        employeeCode: collectionEmployee || undefined,
        exceptionType: exceptionType || undefined,
        paymentDeductionItem: paymentDeductionItem || undefined,
      });
      const raw = res.data as any;
      console.log('[테스트조회] 응답:', raw?.totalElements, '건');
      const items = raw?.content ?? raw ?? [];
      const list = Array.isArray(items) ? items : [];
      // TEST 응답 필드명 → 메인 columns 필드명으로 매핑
      const mapped = list.map((r: any) => ({
        ...r,
        employeeCode: r.collectionEmployee,
        amount: r.paymentAmount,
      }));
      setData(mapped);
      setTotalCount(raw?.totalElements ?? mapped.length);
      setIsTestView(true);
    } catch (err: any) {
      console.error('[테스트조회] 에러:', err);
      alert('테스트 조회 실패: ' + (err?.response?.data?.message || err?.message || '알 수 없는 오류'));
    }
  };

  // ── 조회 탭 핸들러 ──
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
      setIsTestView(false);
    });
  };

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
      setIsTestView(false);
    });
  };

  // ── 업로드 탭 핸들러 ──
  const handleUploadClick = () => {
    if (!uploadMonth) { alert('업적년월을 선택해주세요.'); return; }
    if (!uploadExceptionType) { alert('예외구분을 선택해주세요.'); return; }
    fileInputRef.current?.click();
  };

  const handleFileChange = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;

    const confirmed = window.confirm(
      `[누적 업로드]\n` +
      `업적년월: ${uploadMonth}\n` +
      `예외구분: ${uploadExceptionType}\n` +
      `파일: ${file.name}\n\n기존 데이터에 누적 추가됩니다. 업로드하시겠습니까?`
    );
    if (!confirmed) {
      e.target.value = '';
      return;
    }

    setUploading(true);
    setUploadResult(null);

    const formData = new FormData();
    formData.append('file', file);
    formData.append('applyMonth', uploadMonth.replace(/-/g, ''));
    formData.append('uploadType', '추가');
    formData.append('exceptionType', uploadExceptionType);

    try {
      const res = await commissionApi.uploadExceptionExcel(formData);
      const raw = res.data as any;
      setUploadResult(raw);

      if (raw?.result) {
        // 업로드 성공 시 테스트 데이터 조회
        fetchTestData(uploadMonth.replace(/-/g, ''), uploadExceptionType);
      }
    } catch (err: any) {
      setUploadResult({ result: false, message: err?.message || '업로드 실패' });
    } finally {
      setUploading(false);
      e.target.value = '';
    }
  };

  const fetchTestData = (month: string, excType: string) => {
    commissionApi.getExceptionUploadTest({
      applyMonth: month || undefined,
      exceptionType: excType || undefined,
    }).then((res) => {
      const raw = res.data as any;
      const items = raw?.content ?? raw ?? [];
      const list = Array.isArray(items) ? items : [];
      setTestData(list);
      setTestTotalCount(raw?.totalElements ?? list.length);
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

  const tabStyle = (tab: string) => ({
    padding: '8px 20px',
    cursor: 'pointer',
    borderBottom: activeTab === tab ? '2px solid var(--accent)' : '2px solid transparent',
    color: activeTab === tab ? 'var(--accent)' : '#666',
    fontWeight: activeTab === tab ? 600 : 400,
    fontSize: 14,
    background: 'none',
    border: 'none',
    borderBottomWidth: 2,
    borderBottomStyle: 'solid' as const,
    borderBottomColor: activeTab === tab ? 'var(--accent)' : 'transparent',
  });

  return (
    <div className="page-content">
      {/* 조회탭 빠른 업로드용 숨김 파일 입력 */}
      <input ref={quickUploadRef} type="file" accept=".xlsx,.xls" multiple style={{ display: 'none' }} onChange={handleQuickUpload} />

      {/* ── 조회 ── */}
      {(
        <>
          <div style={{ position: 'relative' }}>
            <div style={{ position: 'absolute', top: 8, right: 8, zIndex: 10, display: 'flex', gap: 6 }}>
              <button type="button" className="btn" onClick={handleCalcClick} style={{
                padding: '10px 14px', whiteSpace: 'nowrap', fontSize: 13,
                display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 2,
                border: '1px solid var(--border-color, #d1d5db)', borderRadius: 4,
                cursor: 'pointer',
              }}>
                <span style={{ fontSize: 20 }}>&#x1F4CA;</span>
                수수료집계(테스트)
              </button>
            </div>
            <FilterArea onSearch={handleSearch} showExcel showCsv
              onCsvDownload={() => exportToCsv(data, columns, '예외처리_수입_지급')}
              onExcelDownload={() => exportToExcel(data, columns, '예외처리_수입_지급')}
              extraButtons={
                <button type="button" className="btn" onClick={handleExTestClick}
                  style={{ backgroundColor: '#16a34a', color: '#fff', border: 'none', padding: '4px 14px', borderRadius: 3, fontSize: 13, cursor: 'pointer' }}>
                  테스트 조회
                </button>
              }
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

          <BasicTable columns={columns} data={data} title={isTestView ? "TEST_Pay_수수료_예외처리2" : "예외처리[수입_지급]"} totalCount={totalCount} footerData={footerData} />

          <div style={{ marginTop: 8, display: 'flex', alignItems: 'center', gap: 8 }}>
            <button type="button" className="btn btn-sm" onClick={() => {
              if (!performanceMonth) { alert('업적년월을 선택해주세요.'); return; }
              quickUploadRef.current?.click();
            }} disabled={uploading}
              style={{ fontSize: 12, backgroundColor: '#7c3aed', color: '#fff', border: 'none', padding: '4px 12px', borderRadius: 3, cursor: 'pointer' }}>
              {uploading ? '업로드 중...' : '테스트 엑셀업로드(누적)'}
            </button>
            <button type="button" className="btn btn-sm" onClick={handleBulkDelete}
              style={{ fontSize: 12, backgroundColor: '#dc2626', color: '#fff', border: 'none', padding: '4px 12px', borderRadius: 3, cursor: 'pointer' }}>
              일괄 삭제
            </button>
            <span style={{ fontSize: 11, color: '#888' }}>누적 업로드 / 일괄 삭제 — TEST_Pay_수수료_예외처리2</span>
          </div>
        </>
      )}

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

      {/* ── 수수료집계 실행 다이얼로그 ── */}
      {calcDialogOpen && (
        <div className="modal-overlay" onClick={() => !calcLoading && setCalcDialogOpen(false)}>
          <div className="modal-dialog" style={{ maxWidth: 1400, width: '95vw', maxHeight: '85vh', padding: 0, display: 'flex', flexDirection: 'column' }}
            onClick={(e) => e.stopPropagation()}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '14px 20px', borderBottom: '1px solid #e5e7eb', flexShrink: 0 }}>
              <h3 style={{ margin: 0, fontWeight: 700, fontSize: 15 }}>
                수수료집계 실행 <span style={{ fontWeight: 400, fontSize: 12, color: '#888' }}>(TEST_P_지급수수료계산_통합)</span>
              </h3>
              <button type="button" onClick={() => !calcLoading && setCalcDialogOpen(false)} disabled={calcLoading}
                style={{ background: 'none', border: 'none', fontSize: 20, cursor: 'pointer', color: '#888', lineHeight: 1 }}>×</button>
            </div>
            <div style={{ padding: '20px', overflowY: 'auto', flex: 1 }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 16, flexWrap: 'wrap', padding: '12px 14px', background: '#fbf6ee', border: '1px solid #eadfce', borderRadius: 8, marginBottom: 16 }}>
                <MonthFilter label="마감일자" value={calcMonth} onChange={setCalcMonth} />
                <span className="filter-label">본부코드</span>
                <input type="text" value={calcHqCode} onChange={(e) => setCalcHqCode(e.target.value)}
                  style={{ padding: '5px 8px', border: '1px solid #d1d5db', borderRadius: 6, fontSize: 13, width: 150 }} />
                <span style={{ fontSize: 11, color: '#888' }}>기본: 0000000010 (메가라이프)</span>
              </div>

              {calcLoading && (
                <div style={{ padding: '20px 0', textAlign: 'center', color: 'var(--accent)', fontSize: 13 }}>
                  SP 실행 중... (최대 수 분 소요)
                </div>
              )}

              {calcResult && (
                <div style={{
                  marginTop: 8, padding: '12px 14px', borderRadius: 4,
                  background: calcResult.result ? '#f0fdf4' : '#fef2f2',
                  color: calcResult.result ? '#166534' : '#991b1b',
                  fontSize: 13, lineHeight: 1.6,
                }}>
                  <div>{calcResult.message}</div>
                  {calcResult.detailCount != null && <div>상세 건수: {calcResult.detailCount.toLocaleString()}건</div>}
                  {calcResult.summaryCount != null && <div>집계 건수: {calcResult.summaryCount.toLocaleString()}건</div>}
                  {calcResult.elapsedMs != null && <div>소요시간: {(calcResult.elapsedMs / 1000).toFixed(1)}초</div>}
                </div>
              )}

              {compareResult && (
                <div style={{
                  marginTop: 8, padding: '12px 14px', borderRadius: 4,
                  background: compareResult.result ? '#f0fdf4' : '#fef2f2',
                  color: compareResult.result ? '#166534' : '#991b1b',
                  fontSize: 13, lineHeight: 1.6,
                }}>
                  <div style={{ fontWeight: 600, marginBottom: 6 }}>{compareResult.message}</div>
                  {compareResult.result && (
                    <>
                      <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: 12, marginBottom: 8 }}>
                        <thead>
                          <tr style={{ borderBottom: '2px solid #ccc' }}>
                            <th style={{ textAlign: 'left', padding: '4px 6px' }}></th>
                            <th style={{ textAlign: 'right', padding: '4px 6px' }}>현재(상세)</th>
                            <th style={{ textAlign: 'right', padding: '4px 6px' }}>비교(복사)</th>
                            <th style={{ textAlign: 'right', padding: '4px 6px' }}>차이</th>
                          </tr>
                        </thead>
                        <tbody>
                          <tr style={{ borderBottom: '1px solid #eee' }}>
                            <td style={{ padding: '3px 6px' }}>상세 건수</td>
                            <td style={{ padding: '3px 6px', textAlign: 'right' }}>{compareResult.newCount?.toLocaleString()}</td>
                            <td style={{ padding: '3px 6px', textAlign: 'right' }}>{compareResult.legacyCount?.toLocaleString()}</td>
                            <td style={{ padding: '3px 6px', textAlign: 'right', color: compareResult.newCount !== compareResult.legacyCount ? '#dc2626' : '#166534' }}>
                              {(compareResult.newCount - compareResult.legacyCount)?.toLocaleString()}
                            </td>
                          </tr>
                          <tr style={{ borderBottom: '1px solid #eee' }}>
                            <td style={{ padding: '3px 6px' }}>FC 금액합계</td>
                            <td style={{ padding: '3px 6px', textAlign: 'right' }}>{Number(compareResult.newFcTotal)?.toLocaleString()}</td>
                            <td style={{ padding: '3px 6px', textAlign: 'right' }}>{Number(compareResult.legacyFcTotal)?.toLocaleString()}</td>
                            <td style={{ padding: '3px 6px', textAlign: 'right', color: Number(compareResult.newFcTotal) !== Number(compareResult.legacyFcTotal) ? '#dc2626' : '#166534' }}>
                              {(Number(compareResult.newFcTotal) - Number(compareResult.legacyFcTotal))?.toLocaleString()}
                            </td>
                          </tr>
                          <tr style={{ borderBottom: '1px solid #eee' }}>
                            <td style={{ padding: '3px 6px' }}>FC 사원수</td>
                            <td style={{ padding: '3px 6px', textAlign: 'right' }}>{compareResult.newFcEmpCnt}</td>
                            <td style={{ padding: '3px 6px', textAlign: 'right' }}>{compareResult.legacyFcEmpCnt}</td>
                            <td style={{ padding: '3px 6px', textAlign: 'right' }}>{compareResult.newFcEmpCnt - compareResult.legacyFcEmpCnt}</td>
                          </tr>
                          <tr style={{ borderBottom: '1px solid #eee' }}>
                            <td style={{ padding: '3px 6px' }}>OV 건수</td>
                            <td style={{ padding: '3px 6px', textAlign: 'right' }}>{compareResult.newOvCount?.toLocaleString()}</td>
                            <td style={{ padding: '3px 6px', textAlign: 'right' }}>{compareResult.legacyOvCount?.toLocaleString()}</td>
                            <td style={{ padding: '3px 6px', textAlign: 'right' }}>{(compareResult.newOvCount - compareResult.legacyOvCount)?.toLocaleString()}</td>
                          </tr>
                          <tr>
                            <td style={{ padding: '3px 6px' }}>OV 금액합계</td>
                            <td style={{ padding: '3px 6px', textAlign: 'right' }}>{Number(compareResult.newOvTotal)?.toLocaleString()}</td>
                            <td style={{ padding: '3px 6px', textAlign: 'right' }}>{Number(compareResult.legacyOvTotal)?.toLocaleString()}</td>
                            <td style={{ padding: '3px 6px', textAlign: 'right' }}>{(Number(compareResult.newOvTotal) - Number(compareResult.legacyOvTotal))?.toLocaleString()}</td>
                          </tr>
                        </tbody>
                      </table>
                      {compareResult.fcDiffCount > 0 && (
                        <details>
                          <summary style={{ cursor: 'pointer', fontSize: 12, color: '#dc2626' }}>
                            FC 금액 차이 사원: {compareResult.fcDiffCount}명
                          </summary>
                          <div style={{ maxHeight: 200, overflow: 'auto', marginTop: 4 }}>
                            <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: 11 }}>
                              <thead>
                                <tr style={{ borderBottom: '1px solid #ddd' }}>
                                  <th style={{ textAlign: 'left', padding: '2px 4px' }}>사원코드</th>
                                  <th style={{ textAlign: 'left', padding: '2px 4px' }}>사원명</th>
                                  <th style={{ textAlign: 'left', padding: '2px 4px' }}>조직</th>
                                  <th style={{ textAlign: 'right', padding: '2px 4px' }}>신규FC</th>
                                  <th style={{ textAlign: 'right', padding: '2px 4px' }}>기존FC</th>
                                  <th style={{ textAlign: 'right', padding: '2px 4px' }}>차이</th>
                                </tr>
                              </thead>
                              <tbody>
                                {(compareResult.fcDiffs || []).map((d: any, i: number) => {
                                  const code = d['사원코드'] || d.사원코드;
                                  const isExpanded = expandedEmp === code;
                                  return (<>
                                    <tr key={i} style={{ borderBottom: '1px solid #f0f0f0', cursor: 'pointer', backgroundColor: isExpanded ? '#eff6ff' : undefined }} onClick={() => handleEmpClick(code)}>
                                      <td style={{ padding: '2px 4px' }}>{isExpanded ? '▼' : '▶'} {code}</td>
                                      <td style={{ padding: '2px 4px' }}>{d['사원명'] || ''}</td>
                                      <td style={{ padding: '2px 4px', fontSize: 10 }}>{d['조직'] || ''}</td>
                                      <td style={{ padding: '2px 4px', textAlign: 'right' }}>{Number(d['신규FC'] || d.신규FC)?.toLocaleString()}</td>
                                      <td style={{ padding: '2px 4px', textAlign: 'right' }}>{Number(d['기존FC'] || d.기존FC)?.toLocaleString()}</td>
                                      <td style={{ padding: '2px 4px', textAlign: 'right', color: '#dc2626' }}>{Number(d['차이'] || d.차이)?.toLocaleString()}</td>
                                    </tr>
                                    {isExpanded && <tr key={`${i}-detail`}><td colSpan={6}>{empDetailTable}</td></tr>}
                                  </>);
                                })}
                              </tbody>
                            </table>
                          </div>
                        </details>
                      )}
                      {compareResult.fcDiffCount === 0 && (
                        <div style={{ fontSize: 12, color: '#166534', fontWeight: 600 }}>FC 금액 차이 없음 (100% 일치)</div>
                      )}

                      {/* ── OV 사원별 비교 ── */}
                      {compareResult.ovDiffCount > 0 ? (
                        <details style={{ marginTop: 6 }}>
                          <summary style={{ cursor: 'pointer', fontSize: 12, color: '#dc2626' }}>
                            OV 차이 사원: {compareResult.ovDiffCount}명
                          </summary>
                          <div style={{ maxHeight: 250, overflow: 'auto', marginTop: 4 }}>
                            <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: 11 }}>
                              <thead>
                                <tr style={{ borderBottom: '1px solid #ddd' }}>
                                  <th style={{ textAlign: 'left', padding: '2px 4px' }}>사원코드</th>
                                  <th style={{ textAlign: 'left', padding: '2px 4px' }}>사원명</th>
                                  <th style={{ textAlign: 'left', padding: '2px 4px' }}>조직</th>
                                  <th style={{ textAlign: 'right', padding: '2px 4px' }}>신규건수</th>
                                  <th style={{ textAlign: 'right', padding: '2px 4px' }}>기존건수</th>
                                  <th style={{ textAlign: 'right', padding: '2px 4px' }}>건수차이</th>
                                  <th style={{ textAlign: 'right', padding: '2px 4px' }}>신규OV</th>
                                  <th style={{ textAlign: 'right', padding: '2px 4px' }}>기존OV</th>
                                  <th style={{ textAlign: 'right', padding: '2px 4px' }}>금액차이</th>
                                </tr>
                              </thead>
                              <tbody>
                                {(compareResult.ovDiffs || []).map((d: any, i: number) => {
                                  const code = d['사원코드'];
                                  const isExpanded = expandedEmp === code;
                                  return (<>
                                    <tr key={i} style={{ borderBottom: '1px solid #f0f0f0', cursor: 'pointer', backgroundColor: isExpanded ? '#eff6ff' : undefined }} onClick={() => handleEmpClick(code)}>
                                      <td style={{ padding: '2px 4px' }}>{isExpanded ? '▼' : '▶'} {code}</td>
                                      <td style={{ padding: '2px 4px' }}>{d['사원명'] || ''}</td>
                                      <td style={{ padding: '2px 4px', fontSize: 10 }}>{d['조직'] || ''}</td>
                                      <td style={{ padding: '2px 4px', textAlign: 'right' }}>{Number(d['신규건수'])?.toLocaleString()}</td>
                                      <td style={{ padding: '2px 4px', textAlign: 'right' }}>{Number(d['기존건수'])?.toLocaleString()}</td>
                                      <td style={{ padding: '2px 4px', textAlign: 'right', color: Number(d['건수차이']) !== 0 ? '#dc2626' : undefined }}>{Number(d['건수차이'])?.toLocaleString()}</td>
                                      <td style={{ padding: '2px 4px', textAlign: 'right' }}>{Number(d['신규OV'])?.toLocaleString()}</td>
                                      <td style={{ padding: '2px 4px', textAlign: 'right' }}>{Number(d['기존OV'])?.toLocaleString()}</td>
                                      <td style={{ padding: '2px 4px', textAlign: 'right', color: '#dc2626' }}>{Number(d['금액차이'])?.toLocaleString()}</td>
                                    </tr>
                                    {isExpanded && <tr key={`${i}-detail`}><td colSpan={9}>{empDetailTable}</td></tr>}
                                  </>);
                                })}
                              </tbody>
                            </table>
                          </div>
                        </details>
                      ) : compareResult.ovDiffCount === 0 ? (
                        <div style={{ fontSize: 12, color: '#166534', fontWeight: 600, marginTop: 4 }}>OV 차이 없음 (100% 일치)</div>
                      ) : null}

                      {/* ── 수수료집계_사원 비교 ── */}
                      {(compareResult.summaryDiffCount != null) && (
                        <div style={{ marginTop: 10, paddingTop: 8, borderTop: '1px solid #ddd' }}>
                          <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 4 }}>
                            수수료집계_사원 — 신규 {compareResult.newSummaryCount}건 vs 기존 {compareResult.legacySummaryCount}건
                          </div>
                          {compareResult.summaryDiffCount > 0 ? (
                            <details open>
                              <summary style={{ cursor: 'pointer', fontSize: 12, color: '#dc2626' }}>
                                집계 차이 사원: {compareResult.summaryDiffCount}명
                              </summary>
                              <div style={{ maxHeight: 300, overflow: 'auto', marginTop: 4 }}>
                                <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: 11 }}>
                                  <thead>
                                    <tr style={{ borderBottom: '1px solid #ddd' }}>
                                      <th style={{ textAlign: 'left', padding: '2px 4px' }}>사원코드</th>
                                      <th style={{ textAlign: 'left', padding: '2px 4px' }}>사원명</th>
                                      <th style={{ textAlign: 'left', padding: '2px 4px' }}>조직</th>
                                      <th style={{ textAlign: 'center', padding: '2px 4px' }}>구분</th>
                                      <th style={{ textAlign: 'right', padding: '2px 4px' }}>신규실지급액</th>
                                      <th style={{ textAlign: 'right', padding: '2px 4px' }}>기존실지급액</th>
                                      <th style={{ textAlign: 'right', padding: '2px 4px' }}>차이</th>
                                      <th style={{ textAlign: 'right', padding: '2px 4px' }}>지급수수료차이</th>
                                      <th style={{ textAlign: 'right', padding: '2px 4px' }}>환수수수료차이</th>
                                    </tr>
                                  </thead>
                                  <tbody>
                                    {(compareResult.summaryDiffs || []).map((d: any, i: number) => {
                                      const code = d['사원코드'];
                                      const isExpanded = expandedEmp === code;
                                      return (<>
                                        <tr key={i} style={{ borderBottom: '1px solid #f0f0f0', cursor: 'pointer', backgroundColor: isExpanded ? '#eff6ff' : undefined }} onClick={() => handleEmpClick(code)}>
                                          <td style={{ padding: '2px 4px' }}>{isExpanded ? '▼' : '▶'} {code}</td>
                                          <td style={{ padding: '2px 4px' }}>{d['사원명'] || ''}</td>
                                          <td style={{ padding: '2px 4px', fontSize: 10 }}>{d['조직'] || ''}</td>
                                          <td style={{ padding: '2px 4px', textAlign: 'center', color: d['존재구분'] !== '양쪽' ? '#7c3aed' : undefined }}>{d['존재구분']}</td>
                                          <td style={{ padding: '2px 4px', textAlign: 'right' }}>{Number(d['신규실지급액'])?.toLocaleString()}</td>
                                          <td style={{ padding: '2px 4px', textAlign: 'right' }}>{Number(d['기존실지급액'])?.toLocaleString()}</td>
                                          <td style={{ padding: '2px 4px', textAlign: 'right', color: '#dc2626' }}>{Number(d['실지급액차이'])?.toLocaleString()}</td>
                                          <td style={{ padding: '2px 4px', textAlign: 'right', color: Number(d['지급수수료차이']) !== 0 ? '#dc2626' : undefined }}>{Number(d['지급수수료차이'])?.toLocaleString()}</td>
                                          <td style={{ padding: '2px 4px', textAlign: 'right', color: Number(d['환수수수료차이']) !== 0 ? '#dc2626' : undefined }}>{Number(d['환수수수료차이'])?.toLocaleString()}</td>
                                        </tr>
                                        {isExpanded && <tr key={`${i}-detail`}><td colSpan={9}>{empDetailTable}</td></tr>}
                                      </>);
                                    })}
                                  </tbody>
                                </table>
                              </div>
                            </details>
                          ) : (
                            <div style={{ fontSize: 12, color: '#166534', fontWeight: 600 }}>집계 차이 없음 (100% 일치)</div>
                          )}
                        </div>
                      )}
                    </>
                  )}
                </div>
              )}
            </div>
            <div style={{ padding: '12px 20px', borderTop: '1px solid #e5e7eb', display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexShrink: 0 }}>
              <div style={{ display: 'flex', gap: 8 }}>
                <button type="button" onClick={handleSummaryExcelDownload}
                  disabled={calcLoading || excelDownloading !== null}
                  style={{ padding: '8px 14px', fontSize: 12, fontWeight: 600, color: '#059669', backgroundColor: '#fff', border: '1px solid #059669', borderRadius: 8, cursor: 'pointer' }}>
                  {excelDownloading === '집계' ? '다운로드중...' : '집계 Excel'}
                </button>
                <button type="button" onClick={handleDetailExcelDownload}
                  disabled={calcLoading || excelDownloading !== null}
                  style={{ padding: '8px 14px', fontSize: 12, fontWeight: 600, color: 'var(--accent)', backgroundColor: '#fff', border: '1px solid var(--accent)', borderRadius: 8, cursor: 'pointer' }}>
                  {excelDownloading === '상세' ? '다운로드중...' : '상세 Excel'}
                </button>
              </div>
              <div style={{ display: 'flex', gap: 8 }}>
                <button type="button" onClick={() => setCalcDialogOpen(false)} disabled={calcLoading}
                  style={{ padding: '8px 16px', fontSize: 13, fontWeight: 600, color: '#344054', backgroundColor: '#fff', border: '1px solid #d0d5dd', borderRadius: 8, cursor: 'pointer' }}>닫기</button>
                <button type="button" onClick={handleQueryCompare} disabled={calcLoading}
                  style={{ padding: '8px 16px', fontSize: 13, fontWeight: 600, color: '#7c3aed', backgroundColor: '#fff', border: '1px solid #7c3aed', borderRadius: 8, cursor: 'pointer' }}>
                  비교 조회
                </button>
                <button type="button" onClick={() => handleCalcExecute('기존')} disabled={calcLoading}
                  style={{ padding: '8px 16px', fontSize: 13, fontWeight: 600, color: '#b45309', backgroundColor: '#fff', border: '1px solid #f59e0b', borderRadius: 8, cursor: 'pointer' }}>
                  {calcLoading ? '실행 중...' : '수수료집계(기존)'}
                </button>
                <button type="button" onClick={() => handleCalcExecute('')} disabled={calcLoading}
                  style={{ padding: '8px 18px', fontSize: 13, fontWeight: 700, color: '#fff', backgroundColor: 'var(--accent)', border: '1px solid var(--accent)', borderRadius: 8, boxShadow: '0 1px 2px rgba(234,88,12,0.25)', cursor: 'pointer' }}>
                  {calcLoading ? '실행 중...' : '수수료집계(신규)'}
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
