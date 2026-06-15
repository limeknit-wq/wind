import { useEffect, useState } from 'react';
import { hrApi } from '../../../../api/2_hr';
import { PART1, PART2, PART3, CONSENT_TEXT, SURVEY_INTRO } from './employeeSurveyData';

interface Props {
  open: boolean;
  /** 'create' = 신규 등록, 'view' = 등록된 응답 열람(읽기전용) */
  mode: 'create' | 'view';
  surveyId?: number | null;
  onClose: () => void;
  onSaved?: () => void;
}

const emptyAnswers = (n: number) => Array.from({ length: n }, () => 0);

export default function EmployeeSurveyModal({ open, mode, surveyId, onClose, onSaved }: Props) {
  // 응답자 정보
  const [applicantName, setApplicantName] = useState('');
  const [phone, setPhone] = useState('');
  const [careerYears, setCareerYears] = useState('');
  const [careerMonths, setCareerMonths] = useState('');
  const [currentAffiliation, setCurrentAffiliation] = useState('');
  const [desiredBranch, setDesiredBranch] = useState('');
  const [writtenDate, setWrittenDate] = useState('');
  // 응답 (선택 보기번호 1-base, 0 = 미응답)
  const [part1, setPart1] = useState<number[]>(emptyAnswers(PART1.length));
  const [part2, setPart2] = useState<number[]>(emptyAnswers(PART2.length));
  const [q13, setQ13] = useState('');
  const [q14, setQ14] = useState('');
  const [agreed, setAgreed] = useState(false);
  const [saving, setSaving] = useState(false);

  const readonly = mode === 'view';

  const reset = () => {
    setApplicantName(''); setPhone(''); setCareerYears(''); setCareerMonths('');
    setCurrentAffiliation(''); setDesiredBranch(''); setWrittenDate('');
    setPart1(emptyAnswers(PART1.length)); setPart2(emptyAnswers(PART2.length));
    setQ13(''); setQ14(''); setAgreed(false);
  };

  useEffect(() => {
    if (!open) return;
    if (mode === 'create') { reset(); return; }
    if (mode === 'view' && surveyId != null) {
      hrApi.getEmployeeSurvey(surveyId).then((res) => {
        const d = res.data as any;
        setApplicantName(d.applicantName ?? '');
        setPhone(d.phone ?? '');
        setCareerYears(d.careerYears != null ? String(d.careerYears) : '');
        setCareerMonths(d.careerMonths != null ? String(d.careerMonths) : '');
        setCurrentAffiliation(d.currentAffiliation ?? '');
        setDesiredBranch(d.desiredBranch ?? '');
        setWrittenDate(d.writtenDate ?? '');
        setPart1((d.part1 ?? emptyAnswers(PART1.length)).map((v: any) => v ?? 0));
        setPart2((d.part2 ?? emptyAnswers(PART2.length)).map((v: any) => v ?? 0));
        setQ13(d.q13 ?? '');
        setQ14(d.q14 ?? '');
        setAgreed(d.agreedYn === 'T');
      }).catch((e) => alert(e?.message ?? '설문 조회 실패'));
    }
  }, [open, mode, surveyId]);

  if (!open) return null;

  const pick = (which: 1 | 2, qIdx: number, optNo: number) => {
    if (readonly) return;
    if (which === 1) setPart1((p) => p.map((v, i) => (i === qIdx ? optNo : v)));
    else setPart2((p) => p.map((v, i) => (i === qIdx ? optNo : v)));
  };

  const handleDelete = async () => {
    if (surveyId == null) return;
    if (!confirm('이 설문 응답을 삭제하시겠습니까?')) return;
    setSaving(true);
    try {
      await hrApi.deleteEmployeeSurvey(surveyId);
      alert('삭제되었습니다.');
      onSaved?.();
      onClose();
    } catch (e: any) {
      alert(e?.message ?? '삭제 실패');
    } finally {
      setSaving(false);
    }
  };

  const handleSave = async () => {
    if (!applicantName.trim()) { alert('성명을 입력해 주세요.'); return; }
    if (!agreed) { alert('개인정보 수집·이용에 동의해야 등록할 수 있습니다.'); return; }
    setSaving(true);
    try {
      await hrApi.createEmployeeSurvey({
        applicantName: applicantName.trim(),
        phone: phone || undefined,
        careerYears: careerYears ? Number(careerYears) : null,
        careerMonths: careerMonths ? Number(careerMonths) : null,
        currentAffiliation: currentAffiliation || undefined,
        desiredBranch: desiredBranch || undefined,
        writtenDate: writtenDate || undefined,
        part1: part1.map((v) => v || null),
        part2: part2.map((v) => v || null),
        q13: q13 || undefined,
        q14: q14 || undefined,
        agreedPrivacy: agreed,
      });
      alert('설문이 등록되었습니다.');
      onSaved?.();
      onClose();
    } catch (e: any) {
      alert(e?.message ?? '등록 실패');
    } finally {
      setSaving(false);
    }
  };

  // ── 스타일 ──
  const ink = '#1f2733', sub = '#5b6675', line = '#dde3ec', pri = '#2563eb', soft = '#eef3fb';
  const infoTh: React.CSSProperties = { background: soft, color: sub, fontWeight: 700, textAlign: 'left', width: 90, padding: '8px 10px', border: `1px solid ${line}`, fontSize: 12.5, whiteSpace: 'nowrap' };
  const infoTd: React.CSSProperties = { padding: '6px 10px', border: `1px solid ${line}`, fontSize: 12.5 };
  const inputStyle: React.CSSProperties = { border: `1px solid ${line}`, borderRadius: 6, padding: '5px 8px', fontSize: 12.5, width: '100%' };
  const h2Style: React.CSSProperties = { fontSize: 15, fontWeight: 800, margin: '22px 0 6px', paddingBottom: 6, borderBottom: `2px solid ${ink}`, display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', color: ink };

  const renderQuestions = (which: 1 | 2, list: typeof PART1, answers: number[]) =>
    list.map((q, qIdx) => (
      <div key={q.no} style={{ margin: '14px 0' }}>
        <div style={{ fontSize: 13.5, fontWeight: 700, marginBottom: 6 }}>
          <span style={{ display: 'inline-block', minWidth: 22, color: pri, fontWeight: 800 }}>{q.no}.</span>
          {q.text}
        </div>
        {q.options?.map((opt, j) => {
          const optNo = j + 1;
          const selected = answers[qIdx] === optNo;
          return (
            <label
              key={j}
              onClick={() => pick(which, qIdx, optNo)}
              style={{
                display: 'flex', alignItems: 'flex-start', gap: 9,
                border: `1px solid ${selected ? pri : line}`, borderRadius: 8,
                padding: '8px 12px', margin: '6px 0 6px 24px', fontSize: 13,
                cursor: readonly ? 'default' : 'pointer',
                background: selected ? '#eef4ff' : '#fff',
              }}
            >
              <span style={{
                flexShrink: 0, width: 20, height: 20, borderRadius: '50%',
                border: `1px solid ${selected ? pri : '#c2ccdb'}`,
                color: selected ? pri : sub, fontSize: 11,
                display: 'flex', alignItems: 'center', justifyContent: 'center',
              }}>{optNo}</span>
              <span>{opt}</span>
            </label>
          );
        })}
      </div>
    ));

  return (
    <div className="modal-overlay" onClick={onClose}>
      <div className="modal-dialog" style={{ minWidth: 720, maxWidth: 860 }} onClick={(e) => e.stopPropagation()}>
        <div className="modal-header" style={{ padding: '8px 14px', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <h3 className="modal-title" style={{ fontSize: 14 }}>
            설계사 인성·열정 자가진단 설문{readonly ? ' (열람)' : ' 등록'}
          </h3>
          <div style={{ display: 'flex', gap: 4 }}>
            {!readonly && (
              <button type="button" className="btn btn-primary btn-sm" onClick={handleSave} disabled={saving}>
                {saving ? '저장 중…' : '저장'}
              </button>
            )}
            {readonly && surveyId != null && (
              <button type="button" className="btn btn-danger btn-sm" onClick={handleDelete} disabled={saving}>삭제</button>
            )}
            <button type="button" className="btn btn-secondary btn-sm" onClick={onClose}>닫기</button>
          </div>
        </div>

        <div className="modal-body" style={{ padding: '14px 20px', maxHeight: '80vh', overflowY: 'auto', background: '#fff' }}>
          <div style={{ fontSize: 11, fontWeight: 800, letterSpacing: 2, color: pri }}>ROOT FINANCIAL GROUP</div>
          <div style={{ fontSize: 13, color: sub, margin: '2px 0 6px' }}>위촉 전 자가진단 · 소요시간 약 10분</div>
          <div style={{ background: soft, borderRadius: 8, padding: '12px 14px', fontSize: 12.5, color: '#33405a', margin: '10px 0 4px' }}>
            {SURVEY_INTRO}
          </div>

          {/* 응답자 정보 */}
          <div style={h2Style}>응답자 정보</div>
          <table style={{ width: '100%', borderCollapse: 'collapse' }}>
            <tbody>
              <tr>
                <th style={infoTh}>성명</th>
                <td style={infoTd}>
                  <input style={inputStyle} value={applicantName} readOnly={readonly}
                    onChange={(e) => setApplicantName(e.target.value)} placeholder="성명" />
                </td>
                <th style={infoTh}>연락처</th>
                <td style={infoTd}>
                  <input style={inputStyle} value={phone} readOnly={readonly}
                    onChange={(e) => setPhone(e.target.value)} placeholder="010-0000-0000" />
                </td>
              </tr>
              <tr>
                <th style={infoTh}>보험경력</th>
                <td style={infoTd}>
                  <span style={{ display: 'inline-flex', gap: 6, alignItems: 'center' }}>
                    <input style={{ ...inputStyle, width: 70 }} value={careerYears} readOnly={readonly}
                      onChange={(e) => setCareerYears(e.target.value.replace(/[^0-9]/g, ''))} /> 년
                    <input style={{ ...inputStyle, width: 70 }} value={careerMonths} readOnly={readonly}
                      onChange={(e) => setCareerMonths(e.target.value.replace(/[^0-9]/g, ''))} /> 개월
                  </span>
                </td>
                <th style={infoTh}>현/전 소속</th>
                <td style={infoTd}>
                  <input style={inputStyle} value={currentAffiliation} readOnly={readonly}
                    onChange={(e) => setCurrentAffiliation(e.target.value)} />
                </td>
              </tr>
              <tr>
                <th style={infoTh}>희망지점</th>
                <td style={infoTd}>
                  <input style={inputStyle} value={desiredBranch} readOnly={readonly}
                    onChange={(e) => setDesiredBranch(e.target.value)} />
                </td>
                <th style={infoTh}>작성일</th>
                <td style={infoTd}>
                  <input type="date" style={inputStyle} value={writtenDate} readOnly={readonly}
                    onChange={(e) => setWrittenDate(e.target.value)} />
                </td>
              </tr>
            </tbody>
          </table>

          {/* Part 1 */}
          <div style={h2Style}>
            Part 1. 가치관 진단 <small style={{ fontSize: 12, fontWeight: 600, color: sub }}>각 문항당 1개 선택</small>
          </div>
          {renderQuestions(1, PART1, part1)}

          {/* Part 2 */}
          <div style={h2Style}>
            Part 2. 업무 태도 진단 <small style={{ fontSize: 12, fontWeight: 600, color: sub }}>각 문항당 1개 선택</small>
          </div>
          {renderQuestions(2, PART2, part2)}

          {/* Part 3 */}
          <div style={h2Style}>
            Part 3. 자유 응답 <small style={{ fontSize: 12, fontWeight: 600, color: sub }}>각 3~5줄 내외</small>
          </div>
          <div style={{ margin: '12px 0' }}>
            <div style={{ fontSize: 13.5, fontWeight: 700, marginBottom: 6 }}>
              <span style={{ display: 'inline-block', minWidth: 22, color: pri, fontWeight: 800 }}>{PART3[0].no}.</span>
              {PART3[0].text}
            </div>
            <textarea style={{ ...inputStyle, minHeight: 70, resize: 'vertical' }} value={q13} readOnly={readonly}
              onChange={(e) => setQ13(e.target.value)} />
          </div>
          <div style={{ margin: '12px 0' }}>
            <div style={{ fontSize: 13.5, fontWeight: 700, marginBottom: 6 }}>
              <span style={{ display: 'inline-block', minWidth: 22, color: pri, fontWeight: 800 }}>{PART3[1].no}.</span>
              {PART3[1].text}
            </div>
            <textarea style={{ ...inputStyle, minHeight: 70, resize: 'vertical' }} value={q14} readOnly={readonly}
              onChange={(e) => setQ14(e.target.value)} />
          </div>

          {/* 동의 */}
          <div style={{ fontSize: 12, color: sub, background: soft, borderRadius: 8, padding: '12px 14px', marginTop: 18 }}>
            <label style={{ display: 'flex', gap: 8, alignItems: 'flex-start', cursor: readonly ? 'default' : 'pointer' }}>
              <input type="checkbox" checked={agreed} disabled={readonly}
                onChange={(e) => setAgreed(e.target.checked)} style={{ marginTop: 3 }} />
              <span><b>[개인정보 수집·이용 동의]</b> {CONSENT_TEXT}</span>
            </label>
          </div>
        </div>
      </div>
    </div>
  );
}
