import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, SelectFilter, TextFilter, MonthFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: '_no', label: 'NO', width: 40, align: 'center' as const },
  { key: 'performanceMonth', label: '업적월', width: 70, align: 'center' as const },
  { key: 'insuranceCompanyName', label: '보험사', width: 100 },
  { key: 'sichaekType', label: '시책구분', width: 90 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractDate', label: '계약일자', width: 90 },
  { key: 'productName', label: '상품명', width: 150 },
  { key: 'contractorName', label: '계약자명', width: 80 },
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'premium', label: '보험료(원)', width: 100, align: 'right' as const },
  { key: 'convertedPremium', label: '환산보험료(원)', width: 110, align: 'right' as const },
  { key: 'sichaekRate', label: '시책율(%)', width: 80, align: 'right' as const },
  { key: 'sichaekAmount', label: '시책수입(원)', width: 110, align: 'right' as const },
  { key: 'remarks', label: '비고', width: 150 },
];

/* ── 행번호 부여 ── */
function addRowNumbers(rows: any[]): any[] {
  return rows.map((r, i) => ({ ...r, _no: i + 1 }));
}

/* ── 필터 옵션 ── */
const SICHAEK_TYPE_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '정기시책', value: '1' },
  { label: '특별시책', value: '2' },
  { label: '물품시책', value: '3' },
];

export default function SichaekIncome() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // 필터 상태
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [startMonth, setStartMonth] = useState('');
  const [endMonth, setEndMonth] = useState('');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [sichaekType, setSichaekType] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');

  const fetchData = () => {
    commissionApi.getSichaekIncome({
      storeCode: getStoreCode(orgValues),
      performanceMonth: startMonth ? startMonth.replace(/-/g, '') : undefined,
      performanceMonthTo: endMonth ? endMonth.replace(/-/g, '') : undefined,
      insuranceCompanyCode: insuranceCompany || undefined,
      sichaekType: sichaekType || undefined,
      policyNumber: policyNumber || undefined,
    }).then((res) => {
      const result = res.data as any;
      const list = result.content ?? result;
      setData(Array.isArray(list) ? list : []);
      setTotalCount(result.totalElements ?? (Array.isArray(list) ? list.length : 0));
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
          <MonthFilter label="업적년월" value={startMonth} onChange={setStartMonth} showQuickButtons />
          <MonthFilter label="~" value={endMonth} onChange={setEndMonth} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="보험사" value={insuranceCompany} onChange={setInsuranceCompany} options={ALL_INSURANCE_OPTIONS} />
          <SelectFilter label="시책구분" value={sichaekType} onChange={setSichaekType} options={SICHAEK_TYPE_OPTIONS} />
          <TextFilter label="증권번호" value={policyNumber} onChange={setPolicyNumber} />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={addRowNumbers(data)}
        title="시책 수입 (건별)"
        totalCount={totalCount}
      />
    </div>
  );
}
