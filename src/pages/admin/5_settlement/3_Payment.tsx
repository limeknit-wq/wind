import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import BasicTable from '../../../components/shared/BasicTable';
import { DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { PAYMENT_TYPE_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'paymentDate', label: '지급일', width: 100 },
  { key: 'plannerCode', label: '설계사코드', width: 100 },
  { key: 'plannerName', label: '설계사명', width: 100 },
  { key: 'businessUnit', label: '사업단', width: 100 },
  { key: 'paymentType', label: '지급유형', width: 100 },
  { key: 'grossAmount', label: '지급액', width: 120, align: 'right' as const },
  { key: 'tax', label: '세금', width: 100, align: 'right' as const },
  { key: 'netAmount', label: '실지급액', width: 120, align: 'right' as const },
  { key: 'status', label: '상태', width: 80 },
];

const dummyData = [
  { paymentDate: '2026-04-01', plannerCode: 'P001', plannerName: '김설계', businessUnit: '1사업단', paymentType: 'DB수수료', grossAmount: '2,500,000', tax: '250,000', netAmount: '2,250,000', status: '지급완료' },
  { paymentDate: '2026-04-01', plannerCode: 'P002', plannerName: '박설계', businessUnit: '2사업단', paymentType: '성과급', grossAmount: '1,800,000', tax: '180,000', netAmount: '1,620,000', status: '지급완료' },
  { paymentDate: '2026-04-05', plannerCode: 'P003', plannerName: '이설계', businessUnit: '1사업단', paymentType: '포인트환급', grossAmount: '500,000', tax: '50,000', netAmount: '450,000', status: '지급대기' },
  { paymentDate: '2026-04-10', plannerCode: 'P004', plannerName: '최설계', businessUnit: '3사업단', paymentType: 'DB수수료', grossAmount: '3,100,000', tax: '310,000', netAmount: '2,790,000', status: '지급대기' },
  { paymentDate: '2026-04-10', plannerCode: 'P005', plannerName: '정설계', businessUnit: '2사업단', paymentType: '기타', grossAmount: '400,000', tax: '40,000', netAmount: '360,000', status: '지급완료' },
];

export default function Payment() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [paymentType, setPaymentType] = useState('');
  const [plannerName, setPlannerName] = useState('');

  const handleSearch = () => { /* noop */ };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <DateRangeFilter label="정산기간" />
          <SelectFilter label="지급유형" options={PAYMENT_TYPE_OPTIONS} value={paymentType} onChange={setPaymentType} />
          <SearchInput placeholder="설계사명" value={plannerName} onChange={setPlannerName} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="정산 내역" totalCount={totalCount} />
    </div>
  );
}
