import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { generateYearMonthOptions } from '../../../../constants/options';

const columns = [
  { key: 'serialNumber', label: '일련번호', width: 80 },
  { key: 'payment', label: '지급년월', width: 80 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'name', label: '소득자명', width: 80 },
  { key: 'headquartersCode', label: '본부', width: 80 },
  { key: 'branchCode', label: '지사', width: 80 },
  { key: 'subBranchCode', label: '지점', width: 80 },
  { key: 'residentNumber', label: '주민번호', width: 100 },
  { key: 'rate', label: '세율', width: 60 },
  { key: 'incomeAmount', label: '소득액', width: 100, align: 'right' as const },
  { key: 'incomeTax', label: '소득세', width: 100, align: 'right' as const },
  { key: 'incomeTaxAlt', label: '지방소득세', width: 100, align: 'right' as const },
  { key: 'paymentAmount', label: '차인지급액', width: 100, align: 'right' as const },
];

export default function BusinessIncomeDeclaration() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [payment, setPayment] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    commissionApi.getBusinessIncomeDeclaration({
      payment: payment || undefined,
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
          <SelectFilter label="지급년월" value={payment} onChange={setPayment} options={yearMonthOptions} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="사업소득 지급명세서제출" totalCount={totalCount} />
    </div>
  );
}
