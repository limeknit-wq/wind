import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import FormTable from '../../../components/shared/FormTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput, TextFilter } from '../../../components/shared/FilterField';
import { autoApi } from '../../../api/8_auto';
import { ALL_INSURANCE_OPTIONS } from '../../../constants/options';

const upperColumns = [
  { key: 'insuranceType', label: '구분' },
  { key: 'contractDate', label: '계약일자' },
  { key: 'insuranceStartDate', label: '보험시작일자' },
  { key: 'insuranceEndDate', label: '보험종료일자' },
  { key: 'insurance', label: '보험종목' },
  { key: 'insuranceCompanyCode', label: '보험사명' },
  { key: 'insuredName', label: '피보험자' },
  { key: 'insuredNumber', label: '피보험자번호' },
  { key: 'contractorName', label: '계약자' },
  { key: 'vehicleNumber', label: '차량번호' },
  { key: 'firstPremium', label: '초회보험료' },
  { key: 'Premium', label: '최종보험료' },
];

const contractFields = [
  [{ label: '수금사원' }, { label: '계약상태' }],
  [{ label: '이전계약사' }, { label: '계약일자' }],
  [{ label: '초회보험료' }, { label: '납입방법' }],
  [{ label: '최종보험료' }, { label: '증권번호' }],
  [{ label: '설계사원' }],
];

const contractorFields = [
  [{ label: '계약자명' }, { label: '계약자주민번호' }],
  [{ label: '휴대전화' }, { label: '전화번호' }],
  [{ label: '메일주소' }, { label: '은행' }],
  [{ label: '계좌번호' }, { label: '주소' }],
];

const vehicleFields = [
  [{ label: '차명코드' }, { label: '등급' }],
  [{ label: 'cc' }, { label: '톤' }],
  [{ label: '연식' }, { label: '차종' }],
  [{ label: '차명' }, { label: '특별요율' }],
  [{ label: '추가부속품' }, { label: '차량가액' }],
  [{ label: '부속품가액' }, { label: '차량합계' }],
];

export default function AutoContractRegister() {
  const [activeTab, setActiveTab] = useState<'일반사항' | '수납/배서'>('일반사항');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [insuranceCompanyCode, setInsuranceCompanyCode] = useState('');
  const [contractDateFrom, setContractDateFrom] = useState('');
  const [contractDateTo, setContractDateTo] = useState('');
  const [contractor, setContractor] = useState('');
  const [insured, setInsured] = useState('');
  const [vehicleNumber, setVehicleNumber] = useState('');

  const fetchData = () => {
    autoApi.getContracts({
      insuranceCompanyCode,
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
  const handleSave = () => {};
  const handleDelete = () => {};
  const handleNew = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="계약기간" onStartDateChange={(v) => setContractDateFrom(v)} onEndDateChange={(v) => setContractDateTo(v)} />
          <SelectFilter label="보험사" value={insuranceCompanyCode} onChange={setInsuranceCompanyCode} options={ALL_INSURANCE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="계약자" value={contractor} onChange={setContractor} />
          <SearchInput placeholder="피보험자" value={insured} onChange={setInsured} />
          <TextFilter label="차량번호" value={vehicleNumber} onChange={setVehicleNumber} />
        </FilterRow>
      </FilterArea>

      <DataTable columns={upperColumns} data={data} title="자동차 계약등록" totalCount={totalCount} />

      <div className="card mt-3">
        <div className="card-header" style={{ display: 'flex', gap: '4px', padding: '8px 16px' }}>
          <button
            type="button"
            className={`btn btn-sm ${activeTab === '일반사항' ? 'btn-primary' : 'btn-outline-secondary'}`}
            onClick={() => setActiveTab('일반사항')}
          >
            일반사항
          </button>
          <button
            type="button"
            className={`btn btn-sm ${activeTab === '수납/배서' ? 'btn-primary' : 'btn-outline-secondary'}`}
            onClick={() => setActiveTab('수납/배서')}
          >
            수납/배서
          </button>
        </div>
        <div className="card-body">
          {activeTab === '일반사항' && (
            <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
              <FormTable title="계약사항" fields={contractFields} />
              <FormTable title="계약자사항" fields={contractorFields} />
              <FormTable title="차량관련사항" fields={vehicleFields} />
            </div>
          )}

          {activeTab === '수납/배서' && (
            <div className="text-center text-muted py-5">수납/배서 내용</div>
          )}

          <div style={{ display: 'flex', justifyContent: 'center', gap: '8px', marginTop: '16px' }}>
            <button type="button" className="btn btn-sm btn-primary" onClick={handleNew}>신규</button>
            <button type="button" className="btn btn-sm btn-primary" onClick={handleSave}>저장</button>
            <button type="button" className="btn btn-sm btn-danger" onClick={handleDelete}>삭제</button>
          </div>
        </div>
      </div>
    </div>
  );
}
