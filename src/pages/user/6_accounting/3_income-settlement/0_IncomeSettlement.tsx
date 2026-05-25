import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter, TextFilter } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { generateYearMonthOptions } from '../../../../constants/options';

const columns = [
  { key: 'performanceMonth', label: '업적년월', width: 80 },
  { key: 'storeCode', label: '점포코드', width: 80 },
  { key: 'serialNumber', label: '일련번호', width: 80 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'installment', label: '회차', width: 60, align: 'right' as const },
  { key: 'insuranceCompanyCode', label: '보험사코드', width: 90 },
  { key: 'contractManager', label: '계약관리자', width: 100 },
  { key: 'contractTypeInfo', label: '계약구분정보', width: 120 },
  { key: 'contractDetailInfo', label: '계약상세정보', width: 150 },
  { key: 'amount', label: '금액', width: 120, align: 'right' as const },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function IncomeSettlement() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const [storeCode, setStoreCode] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    commissionApi.getSettlement({
      performanceMonth: performanceMonth || undefined,
      storeCode: storeCode || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? [];
      setData(items);
      setTotalCount(items.length);
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <SelectFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} options={yearMonthOptions} />
          <TextFilter label="점포코드" value={storeCode} onChange={setStoreCode} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="소득정산" totalCount={totalCount} />
    </div>
  );
}
