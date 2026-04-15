import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import {
  OrgFilter,
  DateRangeFilter,
  SelectFilter,
  TextFilter,
  SearchInput,
} from '../../../components/shared/FilterField';
import { autoApi } from '../../../api/8_auto';
import type { AutoContractView } from '../../../types';
import {
  ALL_INSURANCE_OPTIONS,
  AUTO_CONTRACT_STATUS_OPTIONS,
  AUTO_VEHICLE_CATEGORY_OPTIONS,
  AUTO_INSURANCE_TYPE_OPTIONS,
} from '../../../constants/options';

// ── 계약현황 테이블 컬럼 (스크린샷 기반 - 넓은 테이블) ──
const columns = [
  { key: 'insuranceType', label: '구분', width: 60 },
  {
    key: '_dates',
    label: '일자',
    children: [
      { key: 'contractDate', label: '청약일자', width: 90 },
      { key: 'insuranceStartDate', label: '보험시작', width: 90 },
      { key: 'insuranceEndDate', label: '보험만기', width: 90 },
    ],
  },
  {
    key: '_prevInsurance',
    label: '이전보험',
    children: [
      { key: 'previousInsuranceCompany', label: '이전보험사', width: 80 },
      { key: 'policyNumber', label: '증권번호', width: 120 },
    ],
  },
  { key: 'insuranceCompanyCode', label: '보험사', width: 70 },
  { key: 'insurance', label: '보험종목', width: 80 },
  { key: 'paymentMethod', label: '납입방법', width: 60 },
  {
    key: '_insured',
    label: '피보험자',
    children: [
      { key: 'insuredName', label: '피보험자명', width: 80 },
      { key: 'insuredNumber', label: '피보험자번호', width: 100 },
    ],
  },
  {
    key: '_vehicle',
    label: '차량정보',
    children: [
      { key: 'vehicleNumber', label: '차량번호', width: 100 },
      { key: 'vehicleCategory', label: '차종', width: 50 },
      { key: 'vehicleName', label: '차량명', width: 100 },
      { key: 'modelYear', label: '연식', width: 50 },
      { key: 'cc', label: 'CC', width: 50 },
    ],
  },
  {
    key: '_premium',
    label: '보험료',
    children: [
      { key: 'firstPremium', label: '초회보험료', width: 90, align: 'right' as const },
      { key: 'finalPremium', label: '최종보험료', width: 90, align: 'right' as const },
    ],
  },
  {
    key: '_collection',
    label: '수금',
    children: [
      { key: 'collectionStoreCode', label: '대리점코드', width: 70 },
      { key: 'collectionStoreName', label: '대리점명', width: 80 },
      { key: 'collectionEmployeeCode', label: '수금코드', width: 70 },
      { key: 'collectionEmployeeName', label: '수금사원', width: 70 },
    ],
  },
  {
    key: '_design',
    label: '설계',
    children: [
      { key: 'designStoreCode', label: '대리점코드', width: 70 },
      { key: 'designStoreName', label: '대리점명', width: 80 },
      { key: 'designEmployeeCode', label: '설계코드', width: 70 },
      { key: 'designEmployeeName', label: '설계사', width: 70 },
    ],
  },
  { key: 'transferCategory', label: '이관구분', width: 60 },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'contractStatus', label: '상태', width: 60 },
  { key: 'etcMatter', label: '비고', width: 120 },
];

export default function AutoContractStatus() {
  const [data, setData] = useState<AutoContractView[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // ── 필터 상태 ──
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [contractDateFrom, setContractDateFrom] = useState('');
  const [contractDateTo, setContractDateTo] = useState('');
  const [insuranceCompanyCode, setInsuranceCompanyCode] = useState('');
  const [status, setStatus] = useState('');
  const [insuranceType, setInsuranceType] = useState('');
  const [vehicleNumber, setVehicleNumber] = useState('');
  const [vehicleCategory, setVehicleCategory] = useState('');
  const [contractor, setContractor] = useState('');
  const [insured, setInsured] = useState('');
  const [contractNumberFilter, setContractNumberFilter] = useState('');

  const fetchData = () => {
    autoApi
      .getContractViews({
        org: orgValues[3] || orgValues[2] || orgValues[1] || orgValues[0] || undefined,
        contractDateFrom: contractDateFrom || undefined,
        contractDateTo: contractDateTo || undefined,
        insuranceCompanyCode: insuranceCompanyCode || undefined,
        status: status || undefined,
        insuranceType: insuranceType || undefined,
        vehicleNumber: vehicleNumber || undefined,
        vehicleCategory: vehicleCategory || undefined,
        contractor: contractor || undefined,
        insured: insured || undefined,
        contractNumber: contractNumberFilter ? Number(contractNumberFilter) : undefined,
      })
      .then((res) => {
        const list = Array.isArray(res.data) ? res.data : (res.data as any)?.content ?? [];
        setData(list);
        setTotalCount(list.length);
      });
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => fetchData();

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <TextFilter
            label="접수번호"
            value={contractNumberFilter}
            onChange={setContractNumberFilter}
            width={100}
          />
          <DateRangeFilter
            label="기간"
            onStartDateChange={setContractDateFrom}
            onEndDateChange={setContractDateTo}
          />
        </FilterRow>
        <FilterRow>
          <SelectFilter
            label="보험사"
            value={insuranceCompanyCode}
            onChange={setInsuranceCompanyCode}
            options={ALL_INSURANCE_OPTIONS}
          />
          <SelectFilter
            label="보험구분"
            value={insuranceType}
            onChange={setInsuranceType}
            options={AUTO_INSURANCE_TYPE_OPTIONS}
          />
          <SelectFilter
            label="상태"
            value={status}
            onChange={setStatus}
            options={AUTO_CONTRACT_STATUS_OPTIONS}
          />
          <TextFilter
            label="차량번호"
            value={vehicleNumber}
            onChange={setVehicleNumber}
            width={120}
          />
          <SelectFilter
            label="차종구분"
            value={vehicleCategory}
            onChange={setVehicleCategory}
            options={AUTO_VEHICLE_CATEGORY_OPTIONS}
          />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="계약자" value={contractor} onChange={setContractor} />
          <SearchInput placeholder="피보험자" value={insured} onChange={setInsured} />
        </FilterRow>
      </FilterArea>

      <DataTable columns={columns} data={data} title="자동차 계약현황" totalCount={totalCount} />
    </div>
  );
}
