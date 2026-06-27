import { useEffect, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter, DateRangeFilter, SearchInput } from '../../../../components/shared/FilterField';
import FormTable from '../../../../components/shared/FormTable';
import { FormInput, FormSelect, FormDate } from '../../../../components/shared/FormField';
import { PlusIcon, TrashIcon, PaperclipIcon } from '../../../../components/shared/icons';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';
import {
  ApprovalLineEditor,
  ApprovalStatusBadge,
  useApproval,
  type ApprovalLineStep,
  type ApprovalDocStatus,
} from '../../../../components/shared/approval';
import { groupwareApi } from '../../../../api/11_groupware';
import './expense.css';

const SUB_TABS = ['지출결의서 작성', '신청현황'] as const;

const EXPENSE_TYPE_OPTIONS = [
  { label: '교통비', value: '교통비' },
  { label: '접대비', value: '접대비' },
  { label: '소모품비', value: '소모품비' },
  { label: '회의비', value: '회의비' },
  { label: '출장비', value: '출장비' },
  { label: '교육비', value: '교육비' },
  { label: '기타', value: '기타' },
];

const EXPENSE_TYPE_FILTER_OPTIONS = [{ label: '- 전체 -', value: '' }, ...EXPENSE_TYPE_OPTIONS];

const STATUS_FILTER_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '대기', value: 'pending' },
  { label: '진행중', value: 'progress' },
  { label: '승인', value: 'approved' },
  { label: '반려', value: 'rejected' },
];

const listColumns = [
  { key: '_no', label: 'NO', width: 50, align: 'center' as const },
  { key: 'docNumber', label: '문서번호', width: 130 },
  { key: 'title', label: '제목', width: 240, align: 'left' as const },
  { key: 'expenseType', label: '비용구분', width: 100, align: 'center' as const },
  { key: 'amount', label: '금액(원)', width: 110, align: 'right' as const },
  { key: 'useDate', label: '사용일', width: 100, align: 'center' as const },
  {
    key: 'status',
    label: '상태',
    width: 80,
    align: 'center' as const,
    render: (v: ApprovalDocStatus) => (v ? <ApprovalStatusBadge status={v} size="sm" /> : ''),
  },
  { key: 'createdAt', label: '작성일시', width: 140, align: 'center' as const },
];

interface ExpenseLineItem {
  id: string;
  name: string;
  amount: string;
  note: string;
}

function uid(): string {
  try {
    if (typeof crypto !== 'undefined' && crypto.randomUUID) return crypto.randomUUID();
  } catch { /* ignore */ }
  return `item-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`;
}

function emptyItem(): ExpenseLineItem {
  return { id: uid(), name: '', amount: '', note: '' };
}

export default function ExpenseRequest() {
  const { submit, loading } = useApproval();

  const [activeTab, setActiveTab] = useState<string>(SUB_TABS[0]);

  // 작성 폼 상태
  const [title, setTitle] = useState('');
  const [expenseType, setExpenseType] = useState(EXPENSE_TYPE_OPTIONS[0].value);
  const [useDate, setUseDate] = useState('');
  const [items, setItems] = useState<ExpenseLineItem[]>([emptyItem()]);
  const [proofName, setProofName] = useState('');
  const [line, setLine] = useState<ApprovalLineStep[]>([]);

  // 현황 목록 상태
  const [filterType, setFilterType] = useState('');
  const [filterStatus, setFilterStatus] = useState('');
  const [filterStart, setFilterStart] = useState('');
  const [filterEnd, setFilterEnd] = useState('');
  const [filterName, setFilterName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const totalAmount = items.reduce((sum, it) => sum + (Number(it.amount.replace(/,/g, '')) || 0), 0);

  const updateItem = (id: string, key: keyof ExpenseLineItem, value: string) => {
    setItems((prev) => prev.map((it) => (it.id === id ? { ...it, [key]: value } : it)));
  };
  const addItem = () => setItems((prev) => [...prev, emptyItem()]);
  const removeItem = (id: string) =>
    setItems((prev) => (prev.length <= 1 ? prev : prev.filter((it) => it.id !== id)));

  const fetchList = () => {
    groupwareApi.getExpenses({
      employeeName: filterName || undefined,
      expenseType: filterType || undefined,
      status: filterStatus || undefined,
      startDate: filterStart ? filterStart.replace(/-/g, '') : undefined,
      endDate: filterEnd ? filterEnd.replace(/-/g, '') : undefined,
    }).then((res) => {
      const result = res.data as any;
      const list = Array.isArray(result) ? result : (result?.content ?? []);
      setData((Array.isArray(list) ? list : []).map((r: any, i: number) => ({ ...r, _no: i + 1 })));
      setTotalCount(result?.totalElements ?? (Array.isArray(list) ? list.length : 0));
    }).catch(() => { setData([]); setTotalCount(0); });
  };

  useEffect(() => {
    if (activeTab === '신청현황') fetchList();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [activeTab]);

  const handleSubmit = async () => {
    if (!title.trim()) { window.alert('제목을 입력하세요.'); return; }
    const validItems = items.filter((it) => it.name.trim() && Number(it.amount.replace(/,/g, '')) > 0);
    if (validItems.length === 0) { window.alert('지출 항목을 1건 이상 입력하세요.'); return; }
    if (line.length === 0) { window.alert('결재선을 1명 이상 지정하세요.'); return; }

    const itemLines = validItems
      .map((it) => `- ${it.name}: ${(Number(it.amount.replace(/,/g, '')) || 0).toLocaleString()}원${it.note ? ` (${it.note})` : ''}`)
      .join('\n');
    const content =
      `비용구분: ${expenseType}\n사용일: ${useDate || '-'}\n증빙: ${proofName || '-'}\n\n[지출항목]\n${itemLines}\n\n합계: ${totalAmount.toLocaleString()}원`;
    const docTitle = `[지출결의] ${title.trim()} (${totalAmount.toLocaleString()}원)`;

    const ok = await submit({ title: docTitle, docType: '지출결의서', content, line, action: 'submit' });
    window.alert(ok ? '지출결의서가 상신되었습니다.' : '상신에 실패했습니다. (서버 연결 확인)');
    if (ok) {
      setTitle(''); setUseDate(''); setItems([emptyItem()]); setProofName(''); setLine([]);
      setActiveTab('신청현황');
    }
  };

  return (
    <div className="page-content">
      <div className="sub-tabs">
        {SUB_TABS.map((tab) => (
          <button
            key={tab}
            type="button"
            className={`sub-tab${activeTab === tab ? ' active' : ''}`}
            onClick={() => setActiveTab(tab)}
          >
            {tab}
          </button>
        ))}
      </div>

      {activeTab === '지출결의서 작성' ? (
        <div className="mt-1">
          <FormTable
            title="지출결의서"
            fields={[
              [
                { label: '제목', required: true, span: 3, value: <FormInput value={title} onChange={setTitle} width={400} placeholder="지출 제목을 입력하세요." /> },
              ],
              [
                { label: '비용구분', required: true, value: <FormSelect value={expenseType} onChange={setExpenseType} options={EXPENSE_TYPE_OPTIONS} width={160} /> },
                { label: '사용일', value: <FormDate value={useDate} onChange={setUseDate} width={160} /> },
              ],
              [
                {
                  label: '증빙',
                  span: 3,
                  value: (
                    <div className="flex-row">
                      <FormInput value={proofName} onChange={setProofName} width={300} placeholder="증빙 파일명 / 영수증 번호" />
                      <span className="info-text"><PaperclipIcon size={14} /> 증빙 자료명을 기입하세요.</span>
                    </div>
                  ),
                },
              ],
            ]}
          />

          <div className="exp-items">
            <div className="section-title">
              <span>지출 항목</span>
              <button type="button" className="btn btn-sm btn-primary" onClick={addItem}>
                <PlusIcon /> 항목추가
              </button>
            </div>
            <div className="exp-item-head">
              <span className="exp-col-name">항목명</span>
              <span className="exp-col-amount">금액(원)</span>
              <span className="exp-col-note">비고</span>
              <span className="exp-col-del" />
            </div>
            {items.map((it) => (
              <div className="exp-item-row" key={it.id}>
                <div className="exp-col-name">
                  <FormInput value={it.name} onChange={(v) => updateItem(it.id, 'name', v)} width={240} placeholder="항목명" />
                </div>
                <div className="exp-col-amount">
                  <FormInput type="number" value={it.amount} onChange={(v) => updateItem(it.id, 'amount', v)} width={140} placeholder="0" />
                </div>
                <div className="exp-col-note">
                  <FormInput value={it.note} onChange={(v) => updateItem(it.id, 'note', v)} width={240} placeholder="비고" />
                </div>
                <div className="exp-col-del">
                  <button type="button" className="btn btn-sm btn-danger" onClick={() => removeItem(it.id)} aria-label="항목 삭제">
                    <TrashIcon size={14} />
                  </button>
                </div>
              </div>
            ))}
            <div className="exp-total">
              합계 <strong>{totalAmount.toLocaleString()}원</strong>
            </div>
          </div>

          <div className="mt-2">
            <FormTable
              fields={[
                [
                  { label: '결재선', required: true, span: 3, value: <ApprovalLineEditor value={line} onChange={setLine} /> },
                ],
              ]}
            />
          </div>

          <div className="page-actions-center mt-2">
            <button type="button" className="btn btn-primary" disabled={loading} onClick={handleSubmit}>
              상신
            </button>
          </div>
        </div>
      ) : (
        <div className="mt-1">
          <FilterArea onSearch={fetchList}>
            <FilterRow>
              <SelectFilter label="비용구분" value={filterType} onChange={setFilterType} options={EXPENSE_TYPE_FILTER_OPTIONS} />
              <SelectFilter label="상태" value={filterStatus} onChange={setFilterStatus} options={STATUS_FILTER_OPTIONS} />
              <SearchInput value={filterName} onChange={setFilterName} placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
            </FilterRow>
            <FilterRow>
              <DateRangeFilter label="작성일자" startDate={filterStart} endDate={filterEnd} onStartDateChange={setFilterStart} onEndDateChange={setFilterEnd} />
            </FilterRow>
          </FilterArea>

          <BasicTable
            columns={listColumns}
            data={data}
            title="지출결의 신청현황"
            totalCount={totalCount}
            scrollable
          />
        </div>
      )}

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => setFilterName(emp.employeeName)}
        title="사원 선택"
      />
    </div>
  );
}
