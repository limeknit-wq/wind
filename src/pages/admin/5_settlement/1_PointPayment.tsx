import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import BasicTable from '../../../components/shared/BasicTable';
import { DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { POINT_TYPE_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'paymentDate', label: '지급일', width: 100 },
  { key: 'plannerCode', label: '설계사코드', width: 100 },
  { key: 'plannerName', label: '설계사명', width: 100 },
  { key: 'pointType', label: '포인트유형', width: 120 },
  { key: 'amount', label: '금액', width: 120, align: 'right' as const },
  { key: 'description', label: '내용', width: 200 },
  { key: 'status', label: '상태', width: 80 },
];

const dummyData = [
  { paymentDate: '2026-04-01', plannerCode: 'P001', plannerName: '김설계', pointType: '실적포인트', amount: '50,000', description: '4월 실적 달성 보상', status: '지급완료' },
  { paymentDate: '2026-04-03', plannerCode: 'P002', plannerName: '박설계', pointType: '교육포인트', amount: '30,000', description: '법정교육 이수 보상', status: '지급완료' },
  { paymentDate: '2026-04-05', plannerCode: 'P003', plannerName: '이설계', pointType: '이벤트포인트', amount: '100,000', description: '봄맞이 이벤트 당첨', status: '지급대기' },
  { paymentDate: '2026-04-07', plannerCode: 'P004', plannerName: '최설계', pointType: '차감', amount: '-20,000', description: '포인트 환급 차감', status: '지급완료' },
  { paymentDate: '2026-04-10', plannerCode: 'P005', plannerName: '정설계', pointType: '실적포인트', amount: '80,000', description: '분기 우수 실적 보상', status: '지급대기' },
];

export default function PointPayment() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [pointType, setPointType] = useState('');
  const [plannerName, setPlannerName] = useState('');

  const handleSearch = () => { /* noop */ };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <DateRangeFilter label="지급기간" />
          <SelectFilter label="포인트유형" options={POINT_TYPE_OPTIONS} value={pointType} onChange={setPointType} />
          <SearchInput placeholder="설계사명" value={plannerName} onChange={setPlannerName} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="포인트 지급내역" totalCount={totalCount} />
    </div>
  );
}
