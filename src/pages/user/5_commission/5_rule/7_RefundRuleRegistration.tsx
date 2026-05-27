import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';

const columns = [
  { key: 'SEQ', label: 'SEQ', width: 50 },
  { key: '본부명', label: '본부', width: 80 }, { key: '지사명', label: '지사', width: 80 }, { key: '지점명', label: '지점', width: 80 },
  { key: '보험사명', label: '보험사', width: 90 }, { key: '보험사구분', label: '구분', width: 50 },
  { key: '상품구분', label: '상품구분', width: 70 }, { key: '직급명', label: '직급', width: 60 },
  { key: '시작일자', label: '시작일자', width: 80 }, { key: '종료일자', label: '종료일자', width: 80 }, { key: '지급구분', label: '지급구분', width: 60 },
  ...Array.from({ length: 35 }, (_, i) => ({ key: `환수율${i + 2}`, label: `${i + 2}월`, width: 48 })),
  { key: '비고', label: '비고', width: 100 }, { key: '등록자', label: '등록자', width: 70 },
];

export default function RefundRuleRegistration() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [insuranceCompanyCode, setInsuranceCompanyCode] = useState('');

  const fetchData = useCallback(async () => {
    try {
      const res = await commissionApi.getRefundStd({
        storeCode: getStoreCode(orgValues),
        insuranceCompanyCode: insuranceCompanyCode || undefined,
      });
      const d = res.data;
      const items = Array.isArray(d) ? d : d.content ?? [];
      setData(items); setTotalCount(d.totalElements ?? items.length);
    } catch (e) { console.error('환수규정(표준) 조회 실패', e); }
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
      <BasicTable columns={columns} data={data} totalCount={totalCount} title="환수규정등록(표준)" pageSize={10000} />
    </div>
  );
}
