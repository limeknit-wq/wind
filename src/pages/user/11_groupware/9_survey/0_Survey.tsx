import { useEffect, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter, TextFilter } from '../../../../components/shared/FilterField';
import { FormTextarea } from '../../../../components/shared/FormField';
import { groupwareApi, type Survey, type SurveyQuestion } from '../../../../api/11_groupware';
import './survey.css';

const STATUS_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '진행중', value: 'open' },
  { label: '마감', value: 'closed' },
];

const listColumns = [
  { key: '_no', label: 'NO', width: 50, align: 'center' as const },
  { key: 'title', label: '설문명', width: 300, align: 'left' as const },
  { key: 'startDate', label: '시작일', width: 110, align: 'center' as const },
  { key: 'endDate', label: '종료일', width: 110, align: 'center' as const },
  { key: '_status', label: '상태', width: 90, align: 'center' as const },
  { key: '_responded', label: '참여여부', width: 90, align: 'center' as const },
];

const SCALE_VALUES = ['1', '2', '3', '4', '5'];

export default function SurveyPage() {
  const [status, setStatus] = useState('');
  const [keyword, setKeyword] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // 참여(상세) 모드
  const [detail, setDetail] = useState<Survey | null>(null);
  const [answers, setAnswers] = useState<Record<string, string>>({});
  const [submitting, setSubmitting] = useState(false);

  const fetchList = () => {
    groupwareApi.getSurveys({ status: status || undefined, keyword: keyword || undefined })
      .then((res) => {
        const result = res.data as any;
        const list = Array.isArray(result) ? result : (result?.content ?? []);
        setData((Array.isArray(list) ? list : []).map((r: any, i: number) => ({
          ...r,
          _no: i + 1,
          _status: r.status === 'closed' ? '마감' : '진행중',
          _responded: r.responded ? '참여완료' : '미참여',
        })));
        setTotalCount(result?.totalElements ?? (Array.isArray(list) ? list.length : 0));
      })
      .catch(() => { setData([]); setTotalCount(0); });
  };

  useEffect(() => {
    fetchList();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const openSurvey = (id: string) => {
    setAnswers({});
    groupwareApi.getSurvey(id)
      .then((res) => setDetail((res.data as Survey) ?? null))
      .catch(() => window.alert('설문을 불러오지 못했습니다. (서버 연결 확인)'));
  };

  const setAnswer = (qid: string, value: string) => setAnswers((prev) => ({ ...prev, [qid]: value }));

  const toggleMulti = (qid: string, option: string) => {
    setAnswers((prev) => {
      const cur = prev[qid] ? prev[qid].split('|').filter(Boolean) : [];
      const next = cur.includes(option) ? cur.filter((o) => o !== option) : [...cur, option];
      return { ...prev, [qid]: next.join('|') };
    });
  };

  const handleSubmit = () => {
    if (!detail) return;
    const required = (detail.questions ?? []).filter((q) => q.required);
    const missing = required.some((q) => !answers[q.id]);
    if (missing) { window.alert('필수 문항에 모두 응답해 주세요.'); return; }
    setSubmitting(true);
    groupwareApi.submitSurveyResponse(detail.id, { answers })
      .then(() => {
        window.alert('설문에 참여해 주셔서 감사합니다.');
        setDetail(null);
        fetchList();
      })
      .catch(() => window.alert('제출에 실패했습니다. (서버 연결 확인)'))
      .finally(() => setSubmitting(false));
  };

  const renderQuestion = (q: SurveyQuestion, idx: number) => {
    const selected = answers[q.id] ?? '';
    const multiSelected = selected ? selected.split('|') : [];
    return (
      <div className="survey-q" key={q.id}>
        <div className="survey-q-title">
          <span className="survey-q-no">Q{idx + 1}</span>
          {q.question}
          {q.required && <span className="survey-q-req">*</span>}
        </div>
        <div className="survey-q-body">
          {q.type === 'text' ? (
            <FormTextarea value={selected} onChange={(v) => setAnswer(q.id, v)} rows={3} width={400} placeholder="답변을 입력하세요." />
          ) : q.type === 'scale' ? (
            <div className="survey-scale">
              {SCALE_VALUES.map((v) => (
                <label key={v} className="filter-radio">
                  <input type="radio" name={`q-${q.id}`} checked={selected === v} onChange={() => setAnswer(q.id, v)} />
                  {v}
                </label>
              ))}
            </div>
          ) : q.type === 'multiple' ? (
            <div className="survey-options">
              {(q.options ?? []).map((opt) => (
                <label key={opt} className="filter-radio">
                  <input type="checkbox" checked={multiSelected.includes(opt)} onChange={() => toggleMulti(q.id, opt)} />
                  {opt}
                </label>
              ))}
            </div>
          ) : (
            <div className="survey-options">
              {(q.options ?? []).map((opt) => (
                <label key={opt} className="filter-radio">
                  <input type="radio" name={`q-${q.id}`} checked={selected === opt} onChange={() => setAnswer(q.id, opt)} />
                  {opt}
                </label>
              ))}
            </div>
          )}
        </div>
      </div>
    );
  };

  // 참여(상세) 화면
  if (detail) {
    return (
      <div className="page-content">
        <div className="page-top-bar">
          <div className="section-title"><span>{detail.title}</span></div>
          <button type="button" className="btn btn-outline-secondary" onClick={() => setDetail(null)}>목록</button>
        </div>
        {detail.description && <div className="info-box mt-1">{detail.description}</div>}

        <div className="survey-q-list mt-1">
          {(detail.questions ?? []).length === 0 ? (
            <div className="survey-empty">등록된 문항이 없습니다.</div>
          ) : (
            (detail.questions ?? []).map((q, idx) => renderQuestion(q, idx))
          )}
        </div>

        <div className="page-actions-center mt-2">
          <button type="button" className="btn btn-outline-secondary" onClick={() => setDetail(null)}>취소</button>
          <button type="button" className="btn btn-primary" disabled={submitting} onClick={handleSubmit}>제출</button>
        </div>
      </div>
    );
  }

  // 목록 화면
  return (
    <div className="page-content">
      <FilterArea onSearch={fetchList}>
        <FilterRow>
          <SelectFilter label="상태" value={status} onChange={setStatus} options={STATUS_OPTIONS} />
          <TextFilter label="설문명" value={keyword} onChange={setKeyword} placeholder="검색어" width={200} />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={listColumns}
        data={data}
        title="사내 설문"
        totalCount={totalCount}
        onRowClick={(row) => row?.id && openSurvey(String(row.id))}
        scrollable
      />
    </div>
  );
}
