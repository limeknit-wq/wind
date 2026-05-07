import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, DateRangeFilter, CheckboxFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';

// ─── 소속별 조회 컬럼 ───
const storeColumns = [
  { key: 'no', label: 'NO', width: 40 },
  {
    key: 'affiliation', label: '소속', children: [
      { key: 'businessUnitName', label: '사업단', width: 80 },
      { key: 'headquartersName', label: '본부', width: 80 },
      { key: 'branchName', label: '지점', width: 80 },
    ],
  },
  { key: 'registrationCode', label: '협회코드', width: 80 },
  { key: 'phoneNumber', label: '지점전화번호', width: 110 },
  { key: 'registrationYn', label: '등록유무', width: 70 },
  {
    key: 'openStatus', label: '개설 처리상태', children: [
      { key: 'openApplied', label: '신청건수', width: 70 },
      { key: 'openCompleted', label: '완료건수', width: 70 },
      { key: 'openRejected', label: '반려건수', width: 70 },
      { key: 'openUnconfirmed', label: '미확인건수', width: 80 },
    ],
  },
  {
    key: 'closeStatus', label: '폐쇄 처리상태', children: [
      { key: 'closeApplied', label: '신청건수', width: 70 },
      { key: 'closeCompleted', label: '완료건수', width: 70 },
      { key: 'closeRejected', label: '반려건수', width: 70 },
      { key: 'closeUnconfirmed', label: '미확인건수', width: 80 },
    ],
  },
];

// ─── 보험사별 조회 컬럼 ───
const insurerColumns = [
  { key: 'applicationCategory', label: '신청구분', width: 70 },
  {
    key: 'affiliation', label: '소속', children: [
      { key: 'businessUnitName', label: '사업단', width: 80 },
      { key: 'headquartersName', label: '본부', width: 80 },
      { key: 'branchName', label: '지점', width: 80 },
    ],
  },
  { key: 'insuranceCompanyName', label: '보험사', width: 100 },
  { key: 'subBranchCode', label: '보험사지점코드', width: 110 },
  { key: 'documentSubmissionYn', label: '서류제출여부', width: 90 },
  { key: 'requestDate', label: '신청일자', width: 90 },
  { key: 'registrationCode', label: '협회코드', width: 80 },
  { key: 'phoneNumber', label: '전화번호', width: 100 },
  { key: 'faxNumber', label: '팩스번호', width: 100 },
  {
    key: 'addressGroup', label: '주소', children: [
      { key: 'zipCode', label: '우편번호', width: 70 },
      { key: 'address', label: '주소', width: 200 },
    ],
  },
  {
    key: 'branchManagerInfo', label: '지점장 정보', children: [
      { key: 'subBranchCodeCommission2Code', label: '위촉코드', width: 80 },
      { key: 'subBranchCodeName', label: '성명', width: 80 },
      { key: 'employeeMobilePhone', label: '핸드폰', width: 110 },
      { key: 'employeeResidentNumber', label: '주민번호', width: 110 },
    ],
  },
  { key: 'associationOpenDate', label: '협회개설일', width: 90 },
  { key: 'associationCloseDate', label: '협회폐쇄일', width: 90 },
  { key: 'remarks', label: '비고', width: 150 },
  {
    key: 'hqApproval', label: '본사승인', children: [
      { key: 'processingStatus', label: '처리상태', width: 80 },
      { key: 'processingContent', label: '처리내용', width: 120 },
      { key: 'processingCompletionDate', label: '완료예정일', width: 90 },
    ],
  },
];

const APPLICATION_CATEGORY_OPTIONS = [
  { value: '', label: '-전체-' },
  { value: '개설', label: '개설' },
  { value: '폐쇄', label: '폐쇄' },
];

export default function BranchCodeRequest() {
  // ─── 필터 상태 ───
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [applicationCategory, setApplicationCategory] = useState('');
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [hqUnprocessedOnly, setHqUnprocessedOnly] = useState(false);

  // ─── 탭 상태 ───
  const [activeTab, setActiveTab] = useState<'store' | 'insurer'>('store');

  // ─── 그리드 (탭별 독립) ───
  const [storeData, setStoreData] = useState<any[]>([]);
  const [storeTotalCount, setStoreTotalCount] = useState(0);
  const [insurerData, setInsurerData] = useState<any[]>([]);
  const [insurerTotalCount, setInsurerTotalCount] = useState(0);

  const fetchData = () => {
    const storeCode = getStoreCode(orgValues);
    if (activeTab === 'store') {
      hrApi.getInsuranceBranchCodeRequestByStore({
        storeCode,
        startDate: startDate ? startDate.replace(/-/g, '') : undefined,
        endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      }).then((res) => {
        const result = res.data as any;
        const items = result.content ?? result;
        const list = Array.isArray(items) ? items : [];
        const numbered = list.map((item: any, idx: number) => ({ ...item, no: idx + 1 }));
        setStoreData(numbered);
        setStoreTotalCount(result.totalElements ?? numbered.length);
      });
    } else {
      hrApi.getInsuranceBranchCodeRequest({
        storeCode,
        startDate: startDate ? startDate.replace(/-/g, '') : undefined,
        endDate: endDate ? endDate.replace(/-/g, '') : undefined,
        applicationCategory: applicationCategory || undefined,
        insuranceCompanyCode: insuranceCompany || undefined,
      }).then((res) => {
        const result = res.data as any;
        const items = result.content ?? result;
        let list = Array.isArray(items) ? items : [];
        // 본사 미처리 건만 조회
        if (hqUnprocessedOnly) {
          list = list.filter((item: any) => !item.processingStatus || item.processingStatus.trim() === '');
        }
        setInsurerData(list);
        setInsurerTotalCount(result.totalElements ?? list.length);
      });
    }
  };

  const handleTabChange = (tab: 'store' | 'insurer') => {
    setActiveTab(tab);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="신청구분" value={applicationCategory} onChange={setApplicationCategory} options={APPLICATION_CATEGORY_OPTIONS} width={100} />
          <DateRangeFilter
            label="신청일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당월', '전월', '전전월', '전체']}
          />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="보험사" value={insuranceCompany} onChange={setInsuranceCompany} options={ALL_INSURANCE_OPTIONS} width={150} />
          <CheckboxFilter label="" checked={hqUnprocessedOnly} onChange={setHqUnprocessedOnly} text="본사 미처리 건만 조회" />
        </FilterRow>
      </FilterArea>

      <div className="sub-tabs">
        <button className={`sub-tab ${activeTab === 'store' ? 'active' : ''}`} onClick={() => handleTabChange('store')}>소속별 조회</button>
        <button className={`sub-tab ${activeTab === 'insurer' ? 'active' : ''}`} onClick={() => handleTabChange('insurer')}>보험사별 조회</button>
      </div>

      <DataTable
        columns={activeTab === 'store' ? storeColumns : insurerColumns}
        data={activeTab === 'store' ? storeData : insurerData}
        title={activeTab === 'store' ? '소속별 보험사지점코드신청' : '보험사별 보험사지점코드신청'}
        totalCount={activeTab === 'store' ? storeTotalCount : insurerTotalCount}
        scrollable
      />
    </div>
  );
}
