import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import {
  OrgFilter,
  getStoreCode,
  MonthFilter,
  RadioFilter,
  SelectFilter,
  TextFilter,
  SearchInput,
} from '../../../../components/shared/FilterField';
import { contractApi } from '../../../../api/3_contract';
import {
  ALL_INSURANCE_OPTIONS,
  CONTRACT_STATUS_OPTIONS,
} from '../../../../constants/options';

/* ── 그리드 컬럼 (txt 기준) ── */
const columns = [
  { key: 'no', label: 'NO', width: 50 },
  { key: 'lastPaymentMonth', label: '최종납입월분', width: 90 },
  { key: 'lastPaymentInstallment', label: '최종납입횟수', width: 80 },
  { key: 'insuranceCompanyName', label: '보험사', width: 100 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'insuredName', label: '피보험자', width: 80 },
  { key: 'productName', label: '상품명', width: 200 },
  { key: 'premium', label: '보험료', width: 100 },
  { key: 'depositPremium', label: '입금보험료', width: 100 },
  { key: 'lastDepositDate', label: '최종입금일', width: 90 },
  { key: 'contractDate', label: '계약일자', width: 90 },
  { key: 'contractStatus', label: '계약상태', width: 80 },
  { key: 'collectionStatus', label: '수금상태', width: 80 },
  { key: 'collectionMethod', label: '수금방법', width: 80 },
  { key: 'transferDate', label: '이체일자', width: 80 },
  {
    key: 'collectionPerson',
    label: '수금인',
    children: [
      { key: 'collectionBelonging', label: '소속', width: 80 },
      { key: 'collectionTeam', label: '팀', width: 60 },
      { key: 'collectionFpCode', label: 'FP코드', width: 80 },
      { key: 'collectionEmployeeNumber', label: '사번', width: 70 },
      { key: 'collectionEmployeeName', label: '성명', width: 80 },
    ],
  },
  {
    key: 'recruitPerson',
    label: '모집인',
    children: [
      { key: 'recruitBelonging', label: '소속', width: 80 },
      { key: 'recruitEmployeeNumber', label: '사번', width: 70 },
      { key: 'recruitEmployeeName', label: '성명', width: 80 },
    ],
  },
  { key: 'lastWorkDate', label: '최종작업일', width: 90 },
];

const SUM_FIELDS = ['premium', 'depositPremium'];

export default function CollectionContract() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [lastPaymentMonth, setLastPaymentMonth] = useState('2022-01');
  const [insuranceType, setInsuranceType] = useState('all');
  const [insuranceCompany, setInsuranceCompany] = useState('ISR101');
  const [policyNumber, setPolicyNumber] = useState('');
  const [contractStatus, setContractStatus] = useState('');
  const [contractor, setContractor] = useState('');
  const [insured, setInsured] = useState('');
  const [collectionPerson, setCollectionPerson] = useState('');
  const [recruitPerson, setRecruitPerson] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    contractApi.getCollections({
      storeCode: getStoreCode(orgValues),
      lastPaymentMonth: lastPaymentMonth?.replace(/-/g, '') || undefined,
      insuranceTypeCode: insuranceType === 'all' ? undefined : insuranceType,
      insuranceCompanyCode: insuranceCompany || undefined,
      policyNumber: policyNumber || undefined,
      contractStatus: contractStatus || undefined,
      contractorName: contractor || undefined,
      insuredName: insured || undefined,
      collectionEmployeeCode: collectionPerson || undefined,
      recruitEmployeeCode: recruitPerson || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result.result ?? result;
      setData(Array.isArray(items) ? items.map((item: any, idx: number) => ({ ...item, no: idx + 1 })) : []);
      setTotalCount(result.totalElements ?? (Array.isArray(items) ? items.length : 0));
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  const computedFooter = useMemo(() => {
    const footer: Record<string, any> = { no: '합계' };
    const allKeys: string[] = [];
    columns.forEach((col) => {
      if ('children' in col && col.children) {
        col.children.forEach((c) => allKeys.push(c.key));
      } else {
        allKeys.push(col.key);
      }
    });
    allKeys.forEach((key) => {
      if (SUM_FIELDS.includes(key)) {
        footer[key] = data
          .reduce((sum, row) => sum + (Number(row[key]) || 0), 0)
          .toLocaleString();
      } else {
        footer[key] = '';
      }
    });
    return footer;
  }, [data]);

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter
            label="최종납입월분"
            value={lastPaymentMonth}
            onChange={setLastPaymentMonth}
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
            label=""
            value={insuranceCompany}
            onChange={setInsuranceCompany}
            options={ALL_INSURANCE_OPTIONS}
          />
          <span style={{ fontSize: 12, color: 'var(--color-danger)', marginLeft: 8 }}>
            * 수금 조회시 보험사를 필수로 선택하세요
          </span>
        </FilterRow>
        <FilterRow>
          <TextFilter
            label="증권번호"
            value={policyNumber}
            onChange={setPolicyNumber}
          />
          <SelectFilter
            label="계약상태"
            value={contractStatus}
            onChange={setContractStatus}
            options={CONTRACT_STATUS_OPTIONS}
          />
          <TextFilter
            label="계약자"
            value={contractor}
            onChange={setContractor}
          />
        </FilterRow>
        <FilterRow>
          <TextFilter
            label="피보험자"
            value={insured}
            onChange={setInsured}
          />
        </FilterRow>
        <FilterRow>
          <span className="filter-label">수금인</span>
          <SearchInput
            value={collectionPerson}
            onChange={setCollectionPerson}
            placeholder="수금인"
          />
          <span className="filter-label">모집인</span>
          <SearchInput
            value={recruitPerson}
            onChange={setRecruitPerson}
            placeholder="모집인"
          />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={data}
        footerData={computedFooter}
        totalCount={totalCount}
        title="수금계약조회"
      />
    </div>
  );
}
