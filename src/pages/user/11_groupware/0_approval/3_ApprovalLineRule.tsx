import { useEffect, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import FormTable from '../../../../components/shared/FormTable';
import { SelectFilter } from '../../../../components/shared/FilterField';
import { FormInput, FormSelect, FormTextarea } from '../../../../components/shared/FormField';
import { groupwareApi } from '../../../../api/11_groupware';
import {
  ApprovalLineEditor,
  type ApprovalLineStep,
  type ApprovalLineTemplate,
  type DelegationRule,
} from '../../../../components/shared/approval';

const SUB_TABS = ['결재선 템플릿', '전결규정'] as const;

const DOC_TYPE_OPTIONS = [
  { label: '일반기안', value: '일반기안' },
  { label: '휴가신청서', value: '휴가신청서' },
  { label: '지출결의서', value: '지출결의서' },
  { label: '품의서', value: '품의서' },
  { label: '인사발령', value: '인사발령' },
  { label: '구매요청', value: '구매요청' },
];
const DOC_TYPE_FILTER = [{ label: '- 전체 -', value: '' }, ...DOC_TYPE_OPTIONS];

const RANK_OPTIONS = [
  { label: '팀장', value: '팀장' },
  { label: '지점장', value: '지점장' },
  { label: '본부장', value: '본부장' },
  { label: '대표이사', value: '대표이사' },
];

/* ── 결재선 템플릿 탭 ── */
function TemplatePanel() {
  const [filterType, setFilterType] = useState('');
  const [list, setList] = useState<any[]>([]);
  const [mode, setMode] = useState<'list' | 'edit'>('list');
  const [name, setName] = useState('');
  const [docType, setDocType] = useState(DOC_TYPE_OPTIONS[0].value);
  const [line, setLine] = useState<ApprovalLineStep[]>([]);

  const fetchList = () => {
    groupwareApi.getLineTemplates({ docType: filterType || undefined })
      .then((res) => {
        const result = res.data as any;
        const arr = Array.isArray(result) ? result : (result?.content ?? []);
        setList((Array.isArray(arr) ? arr : []).map((r: ApprovalLineTemplate, i: number) => ({
          ...r, _no: i + 1, _stepCount: r.line?.length ?? 0,
        })));
      })
      .catch(() => setList([]));
  };

  useEffect(() => { fetchList(); /* eslint-disable-next-line react-hooks/exhaustive-deps */ }, []);

  const startNew = () => { setName(''); setDocType(DOC_TYPE_OPTIONS[0].value); setLine([]); setMode('edit'); };

  const handleSave = async () => {
    if (!name.trim()) { window.alert('템플릿명을 입력하세요.'); return; }
    try {
      await groupwareApi.saveLineTemplate({ name: name.trim(), docType, line });
      window.alert('저장되었습니다.');
      setMode('list');
      fetchList();
    } catch {
      window.alert('저장에 실패했습니다. (서버 연결 확인)');
    }
  };

  const columns = [
    { key: '_no', label: 'NO', width: 50, align: 'center' as const },
    { key: 'name', label: '템플릿명', width: 240, align: 'left' as const },
    { key: 'docType', label: '문서종류', width: 120 },
    { key: '_stepCount', label: '결재자수', width: 90, align: 'center' as const },
  ];

  if (mode === 'edit') {
    return (
      <div className="form-stack mt-1">
        <FormTable
          title="결재선 템플릿 등록"
          fields={[
            [
              { label: '템플릿명', required: true, value: <FormInput value={name} onChange={setName} width={240} /> },
              { label: '문서종류', value: <FormSelect value={docType} onChange={setDocType} options={DOC_TYPE_OPTIONS} width={160} /> },
            ],
            [
              { label: '결재선', span: 3, value: <ApprovalLineEditor value={line} onChange={setLine} /> },
            ],
          ]}
        />
        <div className="page-actions-center">
          <button type="button" className="btn btn-outline-secondary" onClick={() => setMode('list')}>취소</button>
          <button type="button" className="btn btn-primary" onClick={handleSave}>저장</button>
        </div>
      </div>
    );
  }

  return (
    <>
      <FilterArea
        onSearch={fetchList}
        extraButtons={<button type="button" className="btn btn-primary" onClick={startNew}>신규</button>}
      >
        <FilterRow>
          <SelectFilter label="문서종류" value={filterType} onChange={setFilterType} options={DOC_TYPE_FILTER} />
        </FilterRow>
      </FilterArea>
      <div className="mt-1">
        <BasicTable columns={columns} data={list} title="결재선 템플릿" totalCount={list.length} />
      </div>
    </>
  );
}

/* ── 전결규정 탭 ── */
function DelegationPanel() {
  const [filterType, setFilterType] = useState('');
  const [list, setList] = useState<any[]>([]);
  const [mode, setMode] = useState<'list' | 'edit'>('list');
  const [docType, setDocType] = useState(DOC_TYPE_OPTIONS[0].value);
  const [rank, setRank] = useState(RANK_OPTIONS[0].value);
  const [condition, setCondition] = useState('');
  const [description, setDescription] = useState('');

  const fetchList = () => {
    groupwareApi.getDelegationRules({ docType: filterType || undefined })
      .then((res) => {
        const result = res.data as any;
        const arr = Array.isArray(result) ? result : (result?.content ?? []);
        setList((Array.isArray(arr) ? arr : []).map((r: DelegationRule, i: number) => ({ ...r, _no: i + 1 })));
      })
      .catch(() => setList([]));
  };

  useEffect(() => { fetchList(); /* eslint-disable-next-line react-hooks/exhaustive-deps */ }, []);

  const startNew = () => {
    setDocType(DOC_TYPE_OPTIONS[0].value); setRank(RANK_OPTIONS[0].value);
    setCondition(''); setDescription(''); setMode('edit');
  };

  const handleSave = async () => {
    try {
      await groupwareApi.saveDelegationRule({ docType, delegateRank: rank, condition, description, useYn: 'Y' });
      window.alert('저장되었습니다.');
      setMode('list');
      fetchList();
    } catch {
      window.alert('저장에 실패했습니다. (서버 연결 확인)');
    }
  };

  const columns = [
    { key: '_no', label: 'NO', width: 50, align: 'center' as const },
    { key: 'docType', label: '문서종류', width: 120 },
    { key: 'delegateRank', label: '전결권자', width: 100 },
    { key: 'condition', label: '적용조건', width: 180, align: 'left' as const },
    { key: 'description', label: '설명', width: 280, align: 'left' as const },
    { key: 'useYn', label: '사용', width: 60, align: 'center' as const },
  ];

  if (mode === 'edit') {
    return (
      <div className="form-stack mt-1">
        <FormTable
          title="전결규정 등록"
          fields={[
            [
              { label: '문서종류', required: true, value: <FormSelect value={docType} onChange={setDocType} options={DOC_TYPE_OPTIONS} width={160} /> },
              { label: '전결권자', required: true, value: <FormSelect value={rank} onChange={setRank} options={RANK_OPTIONS} width={120} /> },
            ],
            [
              { label: '적용조건', span: 3, value: <FormInput value={condition} onChange={setCondition} width={300} placeholder="예: 지출 100만원 이하" /> },
            ],
            [
              { label: '설명', span: 3, value: <FormTextarea value={description} onChange={setDescription} rows={3} width={400} /> },
            ],
          ]}
        />
        <div className="page-actions-center">
          <button type="button" className="btn btn-outline-secondary" onClick={() => setMode('list')}>취소</button>
          <button type="button" className="btn btn-primary" onClick={handleSave}>저장</button>
        </div>
      </div>
    );
  }

  return (
    <>
      <FilterArea
        onSearch={fetchList}
        extraButtons={<button type="button" className="btn btn-primary" onClick={startNew}>신규</button>}
      >
        <FilterRow>
          <SelectFilter label="문서종류" value={filterType} onChange={setFilterType} options={DOC_TYPE_FILTER} />
        </FilterRow>
      </FilterArea>
      <div className="mt-1">
        <BasicTable columns={columns} data={list} title="전결규정" totalCount={list.length} />
      </div>
    </>
  );
}

export default function ApprovalLineRule() {
  const [activeTab, setActiveTab] = useState(0);
  return (
    <div className="page-content">
      <div className="sub-tabs">
        {SUB_TABS.map((tab, idx) => (
          <button
            key={tab}
            type="button"
            className={`sub-tab${activeTab === idx ? ' active' : ''}`}
            onClick={() => setActiveTab(idx)}
          >
            {tab}
          </button>
        ))}
      </div>
      {activeTab === 0 ? <TemplatePanel /> : <DelegationPanel />}
    </div>
  );
}
