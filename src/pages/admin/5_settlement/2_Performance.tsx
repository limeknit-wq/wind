import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { MonthFilter, OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'businessUnit', label: '사업단', width: 100 },
  { key: 'branch', label: '지점', width: 100 },
  { key: 'plannerCode', label: '설계사코드', width: 100 },
  { key: 'plannerName', label: '설계사명', width: 100 },
  { key: 'contractCount', label: '계약건수', width: 80, align: 'right' as const },
  { key: 'totalPremium', label: '총보험료', width: 120, align: 'right' as const },
  { key: 'commission', label: '수수료', width: 120, align: 'right' as const },
];

const dummyData = [
  { businessUnit: '1사업단', branch: '강남지점', plannerCode: 'P001', plannerName: '김설계', contractCount: 12, totalPremium: '15,200,000', commission: '1,520,000' },
  { businessUnit: '1사업단', branch: '서초지점', plannerCode: 'P002', plannerName: '박설계', contractCount: 8, totalPremium: '9,800,000', commission: '980,000' },
  { businessUnit: '2사업단', branch: '분당지점', plannerCode: 'P003', plannerName: '이설계', contractCount: 15, totalPremium: '22,500,000', commission: '2,250,000' },
  { businessUnit: '2사업단', branch: '수원지점', plannerCode: 'P004', plannerName: '최설계', contractCount: 6, totalPremium: '7,400,000', commission: '740,000' },
  { businessUnit: '3사업단', branch: '인천지점', plannerCode: 'P005', plannerName: '정설계', contractCount: 10, totalPremium: '13,600,000', commission: '1,360,000' },
];

const footerData: Record<string, any> = {
  businessUnit: '합계',
  branch: '',
  plannerCode: '',
  plannerName: '',
  contractCount: 51,
  totalPremium: '68,500,000',
  commission: '6,850,000',
};

export default function Performance() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [month, setMonth] = useState('');
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);

  const handleSearch = () => { /* noop */ };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <MonthFilter label="조회월" value={month} onChange={setMonth} />
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="실적 조회"
        totalCount={totalCount}
        footerData={footerData}
      />
    </div>
  );
}
