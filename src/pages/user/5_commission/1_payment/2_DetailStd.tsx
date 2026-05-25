
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import {
  OrgFilter,
  InsurerFilter,
  MonthFilter,
  RadioFilter,
  SelectFilter,
  SearchInput,
  getStoreCode,
} from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';
import { INSURANCE_NAME_MAP } from '../../../../constants/options';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

/* ── 상단 그리드: 조회 (txt/스크린샷 기준 60개 컬럼) ── */
const columns = [
  { key: 'performanceMonth', label: '업적일자', width: 70 },
  { key: 'partnerCompany', label: '보험사명', width: 75 },
  { key: 'policyNumber', label: '증권번호', width: 115 },
  { key: 'shareRate', label: '공유율', width: 50 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 65 },
  { key: 'positionName', label: '직급', width: 50 },
  { key: 'employmentStatus', label: '재직구분', width: 60 },
  { key: 'headquartersCode', label: '사업단', width: 85 },
  { key: 'headquartersName', label: '사업단명', width: 85 },
  { key: 'branchCode', label: '본부', width: 85 },
  { key: 'branchName', label: '본부명', width: 85 },
  { key: 'subBranchCode', label: '지점', width: 85 },
  { key: 'subBranchName', label: '지점명', width: 85 },
  { key: 'centerCode', label: '센터(팀)', width: 85 },
  { key: 'centerName', label: '센터(팀)명', width: 85 },
  { key: 'teamCode', label: '팀', width: 85 },
  { key: 'teamName', label: '팀명', width: 85 },
  { key: 'contractDate', label: '계약일자', width: 75 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'productInsuranceType', label: '상품종류', width: 65 },
  { key: 'installment', label: '회차', width: 45 },
  // { key: 'commissionAggregationType', label: '분급구분', width: 60 }, // [5] MegaNet 미표시
  { key: 'commissionName', label: '수수료명', width: 110 },
  { key: 'commissionType', label: '수수료구분', width: 70 },
  { key: 'paymentType', label: '지급구분', width: 60 },
  { key: 'paidPremium', label: '납입보험료', width: 85 },
  { key: 'convertedPremium', label: '환산보험료', width: 85 },
  { key: 'paymentRate', label: '지급율', width: 55 },
  { key: 'basePaymentRate', label: 'FC규정지급율', width: 85 },
  { key: 'paymentAmount', label: 'FC지급액', width: 85 },
  { key: 'teamLeaderCode', label: '팀장코드', width: 80 },
  { key: 'teamLeaderName', label: '팀장명', width: 65 },
  { key: 'teamLeaderOvAmount', label: '팀장OV지급액', width: 85 },
  { key: 'teamLeaderOvRate', label: '팀장OV지급율', width: 80 },
  { key: 'teamLeaderBaseRate', label: '팀장규정지급율', width: 85 },
  { key: 'centerLeaderCode', label: '센터장코드', width: 80 },
  { key: 'centerLeaderName', label: '센터장명', width: 65 },
  { key: 'centerLeaderOvAmount', label: '센터장OV지급액', width: 90 },
  { key: 'centerLeaderBaseRate', label: '센터장규정지급율', width: 90 },
  { key: 'branchLeaderCode', label: '지점장코드', width: 80 },
  { key: 'branchLeaderName', label: '지점장명', width: 65 },
  { key: 'branchLeaderOvAmount', label: '지점장OV지급액', width: 90 },
  { key: 'branchLeaderOvRate', label: '지점장OV지급율', width: 85 },
  { key: 'branchLeaderBaseRate', label: '지점장규정지급율', width: 90 },
  { key: 'divisionLeaderCode', label: '지사장코드', width: 80 },
  { key: 'divisionLeaderName', label: '지사장명', width: 65 },
  { key: 'divisionLeaderOvRate', label: '지사장OV지급율', width: 85 },
  { key: 'headquartersLeaderCode', label: '본부장코드', width: 80 },
  { key: 'headquartersLeaderName', label: '본부장명', width: 65 },
  { key: 'headquartersLeaderOvAmount', label: '본부장OV지급액', width: 90 },
  { key: 'headquartersLeaderOvRate', label: '본부장OV지급율', width: 85 },
  { key: 'headquartersLeaderBaseRate', label: '본부장규정지급율', width: 90 },
  { key: 'recruiterCode', label: '유치자코드', width: 80 },
  { key: 'recruiterName', label: '유치자명', width: 65 },
  { key: 'recruiterOvAmount', label: '유치자지급액', width: 85 },
  { key: 'recruiterOvRate', label: '유치자지급율', width: 80 },
  { key: 'remarks', label: '등록자', width: 70 },
];

/* ── 하단 그리드: 증번별 지급내역 (txt 기준 31개 컬럼) ── */
const detailColumns = [
  { key: 'performanceMonth', label: '업적일자', width: 70 },
  { key: 'partnerCompany', label: '보험사명', width: 75 },
  { key: 'policyNumber', label: '증권번호', width: 115 },
  { key: 'shareRate', label: '공유율', width: 50 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 65 },
  { key: 'positionName', label: '직급', width: 50 },
  { key: 'employmentStatus', label: '재직구분', width: 60 },
  { key: 'headquartersCode', label: '사업단', width: 85 },
  { key: 'headquartersName', label: '사업단명', width: 85 },
  { key: 'branchCode', label: '본부', width: 85 },
  { key: 'branchName', label: '본부명', width: 85 },
  { key: 'subBranchCode', label: '지점', width: 85 },
  { key: 'subBranchName', label: '지점명', width: 85 },
  { key: 'centerCode', label: '센터(팀)', width: 85 },
  { key: 'centerName', label: '센터(팀)명', width: 85 },
  { key: 'teamCode', label: '팀', width: 85 },
  { key: 'teamName', label: '팀명', width: 85 },
  { key: 'contractDate', label: '계약일자', width: 75 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'productInsuranceType', label: '상품종류', width: 65 },
  { key: 'installment', label: '회차', width: 45 },
  // { key: 'commissionAggregationType', label: '분급구분', width: 60 }, // [5] MegaNet 미표시
  { key: 'commissionName', label: '수수료명', width: 110 },
  { key: 'commissionType', label: '수수료구분', width: 70 },
  { key: 'paymentType', label: '지급구분', width: 60 },
  { key: 'paidPremium', label: '납입보험료', width: 85 },
  { key: 'convertedPremium', label: '환산보험료', width: 85 },
  { key: 'paymentRate', label: '지급율', width: 55 },
  { key: 'basePaymentRate', label: '규정지급율', width: 75 },
  { key: 'paymentAmount', label: '지급액', width: 85 },
];

export default function DetailStd() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [detailData, setDetailData] = useState<any[]>([]);
  const [detailTotalCount, setDetailTotalCount] = useState(0);

  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [startMonth, setStartMonth] = useState(() => {
    const d = new Date();
    d.setMonth(d.getMonth() - 1);
    return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
  });
  const [endMonth, setEndMonth] = useState(() => {
    const d = new Date();
    d.setMonth(d.getMonth() - 1);
    return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
  });
  const [contractType, setContractType] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [policyNumber, setPolicyNumber] = useState('');
  const [insuranceType, setInsuranceType] = useState('');
  const [insuranceCompanyCode, setInsuranceCompanyCode] = useState('');
  const [commissionFilter, setCommissionFilter] = useState('');

  const handleMonthQuick = (type: string) => {
    const d = new Date();
    const fmt = (dt: Date) => `${dt.getFullYear()}-${String(dt.getMonth() + 1).padStart(2, '0')}`;
    if (type === '당월') { setStartMonth(fmt(d)); setEndMonth(fmt(d)); }
    else if (type === '전월') { d.setMonth(d.getMonth() - 1); setStartMonth(fmt(d)); setEndMonth(fmt(d)); }
    else if (type === '전전월') { d.setMonth(d.getMonth() - 2); setStartMonth(fmt(d)); setEndMonth(fmt(d)); }
    else if (type === '전체') { setStartMonth('2014-01'); setEndMonth(fmt(new Date())); }
  };

  const fetchData = () => {
    // SP 방식: 본부코드/지사코드/지점코드/센터코드/팀코드 각각 별도 파라미터
    const params: Record<string, any> = {
      storeCode: orgValues[0] || undefined,           // 사업단 (본부코드)
      headquartersCode: orgValues[1] || undefined,    // 본부 (지사코드)
      branchCode: orgValues[2] || undefined,          // 지점 (지점코드)
      subBranchCode: orgValues[3] || undefined,       // 센터 (센터코드)
      centerCode: orgValues[4] || undefined,          // 팀 (팀코드)
      performanceMonth: startMonth?.replace(/-/g, '') || undefined,
      performanceMonthTo: endMonth?.replace(/-/g, '') || undefined,
      contractType: contractType || undefined,
      employeeCode: employeeCode || undefined,
      policyNumber: policyNumber || undefined,
      insuranceTypeCode: insuranceType || undefined,
      insuranceCompanyCode: insuranceCompanyCode || undefined,
      page: 0,
      size: 10000,
    };
    commissionApi.getPaymentDetail(params as any).then((res) => {
      const result = res.data as any;
      const items = (result?.content ?? result ?? []) as any[];
      // [4] 보험사코드 → 보험사명 매핑
      setData(Array.isArray(items) ? items.map((r: any) => ({
        ...r,
        partnerCompany: INSURANCE_NAME_MAP[r.partnerCompany] || r.partnerCompany,
        _rawPartnerCompany: r.partnerCompany, // 원본 코드 보존 (상세 조회용)
      })) : []);
      setTotalCount(result?.totalElements ?? (Array.isArray(items) ? items.length : 0));
      setDetailData([]);
      setDetailTotalCount(0);
    });
  };

  const handleRowClick = (row: any) => {
    if (!row.policyNumber) return;
    // SP fn_afterSearch2: 증번별 전체 이력 (업적년월 필터 없음, GROUP BY 없음)
    commissionApi.getPaymentDetail({
      policyNumber: row.policyNumber,
      insuranceCompanyCode: row._rawPartnerCompany || row.partnerCompany || undefined,
      page: 0,
      size: 10000,
    } as any).then((res) => {
      const result = res.data as any;
      const items = (result?.content ?? result ?? []) as any[];
      // [4] 보험사코드 → 보험사명 매핑
      setDetailData(Array.isArray(items) ? items.map((r: any) => ({
        ...r,
        partnerCompany: INSURANCE_NAME_MAP[r.partnerCompany] || r.partnerCompany,
      })) : []);
      setDetailTotalCount(result?.totalElements ?? (Array.isArray(items) ? items.length : 0));
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel showCsv
        onCsvDownload={() => exportToCsv(data, columns, '지급상세내역_표준')}
        onExcelDownload={() => exportToExcel(data, columns, '지급상세내역_표준')}
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="기간" value={startMonth} onChange={(v) => { setStartMonth(v); if (!endMonth) setEndMonth(v); }} />
          <span style={{ margin: '0 4px' }}>~</span>
          <MonthFilter label="" value={endMonth} onChange={(v) => { setEndMonth(v); if (!startMonth) setStartMonth(v); }} />
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('당월')}>당월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전월')}>전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전전월')}>전전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전체')}>전체</button>
          <span className="filter-label">사원</span>
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원코드" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
        <FilterRow>
          <RadioFilter
            label="계약"
            value={contractType}
            onChange={setContractType}
            options={[
              { label: '전체', value: '' },
              { label: '신계약', value: '신계약' },
              { label: '비례', value: '비례' },
            ]}
          />
          <span className="filter-label">증권번호</span>
          <SearchInput value={policyNumber} onChange={setPolicyNumber} placeholder="" />
          <InsurerFilter typeValue={insuranceType} companyValue={insuranceCompanyCode} onTypeChange={setInsuranceType} onCompanyChange={setInsuranceCompanyCode} />
        </FilterRow>
      </FilterArea>

      <div className="page-top-bar">
        <div className="section-title">
          <span>조회</span>
          <span className="record-count">[총 {totalCount} 건]</span>
        </div>
      </div>
      <BasicTable
        columns={columns}
        data={data}
        totalCount={totalCount}
        pageSize={50}
        onRowClick={handleRowClick}
      />

      <div className="page-top-bar" style={{ marginTop: 16 }}>
        <div className="section-title">
          <span>증번별 지급내역</span>
          <span className="record-count">[총 {detailTotalCount} 건]</span>
        </div>
        <div className="page-actions">
          <button type="button" className="btn btn-outline-success btn-sm" style={{ marginRight: 8 }}
            onClick={() => exportToExcel(detailData, detailColumns, '증번별_지급내역')}
            disabled={detailData.length === 0}
          >증번별 엑셀</button>
          <RadioFilter
            label="수수료구분"
            value={commissionFilter}
            onChange={setCommissionFilter}
            options={[
              { label: '전체', value: '' },
              { label: 'FC', value: 'FC' },
              { label: '관리자', value: '관리자' },
            ]}
          />
        </div>
      </div>
      <BasicTable
        columns={detailColumns}
        data={detailData}
        totalCount={detailTotalCount}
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
