import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { autoApi } from '../../../api/8_auto';
import { ALL_INSURANCE_OPTIONS, AUTO_CONTRACT_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'insuranceType', label: '구분' },
  { key: 'contractDate', label: '계약일자' },
  { key: 'insuranceCompanyCode', label: '보험사' },
  { key: 'insurance', label: '보험종목' },
  { key: 'insuredName', label: '피보험자' },
  { key: 'contractorName', label: '계약자' },
  { key: 'vehicleNumber', label: '차량번호' },
  { key: 'premium', label: '보험료' },
  { key: 'policyNumber', label: '증권번호' },
  { key: 'contractStatus', label: '상태' },
];

export default function AutoContractStatus() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [insuranceCompanyCode, setInsuranceCompanyCode] = useState('');
  const [status, setStatus] = useState('');
  const [contractDateFrom, setContractDateFrom] = useState('');
  const [contractDateTo, setContractDateTo] = useState('');
  const [contractor, setContractor] = useState('');
  const [insured, setInsured] = useState('');

  const fetchData = () => {
    autoApi.getContracts({
      insuranceCompanyCode,
      status,
      contractDateFrom,
      contractDateTo,
      contractor,
      insured,
    }).then((res) => {
      setData(res.data);
      setTotalCount(res.data.length);
    });
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="계약기간" onStartDateChange={(v) => setContractDateFrom(v)} onEndDateChange={(v) => setContractDateTo(v)} />
          <SelectFilter label="보험사" value={insuranceCompanyCode} onChange={setInsuranceCompanyCode} options={ALL_INSURANCE_OPTIONS} />
          <SelectFilter label="상태" value={status} onChange={setStatus} options={AUTO_CONTRACT_STATUS_OPTIONS} />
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
