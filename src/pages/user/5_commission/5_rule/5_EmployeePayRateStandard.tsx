import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, RadioFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';
import { commissionApi } from '../../../../api/5_commission';

const columns = [
  { key: 'headquartersCode', label: '본부', width: 80 }, { key: 'branchCode', label: '지사', width: 80 },
  { key: 'subBranchCode', label: '지점', width: 80 }, { key: 'teamCode', label: '팀', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 80 }, { key: 'insuranceCompanyCode', label: '보험사코드', width: 80 },
  { key: 'insuranceCompanyType', label: '보험사구분', width: 60 }, { key: 'productType', label: '상품보종', width: 70 },
  { key: 'paymentBasis', label: '지급기준', width: 70 }, { key: 'commissionPosition', label: '수수료직급', width: 70 },
  { key: 'startDate', label: '시작일자', width: 80 }, { key: 'endDate', label: '종료일자', width: 80 },
  { key: 'totalInstallments', label: '총지급회차', width: 65 }, { key: 'advancePaymentMonth', label: '선지급월', width: 55 },
  { key: 'firstPaymentBasis', label: '초회지급기준', width: 80 }, { key: 'adjustmentRateBasis', label: '조정율기준', width: 70 },
  { key: 'insurerRuleApplyYn', label: '보험사규정적용', width: 80 },
  ...Array.from({ length: 60 }, (_, i) => ({ key: `payRate${String(i+1).padStart(2,'0')}`, label: `${i+1}회차`, width: 48 })),
];

export default function EmployeePayRateStandard() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [employeeCode, setEmployeeCode] = useState('');
  const [insuranceType, setInsuranceType] = useState('');
  const [productType, setProductType] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const fetchData = useCallback(async () => {
    try {
      const res = await commissionApi.getEmployeePayRateStd({
        storeCode: getStoreCode(orgValues),
        employeeCode: employeeCode || undefined,
        insuranceCompanyType: insuranceType || undefined,
        productType: productType || undefined,
      });
      const d = res.data;
      const items = Array.isArray(d) ? d : d.content ?? [];
      setData(items); setTotalCount(d.totalElements ?? items.length);
    } catch (e) { console.error('사원지급율(표준) 조회 실패', e); }
  }, [orgValues, employeeCode, insuranceType, productType]);

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <span className="filter-label">·사원</span>
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="·보험사" name="insuranceType" value={insuranceType} onChange={setInsuranceType}
            options={[{ label: '전체', value: '' }, { label: '생보', value: '생보' }, { label: '손보', value: '손보' }]} />
          <RadioFilter label="·보종" name="productType" value={productType} onChange={setProductType}
            options={[{ label: '전체', value: '' }, { label: '장기', value: '장기' }, { label: '일반', value: '일반' }, { label: '자동차', value: '자동차' }]} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} totalCount={totalCount} title="사원지급율등록(표준)" pageSize={10000} />
      <EmployeeSearchDialog open={employeeDialogOpen} onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => { setEmployeeCode(emp.employeeCode); }} title="사원 선택" />
    </div>
  );
}
