import { useState, useRef, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';

/* ── Types ── */
interface Customer {
  id: string;
  name: string;
}

type PageView = 'landing' | 'design';

const MOCK_CUSTOMERS: Customer[] = [
  { id: '1', name: '이하나' },
  { id: '2', name: '이하린' },
  { id: '3', name: '이하영' },
  { id: '4', name: '이하진' },
];

/* ── Main Component ── */
export default function PlannerDesignRequest() {
  const navigate = useNavigate();
  const [view, setView] = useState<PageView>('landing');
  const [searchText, setSearchText] = useState('');
  const [showDropdown, setShowDropdown] = useState(false);
  const [hoverIdx, setHoverIdx] = useState(0);
  const [selectedCustomer, setSelectedCustomer] = useState<Customer | null>(null);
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

  function goToDesign() {
    setView('design');
  }

  return (
    <div className="fcba-page">

      {/* ── Top Header ── */}
      <div className="fcba-topheader">
        <div className="fcba-breadcrumb">
          <span className="fcba-bc-muted">홈</span>
          <span className="fcba-bc-sep">/</span>
          {view === 'landing' ? (
            <span className="fcba-bc-active">보험 분석</span>
          ) : (
            <>
              <span className="fcba-bc-muted" style={{ cursor: 'pointer' }} onClick={() => setView('landing')}>보험 분석</span>
              <span className="fcba-bc-sep">/</span>
              <span className="fcba-bc-active">설계 진행</span>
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
          <button className="fcba-hdr-btn" aria-label="장바구니" onClick={() => navigate('/planner/cart')}>
            <span className="material-symbols-rounded">shopping_cart</span>
            <span className="fcba-hdr-badge">2</span>
          </button>
          <button className="fcba-hdr-btn" aria-label="알림" onClick={() => navigate('/planner/notice')}>
            <span className="material-symbols-rounded">notifications</span>
          </button>
        </div>
      </div>

      {/* ══════════════════════════════════════════════
       *  Landing View — 보험 분석
       * ══════════════════════════════════════════════ */}
      {view === 'landing' && (
        <div className="fcba-content">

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

          {/* Card Grid */}
          <div className="fcba-grid">
            {/* AI 고객 맞춤 분석 */}
            <div className="fcba-card fcba-card--ai">
              <div className="fcba-card-title">AI 고객 맞춤 분석</div>
              <p className="fcba-card-desc">
                보유 고객 데이터를 정밀 분석하여 연령, 직업, 소득에 최적화된 상품을 추출합니다.
              </p>
              <div className="fcba-card-img-wrap fcba-card-img-wrap--grow">
                <img src="/design-request/img_ai.png" alt="" className="fcba-card-img fcba-card-img--ai" />
              </div>
              <button className="fcba-cta-btn" onClick={goToDesign}>분석하기 →</button>
            </div>

            {/* ISSUE */}
            <div className="fcba-card fcba-card--issue">
              <div className="fcba-card-title">ISSUE</div>
              <p className="fcba-card-desc">보험사 시책 이슈를 정리했습니다.</p>
              <div className="fcba-card-img-wrap fcba-card-img-wrap--grow">
                <img src="/design-request/img_issue.png" alt="" className="fcba-card-img fcba-card-img--issue" />
              </div>
            </div>

            {/* 설계 전략 제안 */}
            <div className="fcba-card fcba-card--strategy">
              <img src="/design-request/img_glitter.png" alt="" className="fcba-glitter" />
              <div className="fcba-card-title">설계 전략 제안</div>
              <p className="fcba-card-desc">
                보유 고객 데이터를 정밀 분석하여 연령, 직업, 소득에 최적화된 상품을 추출합니다.<br />
                고객 중심 설계, 설계사 중심 설계 중 원하는 방향의 설계 전략을 제안합니다.
              </p>
              <div className="fcba-strategy-options">
                <button className="fcba-strategy-card" onClick={goToDesign}>
                  <div className="fcba-strategy-ico">
                    <img src="/design-request/img_shield.png" alt="" className="fcba-strategy-img" />
                  </div>
                  <div className="fcba-strategy-info">
                    <span className="fcba-strategy-name">고객 중심 설계</span>
                    <span className="fcba-strategy-subdesc">
                      보장 범위 극대화 및 보험료 효율 중심<br />(최적 담보, 최저 보험료 제안)
                    </span>
                  </div>
                  <div className="fcba-strategy-arrow">
                    <span className="material-symbols-rounded">chevron_right</span>
                  </div>
                </button>
                <button className="fcba-strategy-card" onClick={goToDesign}>
                  <div className="fcba-strategy-ico">
                    <img src="/design-request/img_calculator.png" alt="" className="fcba-strategy-img" />
                  </div>
                  <div className="fcba-strategy-info">
                    <span className="fcba-strategy-name">설계사 중심 설계</span>
                    <span className="fcba-strategy-subdesc">
                      수수료 효율 및 전략 상품 추천 중심<br />(최대 시책, 성과 지표 최적화)
                    </span>
                  </div>
                  <div className="fcba-strategy-arrow">
                    <span className="material-symbols-rounded">chevron_right</span>
                  </div>
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* ══════════════════════════════════════════════
       *  Design View — 설계 진행
       * ══════════════════════════════════════════════ */}
      {view === 'design' && (
        <div className="fcba-content">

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
                      <span className="material-symbols-rounded" style={{ fontSize: 14, color: 'var(--text-on-accent)' }}>menu</span>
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
                      <span className="material-symbols-rounded" style={{ fontSize: 14, color: 'var(--text-on-accent)' }}>download</span>
                      <span className="material-symbols-rounded" style={{ fontSize: 14, color: 'var(--text-on-accent)' }}>print</span>
                      <span className="material-symbols-rounded" style={{ fontSize: 14, color: 'var(--text-on-accent)' }}>more_vert</span>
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
