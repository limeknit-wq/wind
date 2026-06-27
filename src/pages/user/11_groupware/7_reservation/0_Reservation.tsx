import { useEffect, useMemo, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter, DateFilter } from '../../../../components/shared/FilterField';
import FormTable from '../../../../components/shared/FormTable';
import { FormInput, FormSelect, FormDate } from '../../../../components/shared/FormField';
import { groupwareApi, type Resource } from '../../../../api/11_groupware';

const RESOURCE_TYPE_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '회의실', value: '회의실' },
  { label: '차량', value: '차량' },
  { label: '장비', value: '장비' },
];

/** 08:00 ~ 20:00, 30분 단위 시간 옵션 */
const TIME_OPTIONS = (() => {
  const opts: { label: string; value: string }[] = [];
  for (let h = 8; h <= 20; h++) {
    for (const m of ['00', '30']) {
      const v = `${String(h).padStart(2, '0')}:${m}`;
      opts.push({ label: v, value: v });
    }
  }
  return opts;
})();

const columns = [
  { key: '_no', label: 'NO', width: 50, align: 'center' as const },
  { key: 'resourceType', label: '자원구분', width: 90, align: 'center' as const },
  { key: 'resourceName', label: '자원명', width: 160, align: 'left' as const },
  { key: 'date', label: '예약일', width: 110, align: 'center' as const },
  { key: 'startTime', label: '시작', width: 80, align: 'center' as const },
  { key: 'endTime', label: '종료', width: 80, align: 'center' as const },
  { key: 'reserverName', label: '예약자', width: 90, align: 'center' as const },
  { key: 'purpose', label: '사용목적', width: 240, align: 'left' as const },
  { key: 'status', label: '상태', width: 80, align: 'center' as const },
];

function today(): string {
  const d = new Date();
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
}

export default function Reservation() {
  const [resources, setResources] = useState<Resource[]>([]);

  // 예약 등록 폼 상태
  const [resType, setResType] = useState('회의실');
  const [resourceId, setResourceId] = useState('');
  const [date, setDate] = useState(today());
  const [startTime, setStartTime] = useState('09:00');
  const [endTime, setEndTime] = useState('10:00');
  const [purpose, setPurpose] = useState('');
  const [saving, setSaving] = useState(false);

  // 현황 필터
  const [filterType, setFilterType] = useState('');
  const [filterDate, setFilterDate] = useState(today());
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const loadResources = () => {
    groupwareApi.getResources()
      .then((res) => {
        const list = res.data as any;
        setResources(Array.isArray(list) ? list : (list?.content ?? []));
      })
      .catch(() => setResources([]));
  };

  const fetchList = () => {
    groupwareApi.getReservations({
      resourceType: filterType || undefined,
      date: filterDate ? filterDate.replace(/-/g, '') : undefined,
    }).then((res) => {
      const result = res.data as any;
      const list = Array.isArray(result) ? result : (result?.content ?? []);
      setData((Array.isArray(list) ? list : []).map((r: any, i: number) => ({ ...r, _no: i + 1 })));
      setTotalCount(result?.totalElements ?? (Array.isArray(list) ? list.length : 0));
    }).catch(() => { setData([]); setTotalCount(0); });
  };

  useEffect(() => {
    loadResources();
    fetchList();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // 선택된 자원구분에 맞는 자원 드롭다운 옵션
  const resourceOptions = useMemo(() => {
    const filtered = resType ? resources.filter((r) => r.resourceType === resType) : resources;
    return [
      { label: '- 자원 선택 -', value: '' },
      ...filtered.map((r) => ({ label: r.name + (r.location ? ` (${r.location})` : ''), value: r.id })),
    ];
  }, [resources, resType]);

  const handleSave = () => {
    if (!resourceId) { window.alert('예약할 자원을 선택하세요.'); return; }
    if (!date) { window.alert('예약일을 선택하세요.'); return; }
    if (startTime >= endTime) { window.alert('종료 시간이 시작 시간보다 빨라야 합니다.'); return; }
    setSaving(true);
    groupwareApi.addReservation({ resourceId, date: date.replace(/-/g, ''), startTime, endTime, purpose: purpose.trim() || undefined })
      .then(() => {
        window.alert('예약이 등록되었습니다.');
        setPurpose('');
        setFilterType(resType); setFilterDate(date);
        fetchList();
      })
      .catch(() => window.alert('예약 등록에 실패했습니다. (서버 연결 확인)'))
      .finally(() => setSaving(false));
  };

  return (
    <div className="page-content">
      <FormTable
        title="자원 예약"
        fields={[
          [
            { label: '자원구분', required: true, value: <FormSelect value={resType} onChange={(v) => { setResType(v); setResourceId(''); }} options={RESOURCE_TYPE_OPTIONS.filter((o) => o.value)} width={140} /> },
            { label: '자원선택', required: true, value: <FormSelect value={resourceId} onChange={setResourceId} options={resourceOptions} width={240} /> },
          ],
          [
            { label: '예약일', required: true, value: <FormDate value={date} onChange={setDate} width={160} /> },
            {
              label: '시간',
              required: true,
              value: (
                <div className="flex-row">
                  <FormSelect value={startTime} onChange={setStartTime} options={TIME_OPTIONS} width={100} />
                  <span>~</span>
                  <FormSelect value={endTime} onChange={setEndTime} options={TIME_OPTIONS} width={100} />
                </div>
              ),
            },
          ],
          [
            { label: '사용목적', span: 3, value: <FormInput value={purpose} onChange={setPurpose} width={400} placeholder="사용 목적을 입력하세요." /> },
          ],
        ]}
      />
      <div className="page-actions-center mt-2">
        <button type="button" className="btn btn-primary" disabled={saving} onClick={handleSave}>
          예약 등록
        </button>
      </div>

      <div className="mt-2">
        <FilterArea onSearch={fetchList}>
          <FilterRow>
            <SelectFilter label="자원구분" value={filterType} onChange={setFilterType} options={RESOURCE_TYPE_OPTIONS} />
            <DateFilter label="예약일" value={filterDate} onChange={setFilterDate} />
          </FilterRow>
        </FilterArea>

        <BasicTable
          columns={columns}
          data={data}
          title="예약 현황"
          totalCount={totalCount}
          scrollable
        />
      </div>
    </div>
  );
}
