import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, FcSelect, PlannerPageHeader } from '../../components/fc';

/* ── Types ── */
type ClaimStep = 1 | 2 | 3 | 4;
type FilterTab = 'all' | 'clause' | 'case' | 'mediation';

const CLAIM_TYPE_OPTIONS = ['입원', '수술', '통원', '진단', '사망', '기타'];

interface ReviewItem {
  kind: 'clause' | 'case' | 'mediation' | 'warning';
  relevance: number;
  source: string;
  title: string;
  excerpt: string;
  note?: string;
  saved?: boolean;
}

const SAMPLE_REVIEW_ITEMS: ReviewItem[] = [
  {
    kind: 'clause',
    relevance: 98,
    source: '[상품명] · 제[N]조',
    title: '질병입원의료비 보장 조항 — 입원 일당 및 비급여 보장 범위',
    excerpt: '[ 약관 본문 발췌 — 가입 상품에서 자동 추출된 핵심 문장 1~2줄 ]',
    note: '본 진단이 보장 대상에 포함됨을 뒷받침',
    saved: true,
  },
  {
    kind: 'case',
    relevance: 92,
    source: '대법원 YYYY-MM-DD · YYYY다XXXXX',
    title: '[유사 진단] 질병입원의료비 지급 판결 — 보험사 책임 인정 사례',
    excerpt: '[ 판결 요지 1줄 — 어떤 쟁점에서 어떻게 결정되었는지 ]',
    note: '유사 진단명 + 동일 담보 + 면책 쟁점 일치',
  },
  {
    kind: 'mediation',
    relevance: 89,
    source: '금감원 분쟁조정위원회 · YYYY-XXXX호',
    title: '[유사 케이스] 보험금 지급 조정 결정 — 신청인 일부 인용',
    excerpt: '[ 조정 결과 요지 1줄 — 어떤 사실관계에서 어떻게 결정되었는지 ]',
  },
  {
    kind: 'warning',
    relevance: 0,
    source: '주의 — 쟁점 조항',
    title: '면책 조항 — 보장 제외 사유',
    excerpt: '[ 약관 본문 발췌 — 이 조항이 본 케이스에 적용될 경우 거절 사유가 될 수 있어 미리 검토 필요 ]',
  },
];

/* ─── Sidebar steps ─── */
interface StepDef {
  no: string;
  label: string;
  divider?: boolean;
  groupLabel?: string;
}
const STEPS: StepDef[] = [
  { no: '1', label: '청구 가능성 검토' },
  { no: '2', label: '원수사별 가이드' },
  { no: '3', label: '필요 서류 체크리스트' },
  { no: '4', label: '청구 사례·FAQ' },
  { no: '!', label: '이의제기·근거자료', divider: true, groupLabel: '거절 시 대응' },
];

export default function PlannerClaimRequest() {
  const navigate = useNavigate();
  const [activeStep, setActiveStep] = useState<ClaimStep>(1);
  const [customer, setCustomer] = useState('');
  const [claimType, setClaimType] = useState('');
  const [diagnosis, setDiagnosis] = useState('');
  const [filterTab, setFilterTab] = useState<FilterTab>('all');
  const [sortOrder, setSortOrder] = useState('관련도순');
  const [savedSet, setSavedSet] = useState<Set<number>>(
    () => new Set(SAMPLE_REVIEW_ITEMS.map((it, i) => (it.saved ? i : -1)).filter((i) => i >= 0)),
  );

  const toggleSaved = (idx: number) => {
    setSavedSet((prev) => {
      const next = new Set(prev);
      if (next.has(idx)) next.delete(idx);
      else next.add(idx);
      return next;
    });
  };

  const resetForm = () => {
    setCustomer('');
    setClaimType('');
    setDiagnosis('');
  };

  const visibleItems = SAMPLE_REVIEW_ITEMS
    .map((item, idx) => ({ item, idx }))
    .filter(({ item }) => {
      if (filterTab === 'all') return true;
      if (filterTab === 'clause') return item.kind === 'clause' || item.kind === 'warning';
      if (filterTab === 'case') return item.kind === 'case';
      if (filterTab === 'mediation') return item.kind === 'mediation';
      return true;
    });

  return (
    <div className="fccl-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '보험 청구', onClick: () => navigate('/planner/claim') },
          { label: '보험금 청구' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fccl-content">
        <PlannerPageHeader
          title="보험금 청구"
          subtitle="청구 전 가능성을 검토하고, 거절 시 근거 자료로 이의제기하세요."
        />

        <div className="fccl-tabs">
          <button type="button" className="fccl-tab active">청구 전 참고</button>
          <button type="button" className="fccl-tab">온라인 팩스</button>
        </div>

        <div className="fccl-layout">
          {/* Left Sidebar — Step nav + 거절 시 대응 */}
          <div className="fccl-side-col">
            <aside className="fccl-step-nav">
              <div className="fccl-step-nav-label">청구단계</div>
              <ul className="fccl-step-list">
                {STEPS.filter((s) => s.no !== '!').map((s, i) => {
                  const stepNum = (i + 1) as ClaimStep;
                  const isActive = activeStep === stepNum;
                  return (
                    <li key={s.no}>
                      <button
                        type="button"
                        className={`fccl-step-item${isActive ? ' active' : ''}`}
                        onClick={() => setActiveStep(stepNum)}
                      >
                        <span className="fccl-step-no">{s.no}</span>
                        <span className="fccl-step-label">{s.label}</span>
                      </button>
                    </li>
                  );
                })}
              </ul>
            </aside>

            <aside className="fccl-step-nav">
              <div className="fccl-step-nav-label">거절 시 대응</div>
              <ul className="fccl-step-list">
                {STEPS.filter((s) => s.no === '!').map((s) => (
                  <li key={s.no}>
                    <button type="button" className="fccl-step-item warn">
                      <span className="fccl-step-no">{s.no}</span>
                      <span className="fccl-step-label">{s.label}</span>
                    </button>
                  </li>
                ))}
              </ul>
            </aside>

            <button type="button" className="fccl-step-cta">
              바로 팩스 보내기
              <span className="material-symbols-rounded fccl-step-cta-icon">arrow_forward</span>
            </button>
          </div>

          {/* Main */}
          <div className="fccl-main">
            {/* Section 1: 청구 가능성 검토 (form) */}
            <section className="fccl-section">
              <h2 className="fccl-section-title">청구 가능성 검토</h2>
              <p className="fccl-section-sub">
                고객의 가입 상품과 진단을 입력하면, 보장 여부를 가늠할 수 있는 약관 조항·관련 판례·분쟁 조정례를 참고용으로 검색해드려요.
              </p>
              <hr className="fccl-section-divider" />

              <div className="fccl-form">
                <div className="fccl-form-row">
                  <div className="fccl-field">
                    <label className="fccl-label">고객 선택 <span className="fccl-required">*</span></label>
                    <input
                      type="text"
                      className="fccl-input"
                      placeholder="이름·휴대전화로 검색…"
                      value={customer}
                      onChange={(e) => setCustomer(e.target.value)}
                    />
                  </div>

                  <div className="fccl-field">
                    <label className="fccl-label">청구 유형 <span className="fccl-required">*</span></label>
                    <FcSelect
                      value={claimType}
                      onChange={setClaimType}
                      options={[...CLAIM_TYPE_OPTIONS]}
                      placeholder="청구 유형 선택"
                    />
                  </div>
                </div>

                <div className="fccl-field">
                  <label className="fccl-label">진단명·질병코드(KCD)·증상 키워드 <span className="fccl-required">*</span></label>
                  <input
                    type="text"
                    className="fccl-input"
                    placeholder="예) 갑상선암 C73 / 협심증 I20 / 추간판탈출증 M51…"
                    value={diagnosis}
                    onChange={(e) => setDiagnosis(e.target.value)}
                  />
                </div>
              </div>

              <div className="fccl-form-actions">
                <button type="button" className="fccl-btn fccl-btn--ghost" onClick={resetForm}>초기화</button>
                <button type="button" className="fccl-btn fccl-btn--primary">청구 가능성 검토</button>
                <button type="button" className="fccl-btn fccl-btn--accent-ghost">검토 없이 바로 청구</button>
              </div>
            </section>

            {/* Section 2: 검토 결과 */}
            <section className="fccl-section">
              <h2 className="fccl-section-title">검토 결과</h2>
              <p className="fccl-section-sub">[고객명] · [진단명] · 청구 유형 [입원] · 가입 상품 [상품명]</p>
              <hr className="fccl-section-divider fccl-section-divider--mb16" />

              <div className="fccl-result-row">
                <div className="fccl-result-card fccl-result-card--accent">
                  <div className="fccl-result-card-head">
                    <h3 className="fccl-result-card-title">보장 가능성 — 참고 지표</h3>
                    <span className="fccl-tag fccl-tag--green">근거자료 풍부</span>
                  </div>
                  <div className="fccl-result-gauge">
                    <div className="fccl-result-gauge-bar"><div className="fccl-result-gauge-fill" style={{ width: '72%' }} /></div>
                  </div>
                  <p className="fccl-result-card-desc">
                    본 지표는 가입 상품 약관과 유사 판례·조정례의 일치도를 종합한 참고용 추정치입니다. 실제 지급 여부는 원수사 심사로 결정되며, 이 수치는 청구 가부를 보장하지 않습니다.
                  </p>
                </div>

                <div className="fccl-result-card fccl-result-card--summary">
                  <h3 className="fccl-result-card-title">
                    <img src="/star.svg" alt="" className="fccl-result-card-icon" />
                    AI 케이스 요약
                  </h3>
                  <p className="fccl-result-card-desc">
                    고객의 가입 상품 약관상 본 진단은 ①번 조항의 보장 대상에 해당할 가능성이 큽니다. 다만 ②번 면책 조항이 쟁점이 될 수 있어, 청구 시 ③④번 판례와 ⑤번 분쟁 조정례를 참고하시면 도움이 됩니다. 거절될 경우 동일 자료를 이의제기 근거로 활용할 수 있습니다.
                  </p>
                </div>
              </div>

              <div className="fccl-result-filters">
                <button type="button" className={`fccl-chip${filterTab === 'all' ? ' active' : ''}`} onClick={() => setFilterTab('all')}>
                  전체 <span className="fccl-chip-count">9</span>
                </button>
                <button type="button" className={`fccl-chip${filterTab === 'clause' ? ' active' : ''}`} onClick={() => setFilterTab('clause')}>
                  약관조항 <span className="fccl-chip-count">3</span>
                </button>
                <button type="button" className={`fccl-chip${filterTab === 'case' ? ' active' : ''}`} onClick={() => setFilterTab('case')}>
                  판례 <span className="fccl-chip-count">4</span>
                </button>
                <button type="button" className={`fccl-chip${filterTab === 'mediation' ? ' active' : ''}`} onClick={() => setFilterTab('mediation')}>
                  분쟁 조정례 <span className="fccl-chip-count">2</span>
                </button>
                <div className="fccl-result-sort">
                  <FcSelect
                    value={sortOrder}
                    options={['관련도순', '최신순', '가나다순']}
                    onChange={setSortOrder}
                    width={140}
                  />
                </div>
              </div>

              <div className="fccl-result-list">
                {visibleItems.map(({ item, idx }) => {
                  const isSaved = savedSet.has(idx);
                  return (
                    <div key={idx} className={`fccl-review-card${item.kind === 'warning' ? ' fccl-review-card--warn' : ''}`}>
                      <div className="fccl-review-head">
                        <span className={`fccl-review-tag fccl-review-tag--${item.kind}`}>
                          {item.kind === 'clause' ? '약관조항' : item.kind === 'case' ? '판례' : item.kind === 'mediation' ? '분쟁 조정례' : '약관조항'}
                        </span>
                        {item.kind === 'warning' ? (
                          <span className="fccl-review-warn-tag">주의 — 쟁점 조항</span>
                        ) : (
                          <span className="fccl-review-relevance">관련도 {item.relevance}%</span>
                        )}
                        {item.kind !== 'warning' && <span className="fccl-review-source">{item.source}</span>}
                      </div>
                      <div className="fccl-review-title">{item.title}</div>
                      <div className="fccl-review-excerpt">{item.excerpt}</div>
                      <hr className="fccl-review-divider" />
                      <div className="fccl-review-footer">
                        {item.note ? <div className="fccl-review-note">{item.note}</div> : <span />}
                        <div className="fccl-review-actions">
                          <button
                            type="button"
                            className={`fccl-review-action${isSaved ? ' saved' : ''}`}
                            onClick={() => toggleSaved(idx)}
                          >
                            {isSaved && <span className="material-symbols-rounded fccl-review-action-icon">check</span>}
                            {isSaved ? '담기 완료' : '메모 담기'}
                          </button>
                          <button type="button" className="fccl-review-action fccl-review-action--ghost">원문 보기</button>
                        </div>
                      </div>
                    </div>
                  );
                })}
              </div>

              <button type="button" className="fccl-more-btn">남은 5건 더보기 ↓</button>
            </section>

            {/* Section 3: 근거 자료 메모 + 다음 단계 안내 (가로 2칸) */}
            <div className="fccl-bottom-row">
              <section className="fccl-section fccl-bottom-card">
                <h3 className="fccl-bottom-card-title">근거 자료 메모</h3>
                <p className="fccl-bottom-card-desc">
                  검토한 자료는 고객 메모에 저장됩니다.<br />
                  거절 시 이의제기에서 바로 불러올 수 있어요.
                </p>
              </section>
              <section className="fccl-section fccl-bottom-card">
                <h3 className="fccl-bottom-card-title">다음 단계 안내</h3>
                <p className="fccl-bottom-card-desc">
                  검토 결과 보장 가능성이 충분하면, 일반 청구 서류만 준비해 팩스로 전송하세요.
                </p>
                <div className="fccl-bottom-card-actions">
                  <button type="button" className="fccl-bottom-card-cta">청구 팩스 작성</button>
                </div>
              </section>
            </div>

            {/* Footer disclaimer */}
            <p className="fccl-disclaimer">
              ⚠ 참고용 안내: 본 검토 결과는 청구 전 참고용으로 제공되며, 최종 보험금 지급 여부는 원수사의 심사 결과에 따라 결정됩니다. 본 화면의 내용은 법률 자문이 아니며, 구체적인 법률적 판단이 필요한 경우 전문가와 상의하세요.
            </p>
          </div>
        </div>
      </div>
    </div>
  );
}
