import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, SelectFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';

const tabs = ['환산', '환수', '성과'] as const;
type Tab = typeof tabs[number];

export default function CommissionRuleIncome() {
  const [activeTab, setActiveTab] = useState<Tab>('환산');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [insuranceCompanyCode, setInsuranceCompanyCode] = useState('');

  const fetchData = useCallback(async () => {
    try {
      const storeCode = getStoreCode(orgValues);
      const params = { storeCode, insuranceCompanyCode: insuranceCompanyCode || undefined };
      let res;
      if (activeTab === '환산') res = await commissionApi.getRegulationConversion(params);
      else if (activeTab === '환수') res = await commissionApi.getRegulationRefund(params);
      else res = await commissionApi.getRegulationPerformance({ storeCode });
      const d = res.data;
      const items = Array.isArray(d) ? d : d.content ?? [];
      setData(items); setTotalCount(d.totalElements ?? items.length);
    } catch (e) { console.error('수수료규정 조회 실패', e); }
  }, [activeTab, orgValues, insuranceCompanyCode]);

  const columns = activeTab === '환산'
    ? [
        { key: 'SEQ', label: 'SEQ', width: 50 }, { key: '본부명', label: '본부', width: 80 }, { key: '지사명', label: '지사', width: 80 }, { key: '지점명', label: '지점', width: 80 },
        { key: '보험사명', label: '보험사', width: 90 }, { key: '보험사구분', label: '구분', width: 50 }, { key: '상품구분', label: '상품구분', width: 70 },
        { key: '납입시작', label: '납입시작', width: 60 }, { key: '납입종료', label: '납입종료', width: 60 }, { key: '납입주기', label: '납입주기', width: 60 },
        { key: '상품명', label: '상품명', width: 150 }, { key: '지급기준', label: '지급기준', width: 70 },
        { key: '조정율', label: '조정율', width: 60 }, { key: '조정율2', label: '조정율2', width: 60 }, { key: '조정율3', label: '조정율3', width: 60 },
        { key: '시작일자', label: '시작일자', width: 80 }, { key: '종료일자', label: '종료일자', width: 80 }, { key: '등록자명', label: '등록자', width: 70 },
      ]
    : activeTab === '환수'
    ? [
        { key: 'SEQ', label: 'SEQ', width: 50 }, { key: '본부명', label: '본부', width: 80 }, { key: '지사명', label: '지사', width: 80 }, { key: '지점명', label: '지점', width: 80 },
        { key: '보험사명', label: '보험사', width: 90 }, { key: '상품구분', label: '상품구분', width: 70 }, { key: '직급명', label: '직급', width: 60 },
        { key: '시작일자', label: '시작일자', width: 80 }, { key: '종료일자', label: '종료일자', width: 80 }, { key: '지급구분', label: '지급구분', width: 60 },
        ...Array.from({ length: 23 }, (_, i) => ({ key: `환수율${i + 2}`, label: `${i + 2}월`, width: 50 })),
        { key: '비고', label: '비고', width: 100 }, { key: '등록자', label: '등록자', width: 70 },
      ]
    : [
        { key: 'SEQ', label: 'SEQ', width: 50 }, { key: '본부명', label: '본부', width: 80 }, { key: '지사명', label: '지사', width: 80 }, { key: '지점명', label: '지점', width: 80 },
        { key: '수수료명', label: '수수료명', width: 100 }, { key: '시작일자', label: '시작일자', width: 80 }, { key: '종료일자', label: '종료일자', width: 80 },
        { key: '시작구간', label: '시작구간', width: 60 }, { key: '종료구간', label: '종료구간', width: 60 }, { key: '지급구분', label: '지급구분', width: 60 },
        { key: '수수료율', label: '수수료율', width: 60 }, { key: '비고', label: '비고', width: 100 }, { key: '등록자명', label: '등록자', width: 70 },
      ];

  return (
    <div className="page-content">
      <div className="tab-bar" style={{ marginBottom: 8 }}>
        {tabs.map(t => (
          <button key={t} type="button" className={`tab-item${activeTab === t ? ' active' : ''}`} onClick={() => setActiveTab(t)}>{t}</button>
        ))}
      </div>
      <FilterArea onSearch={fetchData}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          {activeTab !== '성과' && (
            <>
              <span className="filter-label">·보험사코드</span>
              <input type="text" className="form-control form-control-sm" style={{ width: 100 }} value={insuranceCompanyCode} onChange={e => setInsuranceCompanyCode(e.target.value)} />
            </>
          )}
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} totalCount={totalCount} title={`수수료규정(수입기준) ${activeTab}`} pageSize={10000} />
    </div>
  );
}
