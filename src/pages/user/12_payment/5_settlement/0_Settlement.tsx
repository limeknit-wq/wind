import { useEffect, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter, DateRangeFilter } from '../../../../components/shared/FilterField';
import { paymentApi } from '../../../../api/12_payment';
import type { Settlement as SettlementType } from '../../../../types/payment';
import '../payment.css';

const STATUS_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '정산예정', value: '정산예정' },
  { label: '정산완료', value: '정산완료' },
];

const PG_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: 'KG이니시스', value: 'KG이니시스' },
  { label: '토스페이먼츠', value: '토스페이먼츠' },
  { label: 'NHN KCP', value: 'NHN KCP' },
];

const columns = [
  { key: '_no', label: 'NO', width: 50, align: 'center' as const },
  { key: 'settlementDate', label: '정산일자', width: 110 },
  { key: 'pgName', label: 'PG사', width: 130 },
  { key: 'count', label: '결제건수', width: 90, align: 'right' as const },
  { key: 'salesAmount', label: '매출금액(원)', width: 130, align: 'right' as const },
  { key: 'fee', label: 'PG수수료(원)', width: 130, align: 'right' as const },
  { key: 'netAmount', label: '정산금액(원)', width: 130, align: 'right' as const },
  { key: 'status', label: '상태', width: 90, align: 'center' as const },
];

function addRowNumbers(rows: SettlementType[]) {
  return rows.map((r, i) => ({ ...r, _no: i + 1 }));
}

export default function Settlement() {
  const [data, setData] = useState<SettlementType[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [filterPg, setFilterPg] = useState('');
  const [filterStatus, setFilterStatus] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');


  const fetchData = () => {
    paymentApi
      .getSettlements({
        pgName: filterPg || undefined,
        status: filterStatus || undefined,
        startDate: startDate ? startDate.replace(/-/g, '') : undefined,
        endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      })
      .then((res) => {
        const list = Array.isArray(res.data) ? res.data : [];
        setData(list);
        setTotalCount(list.length);
      })
      .catch(() => {
        setData([]);
        setTotalCount(0);
      });
  };

  useEffect(() => {
    fetchData();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const footerData = {
    settlementDate: '합계',
    count: data.reduce((s, d) => s + (d.count || 0), 0),
    salesAmount: data.reduce((s, d) => s + (d.salesAmount || 0), 0),
    fee: data.reduce((s, d) => s + (d.fee || 0), 0),
    netAmount: data.reduce((s, d) => s + (d.netAmount || 0), 0),
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <DateRangeFilter label="정산일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <SelectFilter label="PG사" value={filterPg} onChange={setFilterPg} options={PG_OPTIONS} />
          <SelectFilter label="상태" value={filterStatus} onChange={setFilterStatus} options={STATUS_OPTIONS} />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={addRowNumbers(data)}
        title="PG 정산 현황"
        totalCount={totalCount}
        footerData={data.length > 0 ? footerData : undefined}
        scrollable
      />
    </div>
  );
}
