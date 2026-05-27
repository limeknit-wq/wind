import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';

const columns = [
  { key: 'serialNumber', label: '일련번호', width: 70 },
  { key: 'storeCode', label: '점포코드', width: 80 },
  { key: 'colUnnamed', label: '적용년월시작', width: 90 },
  { key: 'colUnnamed2', label: '적용년월종료', width: 90 },
  { key: 'category', label: '구분', width: 70 },
  { key: 'grade', label: '등급타입', width: 70 },
  { key: 'colUnnamed3', label: '업적구간시작', width: 85 },
  { key: 'colUnnamed4', label: '업적구간종료', width: 85 },
  { key: 'paymentRate', label: '지급율', width: 70 },
  { key: 'amount', label: '금액', width: 80 },
  { key: 'registrar', label: '등록자', width: 70 },
  { key: 'registerDate', label: '등록일자', width: 130 },
];

export default function CommissionOVOrg() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);

  const fetchData = useCallback(async () => {
    try {
      const res = await commissionApi.getOvOrg({ storeCode: getStoreCode(orgValues) });
      const d = res.data;
      const items = Array.isArray(d) ? d : d.content ?? [];
      setData(items); setTotalCount(d.totalElements ?? items.length);
    } catch (e) { console.error('OV조직등록 조회 실패', e); }
  }, [orgValues]);

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} totalCount={totalCount} title="수수료OV조직등록(표준)" pageSize={10000} />
    </div>
  );
}
