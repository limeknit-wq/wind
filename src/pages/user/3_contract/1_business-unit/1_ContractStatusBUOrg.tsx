import { useState, useEffect } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import OrgTree from '../../../../components/shared/OrgTree';
import {
  OrgFilter,
  getStoreCode,
  getMonthRange,
  DateRangeFilter,
  RadioFilter,
  SelectFilter,
  TextFilter,
  SearchInput,
} from '../../../../components/shared/FilterField';
import { contractApi } from '../../../../api/3_contract';
import { ALL_INSURANCE_OPTIONS, CONTRACT_STATUS_OPTIONS, COLLECTION_STATUS_OPTIONS, INSURANCE_NAME_MAP } from '../../../../constants/options';
import { useOrgTreeWithRoot, orgStore, type OrgTreeNode } from '../../../../store/orgStore';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'no', label: 'NO', width: 50 },
  { key: 'collectionEmployeeCode', label: '수금사원코드', width: 100 },
  { key: 'collectionEmployeeName', label: '수금사원명', width: 90 },
  { key: 'recruitEmployeeCode', label: '모집사원코드', width: 100 },
  { key: 'recruitEmployeeName', label: '모집사원명', width: 90 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 100 },
  { key: 'contractType', label: '생손보구분', width: 80 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractor', label: '계약자', width: 80 },
  { key: 'insured', label: '피보험자', width: 80 },
  { key: 'monthlyConvertedPremium', label: '월납화보험료', width: 100 },
  { key: 'paidPremium', label: '보험료', width: 100 },
  { key: 'convertedPremium', label: '환산보험료', width: 100 },
  { key: 'convertedPremium2', label: '2차년환산', width: 90 },
  { key: 'convertedPremium3', label: '3차년환산', width: 90 },
  { key: 'adjustedConvertedAmount', label: '조정환산액', width: 100 },
  { key: 'contractStatus', label: '계약상태', width: 80 },
  { key: 'contractDetailStatus', label: '계약상세', width: 80 },
  { key: 'receiptStatus', label: '수납상태', width: 80 },
  { key: 'contractDate', label: '계약일자', width: 90 },
  { key: 'paymentMethod', label: '납입방법', width: 80 },
  { key: 'paymentInstallment', label: '납입회차', width: 80 },
  { key: 'lastPayDate', label: '최종납입', width: 90 },
  { key: 'lastPaymentMonth', label: '최종월도', width: 80 },
  { key: 'insurerProductCode', label: '보험사상품코드', width: 120 },
  { key: 'productName', label: '상품명', width: 200 },
  { key: 'productMiddleCategory', label: '중분류', width: 100 },
  { key: 'productCategory', label: '상품종류', width: 80 },
  { key: 'maturityDate', label: '보험만기', width: 90 },
  { key: 'maturityType', label: '보험만기구분', width: 90 },
  { key: 'paymentPeriod', label: '납입기간', width: 80 },
  { key: 'paymentPeriodType', label: '납입구분', width: 70 },
  { key: 'expiryDate', label: '만기일자', width: 90 },
  { key: 'statusChangeDate', label: '상태변경일', width: 90 },
  { key: 'businessUnitName', label: '사업단', width: 100 },
  { key: 'headquartersName', label: '본부', width: 100 },
  { key: 'subBranchName', label: '지점', width: 100 },
  { key: 'centerName', label: '센터(팀)', width: 80 },
  { key: 'remarks', label: '비고', width: 100 },
  { key: 'dbContractYn', label: 'DB계약여부', width: 90 },
  { key: 'collectionMethod', label: '수금방법', width: 80 },
  { key: 'transferDate', label: '이체일', width: 80 },
  { key: 'elapsedInstallment', label: '경과회차', width: 80 },
  { key: 'associationBranchNumber', label: '협회번호', width: 90 },
  { key: 'associationBranchName', label: '협회지점명', width: 120 },
];


const PAGE_SIZE = 20;

export default function ContractStatusBUOrg() {
  const orgTreeWithRoot = useOrgTreeWithRoot();
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [insuranceType, setInsuranceType] = useState('all');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [startDate, setStartDate] = useState(() => getMonthRange(0).start);
  const [endDate, setEndDate] = useState(() => getMonthRange(0).end);
  const [contractType, setContractType] = useState('all');
  const [contractStatus, setContractStatus] = useState('');
  const [collectionStatus, setCollectionStatus] = useState('');
  const [additionalCondition, setAdditionalCondition] = useState('');
  const [additionalKeyword, setAdditionalKeyword] = useState('');
  const [collectionEmployee, setCollectionEmployee] = useState('');
  const [recruitEmployee, setRecruitEmployee] = useState('');
  const [includeClosedDismissed, setIncludeClosedDismissed] = useState(false);
  const [selectedOrgCode, setSelectedOrgCode] = useState<string | undefined>(undefined);
  const [allData, setAllData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [summaryFooter, setSummaryFooter] = useState<Record<string, any>>({ no: '합계', _serverSummary: true });
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    orgStore.fetch();
  }, []);

  // 전체 데이터 1회 조회 → 프론트 페이지네이션 + 전체 합계 계산
  const handleSearch = () => {
    setLoading(true);
    contractApi.getContractsGa({
      partnerCompany: insuranceCompany || undefined,
      insuranceTypeCode: insuranceType !== 'all' ? insuranceType : undefined,
      contractDateFrom: startDate || undefined,
      contractDateTo: endDate || undefined,
      contractType: contractType !== 'all' ? contractType : undefined,
      contractStatus: contractStatus || undefined,
      collectionStatus: collectionStatus || undefined,
      collectionEmployeeCode: collectionEmployee || undefined,
      recruitEmployeeCode: recruitEmployee || undefined,
      storeCode: getStoreCode(orgValues),
      includeClosedDismissed: includeClosedDismissed || undefined,
      size: 99999,
    }).then((res) => {
      const result = res.data as any;
      const items = (result?.content ?? []).map((item: any, idx: number) => ({
        ...item,
        no: idx + 1,
        insuranceCompanyName: INSURANCE_NAME_MAP[item.partnerCompany] || item.insuranceCompanyName || item.partnerCompany,
      }));
      setAllData(items);
      setTotalCount(result?.totalElements ?? items.length);
      setCurrentPage(0);

      // 전체 합계 계산
      const sum: Record<string, any> = { no: '합계', _serverSummary: true };
      const sumKeys = ['monthlyConvertedPremium', 'paidPremium', 'convertedPremium', 'convertedPremium2', 'convertedPremium3', 'adjustedConvertedAmount'];
      for (const key of sumKeys) sum[key] = 0;
      for (const item of items) {
        for (const key of sumKeys) {
          sum[key] += Number(item[key]) || 0;
        }
      }
      console.log('[계약현황BU조직] 전체건수:', items.length, '합계:', sum);
      setSummaryFooter(sum);
    }).finally(() => setLoading(false));
  };

  // 프론트 페이지네이션
  const totalPages = Math.ceil(allData.length / PAGE_SIZE);
  const pagedData = allData.slice(currentPage * PAGE_SIZE, (currentPage + 1) * PAGE_SIZE);

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <span className="filter-label">수금사원</span>
          <SearchInput
            value={collectionEmployee}
            onChange={setCollectionEmployee}
            placeholder="수금사원"
          onSearch={() => setEmployeeDialogOpen(true)} />
          <span className="filter-label">모집사원</span>
          <SearchInput
            value={recruitEmployee}
            onChange={setRecruitEmployee}
            placeholder="모집사원"
          onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="계약일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당일', '당월', '전월', '전전월', '전체']}
          />
          <RadioFilter
            label="보험사"
            name="insuranceType"
            value={insuranceType}
            onChange={setInsuranceType}
            options={[
              { label: '전체', value: 'all' },
              { label: '생보', value: 'life' },
              { label: '손보', value: 'nonlife' },
            ]}
          />
          <SelectFilter
            label="보험사"
            value={insuranceCompany}
            onChange={setInsuranceCompany}
            options={ALL_INSURANCE_OPTIONS}
          />
        </FilterRow>
        <FilterRow>
          <RadioFilter
            label="계약구분"
            name="contractType"
            value={contractType}
            onChange={setContractType}
            options={[
              { label: '전체', value: 'all' },
              { label: '장기', value: '장기' },
              { label: '일반', value: '일반' },
            ]}
          />
          <SelectFilter
            label="계약상태"
            value={contractStatus}
            onChange={setContractStatus}
            options={CONTRACT_STATUS_OPTIONS}
          />
          <SelectFilter
            label="수납상태"
            value={collectionStatus}
            onChange={setCollectionStatus}
            options={COLLECTION_STATUS_OPTIONS}
          />
        </FilterRow>
        <FilterRow>
          <SelectFilter
            label="추가조건"
            value={additionalCondition}
            onChange={setAdditionalCondition}
            options={[{ label: '전체', value: '' }]}
          />
          <TextFilter
            label=""
            value={additionalKeyword}
            onChange={setAdditionalKeyword}
            placeholder=""
          />
        </FilterRow>
      </FilterArea>

      <div className="info-text">
        ※ 가상계좌 · 방문수금 · 부활건 등은 원수사 수금반영이 늦기 때문에 메가넷 수금확인시 참고바랍니다.
      </div>
      <div className="info-text">
        ※ 계약상태가 정상이고 수납상태가 실효,실효예정인 경우 수납반영이 되지 않았거나 이관 또는 미성립계약일 수 있습니다.
      </div>
      <div className="info-text">
        ※ "환납화보험료"란, 보험료 납입방법 (월납, 2개월납, 6개월납, 연납, 일시납) 보험료를 월단위로 환산한 보험료를 의미합니다.
      </div>

      {/* Split layout: Org tree + Table */}
      <div style={{ display: 'flex', gap: 16, marginTop: 16 }}>
        {/* Left: Organization Tree */}
        <div
          style={{
            width: 220,
            minWidth: 220,
            border: '1px solid var(--border-primary)',
            borderRadius: 4,
            overflow: 'auto',
            maxHeight: 500,
          }}
        >
          <div
            style={{
              padding: '8px 12px',
              backgroundColor: 'var(--bg-secondary)',
              borderBottom: '1px solid var(--border-primary)',
              fontWeight: 600,
              fontSize: 13,
            }}
          >
            조직
          </div>
          <OrgTree
            nodes={orgTreeWithRoot}
            selectedCode={selectedOrgCode}
            onSelect={(node: OrgTreeNode) => setSelectedOrgCode(node.storeCode)}
          />
        </div>

        {/* Right: Table area */}
        <div style={{ flex: 1, minWidth: 0 }}>
          <DataTable
            columns={columns}
            data={pagedData}
            footerData={summaryFooter}
            totalCount={totalCount}
            title={`계약현황 사업단(조직)${loading ? ' (조회중...)' : ''}`}
          />
          {/* 프론트 페이지네이션 (데이터는 이미 전체 로드됨 → 즉시 전환) */}
          {totalPages > 1 && (
            <div style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', gap: 4, marginTop: 8, fontSize: 13 }}>
              <button className="btn-sm" disabled={currentPage === 0} onClick={() => setCurrentPage(0)}>{'<<'}</button>
              <button className="btn-sm" disabled={currentPage === 0} onClick={() => setCurrentPage((p) => p - 1)}>{'<'}</button>
              {(() => {
                const start = Math.max(0, currentPage - 4);
                const end = Math.min(totalPages, start + 10);
                return Array.from({ length: end - start }, (_, i) => start + i).map((p) => (
                  <button
                    key={p}
                    className={`btn-sm${p === currentPage ? ' active' : ''}`}
                    onClick={() => setCurrentPage(p)}
                    style={p === currentPage ? { fontWeight: 700, textDecoration: 'underline' } : {}}
                  >
                    {p + 1}
                  </button>
                ));
              })()}
              <button className="btn-sm" disabled={currentPage >= totalPages - 1} onClick={() => setCurrentPage((p) => p + 1)}>{'>'}</button>
              <button className="btn-sm" disabled={currentPage >= totalPages - 1} onClick={() => setCurrentPage(totalPages - 1)}>{'>>'}</button>
              <span style={{ marginLeft: 8, color: 'var(--text-secondary)' }}>
                {currentPage + 1} / {totalPages} 페이지 ({totalCount}건)
              </span>
            </div>
          )}
        </div>
      </div>

      <div style={{ marginTop: 8 }}>
        <label className="filter-checkbox">
          <input
            type="checkbox"
            checked={includeClosedDismissed}
            onChange={(e) => setIncludeClosedDismissed(e.target.checked)}
          />
          폐쇄,해촉자 포함
        </label>
      </div>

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
