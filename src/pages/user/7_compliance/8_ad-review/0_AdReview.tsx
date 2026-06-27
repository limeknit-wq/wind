import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import FormTable from '../../../../components/shared/FormTable';
import {
  OrgFilter, SelectFilter, TextFilter, DateRangeFilter, getStoreCode,
} from '../../../../components/shared/FilterField';
import { FormInput, FormSelect, FormDate, FormTextarea } from '../../../../components/shared/FormField';
import { complianceApi, type AdReview } from '../../../../api/7_compliance';
import './ad-review.css';

/* ── 광고유형 ── */
const AD_TYPE_OPTIONS = [
  { value: '', label: '전체' },
  { value: '인쇄물', label: '인쇄물' },
  { value: '온라인', label: '온라인' },
  { value: 'SNS', label: 'SNS' },
  { value: '영상', label: '영상' },
  { value: '현수막', label: '현수막' },
];

/* ── 심의상태 ── */
const REVIEW_STATUS_OPTIONS = [
  { value: '', label: '전체' },
  { value: '접수', label: '접수' },
  { value: '심의중', label: '심의중' },
  { value: '승인', label: '승인' },
  { value: '조건부승인', label: '조건부승인' },
  { value: '반려', label: '반려' },
];

/* ── 폼 전용(전체 제외) 광고유형 ── */
const AD_TYPE_FORM_OPTIONS = AD_TYPE_OPTIONS.filter((o) => o.value);

/* ── 심의상태 배지 색상 매핑 ── */
function statusBadgeClass(status: string): string {
  switch (status) {
    case '승인': return 'adr-badge adr-badge--success';
    case '조건부승인': return 'adr-badge adr-badge--info';
    case '심의중': return 'adr-badge adr-badge--warning';
    case '반려': return 'adr-badge adr-badge--danger';
    default: return 'adr-badge adr-badge--neutral';
  }
}

const columns = [
  { key: 'applyNo', label: '심의번호', width: 110 },
  { key: 'adTitle', label: '광고물명', width: 200, align: 'left' as const },
  { key: 'adType', label: '광고유형', width: 90 },
  { key: 'channel', label: '게재매체', width: 110 },
  { key: 'applicantName', label: '신청자', width: 90 },
  { key: 'storeName', label: '소속', width: 120 },
  { key: 'applyDate', label: '신청일', width: 100 },
  {
    key: 'reviewStatus',
    label: '심의상태',
    width: 100,
    render: (v: string) => <span className={statusBadgeClass(v)}>{v || '-'}</span>,
  },
  { key: 'reviewDate', label: '심의완료일', width: 100 },
];

const EMPTY_FORM: Partial<AdReview> = {
  adTitle: '', adType: '인쇄물', channel: '', applicantName: '',
  applyDate: '', reviewStatus: '접수', validUntil: '', opinion: '',
};

export default function AdReview() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [adType, setAdType] = useState('');
  const [reviewStatus, setReviewStatus] = useState('');
  const [keyword, setKeyword] = useState('');
  const [startDate, setStartDate] = useState('2000-01-01');
  const [endDate, setEndDate] = useState('9999-12-31');

  const [data, setData] = useState<AdReview[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [selectedIndex, setSelectedIndex] = useState<number>(-1);
  const [form, setForm] = useState<Partial<AdReview>>(EMPTY_FORM);

  const fetchData = useCallback(async () => {
    try {
      const res = await complianceApi.getAdReviews({
        storeCode: getStoreCode(orgValues),
        adType: adType || undefined,
        reviewStatus: reviewStatus || undefined,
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
  }, [orgValues, adType, reviewStatus, keyword, startDate, endDate]);

  const handleSearch = () => {
    setSelectedIndex(-1);
    fetchData();
  };

  const handleRowClick = (row: AdReview, index: number) => {
    setSelectedIndex(index);
    setForm({ ...row });
  };

  const handleNew = () => {
    setSelectedIndex(-1);
    setForm({ ...EMPTY_FORM });
  };

  const handleSave = async () => {
    try {
      await complianceApi.saveAdReview(form);
      await fetchData();
    } catch {
      /* 저장 실패 시 목록 유지 */
    }
  };

  const setField = (key: keyof AdReview, value: string) =>
    setForm((prev) => ({ ...prev, [key]: value }));

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <SelectFilter label="광고유형" options={AD_TYPE_OPTIONS} value={adType} onChange={setAdType} />
          <SelectFilter label="심의상태" options={REVIEW_STATUS_OPTIONS} value={reviewStatus} onChange={setReviewStatus} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="신청일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
          <TextFilter label="검색어" value={keyword} onChange={setKeyword} placeholder="광고물명/신청자" />
        </FilterRow>
      </FilterArea>

      <div className="split-layout mt-1">
        <div className="split-left">
          <BasicTable
            columns={columns}
            data={data}
            title="심의현황"
            totalCount={totalCount}
            selectedIndex={selectedIndex}
            onRowClick={handleRowClick}
          />
        </div>

        <div className="split-right">
          <FormTable
            title={selectedIndex >= 0 ? '심의 상세' : '신규 심의신청'}
            fields={[
              [
                { label: '광고물명', value: <FormInput value={form.adTitle ?? ''} onChange={(v) => setField('adTitle', v)} width={300} />, required: true, span: 3 },
              ],
              [
                { label: '광고유형', value: <FormSelect value={form.adType ?? ''} onChange={(v) => setField('adType', v)} options={AD_TYPE_FORM_OPTIONS} width={140} />, required: true },
                { label: '게재매체', value: <FormInput value={form.channel ?? ''} onChange={(v) => setField('channel', v)} width={200} /> },
              ],
              [
                { label: '신청자', value: <FormInput value={form.applicantName ?? ''} onChange={(v) => setField('applicantName', v)} width={140} /> },
                { label: '신청일', value: <FormDate value={form.applyDate ?? ''} onChange={(v) => setField('applyDate', v)} /> },
              ],
              [
                { label: '심의상태', value: <FormSelect value={form.reviewStatus ?? ''} onChange={(v) => setField('reviewStatus', v)} options={REVIEW_STATUS_OPTIONS.filter((o) => o.value)} width={140} /> },
                { label: '유효기한', value: <FormDate value={form.validUntil ?? ''} onChange={(v) => setField('validUntil', v)} /> },
              ],
              [
                { label: '심의의견', value: <FormTextarea value={form.opinion ?? ''} onChange={(v) => setField('opinion', v)} rows={4} width={400} />, span: 3 },
              ],
            ]}
          />
          <p className="info-text adr-form-note">※ 광고물 심의는 승인 후 게재 가능하며, 조건부승인 건은 의견 반영 후 재게재해야 합니다.</p>
          <div className="page-actions-center">
            <button type="button" className="btn btn-outline-secondary" onClick={handleNew}>신규</button>
            <button type="button" className="btn btn-primary" onClick={handleSave}>심의신청</button>
          </div>
        </div>
      </div>
    </div>
  );
}
