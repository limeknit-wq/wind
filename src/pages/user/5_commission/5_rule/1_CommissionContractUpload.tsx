import { useState, useCallback } from 'react';
import { commissionApi } from '../../../../api/5_commission';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import {
  MonthFilter,
  RadioFilter,
  SelectFilter,
  SearchInput,
} from '../../../../components/shared/FilterField';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

/* 업로드/조회 공통 컬럼 (조회탭은 적용월 추가) */
const baseColumns = [
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'commissionRank', label: '수수료직급', width: 80 },
  { key: 'contractDate', label: '계약일자', width: 80 },
  { key: 'insuranceCompany', label: '보험사', width: 80 },
  { key: 'policyNumber', label: '증권번호', width: 110 },
  { key: 'productType', label: '상품종류', width: 70 },
  { key: 'premium', label: '보험료', width: 85 },
  { key: 'convertedPremium', label: '환산보험료', width: 85 },
  { key: 'converted2nd', label: '환산2차', width: 75 },
  { key: 'converted3rd', label: '환산3차', width: 75 },
  { key: 'efficiencyResult', label: '효율성적', width: 75 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'paymentMethod', label: '납입방법', width: 70 },
  { key: 'paymentPeriod', label: '납입기간', width: 70 },
  { key: 'contractStatus', label: '계약상태', width: 70 },
  { key: 'statusChangeDate', label: '상태변경일자', width: 90 },
  { key: 'lastInstallment', label: '종납회차', width: 70 },
  { key: 'paymentCategory', label: '지급구분', width: 70 },
  { key: 'installmentCount', label: '분급회차', width: 70 },
  { key: 'incomeCommission', label: '수입수수료', width: 85 },
];

const uploadColumns = [
  { key: 'confirm', label: '확인', width: 50 },
  ...baseColumns,
];

const searchColumns = [
  { key: 'applyMonth', label: '적용월', width: 70 },
  ...baseColumns,
];

export default function CommissionContractUpload() {
  const [activeTab, setActiveTab] = useState<'upload' | 'search'>('upload');

  /* 업로드 탭 상태 */
  const [uploadData, setUploadData] = useState<any[]>([]);
  const [uploadMonth, setUploadMonth] = useState('');
  const [uploadSelection, setUploadSelection] = useState('신규');

  /* 조회 탭 상태 */
  const [searchData, setSearchData] = useState<any[]>([]);
  const [searchTotalCount, setSearchTotalCount] = useState(0);
  const [searchMonth, setSearchMonth] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [insurerType, setInsurerType] = useState('');
  const [insurerSubType, setInsurerSubType] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const handleMonthQuick = (type: string, setter: (v: string) => void) => {
    const d = new Date();
    const fmt = (dt: Date) => `${dt.getFullYear()}-${String(dt.getMonth() + 1).padStart(2, '0')}`;
    if (type === '당월') setter(fmt(d));
    else if (type === '전월') { d.setMonth(d.getMonth() - 1); setter(fmt(d)); }
    else if (type === '전전월') { d.setMonth(d.getMonth() - 2); setter(fmt(d)); }
  };

  const fetchSearch = useCallback(async () => {
    try {
      const month = searchMonth ? searchMonth.replace('-', '') : undefined;
      const res = await commissionApi.getContractUpload({
        applyMonth: month,
        employeeCode: employeeCode || undefined,
        policyNumber: policyNumber || undefined,
        insuranceType: insurerType || undefined,
      });
      const d = res.data;
      const items = Array.isArray(d) ? d : d.content ?? [];
      if (items.length > 0) {
        const mapped = items.map((r: any) => ({
          applyMonth: r.applyMonth,
          employeeCode: r.employeeCode,
          employeeName: r.employeeName,
          commissionRank: r.commissionPosition,
          contractDate: r.contractDate,
          insuranceCompany: r.insuranceCompanyName || r.insuranceCompanyCode,
          policyNumber: r.policyNumber,
          productType: r.productType,
          premium: r.premium,
          convertedPremium: r.convertedPremium,
          converted2nd: r.convertedPremium2,
          converted3rd: r.convertedPremium3,
          efficiencyResult: r.efficiency,
          productName: r.productName,
          paymentMethod: r.paymentMethod,
          paymentPeriod: r.paymentDuration,
          contractStatus: r.contractStatus,
          statusChangeDate: r.statusChangeDate,
          lastInstallment: r.lastInstallment,
          paymentCategory: r.paymentType,
          installmentCount: r.installment2,
          incomeCommission: r.refundCommission,
        }));
        setSearchData(mapped);
        setSearchTotalCount(d.totalElements ?? mapped.length);
      }
    } catch (e) { console.error('수수료계약업로드 조회 실패', e); }
  }, [searchMonth, employeeCode, policyNumber, insurerType]);

  return (
    <div className="page-content">
      {/* 탭 */}
      <div className="tab-bar" style={{ marginBottom: 8 }}>
        <button
          type="button"
          className={`tab-item${activeTab === 'upload' ? ' active' : ''}`}
          onClick={() => setActiveTab('upload')}
        >
          업로드
        </button>
        <button
          type="button"
          className={`tab-item${activeTab === 'search' ? ' active' : ''}`}
          onClick={() => setActiveTab('search')}
        >
          조회
        </button>
      </div>

      {/* 업로드 탭 */}
      {activeTab === 'upload' && (
        <>
          <FilterArea onSearch={() => {}}>
            <FilterRow>
              <MonthFilter label="·업적년월" value={uploadMonth} onChange={setUploadMonth} />
              <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('당월', setUploadMonth)}>당월</button>
              <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전월', setUploadMonth)}>전월</button>
              <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전전월', setUploadMonth)}>전전월</button>
              <RadioFilter
                label="·선택"
                name="uploadSelection"
                value={uploadSelection}
                onChange={setUploadSelection}
                options={[
                  { label: '신규', value: '신규' },
                  { label: '추가', value: '추가' },
                ]}
              />
            </FilterRow>
          </FilterArea>

          <div style={{ display: 'flex', gap: 8, margin: '8px 0' }}>
            <button type="button" className="btn btn-sm btn-primary">엑셀자료 업로드</button>
            <button type="button" className="btn btn-sm btn-outline">엑셀양식 다운로드</button>
          </div>
          <div style={{ fontSize: 12, color: '#cc0000', margin: '4px 0 8px' }}>
            ※ 해당 월의 등록자 기준으로 데이터가 삭제되므로 여러 사람이 동일 파일 업로드 시 중복 데이터가 발생할 수 있습니다.
          </div>

          <BasicTable
            columns={uploadColumns}
            data={uploadData}
            totalCount={uploadData.length}
            title="수수료 계약 데이터"
            pageSize={10000}
          />
        </>
      )}

      {/* 조회 탭 */}
      {activeTab === 'search' && (
        <>
          <FilterArea onSearch={fetchSearch}>
            <FilterRow>
              <MonthFilter label="·업적년월" value={searchMonth} onChange={setSearchMonth} />
              <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('당월', setSearchMonth)}>당월</button>
              <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전월', setSearchMonth)}>전월</button>
              <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전전월', setSearchMonth)}>전전월</button>
              <span className="filter-label">·사원</span>
              <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="" onSearch={() => setEmployeeDialogOpen(true)} />
              <span className="filter-label">·증권번호</span>
              <input
                type="text"
                className="form-control form-control-sm"
                style={{ width: 120 }}
                value={policyNumber}
                onChange={(e) => setPolicyNumber(e.target.value)}
              />
            </FilterRow>
            <FilterRow>
              <span className="filter-label">·사업단</span>
              <span style={{ fontSize: 12, color: '#333', marginRight: 12 }}>메가라이프</span>
              <RadioFilter
                label="·보험사"
                name="insurerType"
                value={insurerType}
                onChange={setInsurerType}
                options={[
                  { label: '전체', value: '' },
                  { label: '생보', value: '생보' },
                  { label: '손보', value: '손보' },
                ]}
              />
              <SelectFilter
                label=""
                value={insurerSubType}
                onChange={setInsurerSubType}
                options={[{ label: '전체', value: '' }]}
                width={120}
              />
            </FilterRow>
          </FilterArea>

          <BasicTable
            columns={searchColumns}
            data={searchData}
            totalCount={searchTotalCount}
            title="수수료계약업로드_수입 조회"
            pageSize={10000}
          />
        </>
      )}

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
