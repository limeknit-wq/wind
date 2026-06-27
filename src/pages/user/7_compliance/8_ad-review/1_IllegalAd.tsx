import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import {
  OrgFilter, SelectFilter, TextFilter, DateRangeFilter, getStoreCode,
} from '../../../../components/shared/FilterField';
import { complianceApi, type IllegalAd } from '../../../../api/7_compliance';
import './ad-review.css';

/* ── 위반유형 ── */
const VIOLATION_TYPE_OPTIONS = [
  { value: '', label: '전체' },
  { value: '미심의광고', label: '미심의광고' },
  { value: '허위과장', label: '허위·과장' },
  { value: '비교광고위반', label: '비교광고위반' },
  { value: '명의도용', label: '명의도용' },
  { value: '무자격모집', label: '무자격모집' },
  { value: '기타', label: '기타' },
];

/* ── 위반등급 ── */
const SEVERITY_OPTIONS = [
  { value: '', label: '전체' },
  { value: '경미', label: '경미' },
  { value: '중대', label: '중대' },
  { value: '심각', label: '심각' },
];

/* ── 조치상태 ── */
const ACTION_STATUS_OPTIONS = [
  { value: '', label: '전체' },
  { value: '미조치', label: '미조치' },
  { value: '조치중', label: '조치중' },
  { value: '완료', label: '완료' },
];

function severityBadgeClass(level: string): string {
  switch (level) {
    case '심각': return 'adr-badge adr-badge--danger';
    case '중대': return 'adr-badge adr-badge--warning';
    case '경미': return 'adr-badge adr-badge--info';
    default: return 'adr-badge adr-badge--neutral';
  }
}

function actionBadgeClass(status: string): string {
  switch (status) {
    case '완료': return 'adr-badge adr-badge--success';
    case '조치중': return 'adr-badge adr-badge--warning';
    case '미조치': return 'adr-badge adr-badge--danger';
    default: return 'adr-badge adr-badge--neutral';
  }
}

const columns = [
  { key: 'detectDate', label: '적발일', width: 100 },
  { key: 'adTitle', label: '광고물명', width: 200, align: 'left' as const },
  { key: 'channel', label: '적발경로', width: 130 },
  { key: 'violationType', label: '위반유형', width: 110 },
  {
    key: 'severity',
    label: '위반등급',
    width: 90,
    render: (v: string) => <span className={severityBadgeClass(v)}>{v || '-'}</span>,
  },
  { key: 'agentName', label: '관련설계사', width: 100 },
  { key: 'storeName', label: '소속', width: 120 },
  {
    key: 'actionStatus',
    label: '조치상태',
    width: 90,
    render: (v: string) => <span className={actionBadgeClass(v)}>{v || '-'}</span>,
  },
  { key: 'actionType', label: '조치내용', width: 110 },
  { key: 'actionDate', label: '조치일', width: 100 },
  { key: 'remarks', label: '비고', width: 160, align: 'left' as const },
];

export default function IllegalAd() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [violationType, setViolationType] = useState('');
  const [severity, setSeverity] = useState('');
  const [actionStatus, setActionStatus] = useState('');
  const [keyword, setKeyword] = useState('');
  const [startDate, setStartDate] = useState('2000-01-01');
  const [endDate, setEndDate] = useState('9999-12-31');

  const [data, setData] = useState<IllegalAd[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = useCallback(async () => {
    try {
      const res = await complianceApi.getIllegalAds({
        storeCode: getStoreCode(orgValues),
        violationType: violationType || undefined,
        severity: severity || undefined,
        actionStatus: actionStatus || undefined,
        keyword: keyword || undefined,
        startDate: startDate || undefined,
        endDate: endDate || undefined,
      });
      const list = Array.isArray(res.data) ? res.data : [];
      setData(list);
      setTotalCount(list.length);
    } catch {
      setData([]);
      setTotalCount(0);
    }
  }, [orgValues, violationType, severity, actionStatus, keyword, startDate, endDate]);

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <SelectFilter label="위반유형" options={VIOLATION_TYPE_OPTIONS} value={violationType} onChange={setViolationType} />
          <SelectFilter label="위반등급" options={SEVERITY_OPTIONS} value={severity} onChange={setSeverity} />
          <SelectFilter label="조치상태" options={ACTION_STATUS_OPTIONS} value={actionStatus} onChange={setActionStatus} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="적발일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
          <TextFilter label="검색어" value={keyword} onChange={setKeyword} placeholder="광고물명/설계사" />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={data}
        title="불법광고 적발·조치 현황"
        totalCount={totalCount}
      />
    </div>
  );
}
