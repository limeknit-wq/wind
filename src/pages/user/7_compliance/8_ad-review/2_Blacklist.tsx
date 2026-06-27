import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import FormTable from '../../../../components/shared/FormTable';
import { SelectFilter, TextFilter } from '../../../../components/shared/FilterField';
import { FormInput, FormSelect, FormDate, FormTextarea } from '../../../../components/shared/FormField';
import { complianceApi, type Blacklist } from '../../../../api/7_compliance';
import './ad-review.css';

/* ── 대상구분 ── */
const TARGET_TYPE_OPTIONS = [
  { value: '', label: '전체' },
  { value: '설계사', label: '설계사' },
  { value: '대행업체', label: '대행업체' },
  { value: '계약자', label: '계약자' },
];

/* ── 사유분류 ── */
const REASON_CATEGORY_OPTIONS = [
  { value: '', label: '전체' },
  { value: '불법광고', label: '불법광고' },
  { value: '부당모집', label: '부당모집' },
  { value: '보험사기', label: '보험사기' },
  { value: '민원다발', label: '민원다발' },
  { value: '계약위반', label: '계약위반' },
  { value: '기타', label: '기타' },
];

/* ── 상태 ── */
const STATUS_OPTIONS = [
  { value: '', label: '전체' },
  { value: '등록', label: '등록' },
  { value: '해제', label: '해제' },
];

function statusBadgeClass(status: string): string {
  switch (status) {
    case '등록': return 'adr-badge adr-badge--danger';
    case '해제': return 'adr-badge adr-badge--neutral';
    default: return 'adr-badge adr-badge--neutral';
  }
}

const columns = [
  { key: 'targetType', label: '대상구분', width: 90 },
  { key: 'targetName', label: '대상명', width: 130, align: 'left' as const },
  { key: 'targetCode', label: '대상코드', width: 130 },
  { key: 'reasonCategory', label: '사유분류', width: 110 },
  { key: 'reason', label: '등록사유', width: 220, align: 'left' as const },
  { key: 'registeredBy', label: '등록자', width: 90 },
  { key: 'registeredDate', label: '등록일', width: 100 },
  { key: 'expireDate', label: '해제예정일', width: 100 },
  {
    key: 'status',
    label: '상태',
    width: 80,
    render: (v: string) => <span className={statusBadgeClass(v)}>{v || '-'}</span>,
  },
];

const EMPTY_FORM: Partial<Blacklist> = {
  targetType: '설계사', targetName: '', targetCode: '', reasonCategory: '불법광고',
  reason: '', expireDate: '', status: '등록', remarks: '',
};

export default function BlacklistMgmt() {
  const [targetType, setTargetType] = useState('');
  const [reasonCategory, setReasonCategory] = useState('');
  const [status, setStatus] = useState('');
  const [keyword, setKeyword] = useState('');

  const [data, setData] = useState<Blacklist[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [selectedIndex, setSelectedIndex] = useState<number>(-1);
  const [form, setForm] = useState<Partial<Blacklist>>(EMPTY_FORM);

  const fetchData = useCallback(async () => {
    try {
      const res = await complianceApi.getBlacklist({
        targetType: targetType || undefined,
        reasonCategory: reasonCategory || undefined,
        status: status || undefined,
        keyword: keyword || undefined,
      });
      const list = Array.isArray(res.data) ? res.data : [];
      setData(list);
      setTotalCount(list.length);
    } catch {
      setData([]);
      setTotalCount(0);
    }
  }, [targetType, reasonCategory, status, keyword]);

  const handleSearch = () => {
    setSelectedIndex(-1);
    fetchData();
  };

  const handleRowClick = (row: Blacklist, index: number) => {
    setSelectedIndex(index);
    setForm({ ...row });
  };

  const handleNew = () => {
    setSelectedIndex(-1);
    setForm({ ...EMPTY_FORM });
  };

  const handleSave = async () => {
    try {
      await complianceApi.saveBlacklist(form);
      await fetchData();
    } catch {
      /* 저장 실패 시 목록 유지 */
    }
  };

  const setField = (key: keyof Blacklist, value: string) =>
    setForm((prev) => ({ ...prev, [key]: value }));

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <SelectFilter label="대상구분" options={TARGET_TYPE_OPTIONS} value={targetType} onChange={setTargetType} />
          <SelectFilter label="사유분류" options={REASON_CATEGORY_OPTIONS} value={reasonCategory} onChange={setReasonCategory} />
          <SelectFilter label="상태" options={STATUS_OPTIONS} value={status} onChange={setStatus} />
          <TextFilter label="검색어" value={keyword} onChange={setKeyword} placeholder="대상명/대상코드" />
        </FilterRow>
      </FilterArea>

      <div className="split-layout mt-1">
        <div className="split-left">
          <BasicTable
            columns={columns}
            data={data}
            title="블랙리스트"
            totalCount={totalCount}
            selectedIndex={selectedIndex}
            onRowClick={handleRowClick}
          />
        </div>

        <div className="split-right">
          <FormTable
            title={selectedIndex >= 0 ? '블랙리스트 상세' : '신규 등록'}
            fields={[
              [
                { label: '대상구분', value: <FormSelect value={form.targetType ?? ''} onChange={(v) => setField('targetType', v)} options={TARGET_TYPE_OPTIONS.filter((o) => o.value)} width={140} />, required: true },
                { label: '상태', value: <FormSelect value={form.status ?? ''} onChange={(v) => setField('status', v)} options={STATUS_OPTIONS.filter((o) => o.value)} width={120} /> },
              ],
              [
                { label: '대상명', value: <FormInput value={form.targetName ?? ''} onChange={(v) => setField('targetName', v)} width={200} />, required: true },
                { label: '대상코드', value: <FormInput value={form.targetCode ?? ''} onChange={(v) => setField('targetCode', v)} width={160} /> },
              ],
              [
                { label: '사유분류', value: <FormSelect value={form.reasonCategory ?? ''} onChange={(v) => setField('reasonCategory', v)} options={REASON_CATEGORY_OPTIONS.filter((o) => o.value)} width={140} /> },
                { label: '해제예정일', value: <FormDate value={form.expireDate ?? ''} onChange={(v) => setField('expireDate', v)} /> },
              ],
              [
                { label: '등록사유', value: <FormTextarea value={form.reason ?? ''} onChange={(v) => setField('reason', v)} rows={3} width={400} />, span: 3 },
              ],
              [
                { label: '비고', value: <FormTextarea value={form.remarks ?? ''} onChange={(v) => setField('remarks', v)} rows={2} width={400} />, span: 3 },
              ],
            ]}
          />
          <p className="info-text adr-form-note">※ 블랙리스트 등록 대상은 신규 위촉·계약 심사 시 자동 경고 대상으로 분류됩니다.</p>
          <div className="page-actions-center">
            <button type="button" className="btn btn-outline-secondary" onClick={handleNew}>신규</button>
            <button type="button" className="btn btn-primary" onClick={handleSave}>저장</button>
          </div>
        </div>
      </div>
    </div>
  );
}
