import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import BasicTable from '../../../components/shared/BasicTable';
import { DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { PROCESSING_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'salesDate', label: '매출일', width: 100 },
  { key: 'plannerCode', label: '설계사코드', width: 100 },
  { key: 'plannerName', label: '설계사명', width: 100 },
  { key: 'productName', label: '상품명', width: 200 },
  { key: 'customerName', label: '고객명', width: 100 },
  { key: 'amount', label: '금액', width: 120, align: 'right' as const },
  { key: 'status', label: '상태', width: 80 },
  { key: 'paymentDate', label: '결제일', width: 100 },
];

const dummyData = [
  { salesDate: '2026-04-01', plannerCode: 'P001', plannerName: '김설계', productName: '무배당 종신보험', customerName: '이고객', amount: '1,500,000', status: '완료', paymentDate: '2026-04-03' },
  { salesDate: '2026-04-03', plannerCode: 'P002', plannerName: '박설계', productName: '건강보험 플러스', customerName: '최고객', amount: '800,000', status: '처리중', paymentDate: '' },
  { salesDate: '2026-04-05', plannerCode: 'P003', plannerName: '이설계', productName: '연금저축보험', customerName: '정고객', amount: '2,000,000', status: '완료', paymentDate: '2026-04-07' },
  { salesDate: '2026-04-08', plannerCode: 'P004', plannerName: '최설계', productName: '변액유니버셜보험', customerName: '강고객', amount: '3,200,000', status: '접수', paymentDate: '' },
  { salesDate: '2026-04-10', plannerCode: 'P005', plannerName: '정설계', productName: '저축보험 스마트', customerName: '한고객', amount: '1,200,000', status: '완료', paymentDate: '2026-04-12' },
];

export default function DbSalesHistory() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [status, setStatus] = useState('');
  const [plannerName, setPlannerName] = useState('');

  const handleSearch = () => { /* noop */ };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <DateRangeFilter label="매출기간" />
          <SearchInput placeholder="설계사명" value={plannerName} onChange={setPlannerName} />
          <SelectFilter label="상태" options={PROCESSING_STATUS_OPTIONS} value={status} onChange={setStatus} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="DB매출 내역" totalCount={totalCount} />
    </div>
  );
}
