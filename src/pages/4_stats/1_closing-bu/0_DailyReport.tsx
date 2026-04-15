
import { useState, useEffect} from 'react';
import { statsApi } from '../../../api/4_stats';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, TextFilter, CheckboxFilter , getStoreCode } from '../../../components/shared/FilterField';

const CATEGORY_OPTIONS = [
  { label: '전체', value: '' },
  { label: '환산', value: '환산' },
  { label: '조정환산', value: '조정환산' },
  { label: '환산(보장)', value: '환산(보장)' },
  { label: '조정환산(보장)', value: '조정환산(보장)' },
  { label: '환산(저축)', value: '환산(저축)' },
  { label: '조정환산(저축)', value: '조정환산(저축)' },
];

const personColumns = [
  { key: 'storeCode', label: '사업소코드', width: 90 },
  { key: 'orgName', label: '조직', width: 100 },
  { key: 'salaryType', label: '급여지급형태', width: 100 },
  { key: 'appointDate', label: '위촉일자', width: 90 },
  { key: 'convertedMonths', label: '환산월수', width: 70, align: 'right' as const },
  {
    key: 'collection', label: '수금',
    children: [
      { key: 'collectionCount', label: '건수', width: 60, align: 'right' as const },
      { key: 'collectionPremium', label: '보험료', width: 100, align: 'right' as const },
      { key: 'collectionConvertedPremium', label: '환산보험료', width: 100, align: 'right' as const },
      { key: 'collectionAdjustedConverted', label: '조정환산', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'maintenance', label: '유지',
    children: [
      { key: 'maintenanceCount', label: '건수', width: 60, align: 'right' as const },
      { key: 'maintenancePremium', label: '보험료', width: 100, align: 'right' as const },
      { key: 'maintenanceConvertedPremium', label: '환산보험료', width: 100, align: 'right' as const },
      { key: 'maintenanceAdjustedConverted', label: '조정환산', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'total', label: '합산',
    children: [
      { key: 'totalConvertedPremium', label: '환산보험료', width: 100, align: 'right' as const },
      { key: 'totalAdjustedConverted', label: '조정환산', width: 90, align: 'right' as const },
    ],
  },
];

const orgColumns = [
  { key: 'storeCode', label: '사업소코드', width: 90 },
  { key: 'orgName', label: '조직', width: 120 },
  { key: 'headCount', label: '인원수', width: 70, align: 'right' as const },
  {
    key: 'collection', label: '수금',
    children: [
      { key: 'collectionCount', label: '건수', width: 60, align: 'right' as const },
      { key: 'collectionPremium', label: '보험료', width: 100, align: 'right' as const },
      { key: 'collectionConvertedPremium', label: '환산보험료', width: 100, align: 'right' as const },
      { key: 'collectionAdjustedConverted', label: '조정환산', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'maintenance', label: '유지',
    children: [
      { key: 'maintenanceCount', label: '건수', width: 60, align: 'right' as const },
      { key: 'maintenancePremium', label: '보험료', width: 100, align: 'right' as const },
      { key: 'maintenanceConvertedPremium', label: '환산보험료', width: 100, align: 'right' as const },
      { key: 'maintenanceAdjustedConverted', label: '조정환산', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'total', label: '합산',
    children: [
      { key: 'totalConvertedPremium', label: '환산보험료', width: 100, align: 'right' as const },
      { key: 'totalAdjustedConverted', label: '조정환산', width: 90, align: 'right' as const },
    ],
  },
];

const detailColumns = [
  { key: 'policyNo', label: '증권번호', width: 110 },
  { key: 'collectorName', label: '수금사원명', width: 90 },
  { key: 'insurerName', label: '보험사명', width: 90 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'productType', label: '상품종류', width: 80 },
  { key: 'monthlyPremium', label: '월납화보험료', width: 100, align: 'right' as const },
  { key: 'paidPremium', label: '납입보험료', width: 100, align: 'right' as const },
  { key: 'convertedPremium', label: '환산보험료', width: 100, align: 'right' as const },
  { key: 'adjustedConverted', label: '조정환산액', width: 90, align: 'right' as const },
  { key: 'paymentMethod', label: '납입방법', width: 80 },
  { key: 'contractDate', label: '계약일자', width: 90 },
  { key: 'expiryDate', label: '만기일자', width: 90 },
  { key: 'contractStatus', label: '계약상태', width: 80 },
  { key: 'contractor', label: '계약자', width: 80 },
  { key: 'division', label: '사업단', width: 80 },
  { key: 'headquarters', label: '본부', width: 80 },
];

export default function DailyReport() {
  const [activeTab, setActiveTab] = useState<'person' | 'org'>('person');
  const [upperData, setUpperData] = useState<any[]>([]);
  const [upperTotalCount, setUpperTotalCount] = useState(0);
  const [detailData, setDetailData] = useState<any[]>([]);
  const [detailTotalCount, setDetailTotalCount] = useState(0);

  // Filter states
  const [employeeNo, setEmployeeNo] = useState('');
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [category, setCategory] = useState('');
  const [closingYn, setClosingYn] = useState(false);
  const [prevOrgOnly, setPrevOrgOnly] = useState(false);

  const buildParams = () => ({
    storeCode: getStoreCode(orgValues),
    employeeNo: employeeNo || undefined,
    org: orgValues.filter(Boolean).join(',') || undefined,
    contractDateFrom: startDate || undefined,
    contractDateTo: endDate || undefined,
    category: category || undefined,
    closingYn: closingYn ? 'Y' : undefined,
    prevOrgOnly: prevOrgOnly ? 'Y' : undefined,
  });

  const fetchData = async () => {
    try {
      const params = buildParams();

      if (activeTab === 'person') {
        const res = await statsApi.getDailyReportByPerson(params);
        const list = res.data || [];
        setUpperData(list);
        setUpperTotalCount(list.length);
      } else {
        const res = await statsApi.getDailyReportByOrg(params);
        const list = res.data || [];
        setUpperData(list);
        setUpperTotalCount(list.length);
      }

      const detailRes = await statsApi.getDailyReportDetail(params);
      const detailList = detailRes.data || [];
      setDetailData(detailList);
      setDetailTotalCount(detailList.length);
    } catch (error) {
      console.error('Failed to fetch daily report:', error);
    }
  };

  useEffect(() => {
    fetchData();
  }, [activeTab]);

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <TextFilter label="사번" value={employeeNo} onChange={setEmployeeNo} placeholder="사번" width={120} />
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="기간"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당월', '전월', '전전월', '전체']}
          />
          <SelectFilter label="구분" value={category} onChange={setCategory} options={CATEGORY_OPTIONS} width={140} />
          <CheckboxFilter label="마감" checked={closingYn} onChange={setClosingYn} />
          <CheckboxFilter label="전월조직원만이전사실적합" checked={prevOrgOnly} onChange={setPrevOrgOnly} text="전월조직원만이전사실적합" />
        </FilterRow>
      </FilterArea>

      <div className="toggle-tabs">
        <button
          className={`btn btn-sm${activeTab === 'person' ? ' btn-primary' : ''}`}
          onClick={() => setActiveTab('person')}
        >
          영업일보(인별)
        </button>
        <button
          className={`btn btn-sm${activeTab === 'org' ? ' btn-primary' : ''}`}
          onClick={() => setActiveTab('org')}
        >
          영업일보(조직)
        </button>
      </div>

      <DataTable
        columns={activeTab === 'person' ? personColumns : orgColumns}
        data={upperData}
        title={activeTab === 'person' ? '영업일보(인별)' : '영업일보(조직)'}
        totalCount={upperTotalCount}
      />
      <DataTable
        columns={detailColumns}
        data={detailData}
        title="영업일보 상세"
        totalCount={detailTotalCount}
      />
    </div>
  );
}
