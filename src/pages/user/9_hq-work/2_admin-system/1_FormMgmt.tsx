import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import FormTable from '../../../../components/shared/FormTable';
import { SelectFilter, TextFilter } from '../../../../components/shared/FilterField';
import { FormInput, FormSelect, FormTextarea } from '../../../../components/shared/FormField';
import { systemApi, type SystemForm } from '../../../../api/9_system';
import './admin-system.css';

/* ── 서식 분류 ── */
const CATEGORY_OPTIONS = [
  { value: '', label: '전체' },
  { value: '계약', label: '계약' },
  { value: '인사', label: '인사' },
  { value: '회계', label: '회계' },
  { value: '준법', label: '준법' },
  { value: '교육', label: '교육' },
  { value: '기타', label: '기타' },
];

const USE_YN_OPTIONS = [
  { value: '', label: '전체' },
  { value: 'Y', label: '사용' },
  { value: 'N', label: '미사용' },
];

const USE_YN_FORM_OPTIONS = [
  { value: 'Y', label: '사용' },
  { value: 'N', label: '미사용' },
];

function formatSize(bytes: number): string {
  if (!bytes) return '-';
  if (bytes < 1024) return `${bytes} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`;
  return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
}

const EMPTY_FORM: Partial<SystemForm> = {
  formCode: '', formName: '', category: '계약', version: '1.0',
  fileName: '', useYn: 'Y', remarks: '',
};

export default function FormMgmt() {
  const [category, setCategory] = useState('');
  const [useYn, setUseYn] = useState('');
  const [keyword, setKeyword] = useState('');

  const [data, setData] = useState<SystemForm[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [selectedIndex, setSelectedIndex] = useState<number>(-1);
  const [form, setForm] = useState<Partial<SystemForm>>(EMPTY_FORM);

  const fetchData = useCallback(async () => {
    try {
      const res = await systemApi.getForms({
        category: category || undefined,
        useYn: useYn || undefined,
        keyword: keyword || undefined,
      });
      const list = Array.isArray(res.data) ? res.data : [];
      setData(list);
      setTotalCount(list.length);
    } catch {
      setData([]);
      setTotalCount(0);
    }
  }, [category, useYn, keyword]);

  const handleSearch = () => {
    setSelectedIndex(-1);
    fetchData();
  };

  const handleDownload = (row: SystemForm) => {
    /* 실제 파일 URL은 백엔드 연동 시 제공. 미연동 환경에서는 동작 없음 처리 */
    if (!row.fileName) return;
  };

  const columns = [
    { key: 'formCode', label: '서식코드', width: 110 },
    { key: 'formName', label: '서식명', width: 240, align: 'left' as const },
    { key: 'category', label: '분류', width: 90 },
    { key: 'version', label: '버전', width: 70 },
    { key: 'fileName', label: '파일명', width: 200, align: 'left' as const },
    {
      key: 'fileSize',
      label: '크기',
      width: 90,
      align: 'right' as const,
      render: (v: number) => formatSize(v),
    },
    { key: 'uploadedBy', label: '등록자', width: 90 },
    { key: 'uploadedDate', label: '등록일', width: 100 },
    {
      key: 'useYn',
      label: '사용',
      width: 70,
      render: (v: string) => (
        <span className={`sys-badge ${v === 'Y' ? 'sys-badge--success' : 'sys-badge--neutral'}`}>
          {v === 'Y' ? '사용' : '미사용'}
        </span>
      ),
    },
    {
      key: 'download',
      label: '다운로드',
      width: 90,
      render: (_v: unknown, row: SystemForm) => (
        <button type="button" className="btn btn-sm btn-outline-primary" onClick={() => handleDownload(row)}>받기</button>
      ),
    },
  ];

  const handleRowClick = (row: SystemForm, index: number) => {
    setSelectedIndex(index);
    setForm({ ...row });
  };

  const handleNew = () => {
    setSelectedIndex(-1);
    setForm({ ...EMPTY_FORM });
  };

  const handleSave = async () => {
    try {
      await systemApi.saveForm(form);
      await fetchData();
    } catch {
      /* 저장 실패 시 목록 유지 */
    }
  };

  const setField = (key: keyof SystemForm, value: string) =>
    setForm((prev) => ({ ...prev, [key]: value }));

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <SelectFilter label="분류" options={CATEGORY_OPTIONS} value={category} onChange={setCategory} />
          <SelectFilter label="사용여부" options={USE_YN_OPTIONS} value={useYn} onChange={setUseYn} />
          <TextFilter label="검색어" value={keyword} onChange={setKeyword} placeholder="서식코드/서식명" />
        </FilterRow>
      </FilterArea>

      <div className="split-layout mt-1">
        <div className="split-left">
          <BasicTable
            columns={columns}
            data={data}
            title="서식 목록"
            totalCount={totalCount}
            selectedIndex={selectedIndex}
            onRowClick={handleRowClick}
          />
        </div>

        <div className="split-right">
          <FormTable
            title={selectedIndex >= 0 ? '서식 상세' : '신규 서식 등록'}
            fields={[
              [
                { label: '서식코드', value: <FormInput value={form.formCode ?? ''} onChange={(v) => setField('formCode', v)} width={140} />, required: true },
                { label: '버전', value: <FormInput value={form.version ?? ''} onChange={(v) => setField('version', v)} width={100} /> },
              ],
              [
                { label: '서식명', value: <FormInput value={form.formName ?? ''} onChange={(v) => setField('formName', v)} width={300} />, required: true, span: 3 },
              ],
              [
                { label: '분류', value: <FormSelect value={form.category ?? ''} onChange={(v) => setField('category', v)} options={CATEGORY_OPTIONS.filter((o) => o.value)} width={140} /> },
                { label: '사용여부', value: <FormSelect value={form.useYn ?? ''} onChange={(v) => setField('useYn', v)} options={USE_YN_FORM_OPTIONS} width={120} /> },
              ],
              [
                { label: '파일명', value: <FormInput value={form.fileName ?? ''} onChange={(v) => setField('fileName', v)} width={300} />, span: 3 },
              ],
              [
                { label: '비고', value: <FormTextarea value={form.remarks ?? ''} onChange={(v) => setField('remarks', v)} rows={3} width={400} />, span: 3 },
              ],
            ]}
          />
          <p className="info-text sys-note">※ 파일 업로드는 백엔드 연동 시 활성화됩니다. 서식코드는 중복될 수 없습니다.</p>
          <div className="page-actions-center">
            <button type="button" className="btn btn-outline-secondary" onClick={handleNew}>신규</button>
            <button type="button" className="btn btn-primary" onClick={handleSave}>저장</button>
          </div>
        </div>
      </div>
    </div>
  );
}
