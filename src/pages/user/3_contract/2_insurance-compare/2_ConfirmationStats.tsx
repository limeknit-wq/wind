import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, SelectFilter, DateRangeFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { contractApi } from '../../../../api/3_contract';

const columns = [
  { key: '_no', label: 'NO', width: 40, align: 'center' as const },
  { key: 'orgName', label: '조직명', width: 160 },
  { key: 'lifeCount', label: '생보(건)', width: 100, align: 'right' as const },
  { key: 'nonLifeCount', label: '손보(건)', width: 100, align: 'right' as const },
  { key: 'totalCount', label: '합계(건)', width: 100, align: 'right' as const },
  { key: 'matchedCount', label: '매칭완료(건)', width: 110, align: 'right' as const },
  { key: 'unmatchedCount', label: '미매칭(건)', width: 100, align: 'right' as const },
  { key: 'printedCount', label: '출력(건)', width: 100, align: 'right' as const },
  { key: 'matchRate', label: '매칭률(%)', width: 100, align: 'right' as const },
];

/* ── 행번호 부여 ── */
function addRowNumbers(rows: any[]): any[] {
  return rows.map((r, i) => ({ ...r, _no: i + 1 }));
}

/* ── 필터 옵션 ── */
const INSURANCE_TYPE_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '생보', value: 'L' },
  { label: '손보', value: 'N' },
];

const ORG_CRITERIA_OPTIONS = [
  { label: '사업단', value: 'businessUnit' },
  { label: '본부', value: 'headquarters' },
  { label: '지점', value: 'branch' },
];

const NUMERIC_KEYS = ['lifeCount', 'nonLifeCount', 'totalCount', 'matchedCount', 'unmatchedCount', 'printedCount'] as const;

export default function ConfirmationStats() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // 필터 상태
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [insuranceType, setInsuranceType] = useState('');
  const [orgCriteria, setOrgCriteria] = useState('businessUnit');

  const fetchData = () => {
    contractApi.getConfirmationStats({
      storeCode: getStoreCode(orgValues),
      startDate: startDate ? startDate.replace(/-/g, '') : undefined,
      endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      insuranceType: insuranceType || undefined,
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
          <OrgFilter values={orgValues} onChange={setOrgValues} label="영업조직" />
          <DateRangeFilter label="신청기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="보종" value={insuranceType} onChange={setInsuranceType} options={INSURANCE_TYPE_OPTIONS} />
          <SelectFilter label="집계기준" value={orgCriteria} onChange={setOrgCriteria} options={ORG_CRITERIA_OPTIONS} />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={addRowNumbers(data)}
        title="확인서 통계"
        totalCount={totalCount}
        footerData={footerData}
      />
    </div>
  );
}
