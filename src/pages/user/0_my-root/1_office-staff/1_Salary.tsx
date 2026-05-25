import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import { DateRangeFilter } from '../../../../components/shared/FilterField';
import BasicTable from '../../../../components/shared/BasicTable';

const columns = [
  { key: 'payMonth', label: '지급년월', width: 120 },
  { key: 'basicPayTotal', label: '기본지급합계', width: 140 },
  { key: 'deductTotal', label: '공제합계', width: 140 },
  { key: 'netPay', label: '차인지급액', width: 140 },
  { key: 'detail', label: '상세보기', width: 80 },
];

const footerData: Record<string, any> = {
  payMonth: '합계',
  basicPayTotal: 0,
  deductTotal: 0,
  netPay: 0,
  detail: '',
};

export default function Salary() {
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');

  const handleSearch = () => {
    // Mock search
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <DateRangeFilter
            label="지급년월"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            showQuickButtons
          />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={[]}
        footerData={footerData}
        title="내근 급여(본인) 내역"
        totalCount={0}
      />
    </div>
  );
}
