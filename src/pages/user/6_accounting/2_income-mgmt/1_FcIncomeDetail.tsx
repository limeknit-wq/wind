import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter , getStoreCode } from '../../../../components/shared/FilterField';
import { accountingApi } from '../../../../api/6_accounting';
import { generateYearMonthOptions } from '../../../../constants/options';

const columns = [
  { key: 'payYymm', label: '급여년월', width: 80 },
  { key: 'noEmp', label: '사원코드', width: 80 },
  { key: 'nmKorname', label: '사원명', width: 80 },
  { key: 'cdJobres', label: '직급코드', width: 80 },
  { key: 'baseSalary', label: '기본급', width: 100, align: 'right' as const },
  { key: 'payMeals', label: '식대', width: 80, align: 'right' as const },
  { key: 'payCar', label: '차량비', width: 80, align: 'right' as const },
  { key: 'payTotal', label: '지급총액', width: 100, align: 'right' as const },
  { key: 'taxWork', label: '소득세', width: 90, align: 'right' as const },
  { key: 'taxJumin', label: '주민세', width: 90, align: 'right' as const },
  { key: 'insMedical', label: '건강보험', width: 90, align: 'right' as const },
  { key: 'insTreatment', label: '요양보험', width: 90, align: 'right' as const },
  { key: 'insPension', label: '국민연금', width: 90, align: 'right' as const },
  { key: 'insWork', label: '고용보험', width: 90, align: 'right' as const },
  { key: 'deductTotal', label: '공제합계', width: 100, align: 'right' as const },
  { key: 'payTakehome', label: '실수령액', width: 100, align: 'right' as const },
  { key: 'remark', label: '비고', width: 120 },
];

export default function FcIncomeDetail() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [payYymm, setPayYymm] = useState('');
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    accountingApi.getSalaryPay({
      storeCode: getStoreCode(orgValues),
      payYymm: payYymm || undefined,
      cdDept: orgValues[0] || undefined,
      headquartersCode: orgValues[1] || undefined,
      branchCode: orgValues[2] || undefined,
      subBranchCode: orgValues[3] || undefined,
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
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <SelectFilter label="급여년월" value={payYymm} onChange={setPayYymm} options={yearMonthOptions} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="FC소득내역" totalCount={totalCount} />
    </div>
  );
}
