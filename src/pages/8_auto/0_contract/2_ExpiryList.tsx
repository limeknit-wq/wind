import { useState, useEffect} from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput , getStoreCode } from '../../../components/shared/FilterField';
import { autoApi } from '../../../api/8_auto';
import { ALL_INSURANCE_OPTIONS, AUTO_CONTRACT_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'insuranceEndDate', label: '만기일' },
  { key: 'insuranceCompanyCode', label: '보험사' },
  { key: 'policyNumber', label: '증권번호' },
  { key: 'contractorName', label: '계약자' },
  { key: 'insuredName', label: '피보험자' },
  { key: 'vehicleNumber', label: '차량번호' },
  { key: 'premium', label: '보험료' },
  { key: 'contractStatus', label: '상태' },
];

export default function ExpiryList() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [insuranceCompanyCode, setInsuranceCompanyCode] = useState('');
  const [status, setStatus] = useState('');
  const [endDateFrom, setEndDateFrom] = useState('');
  const [endDateTo, setEndDateTo] = useState('');
  const [contractor, setContractor] = useState('');

  const fetchData = () => {
    autoApi.getExpiryContracts({
      storeCode: getStoreCode(orgValues),
      endDateFrom,
      endDateTo,
      insuranceCompanyCode,
      status,
      contractor,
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
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="만기기간" onStartDateChange={(v) => setEndDateFrom(v)} onEndDateChange={(v) => setEndDateTo(v)} />
          <SelectFilter label="보험사" value={insuranceCompanyCode} onChange={setInsuranceCompanyCode} options={ALL_INSURANCE_OPTIONS} />
          <SelectFilter label="상태" value={status} onChange={setStatus} options={AUTO_CONTRACT_STATUS_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="계약자" value={contractor} onChange={setContractor} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="만기리스트" totalCount={totalCount} />
    </div>
  );
}
