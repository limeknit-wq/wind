import { useState, useEffect} from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput , getStoreCode } from '../../../components/shared/FilterField';
import { autoApi } from '../../../api/8_auto';
import { ALL_INSURANCE_OPTIONS, AUTO_CATEGORY_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'endorsementType', label: '구분' },
  { key: 'DateValue', label: '처리일' },
  { key: 'insuranceCompanyCode', label: '보험사' },
  { key: 'policyNumber', label: '증권번호' },
  { key: 'contractNumber', label: '계약자' },
  { key: 'premium', label: '금액' },
  { key: 'vehicleReplacement', label: '상태' },
];

export default function PaymentEndorsement() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [insuranceCompanyCode, setInsuranceCompanyCode] = useState('');
  const [category, setCategory] = useState('');
  const [contractDateFrom, setContractDateFrom] = useState('');
  const [contractDateTo, setContractDateTo] = useState('');
  const [contractor, setContractor] = useState('');

  const fetchData = () => {
    autoApi.getContracts({
      storeCode: getStoreCode(orgValues),
      insuranceCompanyCode,
      status: category,
      contractDateFrom,
      contractDateTo,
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
          <DateRangeFilter label="처리기간" onStartDateChange={(v) => setContractDateFrom(v)} onEndDateChange={(v) => setContractDateTo(v)} />
          <SelectFilter label="보험사" value={insuranceCompanyCode} onChange={setInsuranceCompanyCode} options={ALL_INSURANCE_OPTIONS} />
          <SelectFilter label="구분" value={category} onChange={setCategory} options={AUTO_CATEGORY_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="계약자" value={contractor} onChange={setContractor} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="수납,배서현황" totalCount={totalCount} />
    </div>
  );
}
