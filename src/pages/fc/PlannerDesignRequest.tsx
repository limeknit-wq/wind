import { useState, useRef, useEffect } from 'react';

/* ── Types ── */
interface Customer {
  id: string;
  name: string;
}

type DesignStep = 1 | 2 | 3;

type RatioPreset = '10:90' | '30:70' | '50:50' | '70:30' | '90:10';
type StrategyType = 'customer' | 'planner' | null;

const RATIO_PRESETS: { label: string; value: RatioPreset; desc: string }[] = [
  { label: '10 : 90', value: '10:90', desc: '보장 중심' },
  { label: '30 : 70', value: '30:70', desc: '보장 우위' },
  { label: '50 : 50', value: '50:50', desc: '균형' },
  { label: '70 : 30', value: '70:30', desc: '수수료 우위' },
  { label: '90 : 10', value: '90:10', desc: '수수료 중심' },
];

const STEP_LABELS = ['분석', '전략 선택', '최종 설계 제안'] as const;

const MOCK_CUSTOMERS: Customer[] = [
  { id: '1', name: '이하나' },
  { id: '2', name: '이하린' },
  { id: '3', name: '이하영' },
  { id: '4', name: '이하진' },
];

/* ── Main Component ── */
export default function PlannerDesignRequest() {
  const [step, setStep] = useState<DesignStep>(1);
  const [searchText, setSearchText] = useState('');
  const [showDropdown, setShowDropdown] = useState(false);
  const [hoverIdx, setHoverIdx] = useState(0);
  const [selectedCustomer, setSelectedCustomer] = useState<Customer | null>(null);
  const [selectedStrategy, setSelectedStrategy] = useState<StrategyType>(null);
  const [selectedRatio, setSelectedRatio] = useState<RatioPreset>('50:50');
  const wrapRef = useRef<HTMLDivElement>(null);

  const filtered = searchText.trim()
    ? MOCK_CUSTOMERS.filter((c) => c.name.includes(searchText.trim()))
    : [];

  /* 외부 클릭 시 드롭다운 닫기 */
  useEffect(() => {
    function onClickOutside(e: MouseEvent) {
      if (wrapRef.current && !wrapRef.current.contains(e.target as Node)) {
        setShowDropdown(false);
      }
    }
    document.addEventListener('mousedown', onClickOutside);
    return () => document.removeEventListener('mousedown', onClickOutside);
  }, []);

  function handleChange(val: string) {
    setSearchText(val);
    setShowDropdown(val.trim().length > 0);
    setHoverIdx(0);
    if (!val.trim()) setSelectedCustomer(null);
  }

  function handleSelect(c: Customer) {
    setSelectedCustomer(c);
    setSearchText(c.name);
    setShowDropdown(false);
  }

  return (
    <div className="fcba-page">

      {/* ── Top Header ── */}
      <div className="fcba-topheader">
        <div className="fcba-breadcrumb">
          <span className="fcba-bc-muted">홈</span>
          <span className="fcba-bc-sep">/</span>
          {step === 1 ? (
            <span className="fcba-bc-active">보험 분석</span>
          ) : (
            <>
              <span className="fcba-bc-muted" style={{ cursor: 'pointer' }} onClick={() => setStep(1)}>보험 분석</span>
              <span className="fcba-bc-sep">/</span>
              <span className="fcba-bc-active">{STEP_LABELS[step - 1]}</span>
            </>
          )}
        </div>
        <div className="fcba-hdr-right">
          <div className="fcba-hdr-search">
            <span className="material-symbols-rounded fcba-hdr-search-ico">search</span>
            <input
              className="fcba-hdr-search-input"
              placeholder="통합 검색 (공지, 상품, 고객)..."
            />
          </div>
          <button className="fcba-hdr-btn" aria-label="장바구니">
            <span className="material-symbols-rounded">shopping_cart</span>
            <span className="fcba-hdr-badge">2</span>
          </button>
          <button className="fcba-hdr-btn" aria-label="알림">
            <span className="material-symbols-rounded">notifications</span>
          </button>
        </div>
      </div>

      {/* ── Step Indicator ── */}
      <div className="fcba-steps">
        {STEP_LABELS.map((label, i) => {
          const stepNum = (i + 1) as DesignStep;
          const isActive = step === stepNum;
          const isDone = step > stepNum;
          return (
            <div
              key={label}
              className={`fcba-step${isActive ? ' active' : ''}${isDone ? ' done' : ''}`}
              onClick={() => { if (isDone) setStep(stepNum); }}
            >
              <div className="fcba-step-circle">
                {isDone ? (
                  <span className="material-symbols-rounded" style={{ fontSize: 16 }}>check</span>
                ) : (
                  stepNum
                )}
              </div>
              <span className="fcba-step-label">{label}</span>
              {i < STEP_LABELS.length - 1 && <div className="fcba-step-line" />}
            </div>
          );
        })}
      </div>

      {/* ══════════════════════════════════════════════
       *  Step 1: 분석
       * ══════════════════════════════════════════════ */}
      {step === 1 && (
        <div className="fcba-content fcba-step-content">

          {/* Page Header */}
          <div className="fcba-page-header">
            <div>
              <h1 className="fcba-title">보험 분석</h1>
              <p className="fcba-subtitle">AI 기반 보험 설계를 시작하세요. 최적의 전략을 제안합니다.</p>
            </div>
          </div>

          {/* Gradient Banner */}
          <div className="fcba-banner">
            <span>✨ 지능형 설계 요청으로 <strong>AI 기반 보험 설계</strong>를 시작하세요.</span>
          </div>

          {/* Card 1: 고객명 검색 + 액션 버튼 */}
          <div className="fcba-card-top">
            <div className="fcba-search-section">
              <h2 className="fcba-sec-title">고객명 검색</h2>
              <div className="fcba-cust-search" ref={wrapRef}>
                <div className="fcba-sbar">
                  <span className="material-symbols-rounded fcba-sbar-ico">search</span>
                  <input
                    className="fcba-sbar-input"
                    placeholder="고객명을 입력하세요"
                    value={searchText}
                    onChange={(e) => handleChange(e.target.value)}
                    onFocus={() => { if (searchText.trim()) setShowDropdown(true); }}
                  />
                </div>
                {showDropdown && filtered.length > 0 && (
                  <div className="fcba-dropdown">
                    {filtered.map((c, i) => (
                      <div
                        key={c.id}
                        className={`fcba-dropdown-item${i === hoverIdx ? ' active' : ''}`}
                        onMouseEnter={() => setHoverIdx(i)}
                        onClick={() => handleSelect(c)}
                      >
                        {c.name}
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </div>

            <div className="fcba-actions">
              <button className="fcba-act-card fcba-act-card--upload">
                <div className="fcba-act-ico">
                  <img src="/design-request/icon_upload.svg" alt="" width={48} height={48} />
                </div>
                <div className="fcba-act-info">
                  <span className="fcba-act-label">건강검진 파일 업로드</span>
                </div>
              </button>
              <button className="fcba-act-card fcba-act-card--auth">
                <div className="fcba-act-ico">
                  <img src="/design-request/icon_nhis.svg" alt="" width={38} height={38} />
                </div>
                <div className="fcba-act-info">
                  <span className="fcba-act-label">국민건강공단 본인인증</span>
                </div>
              </button>
            </div>
          </div>

          {/* Card 2: PDF 미리보기 + 건강보고서 확인 방법 */}
          <div className="fcba-bottom-row">
            <div className="fcba-pdf-area">
              {selectedCustomer ? (
                <div className="fcba-pdf-viewer">
                  <div className="fcba-pdf-toolbar">
                    <div className="fcba-pdf-tl">
                      <span className="material-symbols-rounded" style={{ fontSize: 14, color: '#fff' }}>menu</span>
                      <span className="fcba-pdf-fname">건강보고서</span>
                    </div>
                    <div className="fcba-pdf-tc">
                      <div className="fcba-pdf-pn fcba-pdf-pn--dark">1</div>
                      <div className="fcba-pdf-pn">/&nbsp;&nbsp;&nbsp;1</div>
                      <span className="fcba-pdf-zbtn">-</span>
                      <div className="fcba-pdf-pn fcba-pdf-pn--dark">100%</div>
                      <span className="fcba-pdf-zbtn">+</span>
                    </div>
                    <div className="fcba-pdf-tr">
                      <span className="material-symbols-rounded" style={{ fontSize: 14, color: '#fff' }}>download</span>
                      <span className="material-symbols-rounded" style={{ fontSize: 14, color: '#fff' }}>print</span>
                      <span className="material-symbols-rounded" style={{ fontSize: 14, color: '#fff' }}>more_vert</span>
                    </div>
                  </div>
                  <div className="fcba-pdf-body">
                    <div className="fcba-pdf-page" />
                  </div>
                </div>
              ) : (
                <div className="fcba-pdf-empty">
                  <span className="material-symbols-rounded fcba-pdf-empty-ico">find_in_page</span>
                  <h3 className="fcba-pdf-empty-title">건강 보고서 미리보기</h3>
                  <p className="fcba-pdf-empty-desc">
                    검색된 고객의 건강 검진 보고서를<br />미리 확인할 수 있습니다.
                  </p>
                </div>
              )}
            </div>

            <div className="fcba-report">
              <h2 className="fcba-sec-title">건강보고서 확인 방법</h2>
              <div className="fcba-report-cards">
                <div className="fcba-rpt-card">
                  <div className="fcba-rpt-ico">
                    <img src="/design-request/icon_cloud.svg" alt="" width={42} height={42} />
                  </div>
                  <div className="fcba-rpt-row">
                    <div className="fcba-rpt-info">
                      <span className="fcba-rpt-title">보고서 다운로드</span>
                      <span className="fcba-rpt-desc">건강검진 보고서를 다운로드할 수 있습니다.</span>
                    </div>
                    <button className="fcba-rpt-arrow" aria-label="보고서 다운로드">
                      <span className="material-symbols-rounded">chevron_right</span>
                    </button>
                  </div>
                </div>
                <div className="fcba-rpt-card">
                  <div className="fcba-rpt-ico">
                    <img src="/design-request/icon_pdf.svg" alt="" width={42} height={42} />
                  </div>
                  <div className="fcba-rpt-row">
                    <div className="fcba-rpt-info">
                      <span className="fcba-rpt-title">PDF 보기</span>
                      <span className="fcba-rpt-desc">건강검진 보고서를 PDF로 확인합니다.</span>
                    </div>
                    <button className="fcba-rpt-arrow" aria-label="PDF 보기">
                      <span className="material-symbols-rounded">chevron_right</span>
                    </button>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* ══════════════════════════════════════════════
       *  Step 2: 전략 선택
       * ══════════════════════════════════════════════ */}
      {step === 2 && (
        <div className="fcba-content fcba-step-content">
          <div className="fcba-page-header">
            <div>
              <h1 className="fcba-title">전략 선택</h1>
              <p className="fcba-subtitle">AI 추천 전략을 선택하거나 직접 비율을 설정하세요.</p>
            </div>
          </div>

          {/* 전략 선택 */}
          <div className="fcba-grid" style={{ gridTemplateColumns: '1fr 1fr', gridTemplateRows: 'auto' }}>
            <button
              className={`fcba-strategy-card fcba-strategy-card--selectable${selectedStrategy === 'customer' ? ' fcba-strategy-card--selected' : ''}`}
              onClick={() => setSelectedStrategy('customer')}
            >
              <div className="fcba-strategy-ico fcba-strategy-ico--green">
                <span className="material-symbols-rounded" style={{ fontSize: 32 }}>verified_user</span>
              </div>
              <div className="fcba-strategy-info">
                <span className="fcba-strategy-name">고객 중심 설계</span>
                <span className="fcba-strategy-subdesc">
                  보장 범위 극대화 및 보험료 효율 중심<br />(최적 담보, 최저 보험료 제안)
                </span>
              </div>
              {selectedStrategy === 'customer' && (
                <div className="fcba-strategy-check">
                  <span className="material-symbols-rounded">check_circle</span>
                </div>
              )}
            </button>
            <button
              className={`fcba-strategy-card fcba-strategy-card--selectable${selectedStrategy === 'planner' ? ' fcba-strategy-card--selected' : ''}`}
              onClick={() => setSelectedStrategy('planner')}
            >
              <div className="fcba-strategy-ico fcba-strategy-ico--amber">
                <span className="material-symbols-rounded" style={{ fontSize: 32 }}>hub</span>
              </div>
              <div className="fcba-strategy-info">
                <span className="fcba-strategy-name">설계사 중심 설계</span>
                <span className="fcba-strategy-subdesc">
                  수수료 효율 및 전략 상품 추천 중심<br />(최대 시책, 성과 지표 최적화)
                </span>
              </div>
              {selectedStrategy === 'planner' && (
                <div className="fcba-strategy-check">
                  <span className="material-symbols-rounded">check_circle</span>
                </div>
              )}
            </button>
          </div>

          {/* 비율 선택 */}
          <div className="fcba-ratio-selector">
            <h2 className="fcba-sec-title">보장 / 수수료 비율 선택</h2>
            <p className="fcba-ratio-desc">보장 중심과 수수료 중심 간의 비율을 선택하세요.</p>
            <div className="fcba-ratio-btns">
              {RATIO_PRESETS.map((r) => (
                <button
                  key={r.value}
                  className={`fcba-ratio-btn${selectedRatio === r.value ? ' fcba-ratio-btn--active' : ''}`}
                  onClick={() => setSelectedRatio(r.value)}
                >
                  <span className="fcba-ratio-btn-label">{r.label}</span>
                  <span className="fcba-ratio-btn-desc">{r.desc}</span>
                </button>
              ))}
            </div>

            {/* 비율 미리보기 바 */}
            <div className="fcba-ratio-preview">
              <div className="fcba-ratio-bar">
                <div
                  className="fcba-ratio-bar-fill fcba-ratio-bar-fill--cover"
                  style={{ width: `${parseInt(selectedRatio.split(':')[0])}%` }}
                >
                  보장 {selectedRatio.split(':')[0]}%
                </div>
                <div
                  className="fcba-ratio-bar-fill fcba-ratio-bar-fill--comm"
                  style={{ width: `${parseInt(selectedRatio.split(':')[1])}%` }}
                >
                  수수료 {selectedRatio.split(':')[1]}%
                </div>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* ══════════════════════════════════════════════
       *  Step 3: 최종 설계 제안
       * ══════════════════════════════════════════════ */}
      {step === 3 && (
        <div className="fcba-content fcba-step-content">
          <div className="fcba-page-header">
            <div>
              <h1 className="fcba-title">최종 설계 제안</h1>
              <p className="fcba-subtitle">선택한 전략과 비율을 기반으로 최적의 설계안을 제안합니다.</p>
            </div>
          </div>

          <div className="fcba-final-summary">
            {/* 선택 요약 */}
            <div className="fcba-final-card">
              <h3 className="fcba-final-card-title">설계 요약</h3>
              <div className="fcba-final-rows">
                <div className="fcba-final-row">
                  <span className="fcba-final-row-label">고객</span>
                  <span className="fcba-final-row-value">{selectedCustomer?.name ?? '미선택'}</span>
                </div>
                <div className="fcba-final-row">
                  <span className="fcba-final-row-label">전략</span>
                  <span className="fcba-final-row-value">
                    {selectedStrategy === 'customer' ? '고객 중심 설계' : selectedStrategy === 'planner' ? '설계사 중심 설계' : '미선택'}
                  </span>
                </div>
                <div className="fcba-final-row">
                  <span className="fcba-final-row-label">비율</span>
                  <span className="fcba-final-row-value">보장 {selectedRatio.split(':')[0]}% / 수수료 {selectedRatio.split(':')[1]}%</span>
                </div>
              </div>
            </div>

            {/* 추천 상품 카드 */}
            <div className="fcba-final-card">
              <h3 className="fcba-final-card-title">AI 추천 상품</h3>
              <div className="fcba-final-products">
                <div className="fcba-final-product">
                  <div className="fcba-final-product-ico">
                    <span className="material-symbols-rounded" style={{ fontSize: 28 }}>health_and_safety</span>
                  </div>
                  <div className="fcba-final-product-info">
                    <span className="fcba-final-product-name">종합건강보험 플러스</span>
                    <span className="fcba-final-product-detail">월 45,000원 | 보장 범위: 종합</span>
                  </div>
                  <span className="fcba-final-product-score">적합도 95%</span>
                </div>
                <div className="fcba-final-product">
                  <div className="fcba-final-product-ico">
                    <span className="material-symbols-rounded" style={{ fontSize: 28 }}>shield</span>
                  </div>
                  <div className="fcba-final-product-info">
                    <span className="fcba-final-product-name">암보험 특약</span>
                    <span className="fcba-final-product-detail">월 22,000원 | 보장 범위: 암 특화</span>
                  </div>
                  <span className="fcba-final-product-score">적합도 88%</span>
                </div>
                <div className="fcba-final-product">
                  <div className="fcba-final-product-ico">
                    <span className="material-symbols-rounded" style={{ fontSize: 28 }}>savings</span>
                  </div>
                  <div className="fcba-final-product-info">
                    <span className="fcba-final-product-name">연금저축보험</span>
                    <span className="fcba-final-product-detail">월 30,000원 | 보장 범위: 연금</span>
                  </div>
                  <span className="fcba-final-product-score">적합도 82%</span>
                </div>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* ── Step Navigation Buttons ── */}
      <div className="fcba-step-nav">
        {step > 1 && (
          <button className="fcba-step-nav-btn fcba-step-nav-btn--prev" onClick={() => setStep((step - 1) as DesignStep)}>
            <span className="material-symbols-rounded">arrow_back</span>
            이전
          </button>
        )}
        <div style={{ flex: 1 }} />
        {step < 3 ? (
          <button className="fcba-step-nav-btn fcba-step-nav-btn--next" onClick={() => setStep((step + 1) as DesignStep)}>
            다음
            <span className="material-symbols-rounded">arrow_forward</span>
          </button>
        ) : (
          <button className="fcba-step-nav-btn fcba-step-nav-btn--submit">
            <span className="material-symbols-rounded">send</span>
            설계안 제출
          </button>
        )}
      </div>

      {/* ── 플로팅 챗봇 버튼 ── */}
      <button className="fcba-float-btn" aria-label="ROOT AI 채팅">
        <img
          src="/dbstore/robot_1_96_1733.png"
          alt="ROOT AI"
          className="fcba-float-img"
          onError={(e) => { (e.target as HTMLImageElement).style.display = 'none'; }}
        />
      </button>
    </div>
  );
}
