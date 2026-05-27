
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import {
  OrgFilter,
  InsurerFilter,
  DateRangeFilter,
  SearchInput,
} from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { downloadFromServer } from '../../../../utils/exportUtils';
import { INSURANCE_NAME_MAP } from '../../../../constants/options';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

/* ── 그리드 컬럼 (스크린샷 기준 21개) ── */
const columns = [
  { key: 'performanceMonth', label: '업적월자', width: 70 },
  { key: 'paymentMonth', label: '지급월자', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 65 },
  { key: 'headquartersCode', label: '본부코드', width: 70 },
  { key: 'headquartersName', label: '본부명', width: 85 },
  { key: 'branchCode', label: '지사코드', width: 70 },
  { key: 'branchName', label: '지사명', width: 85 },
  { key: 'subBranchCode', label: '지점코드', width: 70 },
  { key: 'subBranchName', label: '지점명', width: 85 },
  { key: 'centerCode', label: '센터(팀)코드', width: 85 },
  { key: 'centerName', label: '센터(팀)명', width: 85 },
  { key: 'teamCode', label: '팀코드', width: 70 },
  { key: 'teamName', label: '팀명', width: 85 },
  { key: 'partnerCompany', label: '보험사명', width: 75 },
  { key: 'commissionName', label: '수수료명', width: 110 },
  { key: 'policyNumber', label: '증권번호', width: 115 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'installment', label: '회차', width: 45 },
  { key: 'collectionEmployeeCode', label: '수금사원코드', width: 85 },
  { key: 'collectionEmployeeName', label: '수금사원명', width: 75 },
];

function getInitialDate(): { start: string; end: string } {
  const now = new Date();
  const y = now.getFullYear();
  const m = String(now.getMonth() + 1).padStart(2, '0');
  const d = String(now.getDate()).padStart(2, '0');
  return {
    start: `${y}-${m}-01`,
    end: `${y}-${m}-${d}`,
  };
}

export default function Detail() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  /* ── 필터 상태 ── */
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);

  const [startDate, setStartDate] = useState(() => getInitialDate().start);
  const [endDate, setEndDate] = useState(() => getInitialDate().end);

  const [insuranceType, setInsuranceType] = useState('');
  const [insuranceCompanyCode, setInsuranceCompanyCode] = useState('');

  const [policyNumber, setPolicyNumber] = useState('');

  const [employeeCode, setEmployeeCode] = useState('');
  const [, setEmployeeName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  /* ── 공통 파라미터 빌더 ── */
  const buildParams = () => ({
    storeCode: orgValues[0] || undefined,
    headquartersCode: orgValues[1] || undefined,
    branchCode: orgValues[2] || undefined,
    subBranchCode: orgValues[3] || undefined,
    centerCode: orgValues[4] || undefined,
    performanceMonth: startDate?.replace(/-/g, '').substring(0, 6) || undefined,
    performanceMonthTo: endDate?.replace(/-/g, '').substring(0, 6) || undefined,
    insuranceTypeCode: insuranceType || undefined,
    insuranceCompanyCode: insuranceCompanyCode || undefined,
    policyNumber: policyNumber || undefined,
    employeeCode: employeeCode || undefined,
  });

  /* ── API 호출 ── */
  const fetchData = () => {
    const params: Record<string, any> = {
      ...buildParams(),
      page: 0,
      size: 999999,
    };
    commissionApi.getPaymentDetailRaw(params as any).then((res) => {
      const result = res.data as any;
      const items = (result?.content ?? result ?? []) as any[];
      setData(
        Array.isArray(items)
          ? items.map((r: any) => ({
              ...r,
              partnerCompany: INSURANCE_NAME_MAP[r.partnerCompany] || r.partnerCompany,
            }))
          : [],
      );
      setTotalCount(result?.totalElements ?? (Array.isArray(items) ? items.length : 0));
    });
  };

  /* ── 서버사이드 CSV 다운로드 (로딩바 자동 표시) ── */
  const handleDownload = () =>
    downloadFromServer(
      '/v1/commission/payment/detail-raw/download',
      buildParams(),
      '지급상세내역.csv',
    );

  return (
    <div className="page-content">
      <FilterArea
        onSearch={fetchData}
        showExcel
        showCsv
        onCsvDownload={handleDownload}
        onExcelDownload={handleDownload}
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="기간"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당일', '당월', '전월', '전전월', '전체']}
          />
          <InsurerFilter
            typeValue={insuranceType}
            companyValue={insuranceCompanyCode}
            onTypeChange={setInsuranceType}
            onCompanyChange={setInsuranceCompanyCode}
          />
          <span className="filter-label">증권번호</span>
          <SearchInput
            value={policyNumber}
            onChange={setPolicyNumber}
            placeholder=""
          />
          <span className="filter-label">사원</span>
          <SearchInput
            value={employeeCode}
            onChange={setEmployeeCode}
            placeholder="사원"
            onSearch={() => setEmployeeDialogOpen(true)}
          />
        </FilterRow>
      </FilterArea>

      <div className="page-top-bar">
        <span className="record-count">[총 {totalCount} 건]</span>
      </div>

      <BasicTable
        columns={columns}
        data={data}
        totalCount={totalCount}
        pageSize={50}
      />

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
