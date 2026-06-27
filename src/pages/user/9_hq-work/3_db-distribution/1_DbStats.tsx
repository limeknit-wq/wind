import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, SelectFilter, DateRangeFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { dbApi } from '../../../../api/14_db';

const columns = [
  { key: '_no', label: 'NO', width: 40, align: 'center' as const },
  { key: 'orgName', label: '조직명', width: 160 },
  { key: 'dbType', label: 'DB구분', width: 90 },
  { key: 'distributionCount', label: '분배건수', width: 100, align: 'right' as const },
  { key: 'contactedCount', label: '접촉건수', width: 100, align: 'right' as const },
  { key: 'contractCount', label: '계약건수', width: 100, align: 'right' as const },
  { key: 'pendingCount', label: '미처리건수', width: 100, align: 'right' as const },
  { key: 'contactRate', label: '접촉률(%)', width: 100, align: 'right' as const },
  { key: 'contractRate', label: '계약률(%)', width: 100, align: 'right' as const },
];

/* ── 행번호 부여 ── */
function addRowNumbers(rows: any[]): any[] {
  return rows.map((r, i) => ({ ...r, _no: i + 1 }));
}

/* ── 필터 옵션 ── */
const DB_TYPE_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: 'TM', value: 'TM' },
  { label: '온라인', value: 'ON' },
  { label: '제휴', value: 'PT' },
  { label: '기타', value: 'ETC' },
];

const ORG_CRITERIA_OPTIONS = [
  { label: '사업단', value: 'businessUnit' },
  { label: '본부', value: 'headquarters' },
  { label: '지점', value: 'branch' },
];

const NUMERIC_KEYS = ['distributionCount', 'contactedCount', 'contractCount', 'pendingCount'] as const;

export default function DbStats() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // 필터 상태
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [dbType, setDbType] = useState('');
  const [orgCriteria, setOrgCriteria] = useState('businessUnit');

  const fetchData = () => {
    dbApi.getDbStats({
      storeCode: getStoreCode(orgValues),
      startDate: startDate ? startDate.replace(/-/g, '') : undefined,
      endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      dbType: dbType || undefined,
      orgCriteria: orgCriteria || undefined,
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

  const footerData = useMemo(() => {
    if (data.length === 0) return undefined;
    const footer: Record<string, any> = { orgName: '합계' };
    for (const key of NUMERIC_KEYS) {
      footer[key] = data.reduce((s: number, r: any) => s + (Number(r[key]) || 0), 0);
    }
    return footer;
  }, [data]);

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="분배기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="DB구분" value={dbType} onChange={setDbType} options={DB_TYPE_OPTIONS} />
          <SelectFilter label="집계기준" value={orgCriteria} onChange={setOrgCriteria} options={ORG_CRITERIA_OPTIONS} />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={addRowNumbers(data)}
        title="DB 통계/분배현황"
        totalCount={totalCount}
        footerData={footerData}
      />
    </div>
  );
}
