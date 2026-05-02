
import { useState, useMemo } from 'react';
import { statsApi } from '../../../../api/4_stats';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, getStoreCode } from '../../../../components/shared/FilterField';

const INSURANCE_COMPANY_NAMES: Record<string, string> = {
  ISR101: '교보생명', ISR102: 'DB생명', ISR103: '동양생명', ISR104: '흥국생명',
  ISR105: 'KDB생명', ISR106: '미래에셋생명', ISR107: '한화생명', ISR108: '삼성생명',
  ISR109: 'AIA생명', ISR110: 'ABL생명', ISR112: '메트라이프', ISR113: 'iM라이프',
  ISR114: '라이나생명', ISR115: 'PCA생명', ISR116: 'NH생명', ISR117: '푸본현대생명',
  ISR118: '신한라이프', ISR119: 'KB라이프', ISR120: '처브라이프생명', ISR121: '푸르덴셜생명',
  ISR122: 'IBK연금', ISR124: '카디프생명', ISR126: '하나생명',
  ISR201: 'KB손보', ISR202: 'DB손보', ISR203: 'MG손보', ISR204: 'AIG손보',
  ISR205: '메리츠화재', ISR206: '한화손보', ISR207: '현대해상', ISR208: '흥국화재',
  ISR209: '롯데손보', ISR210: '삼성화재', ISR211: '하나손보', ISR212: '농협손보',
  ISR213: '라이나손보',
};

const baseColumns = [
  { key: 'businessUnit', label: '사업단', width: 80 },
  { key: 'headquarters', label: '본부', width: 80 },
  { key: 'branch', label: '지점', width: 80 },
  { key: 'center', label: '센터(팀)', width: 80 },
  { key: 'team', label: '팀', width: 70 },
  { key: 'employeeName', label: '사원명', width: 80 },
  {
    key: 'totalGroup', label: '합계',
    children: [
      { key: 'totalCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'totalMonthlyPremium', label: '월납보험료', width: 90, align: 'right' as const },
      { key: 'totalFirstPremium', label: '초회보험료', width: 90, align: 'right' as const },
      { key: 'totalConverted', label: '환산보험료', width: 90, align: 'right' as const },
    ],
  },
];

export default function InsuranceStatus() {
  const [rawData, setRawData] = useState<any[]>([]);
  const [flatData, setFlatData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');

  const isrCodes = useMemo(() => {
    const codes = new Set<string>();
    rawData.forEach((row: any) => {
      if (row.insuranceData) {
        Object.keys(row.insuranceData).forEach((k) => codes.add(k));
      }
    });
    return Array.from(codes).sort();
  }, [rawData]);

  const columns = useMemo(() => {
    const isrColumns = isrCodes.map((code) => ({
      key: `isr_${code}`,
      label: INSURANCE_COMPANY_NAMES[code] || code,
      children: [
        { key: `isr_${code}_count`, label: '건수', width: 45, align: 'right' as const },
        { key: `isr_${code}_monthlyPremium`, label: '월납', width: 70, align: 'right' as const },
        { key: `isr_${code}_firstPremium`, label: '초회', width: 70, align: 'right' as const },
        { key: `isr_${code}_converted`, label: '환산', width: 70, align: 'right' as const },
      ],
    }));
    return [...baseColumns, ...isrColumns];
  }, [isrCodes]);

  const fetchData = async () => {
    try {
      const res = await statsApi.getInsuranceStatus({
        storeCode: getStoreCode(orgValues),
        org: orgValues.filter(Boolean).join(',') || undefined,
        contractDateFrom: startDate || undefined,
        contractDateTo: endDate || undefined,
      });
      const list = res.data || [];
      setRawData(list);

      const flat = list.map((row: any) => {
        const base = { ...row };
        if (row.insuranceData) {
          Object.entries(row.insuranceData).forEach(([code, metrics]: [string, any]) => {
            base[`isr_${code}_count`] = metrics?.count;
            base[`isr_${code}_monthlyPremium`] = metrics?.monthlyPremium;
            base[`isr_${code}_firstPremium`] = metrics?.firstPremium;
            base[`isr_${code}_converted`] = metrics?.converted;
          });
        }
        return base;
      });
      setFlatData(flat);
      setTotalCount(flat.length);
    } catch (error) {
      console.error('Failed to fetch insurance status:', error);
    }
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter
            label="계약일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={flatData} title="보험사별현황" totalCount={totalCount} />
    </div>
  );
}
