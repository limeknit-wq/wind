import { useState, useEffect } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import OrgTree from '../../../../components/shared/OrgTree';
import {
  OrgFilter,
  getStoreCode,
  DateRangeFilter,
  RadioFilter,
  SelectFilter,
  TextFilter,
  SearchInput,
} from '../../../../components/shared/FilterField';
import { contractApi } from '../../../../api/3_contract';
import { ALL_INSURANCE_OPTIONS, CONTRACT_STATUS_OPTIONS, COLLECTION_STATUS_OPTIONS } from '../../../../constants/options';
import { useOrgTreeWithRoot, orgStore, type OrgTreeNode } from '../../../../store/orgStore';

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
  { key: 'branchName', label: '지점', width: 100 },
  { key: 'centerName', label: '센터(팀)', width: 80 },
  { key: 'remarks', label: '비고', width: 100 },
  { key: 'dbContractYn', label: 'DB계약여부', width: 90 },
  { key: 'collectionMethod', label: '수금방법', width: 80 },
  { key: 'transferDate', label: '이체일', width: 80 },
  { key: 'elapsedInstallment', label: '경과회차', width: 80 },
  { key: 'associationBranchNumber', label: '협회번호', width: 90 },
  { key: 'associationBranchName', label: '협회지점명', width: 120 },
];

const SUM_FIELDS = [
  'monthlyConvertedPremium', 'paidPremium', 'convertedPremium',
  'convertedPremium2', 'convertedPremium3', 'adjustedConvertedAmount',
];
const footerData: Record<string, any> = { no: '합계' };

export default function ContractStatusBUOrg() {
  const orgTreeWithRoot = useOrgTreeWithRoot();
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [insuranceType, setInsuranceType] = useState('all');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [contractType, setContractType] = useState('장기');
  const [contractStatus, setContractStatus] = useState('');
  const [collectionStatus, setCollectionStatus] = useState('');
  const [additionalCondition, setAdditionalCondition] = useState('');
  const [additionalKeyword, setAdditionalKeyword] = useState('');
  const [collectionEmployee, setCollectionEmployee] = useState('');
  const [recruitEmployee, setRecruitEmployee] = useState('');
  const [includeClosedDismissed, setIncludeClosedDismissed] = useState(false);
  const [selectedOrgCode, setSelectedOrgCode] = useState<string | undefined>(undefined);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  useEffect(() => {
    orgStore.fetch();
  }, []);

  const fetchData = () => {
    contractApi.getContractsGa({
      partnerCompany: insuranceCompany || undefined,
      insuranceTypeCode: insuranceType !== 'all' ? insuranceType : undefined,
      contractDateFrom: startDate || undefined,
      contractDateTo: endDate || undefined,
      contractType: contractType !== 'all' ? contractType : undefined,
      contractStatus: contractStatus || undefined,
      collectionEmployeeCode: collectionEmployee || undefined,
      recruitEmployeeCode: recruitEmployee || undefined,
      storeCode: getStoreCode(orgValues),
    }).then((res) => {
      setData((res.data?.content ?? []).map((item: any, idx: number) => ({ ...item, no: idx + 1 })));
      setTotalCount(res.data?.totalElements ?? 0);
    });
  };

  const handleSearch = () => {
    fetchData();
  };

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
          />
          <span className="filter-label">모집사원</span>
          <SearchInput
            value={recruitEmployee}
            onChange={setRecruitEmployee}
            placeholder="모집사원"
          />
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
            data={data}
            footerData={footerData}
            totalCount={totalCount}
            title="계약현황 사업단(조직)"
            scrollable
          />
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
    </div>
  );
}
