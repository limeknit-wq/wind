
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import {
  OrgFilter,
  MonthFilter,
  SearchInput,
} from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 65 },
  { key: 'contractDate', label: '계약일자', width: 75 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 75 },
  { key: 'policyNumber', label: '증권번호', width: 115 },
  { key: 'productInsuranceType', label: '상품종류', width: 65 },
  { key: 'productCategory', label: '보종', width: 55 },
  { key: 'paymentMethod', label: '납입방법', width: 60 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'vehicleNumber', label: '차량번호', width: 80 },
  { key: 'contractor', label: '계약자', width: 70 },
  { key: 'insured', label: '피보험자', width: 70 },
  { key: 'paidPremium', label: '보험료', width: 85 },
  { key: 'convertedPremium', label: '환산보험료', width: 85 },
  { key: 'installment', label: '납입회차', width: 55 },
  { key: 'paymentType', label: '납입구분', width: 60 },
  { key: 'receiptDate', label: '영수일자', width: 75 },
  { key: 'paidCommission', label: '지급수수료', width: 85 },
  { key: 'incentiveAmount', label: '시책금액', width: 80 },
  { key: 'teamLeaderCommission', label: '팀장수수료', width: 80 },
  { key: 'branchLeaderCommission', label: '지점장수수료', width: 85 },
  { key: 'headquartersLeaderCommission', label: '본부장수수료', width: 85 },
  { key: 'headquartersName', label: '본부명', width: 85 },
  { key: 'subBranchName', label: '지점명', width: 85 },
  { key: 'centerName', label: '센터(팀)명', width: 85 },
];

export default function ByAgent() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  // 사업단 1단계는 메가라이프(0000000010)로 고정 (다른 화면들과 UX 통일)
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const handleMonthQuick = (type: string) => {
    const d = new Date();
    const fmt = (dt: Date) => `${dt.getFullYear()}-${String(dt.getMonth() + 1).padStart(2, '0')}`;
    if (type === '당월') setPerformanceMonth(fmt(d));
    else if (type === '전월') { d.setMonth(d.getMonth() - 1); setPerformanceMonth(fmt(d)); }
    else if (type === '전전월') { d.setMonth(d.getMonth() - 2); setPerformanceMonth(fmt(d)); }
  };

  const fetchData = () => {
    // OrgFilter 5단계: [사업단, 본부, 지점, 센터, 팀]
    // businessUnitCode(사업단)는 SP @사업단코드 — 지급_사업단계약업로드.본부코드 AND 사원마스터V.사업단 매칭
    commissionApi.getPaymentByAgent({
      paymentMonth: performanceMonth?.replace(/-/g, '') || undefined,
      businessUnitCode: orgValues[0] || undefined,
      headquartersCode: orgValues[1] || undefined,
      subBranchCode: orgValues[2] || undefined,
      centerCode: orgValues[3] || undefined,
      teamCode: orgValues[4] || undefined,
      employeeCode: employeeCode || undefined,
      page: 0,
      size: 10000,
    }).then((res) => {
      const result = res.data as any;
      const items = result?.content ?? result ?? [];
      setData(Array.isArray(items) ? items : []);
      setTotalCount(result?.totalElements ?? (Array.isArray(items) ? items.length : 0));
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel showCsv
        onCsvDownload={() => exportToCsv(data, columns, '지급수수료_설계사별')}
        onExcelDownload={() => exportToExcel(data, columns, '지급수수료_설계사별')}
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="기간" value={performanceMonth} onChange={setPerformanceMonth} />
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('당월')}>당월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전월')}>전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전전월')}>전전월</button>
          <span className="filter-label">사원</span>
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원코드" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={data}
        totalCount={totalCount}
        title="지급수수료설계사별현황"
        pageSize={20}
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
