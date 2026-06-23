import { useEffect, useState } from 'react';
import { useParams } from 'react-router-dom';
import apiClient from '../../api/client';

/**
 * 공개 AI 사전 설문지 페이지 — 알림톡 진입 (인증 무관).
 *
 * 라우트: /survey/:token (App.tsx 의 AppRouter 가 인증 분기보다 먼저 매칭)
 *
 * 흐름:
 *  - mount: GET /api/v1/public/surveys/{token} → 메타 (이름·만료·상태)
 *  - 작성: 10문항 + 필수 동의(③ 개인정보)
 *  - 제출: POST /api/v1/public/surveys/{token} → 감사 화면
 *  - 상태 분기: 'completed' (이미 제출) / 'expired' / 'notFound' / 'editable'
 */

type Meta = {
  customerName: string;
  birthDate: string | null;
  phone: string;
  expiresAt: string;
  status: 'S' | 'C' | 'E';
  editable: boolean;
};

type AnswerState = { options: string[]; custom?: string; priorities?: string[] };

const Q1_OPTIONS = ['사무직 / 회사원', '전문직 (의사, 변호사 등)', '자영업 / 사업가', '프리랜서 / 1인 기업', '공무원 / 공공기관', '생산직 / 기술직', '주부 / 무직 / 구직 중', '기타'];
const Q2_OPTIONS = ['외향적 / 적극적', '내향적 / 신중함', '계획적 / 분석적', '즉흥적 / 직관적', '안정 추구', '도전 추구', '가족·관계 중심', '성취·자기실현 중심'];
const Q3_OPTIONS = ['300만 원 미만', '300만~500만 원', '500만~700만 원', '700만~1,000만 원', '1,000만 원 이상', '비정기적 수입'];
const Q4_OPTIONS = ['지출 > 소득 (마이너스)', '거의 다 지출, 저축 거의 없음', '약 10~30% 저축 중', '약 30~50% 저축 중', '50% 이상 저축', '잘 모르겠음 / 가계부 미작성'];
const Q5_OPTIONS = ['예금 / 적금', '주식·펀드·ETF', '부동산 (자가)', '부동산 (투자용)', '가상자산', '연금 / 보험(저축성)', '사업체 자산', '별다른 자산 없음'];
const Q6_OPTIONS = ['미혼 / 1인 가구', '기혼 / 자녀 없음', '기혼 / 미취학 자녀', '기혼 / 초중고 자녀', '기혼 / 성인 자녀', '한부모 가정', '부모님 부양 중', '기타'];
const Q7_OPTIONS = ['[재무] 노후 자금 / 주택 / 부채', '[재무] 자녀 교육비 / 자산 운용', '[직업] 이직·창업·번아웃', '[직업] 은퇴 / 인생 2막', '[가족] 자녀 교육·진로', '[가족] 부모님 건강·부양', '[가족] 배우자·결혼 관계', '[건강] 본인 건강 관리', '[관계] 인간관계 / 사회생활', '특별한 고민 없음'];
const Q8_OPTIONS = ['운동·건강', '여행·여가', '문화·콘텐츠', '재테크·자기계발', '가족·반려', '기타 / 특별 관심'];
const Q9_OPTIONS = ['사회 초년생', '연애 중 / 결혼 준비', '신혼 / 자녀 계획', '육아·가정 형성기', '자녀 독립 / 중년기', '은퇴 준비 / 노후 진입', '재취업 / 인생 2막'];
const Q10_OPTIONS = ['재무 / 돈', '건강 / 컨디션', '가족 / 관계', '일 / 커리어', '자기계발 / 배움', '노후 / 미래', '취미 / 라이프', '마음 / 정서', '사회 이슈', '특별히 없음'];

export default function PlannerCustomerSurvey() {
  const { token = '' } = useParams();

  const [meta, setMeta] = useState<Meta | null>(null);
  const [loadStatus, setLoadStatus] = useState<'loading' | 'ok' | 'notFound' | 'expired' | 'completed' | 'error'>('loading');
  const [loadError, setLoadError] = useState<string | null>(null);

  const [birthDate, setBirthDate] = useState('');

  const [q1, setQ1] = useState<AnswerState>({ options: [], custom: '' });
  const [q2, setQ2] = useState<AnswerState>({ options: [], custom: '' });
  const [q3, setQ3] = useState<AnswerState>({ options: [], custom: '' });
  const [q4, setQ4] = useState<AnswerState>({ options: [], custom: '' });
  const [q5, setQ5] = useState<AnswerState>({ options: [], custom: '' });
  const [q6, setQ6] = useState<AnswerState>({ options: [], custom: '' });
  const [q7, setQ7] = useState<AnswerState>({ options: [], priorities: [], custom: '' });
  const [q8, setQ8] = useState<AnswerState>({ options: [] });
  const [q9, setQ9] = useState<AnswerState>({ options: [], custom: '' });
  const [q10, setQ10] = useState<AnswerState>({ options: [], custom: '' });

  const [mydataAuth, setMydataAuth] = useState(false);
  const [credit4uAuth, setCredit4uAuth] = useState(false);
  const [privacy, setPrivacy] = useState(false);

  // 크레딧포유 자격증명 (선택) — ② 동의 시에만 입력란 노출. 입력하면 보고서 출력 시 설계사 폼에 자동 채움.
  const [credit4uIdInput, setCredit4uIdInput] = useState('');
  const [credit4uPwInput, setCredit4uPwInput] = useState('');

  const [submitting, setSubmitting] = useState(false);
  const [submitError, setSubmitError] = useState<string | null>(null);
  const [submitted, setSubmitted] = useState(false);

  // 간단 알림 팝업 (Q 미응답 / 필수 동의 미체크 안내)
  const [alertOpen, setAlertOpen] = useState(false);
  const [alertMessage, setAlertMessage] = useState('');
  const showAlert = (msg: string) => { setAlertMessage(msg); setAlertOpen(true); };

  useEffect(() => {
    if (!token) {
      setLoadStatus('notFound');
      return;
    }
    apiClient.get<Meta>(`/v1/public/surveys/${token}`)
      .then((res) => {
        const m = res.data;
        setMeta(m);
        if (m.status === 'C') setLoadStatus('completed');
        else if (!m.editable || m.status === 'E') setLoadStatus('expired');
        else setLoadStatus('ok');
        // 생년월일 prefill (있는 경우)
        if (m.birthDate && m.birthDate.length === 8) {
          setBirthDate(`${m.birthDate.slice(0, 4)}-${m.birthDate.slice(4, 6)}-${m.birthDate.slice(6, 8)}`);
        }
      })
      .catch((e: any) => {
        if (e?.response?.status === 404) {
          setLoadStatus('notFound');
        } else {
          setLoadStatus('error');
          setLoadError(e?.response?.data?.message || e?.message || '설문지를 불러오지 못했어요.');
        }
      });
  }, [token]);

  const togglePriority = (state: AnswerState, opt: string): AnswerState => {
    const pri = state.priorities ?? [];
    if (pri.includes(opt)) return { ...state, priorities: pri.filter((o) => o !== opt) };
    if (pri.length >= 2) return state;
    return { ...state, priorities: [...pri, opt] };
  };

  const handleReset = () => {
    setQ1({ options: [], custom: '' });
    setQ2({ options: [], custom: '' });
    setQ3({ options: [], custom: '' });
    setQ4({ options: [], custom: '' });
    setQ5({ options: [], custom: '' });
    setQ6({ options: [], custom: '' });
    setQ7({ options: [], priorities: [], custom: '' });
    setQ8({ options: [] });
    setQ9({ options: [], custom: '' });
    setQ10({ options: [], custom: '' });
    setMydataAuth(false);
    setCredit4uAuth(false);
    setPrivacy(false);
    setSubmitError(null);
  };

  const handleSubmit = () => {
    // 미응답 문항을 라벨로 모음
    const missing: string[] = [];
    if (q1.options.length === 0) missing.push('Q1. 직업');
    if (q2.options.length === 0) missing.push('Q2. 성향·가치관');
    if (q3.options.length === 0) missing.push('Q3. 월 평균 세후 소득');
    if (q4.options.length === 0) missing.push('Q4. 월 평균 지출·저축 패턴');
    if (q5.options.length === 0) missing.push('Q5. 보유 자산·부채');
    if (q6.options.length === 0) missing.push('Q6. 가족 구성');
    if ((q7.priorities?.length ?? 0) === 0) missing.push('Q7. 가장 큰 고민');
    if (q8.options.length === 0) missing.push('Q8. 관심 영역');
    if (q9.options.length === 0) missing.push('Q9. 인생 단계');
    if (q10.options.length === 0) missing.push('Q10. 최근 관심·고민');

    if (missing.length > 0) {
      const list = missing.map((m) => `· ${m}`).join('\n');
      const head = missing.length === 1
        ? '아직 선택하지 않은 항목이 있어요.'
        : `아직 선택하지 않은 항목이 ${missing.length}개 있어요.`;
      showAlert(`${head}\n\n${list}`);
      return;
    }
    if (!privacy) {
      showAlert('③ 개인정보 수집·이용 및 AI 분석 활용 동의 (필수)에 체크해 주세요.');
      return;
    }
    if (!meta) return;
    setSubmitting(true);
    setSubmitError(null);
    // 크레딧포유 ID/비번 둘 다 입력됐을 때만 전송 (서버가 AES 암호화). 하나라도 비면 생략.
    const credId = credit4uIdInput.trim();
    const credPw = credit4uPwInput;
    const credentials = (credId && credPw)
      ? { credit4uId: credId, credit4uPassword: credPw }
      : undefined;
    apiClient.post(`/v1/public/surveys/${token}`, {
      customer: {
        name: meta.customerName,
        birthDate: birthDate.replace(/\D/g, '') || meta.birthDate || undefined,
        phone: meta.phone,
      },
      answers: {
        q1_job: q1,
        q2_personality: q2,
        q3_income: q3,
        q4_savings: q4,
        q5_assets: q5,
        q6_family: q6,
        q7_concern: { priorities: q7.priorities ?? [], custom: q7.custom ?? '' },
        q8_interests: { options: q8.options },
        q9_lifeStage: q9,
        q10_recentMind: q10,
      },
      consents: { mydataAuth, credit4uAuth, privacy },
      credentials,
    })
      .then(() => setSubmitted(true))
      .catch((e: any) => {
        if (e?.response?.status === 410) {
          setLoadStatus('expired');
        } else if (e?.response?.status === 409) {
          setLoadStatus('completed');
        } else {
          setSubmitError(e?.response?.data?.message || e?.message || '제출에 실패했어요. 다시 시도해 주세요.');
        }
      })
      .finally(() => setSubmitting(false));
  };

  // ── 분기 화면 ──
  if (loadStatus === 'loading') return <CenteredMessage title="설문지를 불러오는 중..." />;
  if (loadStatus === 'notFound') return <CenteredMessage title="설문지를 찾을 수 없어요" sub="링크를 다시 확인해 주세요." />;
  if (loadStatus === 'expired') return <CenteredMessage title="만료된 설문지예요" sub="담당 설계사에게 다시 요청해 주세요." />;
  if (loadStatus === 'completed') return <CenteredMessage title="이미 제출하셨어요" sub="감사합니다. 담당 설계사가 응답을 확인했어요." />;
  if (loadStatus === 'error') return <CenteredMessage title="설문지를 불러오지 못했어요" sub={loadError ?? '잠시 후 다시 시도해 주세요.'} />;

  if (submitted) {
    return <CenteredMessage title="제출 완료!" sub="응답이 담당 설계사에게 전달됐어요. 감사합니다 :)" />;
  }

  return (
    <div className="fcs-page">
      <header className="fcs-header">
        <h1 className="fcs-title">AI 멘토링 고객 사전 설문지</h1>
        <p className="fcs-sub">
          AI 퍼스널 멘토링 보고서 작성을 위해 사전 정보를 입력해 주세요.<br />
          작성한 내용은 보고서 생성 외 목적으로 사용되지 않습니다.
        </p>
      </header>

      {/* 고객 정보 */}
      <section className="fcs-section">
        <h2 className="fcs-section-title">고객 정보</h2>
        <div className="fcs-form-grid">
          <div className="fcs-field">
            <label className="fcs-label fcs-label--required">고객 성명</label>
            <input type="text" className="fcs-input" value={meta!.customerName} readOnly />
          </div>
          <div className="fcs-field">
            <label className="fcs-label">생년월일</label>
            <input
              type="date"
              className="fcs-input"
              value={birthDate}
              onChange={(e) => setBirthDate(e.target.value)}
              max={new Date().toISOString().slice(0, 10)}
            />
          </div>
          <div className="fcs-field">
            <label className="fcs-label">연락처</label>
            <input type="text" className="fcs-input" value={formatPhone(meta!.phone)} readOnly />
          </div>
        </div>
      </section>

      {/* Q1 — 단일 선택 */}
      <QuestionSection
        no="Q1" tag="직업" title="현재 어떤 일을 하고 계신가요?"
        note="AI 멘토링 톤 결정에 사용되는 핵심 문항입니다."
        options={Q1_OPTIONS} state={q1} setState={setQ1}
        single
        customPlaceholder="회사명·직급·연차 등을 자유롭게 적어주세요"
      />

      {/* Q2 */}
      <QuestionSection
        no="Q2" tag="성향/가치관" title="대화하면서 느껴지는 성향을 선택해주세요. (복수 선택)"
        options={Q2_OPTIONS} state={q2} setState={setQ2}
        customPlaceholder="본인의 성향을 자유롭게 적어주세요"
      />

      {/* Q3 — 단일 선택 */}
      <QuestionSection
        no="Q3" tag="소득수준" title="월 평균 세후 소득은 어느 구간인가요?"
        options={Q3_OPTIONS} state={q3} setState={setQ3}
        single
        customPlaceholder="추가로 알려주실 내용이 있다면"
      />

      {/* Q4 — 단일 선택 */}
      <QuestionSection
        no="Q4" tag="소득수준" title="월 평균 지출·저축 패턴은 어떻습니까?"
        options={Q4_OPTIONS} state={q4} setState={setQ4}
        single
        customPlaceholder="큰 지출이나 저축 방식이 있다면"
      />

      {/* Q5 */}
      <QuestionSection
        no="Q5" tag="자산현황" title="현재 보유 자산과 부채 상황은? (복수 선택)"
        options={Q5_OPTIONS} state={q5} setState={setQ5}
        customPlaceholder="대략적인 자산·부채 규모를 적어주세요"
      />

      {/* Q6 — 단일 선택 */}
      <QuestionSection
        no="Q6" tag="가족" title="현재 가족 구성은?"
        options={Q6_OPTIONS} state={q6} setState={setQ6}
        single
        customPlaceholder="가족 구성에 대해 자유롭게"
      />

      {/* Q7 — 1·2 순위 */}
      <section className="fcs-section">
        <div className="fcs-q-head">
          <span className="fcs-q-no">Q7</span><span className="fcs-q-tag">종합 고민</span>
        </div>
        <h3 className="fcs-q-title">현재 가장 큰 고민은? (1·2순위로 2개까지 선택)</h3>
        <p className="fcs-q-note">AI 종합 코칭의 핵심 자료. 직업·가족·재무 고민이 통합되는 가장 중요한 문항입니다.</p>
        <div className="fcs-options fcs-options--2col">
          {Q7_OPTIONS.map((opt) => {
            const idx = (q7.priorities ?? []).indexOf(opt);
            const checked = idx >= 0;
            return (
              <label key={opt} className={`fcs-opt${checked ? ' is-checked' : ''}`}>
                <input
                  type="checkbox"
                  checked={checked}
                  onChange={() => setQ7((s) => togglePriority(s, opt))}
                />
                <span className="fcs-opt-text">
                  {checked && <span className="fcs-opt-pri">{idx + 1}순위</span>}
                  {opt}
                </span>
              </label>
            );
          })}
        </div>
        <label className="fcs-custom-label">자유 입력</label>
        <textarea
          className="fcs-textarea"
          placeholder="구체적인 상황을 함께 적어주세요"
          value={q7.custom ?? ''}
          onChange={(e) => setQ7((s) => ({ ...s, custom: e.target.value }))}
        />
      </section>

      {/* Q8 — 관심사 (체크박스만, custom 없음) */}
      <section className="fcs-section">
        <div className="fcs-q-head">
          <span className="fcs-q-no">Q8</span><span className="fcs-q-tag">관심사</span>
        </div>
        <h3 className="fcs-q-title">관심 있는 영역을 선택해 주세요</h3>
        <p className="fcs-q-note">관심 영역이 AI 대화의 진입점이 됩니다. 1개 이상 선택해 주세요.</p>
        <div className="fcs-options fcs-options--1col">
          {Q8_OPTIONS.map((opt) => {
            const checked = q8.options.includes(opt);
            return (
              <label key={opt} className={`fcs-opt${checked ? ' is-checked' : ''}`}>
                <input
                  type="checkbox"
                  checked={checked}
                  onChange={() => setQ8((s) => ({
                    ...s,
                    options: s.options.includes(opt)
                      ? s.options.filter((o) => o !== opt)
                      : [...s.options, opt],
                  }))}
                />
                <span className="fcs-opt-text">{opt}</span>
              </label>
            );
          })}
        </div>
      </section>

      {/* Q9 — 단일 선택 */}
      <QuestionSection
        no="Q9" tag="라이프 단계" title="현재 본인의 인생 단계는?"
        options={Q9_OPTIONS} state={q9} setState={setQ9}
        single
        customPlaceholder="현재 상황을 구체적으로 적어주세요"
      />

      {/* Q10 — 최대 1000자 */}
      <section className="fcs-section">
        <div className="fcs-q-head">
          <span className="fcs-q-no">Q10</span><span className="fcs-q-tag">최근 관심·고민</span>
        </div>
        <h3 className="fcs-q-title">최근 가장 관심 가거나 마음 쓰이는 일은?</h3>
        <p className="fcs-q-note">앞 문항에서 다 담지 못한「지금 이 순간 가장 마음 쓰이는 일」을 자유롭게. AI 종합 코칭의 마무리 컨텍스트.</p>
        <div className="fcs-options fcs-options--2col">
          {Q10_OPTIONS.map((opt) => {
            const checked = q10.options.includes(opt);
            return (
              <label key={opt} className={`fcs-opt${checked ? ' is-checked' : ''}`}>
                <input
                  type="checkbox"
                  checked={checked}
                  onChange={() => setQ10((s) => ({
                    ...s,
                    options: s.options.includes(opt)
                      ? s.options.filter((o) => o !== opt)
                      : [...s.options, opt],
                  }))}
                />
                <span className="fcs-opt-text">{opt}</span>
              </label>
            );
          })}
        </div>
        <label className="fcs-custom-label">자유 입력</label>
        <textarea
          className="fcs-textarea"
          maxLength={1000}
          placeholder="떠오르는 대로 자유롭게 (최대 1000자)"
          value={q10.custom ?? ''}
          onChange={(e) => setQ10((s) => ({ ...s, custom: e.target.value }))}
        />
        <div className="fcs-textarea-count">{(q10.custom ?? '').length} / 1000자</div>
      </section>

      {/* 정보 수집·이용 동의 */}
      <section className="fcs-section">
        <h2 className="fcs-section-title">정보 수집·이용 동의</h2>

        <label className="fcs-consent">
          <input type="checkbox" checked={mydataAuth} onChange={(e) => setMydataAuth(e.target.checked)} />
          <span>
            <strong>① 건강 정보 수집·이용 동의 (선택)</strong>
            <em>
              국민건강보험공단(NHIS)에서 본인의 건강검진 결과 · 진료 내역 · 투약 내역을 수집하여 AI 보고서 작성에 활용하는 것에 동의합니다.
            </em>
          </span>
        </label>

        <label className="fcs-consent">
          <input type="checkbox" checked={credit4uAuth} onChange={(e) => setCredit4uAuth(e.target.checked)} />
          <span>
            <strong>② 보험계약 정보 수집·이용 동의 (선택)</strong>
            <em>
              크레딧포유(한국신용정보원)에서 본인의 가입 보험계약 내역을 수집하여 AI 보고서 작성에 활용하는 것에 동의합니다.
            </em>
          </span>
        </label>

        {/* ② 동의 시에만 크레딧포유 ID/비번 입력란 노출 (선택). 미입력 시 담당 설계사가 직접 받음. */}
        {credit4uAuth && (
          <div className="fcs-form-grid">
            <p className="fcs-q-note">
              아래에 크레딧포유 ID·비밀번호를 입력해 주시면 담당 설계사가 더 빠르게 보험계약을 조회할 수 있어요.
              입력은 선택이며, 비밀번호는 안전하게 암호화되어 저장됩니다.
            </p>
            <div className="fcs-field">
              <label className="fcs-label">크레딧포유 ID</label>
              <input
                type="text"
                className="fcs-input"
                value={credit4uIdInput}
                onChange={(e) => setCredit4uIdInput(e.target.value)}
                autoComplete="off"
                placeholder="크레딧포유 로그인 ID (선택)"
              />
            </div>
            <div className="fcs-field">
              <label className="fcs-label">크레딧포유 비밀번호</label>
              <input
                type="password"
                className="fcs-input"
                value={credit4uPwInput}
                onChange={(e) => setCredit4uPwInput(e.target.value)}
                autoComplete="new-password"
                placeholder="크레딧포유 로그인 비밀번호 (선택)"
              />
            </div>
          </div>
        )}

        <label className="fcs-consent fcs-consent--required">
          <input type="checkbox" checked={privacy} onChange={(e) => setPrivacy(e.target.checked)} />
          <span>
            <strong>* ③ 개인정보 수집·이용 및 AI 분석 활용 동의 (필수)</strong>
            <em>
              · 수집 항목: 이름, 생년월일, 휴대전화, 설문 응답(직업/소득/가족 등)<br />
              · 이용 목적: AI 보험 분석 보고서 작성<br />
              · 보유 기간: 보고서 발급일로부터 3년 (또는 동의 철회 시까지)<br />
              · 동의 거부 권리: 동의하지 않을 권리가 있으며, 거부 시 보고서가 작성되지 않습니다.
            </em>
          </span>
        </label>
      </section>

      {submitError && (
        <div className="fcs-error-banner">{submitError}</div>
      )}

      <div className="fcs-actions">
        <button
          type="button"
          className="fcs-btn fcs-btn--primary"
          onClick={handleSubmit}
          disabled={submitting}
        >
          {submitting ? '제출 중...' : '제출하기'}
        </button>
        <button
          type="button"
          className="fcs-btn fcs-btn--secondary"
          onClick={handleReset}
          disabled={submitting}
        >
          초기화
        </button>
      </div>

      {/* 입력 확인 팝업 */}
      {alertOpen && (
        <div className="fcs-alert-overlay" onClick={() => setAlertOpen(false)}>
          <div className="fcs-alert" onClick={(e) => e.stopPropagation()}>
            <h3 className="fcs-alert-title">입력 확인</h3>
            <p className="fcs-alert-msg">{alertMessage}</p>
            <button
              type="button"
              className="fcs-alert-btn"
              onClick={() => setAlertOpen(false)}
            >
              확인
            </button>
          </div>
        </div>
      )}
    </div>
  );
}

function QuestionSection({
  no, tag, title, note, options, state, setState, customPlaceholder, single,
}: {
  no: string; tag: string; title: string; note?: string;
  options: string[]; state: AnswerState;
  setState: React.Dispatch<React.SetStateAction<AnswerState>>;
  customPlaceholder?: string;
  /** true 면 라디오처럼 동작 (1개만 선택). 기본 false (체크박스). */
  single?: boolean;
}) {
  const toggle = (opt: string) => {
    setState((s) => {
      const has = s.options.includes(opt);
      if (single) {
        return has ? { ...s, options: [] } : { ...s, options: [opt] };
      }
      return has
        ? { ...s, options: s.options.filter((o) => o !== opt) }
        : { ...s, options: [...s.options, opt] };
    });
  };
  return (
    <section className="fcs-section">
      <div className="fcs-q-head">
        <span className="fcs-q-no">{no}</span><span className="fcs-q-tag">{tag}</span>
      </div>
      <h3 className="fcs-q-title">{title}</h3>
      {note && <p className="fcs-q-note">{note}</p>}
      <div className="fcs-options fcs-options--2col">
        {options.map((opt) => {
          const checked = state.options.includes(opt);
          return (
            <label key={opt} className={`fcs-opt${checked ? ' is-checked' : ''}`}>
              <input
                type={single ? 'radio' : 'checkbox'}
                name={single ? `fcs-${no}` : undefined}
                checked={checked}
                onChange={() => toggle(opt)}
              />
              <span className="fcs-opt-text">{opt}</span>
            </label>
          );
        })}
      </div>
      {customPlaceholder && (
        <>
          <label className="fcs-custom-label">자유 입력</label>
          <textarea
            className="fcs-textarea"
            placeholder={customPlaceholder}
            value={state.custom ?? ''}
            onChange={(e) => setState((s) => ({ ...s, custom: e.target.value }))}
          />
        </>
      )}
    </section>
  );
}

function CenteredMessage({ title, sub }: { title: string; sub?: string }) {
  return (
    <div className="fcs-page fcs-page--center">
      <div className="fcs-center-card">
        <h1 className="fcs-title">{title}</h1>
        {sub && <p className="fcs-sub">{sub}</p>}
      </div>
    </div>
  );
}

function formatPhone(digits: string): string {
  if (digits.length === 11) return `${digits.slice(0, 3)}-${digits.slice(3, 7)}-${digits.slice(7)}`;
  if (digits.length === 10) return `${digits.slice(0, 3)}-${digits.slice(3, 6)}-${digits.slice(6)}`;
  return digits;
}
