import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import FormTable from '../../../components/shared/FormTable';
import {
  OrgFilter,
  DateRangeFilter,
  RadioFilter,
  SelectFilter,
  TextFilter,
  SearchInput,
} from '../../../components/shared/FilterField';
import { contractApi } from '../../../api/3_contract';
import { ALL_INSURANCE_OPTIONS } from '../../../constants/options';

const SUB_TABS = ['생보,장기', '일 반'] as const;

const topColumns = [
  { key: 'contractDate', label: '계약일자', width: 100 },
  { key: 'partnerCompany', label: '보험사', width: 100 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractor', label: '계약자명', width: 80 },
  { key: 'paidPremium', label: '납입보험료', width: 100 },
  { key: 'Rate', label: '원수사환산P', width: 100 },
  { key: 'convertedPremium', label: '환산P', width: 80 },
  { key: 'contractStatus', label: '계약상태', width: 80 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'recruitEmployeeCode', label: '모집사원명', width: 90 },
  { key: 'collectionEmployeeCode', label: '수금사원명', width: 90 },
];

const shareColumns = [
  { key: 'no', label: 'NO', width: 50 },
  { key: 'shareEmployeeCode', label: '공유사원코드', width: 100 },
  { key: 'shareEmployeeName', label: '공유사원명', width: 90 },
  { key: 'shareType', label: '공유구분', width: 80 },
  { key: 'shareRate', label: '공유율', width: 70 },
  { key: 'remark', label: '비고', width: 150 },
];

const paymentHistoryColumns = [
  { key: 'no', label: 'NO', width: 50 },
  { key: 'paymentDate', label: '수납일자', width: 100 },
  { key: 'installment', label: '회차', width: 60 },
  { key: 'paymentAmount', label: '수납금액', width: 100 },
  { key: 'paymentMethod', label: '납입방법', width: 80 },
  { key: 'status', label: '상태', width: 70 },
  { key: 'remark', label: '비고', width: 150 },
];

export default function ContractRegister() {
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [contractType, setContractType] = useState('all');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [contractStatus, setContractStatus] = useState('');
  const [paymentMethod, setPaymentMethod] = useState('');
  const [searchCondition, setSearchCondition] = useState('');
  const [searchKeyword, setSearchKeyword] = useState('');
  const [selectedRowIndex, setSelectedRowIndex] = useState<number | undefined>(undefined);

  // Detail form states
  const [recruitEmployee, setRecruitEmployee] = useState('');
  const [collectionEmployee, setCollectionEmployee] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    contractApi.getContractsGa({
      partnerCompany: insuranceCompany || undefined,
      contractDateFrom: startDate || undefined,
      contractDateTo: endDate || undefined,
      contractStatus: contractStatus || undefined,
      contractType: contractType !== 'all' ? contractType : undefined,
    }).then((res) => {
      const content = res.data.content || res.data;
      setData(content);
      setTotalCount(res.data.totalElements ?? content.length);
    });
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => {
    fetchData();
  };

  const handleSave = () => {
    // Save logic
  };

  const detailContractorFields = [
    [
      {
        label: '모집사원',
        value: (
          <div style={{ display: 'flex', gap: 4, alignItems: 'center' }}>
            <input type="text" className="filter-input" style={{ width: 120 }} readOnly />
            <SearchInput
              value={recruitEmployee}
              onChange={setRecruitEmployee}
              placeholder="사원검색"
              width={120}
            />
          </div>
        ),
      },
      {
        label: '수금사원',
        value: (
          <div style={{ display: 'flex', gap: 4, alignItems: 'center' }}>
            <input type="text" className="filter-input" style={{ width: 120 }} readOnly />
            <SearchInput
              value={collectionEmployee}
              onChange={setCollectionEmployee}
              placeholder="사원검색"
              width={120}
            />
          </div>
        ),
      },
    ],
    [
      { label: '계약자명', value: <input type="text" className="filter-input" style={{ width: 140 }} /> },
      { label: '계약자 생년월일', value: <input type="text" className="filter-input" style={{ width: 140 }} placeholder="YYYYMMDD" /> },
    ],
    [
      { label: '계약자 휴대폰', value: <input type="text" className="filter-input" style={{ width: 140 }} /> },
      { label: '계약자 주소', value: <input type="text" className="filter-input" style={{ width: 300 }} />, span: 3 },
    ],
    [
      { label: '피보험자명', value: <input type="text" className="filter-input" style={{ width: 140 }} /> },
      { label: '피보험자 생년월일', value: <input type="text" className="filter-input" style={{ width: 140 }} placeholder="YYYYMMDD" /> },
    ],
    [
      { label: '피보험자 휴대폰', value: <input type="text" className="filter-input" style={{ width: 140 }} /> },
    ],
  ];

  const detailContractFields = [
    [
      { label: '상품명', value: <input type="text" className="filter-input" style={{ width: 200 }} /> },
      { label: '증권번호', value: <input type="text" className="filter-input" style={{ width: 140 }} /> },
    ],
    [
      { label: '계약일자', value: <input type="date" className="filter-date" /> },
      { label: '보험기간', value: <input type="text" className="filter-input" style={{ width: 140 }} /> },
    ],
    [
      { label: '보험료(월)', value: <input type="text" className="filter-input" style={{ width: 120 }} /> },
      {
        label: '환산1차',
        value: <input type="text" className="filter-input" style={{ width: 100 }} />,
      },
    ],
    [
      { label: '환산2차', value: <input type="text" className="filter-input" style={{ width: 100 }} /> },
      { label: '환산3차', value: <input type="text" className="filter-input" style={{ width: 100 }} /> },
    ],
    [
      {
        label: '납입방법',
        value: (
          <select className="filter-select">
            <option value="">-선택-</option>
            <option value="monthly">월납</option>
            <option value="quarterly">3개월납</option>
            <option value="semiannual">6개월납</option>
            <option value="annual">연납</option>
            <option value="lump">일시납</option>
          </select>
        ),
      },
      {
        label: '수금방법',
        value: (
          <select className="filter-select">
            <option value="">-선택-</option>
            <option value="auto">자동이체</option>
            <option value="card">카드</option>
            <option value="visit">방문수금</option>
            <option value="virtual">가상계좌</option>
          </select>
        ),
      },
    ],
    [
      { label: '납입기간', value: <input type="text" className="filter-input" style={{ width: 100 }} /> },
      {
        label: '계약상태',
        value: (
          <select className="filter-select">
            <option value="">-선택-</option>
            <option value="active">유지</option>
            <option value="lapsed">실효</option>
            <option value="cancelled">해지</option>
            <option value="matured">만기</option>
          </select>
        ),
      },
    ],
    [
      { label: '최종납일', value: <input type="date" className="filter-date" /> },
      { label: '회차', value: <input type="text" className="filter-input" style={{ width: 80 }} /> },
    ],
  ];

  return (
    <div className="page-content">
      <FilterArea
        onSearch={handleSearch}
        showExcel
        showCsv
        extraButtons={
          <button type="button" className="btn btn-primary" onClick={handleSave}>
            저장
          </button>
        }
      >
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter
            label="조회기간"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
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
              { label: '장기', value: 'longterm' },
              { label: '일반', value: 'general' },
            ]}
          />
          <SelectFilter
            label="보험사"
            value={insuranceCompany}
            onChange={setInsuranceCompany}
            options={ALL_INSURANCE_OPTIONS}
          />
          <SelectFilter
            label="계약상태"
            value={contractStatus}
            onChange={setContractStatus}
            options={[
              { label: '-전체-', value: '' },
              { label: '유지', value: 'active' },
              { label: '실효', value: 'lapsed' },
              { label: '해지', value: 'cancelled' },
              { label: '만기', value: 'matured' },
            ]}
          />
          <SelectFilter
            label="납입방법"
            value={paymentMethod}
            onChange={setPaymentMethod}
            options={[
              { label: '-전체-', value: '' },
              { label: '월납', value: 'monthly' },
              { label: '3개월납', value: 'quarterly' },
              { label: '6개월납', value: 'semiannual' },
              { label: '연납', value: 'annual' },
              { label: '일시납', value: 'lump' },
            ]}
          />
        </FilterRow>
        <FilterRow>
          <SelectFilter
            label="검색조건"
            value={searchCondition}
            onChange={setSearchCondition}
            options={[
              { label: '-선택-', value: '' },
              { label: '계약자', value: 'contractor' },
              { label: '피보험자', value: 'insured' },
              { label: '증권번호', value: 'policyNumber' },
            ]}
          />
          <TextFilter
            label=""
            value={searchKeyword}
            onChange={setSearchKeyword}
            placeholder="검색어 입력"
          />
        </FilterRow>
      </FilterArea>

      {/* Top DataTable: contract list */}
      <DataTable
        columns={topColumns}
        data={data}
        totalCount={totalCount}
        title="계약목록"
        onRowClick={(_, index) => setSelectedRowIndex(index)}
        selectedIndex={selectedRowIndex}
      />

      {/* Sub-tabs */}
      <div style={{ marginTop: 16 }}>
        <div className="sub-tab-bar">
          {SUB_TABS.map((tab) => (
            <button
              key={tab}
              type="button"
              className={`sub-tab${activeSubTab === tab ? ' active' : ''}`}
              onClick={() => setActiveSubTab(tab)}
            >
              {tab}
            </button>
          ))}
        </div>
      </div>

      {/* Detail form for selected contract */}
      <div style={{ marginTop: 8 }}>
        <FormTable title="계약자 / 피보험자 정보" fields={detailContractorFields} />
        <FormTable title="계약 정보" fields={detailContractFields} />

        {/* Share employees section */}
        <div style={{ marginTop: 16 }}>
          <DataTable
            columns={shareColumns}
            data={[]}
            totalCount={0}
            title="공유사원"
          />
        </div>

        {/* Payment history section */}
        <div style={{ marginTop: 16 }}>
          <DataTable
            columns={paymentHistoryColumns}
            data={[]}
            totalCount={0}
            title="수납이력(본사관리)"
          />
        </div>
      </div>
    </div>
  );
}
