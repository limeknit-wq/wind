import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';

const columns = [
  { key: 'headquartersCode', label: '본부', width: 80 }, { key: 'branchCode', label: '지사', width: 80 }, { key: 'subBranchCode', label: '지점', width: 80 },
  { key: 'insuranceCompanyCode', label: '보험사코드', width: 80 }, { key: 'insuranceCompanyType', label: '보험사구분', width: 60 },
  { key: 'productType', label: '상품구분', width: 70 }, { key: 'paymentStart', label: '납입시작', width: 60 }, { key: 'paymentEnd', label: '납입종료', width: 60 },
  { key: 'paymentCycle', label: '납입주기', width: 60 }, { key: 'productName', label: '상품명', width: 150 }, { key: 'paymentBasis', label: '지급기준', width: 70 },
  { key: 'startDate', label: '시작일자', width: 80 }, { key: 'endDate', label: '종료일자', width: 80 },
  { key: 'totalInstallments', label: '총지급회차', width: 65 }, { key: 'totalPaymentRate', label: '총지급율', width: 60 },
  { key: 'advancePaymentMonth', label: '선지급월', width: 55 }, { key: 'firstCommissionRate', label: '초회수수료율', width: 75 },
  ...Array.from({ length: 36 }, (_, i) => ({ key: `payRate${String(i+1).padStart(2,'0')}`, label: `${i+1}회차`, width: 50 })),
];

export default function CommissionRuleStandard() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [insuranceCompanyCode, setInsuranceCompanyCode] = useState('');

  const fetchData = useCallback(async () => {
    try {
      const res = await commissionApi.getRegulationStandard({
        storeCode: getStoreCode(orgValues),
        insuranceCompanyCode: insuranceCompanyCode || undefined,
      });
      const d = res.data;
      const items = Array.isArray(d) ? d : d.content ?? [];
      setData(items); setTotalCount(d.totalElements ?? items.length);
    } catch (e) { console.error('수수료규정(표준) 조회 실패', e); }
  }, [orgValues, insuranceCompanyCode]);

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <span className="filter-label">·보험사코드</span>
          <input type="text" className="form-control form-control-sm" style={{ width: 100 }} value={insuranceCompanyCode} onChange={e => setInsuranceCompanyCode(e.target.value)} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} totalCount={totalCount} title="수수료규정(표준)" pageSize={10000} />
    </div>
  );
}
