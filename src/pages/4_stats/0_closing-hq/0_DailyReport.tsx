
import { useState, useEffect } from 'react';
import { statsApi } from '../../../api/4_stats';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, RadioFilter, CheckboxFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';

const upperColumns = [
  { key: 'division', label: '사업단' },
  { key: 'headquarters', label: '본부' },
  { key: 'branch', label: '지점' },
  { key: 'center', label: '센터(팀)' },
  { key: 'team', label: '팀' },
  { key: 'agentName', label: '사원명' },
  // 전체
  { key: 'totalCount', label: '전체-건수' },
  { key: 'totalMonthlyPremium', label: '전체-월납화보험료' },
  { key: 'totalPremium', label: '전체-보험료' },
  { key: 'totalConverted', label: '전체-환산' },
  { key: 'totalAdjustedConverted', label: '전체-조정환산' },
  // 보장
  { key: 'protectionCount', label: '보장-건수' },
  { key: 'protectionMonthlyPremium', label: '보장-월납화보험료' },
  { key: 'protectionPremium', label: '보장-보험료' },
  // 저축
  { key: 'savingsCount', label: '저축-건수' },
  { key: 'savingsMonthlyPremium', label: '저축-월납화보험료' },
  { key: 'savingsPremium', label: '저축-보험료' },
  // 장기
  { key: 'longTermCount', label: '장기-건수' },
  { key: 'longTermMonthlyPremium', label: '장기-월납화보험료' },
];

const lowerColumns = [
  { key: 'policyNo', label: '증권번호' },
  { key: 'collectorName', label: '수금사원명' },
  { key: 'insurerName', label: '보험사명' },
  { key: 'productName', label: '상품명' },
  { key: 'productType', label: '상품종류' },
  { key: 'monthlyPremium', label: '월납화보험료' },
  { key: 'paidPremium', label: '납입보험료' },
  { key: 'convertedPremium', label: '환산보험료' },
  { key: 'adjustedConverted', label: '조정환산액' },
  { key: 'paymentMethod', label: '납입방법' },
  { key: 'contractDate', label: '계약일자' },
  { key: 'expiryDate', label: '만기일자' },
  { key: 'contractStatus', label: '계약상태' },
  { key: 'contractor', label: '계약자' },
  { key: 'division', label: '사업단' },
  { key: 'headquarters', label: '본부' },
];

export default function DailyReport() {
  const [upperData, setUpperData] = useState<any[]>([]);
  const [upperTotalCount, setUpperTotalCount] = useState(0);
  const [lowerData, setLowerData] = useState<any[]>([]);
  const [lowerTotalCount, setLowerTotalCount] = useState(0);

  const fetchData = async () => {
    try {
      const res = await statsApi.getDailyReport();
      const list = res.data || [];
      setUpperData(list);
      setUpperTotalCount(list.length);
      setLowerData(list);
      setLowerTotalCount(list.length);
    } catch (error) {
      console.error('Failed to fetch daily report:', error);
    }
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="계약일자" quickButtons={['당월', '전월', '전전월', '전체']} />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="조직레벨" options={['사업단', '본부', '지점', '센터(팀)', '팀', 'FC']} />
          <RadioFilter label="계약구분" options={['전체', '장기', '일반']} />
          <CheckboxFilter label="월납" />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="보험사" options={['전체', '생보', '손보']} />
          <SelectFilter label="보험사" />
          <SearchInput placeholder="사원" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={upperColumns} data={upperData} title="영업일보(인별,조직) - 요약" totalCount={upperTotalCount} />
      <DataTable columns={lowerColumns} data={lowerData} title="영업일보(인별,조직) - 상세" totalCount={lowerTotalCount} />
    </div>
  );
}
