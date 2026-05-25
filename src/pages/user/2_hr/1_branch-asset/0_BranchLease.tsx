import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, DateRangeFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const SUB_TABS = ['지점임차관리', '임차보증통계'] as const;

const leaseColumns = [
  { key: 'businessUnitName', label: '사업단명', width: 80 },
  { key: 'headquartersName', label: '본부명', width: 100 },
  { key: 'branchName', label: '지점명', width: 100 },
  { key: 'managerName', label: '지점장명', width: 80 },
  { key: 'deposit', label: '보증금', width: 90, align: 'right' as const },
  { key: 'leaseFee', label: '임차료', width: 90, align: 'right' as const },
  { key: 'maintenanceFee', label: '정액관리비', width: 80, align: 'right' as const },
  { key: 'contractPeriod', label: '계약기간', children: [
    { key: 'contractStartDate', label: '계약시작일', width: 90 },
    { key: 'contractEndDate', label: '계약종료일', width: 90 },
  ]},
  { key: 'bondConservation', label: '채권보전', width: 80 },
  { key: 'contractArea', label: '계약면적(평)', width: 80, align: 'right' as const },
  { key: 'exclusiveArea', label: '전용면적', width: 70, align: 'right' as const },
  { key: 'designerCount', label: '소속설계사수', width: 80, align: 'right' as const },
  { key: 'buildingName', label: '건물명', width: 100 },
  { key: 'address', label: '주소', width: 200 },
  { key: 'landlord', label: '임대인', width: 100 },
  { key: 'attachmentName', label: '임차서류첨부', width: 120 },
  { key: 'remarks', label: '비고', width: 150 },
  { key: 'loanYn', label: '대출유무', width: 70 },
  { key: 'loanDate', label: '대출일', width: 90 },
  { key: 'loanAmount', label: '대출금', width: 90, align: 'right' as const },
  { key: 'loanRenewalDate', label: '대출갱신일', width: 90 },
  { key: 'loanRepaymentDate', label: '대출상환일', width: 90 },
];

const statsColumns = [
  { key: 'businessUnitName', label: '사업단명', width: 120 },
  { key: 'totalLeaseDeposit', label: '총임차보증금', width: 110, align: 'right' as const },
  { key: 'totalLoanLimit', label: '총대출한도', width: 110, align: 'right' as const },
  { key: 'totalLoanAmount', label: '총대출금', width: 110, align: 'right' as const },
  { key: 'availableLoanBalance', label: '대출가능잔액', width: 110, align: 'right' as const },
  { key: 'totalLeaseCount', label: '총임차건수', width: 90, align: 'right' as const },
  { key: 'remarks', label: '비고', width: 200 },
];

export default function BranchLease() {
  const [leaseData, setLeaseData] = useState<any[]>([]);
  const [statsData, setStatsData] = useState<any[]>([]);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [activeTab, setActiveTab] = useState<string>(SUB_TABS[0]);

  const fetchData = () => {
    const params = {
      storeCode: getStoreCode(orgValues),
      startDate: startDate || undefined,
      endDate: endDate || undefined,
    };
    hrApi.getRents(params).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setLeaseData(Array.isArray(items) ? items : []);
    });
    hrApi.getRentStats(params).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setStatsData(Array.isArray(items) ? items : []);
    }).catch(() => {
      setStatsData([]);
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} maxLevel={3} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter label="계약기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} quickButtons={['당일', '당월', '전월', '전전월', '전체']} />
        </FilterRow>
      </FilterArea>
      <div className="sub-tabs">
        {SUB_TABS.map((tab) => (
          <button
            key={tab}
            type="button"
            className={`sub-tab${activeTab === tab ? ' active' : ''}`}
            onClick={() => setActiveTab(tab)}
          >
            {tab}
          </button>
        ))}
      </div>
      {activeTab === '지점임차관리' && (
        <BasicTable columns={leaseColumns} data={leaseData} title="지점임차관리" totalCount={leaseData.length} pageSize={9999} scrollable />
      )}
      {activeTab === '임차보증통계' && (
        <BasicTable columns={statsColumns} data={statsData} title="임차보증통계" totalCount={statsData.length} pageSize={9999} />
      )}
    </div>
  );
}
