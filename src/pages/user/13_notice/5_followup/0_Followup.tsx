import { useCallback, useEffect, useMemo, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter, TextFilter } from '../../../../components/shared/FilterField';
import { noticeApi } from '../../../../api/13_notice';
import type { FollowupType, NoticeFollowup } from '../../../../types/notice';
import { withComma } from '../utils/koreanAmount';
import { maskName } from '../utils/mask';
import '../13_notice.css';

const TYPE_LABEL: Record<FollowupType, string> = {
  returned: '반송',
  unfulfilled: '미이행',
  guaranteeClaim: '보증청구',
  legal: '법적조치',
};

const TYPE_FILTER_OPTIONS = [
  { label: '- 전체 -', value: '' },
  ...Object.entries(TYPE_LABEL).map(([value, label]) => ({ label, value })),
];

/** D-day 표시 + 색상 톤 */
function ddayCell(dDay: number | undefined) {
  if (dDay == null) return '';
  if (dDay < 0) return <span className="notice-dday over">D+{Math.abs(dDay)} (경과)</span>;
  if (dDay === 0) return <span className="notice-dday over">D-DAY</span>;
  if (dDay <= 3) return <span className="notice-dday near">D-{dDay}</span>;
  return <span className="notice-dday safe">D-{dDay}</span>;
}

const columns = [
  { key: '_no', label: 'NO', width: 50, align: 'center' as const },
  { key: 'docNumber', label: '문서번호', width: 130 },
  { key: 'title', label: '제목', width: 220, align: 'left' as const },
  { key: 'receiverName', label: '수신인', width: 90 },
  { key: '_type', label: '유형', width: 90, align: 'center' as const },
  { key: 'dueDate', label: '이행기한', width: 100 },
  { key: 'dDay', label: 'D-day', width: 100, align: 'center' as const, render: (v: number) => ddayCell(v) },
  { key: '_amount', label: '금액', width: 110, align: 'right' as const },
  { key: 'status', label: '진행상태', width: 110 },
  { key: 'nextAction', label: '다음 조치', width: 160, align: 'left' as const },
];

export default function Followup() {
  const [type, setType] = useState('');
  const [keyword, setKeyword] = useState('');
  const [list, setList] = useState<NoticeFollowup[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = useCallback(() => {
    noticeApi.getFollowups({
      type: type || undefined,
      keyword: keyword || undefined,
    }).then((res) => {
      const result = res.data as any;
      const arr = Array.isArray(result) ? result : (result?.content ?? []);
      setList(Array.isArray(arr) ? arr : []);
      setTotalCount(result?.totalElements ?? (Array.isArray(arr) ? arr.length : 0));
    }).catch(() => {
      setList([]);
      setTotalCount(0);
    });
  }, [type, keyword]);

  useEffect(() => {
    fetchData();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const stats = useMemo(() => {
    const s = { returned: 0, unfulfilled: 0, guaranteeClaim: 0, legal: 0, total: list.length };
    for (const f of list) {
      if (f.type in s) (s as any)[f.type] += 1;
    }
    return s;
  }, [list]);

  // 후속관리 대상은 모두 발송이 완료된 문서이므로 수신인 개인정보를 마스킹해 노출
  const rows = list.map((f, i) => ({
    ...f,
    _no: i + 1,
    receiverName: maskName(f.receiverName),
    _type: TYPE_LABEL[f.type] || f.type,
    _amount: f.amount != null ? withComma(f.amount) : '',
  }));

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <SelectFilter label="유형" value={type} onChange={setType} options={TYPE_FILTER_OPTIONS} />
          <TextFilter label="제목/수신인" value={keyword} onChange={setKeyword} placeholder="검색어" width={160} />
        </FilterRow>
      </FilterArea>

      <div className="notice-stat-cards mt-1">
        <div className="notice-stat-card">
          <div className="notice-stat-card-label">반송</div>
          <div className="notice-stat-card-value tone-danger">{stats.returned}</div>
        </div>
        <div className="notice-stat-card">
          <div className="notice-stat-card-label">미이행</div>
          <div className="notice-stat-card-value tone-warning">{stats.unfulfilled}</div>
        </div>
        <div className="notice-stat-card">
          <div className="notice-stat-card-label">보증청구</div>
          <div className="notice-stat-card-value tone-info">{stats.guaranteeClaim}</div>
        </div>
        <div className="notice-stat-card">
          <div className="notice-stat-card-label">법적조치</div>
          <div className="notice-stat-card-value tone-danger">{stats.legal}</div>
        </div>
        <div className="notice-stat-card">
          <div className="notice-stat-card-label">전체</div>
          <div className="notice-stat-card-value">{stats.total}</div>
        </div>
      </div>

      <div className="mt-2">
        <BasicTable
          columns={columns}
          data={rows}
          title="반송·미이행 후속관리"
          totalCount={totalCount}
          scrollable
        />
      </div>
    </div>
  );
}
