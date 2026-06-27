import { useEffect, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter, DateRangeFilter, SearchInput } from '../../../../components/shared/FilterField';
import FormTable from '../../../../components/shared/FormTable';
import { FormInput, FormSelect, FormDate, FormTextarea } from '../../../../components/shared/FormField';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';
import { groupwareApi } from '../../../../api/11_groupware';

const SUB_TABS = ['보고작성', '보고목록'] as const;

const REPORT_TYPE_OPTIONS = [
  { label: '일일보고', value: '일일보고' },
  { label: '주간보고', value: '주간보고' },
];

const REPORT_TYPE_FILTER_OPTIONS = [{ label: '- 전체 -', value: '' }, ...REPORT_TYPE_OPTIONS];

const listColumns = [
  { key: '_no', label: 'NO', width: 50, align: 'center' as const },
  { key: 'reportDate', label: '보고일자', width: 110, align: 'center' as const },
  { key: 'reportType', label: '유형', width: 90, align: 'center' as const },
  { key: 'employeeName', label: '작성자', width: 90, align: 'center' as const },
  { key: 'orgName', label: '소속', width: 160, align: 'left' as const },
  { key: 'title', label: '제목', width: 280, align: 'left' as const },
  { key: 'createdAt', label: '작성일시', width: 140, align: 'center' as const },
];

function today(): string {
  const d = new Date();
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
}

export default function WorkReport() {
  const [activeTab, setActiveTab] = useState<string>(SUB_TABS[0]);

  // 작성 폼 상태
  const [reportType, setReportType] = useState(REPORT_TYPE_OPTIONS[0].value);
  const [reportDate, setReportDate] = useState(today());
  const [title, setTitle] = useState('');
  const [content, setContent] = useState('');
  const [plan, setPlan] = useState('');
  const [saving, setSaving] = useState(false);

  // 목록 상태
  const [filterType, setFilterType] = useState('');
  const [filterStart, setFilterStart] = useState('');
  const [filterEnd, setFilterEnd] = useState('');
  const [filterName, setFilterName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchList = () => {
    groupwareApi.getWorkReports({
      employeeName: filterName || undefined,
      reportType: filterType || undefined,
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
    if (activeTab === '보고목록') fetchList();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [activeTab]);

  const handleSave = () => {
    if (!title.trim()) { window.alert('제목을 입력하세요.'); return; }
    if (!content.trim()) { window.alert('보고 내용을 입력하세요.'); return; }
    setSaving(true);
    groupwareApi.saveWorkReport({ reportType, reportDate: reportDate.replace(/-/g, ''), title: title.trim(), content: content.trim(), plan: plan.trim() })
      .then(() => {
        window.alert('업무보고가 등록되었습니다.');
        setTitle(''); setContent(''); setPlan('');
        setActiveTab('보고목록');
      })
      .catch(() => window.alert('등록에 실패했습니다. (서버 연결 확인)'))
      .finally(() => setSaving(false));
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

      {activeTab === '보고작성' ? (
        <div className="mt-1">
          <FormTable
            title="업무보고 작성"
            fields={[
              [
                { label: '보고유형', required: true, value: <FormSelect value={reportType} onChange={setReportType} options={REPORT_TYPE_OPTIONS} width={140} /> },
                { label: '보고일자', required: true, value: <FormDate value={reportDate} onChange={setReportDate} width={160} /> },
              ],
              [
                { label: '제목', required: true, span: 3, value: <FormInput value={title} onChange={setTitle} width={400} placeholder="보고 제목을 입력하세요." /> },
              ],
              [
                { label: '금일/금주 실적', required: true, span: 3, value: <FormTextarea value={content} onChange={setContent} rows={6} width={400} placeholder="수행한 업무 내용을 입력하세요." /> },
              ],
              [
                { label: '익일/익주 계획', span: 3, value: <FormTextarea value={plan} onChange={setPlan} rows={5} width={400} placeholder="예정된 업무 계획을 입력하세요." /> },
              ],
            ]}
          />
          <div className="page-actions-center mt-2">
            <button type="button" className="btn btn-primary" disabled={saving} onClick={handleSave}>
              등록
            </button>
          </div>
        </div>
      ) : (
        <div className="mt-1">
          <FilterArea onSearch={fetchList} showExcel>
            <FilterRow>
              <SelectFilter label="보고유형" value={filterType} onChange={setFilterType} options={REPORT_TYPE_FILTER_OPTIONS} />
              <SearchInput value={filterName} onChange={setFilterName} placeholder="작성자명" onSearch={() => setEmployeeDialogOpen(true)} />
            </FilterRow>
            <FilterRow>
              <DateRangeFilter label="보고일자" startDate={filterStart} endDate={filterEnd} onStartDateChange={setFilterStart} onEndDateChange={setFilterEnd} />
            </FilterRow>
          </FilterArea>

          <BasicTable
            columns={listColumns}
            data={data}
            title="업무보고 목록"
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
