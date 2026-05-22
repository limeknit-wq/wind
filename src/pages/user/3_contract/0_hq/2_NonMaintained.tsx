import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import {
  OrgFilter,
  DateRangeFilter,
  RadioFilter,
  SelectFilter,
  TextFilter,
  SearchInput,
} from '../../../../components/shared/FilterField';
import { contractApi } from '../../../../api/3_contract';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';
import { getStoreCode } from '../../../../components/shared/FilterField';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'no', label: 'NO', width: 50 },
  {
    key: 'collectionEmployeeInfo',
    label: '수금인정보',
    children: [
      { key: 'businessUnitName', label: '사업단', width: 80 },
      { key: 'headquartersName', label: '본부', width: 80 },
      { key: 'subBranchName', label: '지점', width: 80 },
      { key: 'centerName', label: '센터(팀)', width: 80 },
      { key: 'teamName', label: '팀', width: 60 },
      { key: 'collectionEmployeeCode', label: '사원코드', width: 80 },
      { key: 'collectionEmployeeName', label: '사원명', width: 80 },
    ],
  },
  { key: 'contractStatusName', label: '계약상태', width: 80 },
  { key: 'collectionStatus', label: '수납상태', width: 80 },
  { key: 'insuranceCompanyName', label: '보험사', width: 100 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractDate', label: '계약일자', width: 100 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'paymentCycle', label: '납입주기', width: 70 },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'insuredName', label: '피보험자', width: 80 },
  { key: 'originalPremium', label: '보험료', width: 100 },
  { key: 'lastPaymentMonth', label: '최종납입월분', width: 100 },
  { key: 'lastPaymentInstallment', label: '최종납입회차', width: 80 },
  { key: 'paymentPeriod', label: '납입기간', width: 80 },
  { key: 'insurancePeriod', label: '보험기간', width: 80 },
];

const footerData: Record<string, any> = {
  no: '합계',
  businessUnitName: '',
  headquartersName: '',
  subBranchName: '',
  centerName: '',
  teamName: '',
  collectionEmployeeCode: '',
  collectionEmployeeName: '',
  contractStatusName: '',
  collectionStatus: '',
  insuranceCompanyName: '',
  policyNumber: '',
  contractDate: '',
  productName: '',
  paymentCycle: '',
  contractorName: '',
  insuredName: '',
  originalPremium: '0',
  lastPaymentMonth: '',
  lastPaymentInstallment: '',
  paymentPeriod: '',
  insurancePeriod: '',
};

export default function NonMaintained() {
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [insuranceType, setInsuranceType] = useState('all');
  const [insuranceCompany, setInsuranceCompany] = useState('ISR101');
  const [collectionStatusVal, setCollectionStatusVal] = useState('연체');
  const [startDate, setStartDate] = useState('2022-01');
  const [endDate, setEndDate] = useState('2022-01');
  const [collectionEmployeeCode, setCollectionEmployeeCode] = useState('');
  const [contractor, setContractor] = useState('');
  const [insured, setInsured] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    contractApi.getOverdueLapsed({
      storeCode: getStoreCode(orgValues),
      insuranceTypeCode: insuranceType === 'all' ? undefined : insuranceType,
      insuranceCompanyCode: insuranceCompany || undefined,
      collectionStatus: collectionStatusVal || undefined,
      contractMonthFrom: startDate?.replace(/-/g, '') || undefined,
      contractMonthTo: endDate?.replace(/-/g, '') || undefined,
      employeeCode: collectionEmployeeCode || undefined,
      contractorName: contractor || undefined,
      insuredName: insured || undefined,
      policyNumber: policyNumber || undefined,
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

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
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
          <SelectFilter
            label="수납상태"
            value={collectionStatusVal}
            onChange={setCollectionStatusVal}
            options={[
              { label: '연체', value: '연체' },
              { label: '실효예정', value: '실효예정' },
              { label: '실효', value: '실효' },
            ]}
          />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="계약년월"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당일', '당월', '전월', '전전월', '전체']}
          />
          <span style={{ fontSize: 12, color: 'var(--color-danger)', marginLeft: 4 }}>
            (기간은 가능하면 1개월씩)
          </span>
        </FilterRow>
        <FilterRow>
          <span className="filter-label">수금사원코드</span>
          <SearchInput
            value={collectionEmployeeCode}
            onChange={setCollectionEmployeeCode}
            placeholder="수금사원코드"
          onSearch={() => setEmployeeDialogOpen(true)} />
          <TextFilter
            label="계약자"
            value={contractor}
            onChange={setContractor}
          />
          <TextFilter
            label="피보험자"
            value={insured}
            onChange={setInsured}
          />
          <TextFilter
            label="증권번호"
            value={policyNumber}
            onChange={setPolicyNumber}
          />
        </FilterRow>
      </FilterArea>

      <div className="info-text">
        ※ 메가넷 본사DATA 기준(가상계좌 · 방문수금 · 부활건 등은 원수사 수금반영이 늦기 때문에 메가넷 수금확인시 참고바랍니다.)
      </div>
      <div className="info-text">
        ※ 계약상태가 정상이고 수납상태가 실효,실효예정인 경우 수납반영이 되지 않았거나 이관 또는 미성립계약일 수 있습니다.
      </div>

      <DataTable
        columns={columns}
        data={data}
        footerData={footerData}
        totalCount={totalCount}
        title="미유지(연체,실효)"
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
