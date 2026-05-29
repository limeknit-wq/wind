import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { plannerApi } from '../../api/100_planner';
import type { PlannerMonthlyGoalDetail } from '../../types';
import {
  DownloadIcon,
  SearchIcon,
  WriteIcon,
} from '../../components/shared/icons';
import { PlannerTopBar, FcSelect } from '../../components/fc';

const MONTH_OPTIONS = ['2023년 10월', '2023년 09월', '2023년 08월'] as const;

/* ── Types ────────────────────────────────────────────────── */
type FilterTab = '전체' | '지급대기' | '정산완료';

interface ReportRow {
  no: number;
  /** First letter for avatar initial */
  initial: string;
  customerName: string;
  contractNo: string;
  phone: string;
  productName: string;
  dbType: string;
  settlementAmount: string;
  registeredAt: string;
}

/* ── Static data ─────────────────────────────────────────── */
const REPORT_ROWS: ReportRow[] = [
  {
    no: 4,
    initial: 'K',
    customerName: '김지수',
    contractNo: '#C-8821',
    phone: '010-1234-5678',
    productName: '종신보험 프리미엄 플랜',
    dbType: '지문적성 DB',
    settlementAmount: '1,250,000',
    registeredAt: '2025-12-01',
  },
  {
    no: 3,
    initial: 'L',
    customerName: '이태용',
    contractNo: '#C-8821',
    phone: '010-1234-5678',
    productName: '종신보험 프리미엄 플랜',
    dbType: '차금차금 DB',
    settlementAmount: '850,000',
    registeredAt: '2025-12-01',
  },
  {
    no: 2,
    initial: 'P',
    customerName: '박수진',
    contractNo: '#C-8821',
    phone: '010-1234-5678',
    productName: '종신보험 프리미엄 플랜',
    dbType: '다큐상조 DB',
    settlementAmount: '2,100,000',
    registeredAt: '2025-12-01',
  },
  {
    no: 1,
    initial: 'P',
    customerName: '박수진',
    contractNo: '#C-8821',
    phone: '010-1234-5678',
    productName: '종신보험 프리미엄 플랜',
    dbType: '메가케어 DB',
    settlementAmount: '2,100,000',
    registeredAt: '2025-12-01',
  },
];

const FILTER_TABS: FilterTab[] = ['전체', '지급대기', '정산완료'];

type DbTagStyle = { bg: string; fg: string };
function getDbTagStyle(dbType: string): DbTagStyle {
  if (dbType.includes('지문적성')) return { bg: 'var(--report-tag-fingerprint-bg)', fg: 'var(--report-tag-fingerprint-fg)' };
  if (dbType.includes('차금차금')) return { bg: 'var(--report-tag-charge-bg)', fg: 'var(--report-tag-charge-fg)' };
  if (dbType.includes('다큐상조')) return { bg: 'var(--report-tag-daiku-bg)', fg: 'var(--report-tag-daiku-fg)' };
  if (dbType.includes('메가케어')) return { bg: 'var(--report-tag-megacare-bg)', fg: 'var(--report-tag-megacare-fg)' };
  return { bg: 'rgba(255, 255, 255, 0.08)', fg: 'var(--text-muted)' };
}

/* ── SVG Icons (Figma 기준) ───────────────────────────────── */
/** 트렌드 상승 화살표 — 초록색 (semantic success) — 인라인 유지 */
function TrendUpIcon() {
  return (
    <svg width="12" height="7" viewBox="0 0 12 7" fill="none" xmlns="http://www.w3.org/2000/svg">
      <path d="M1 6L4.5 2.5L7 4.5L11 1" stroke="var(--color-success)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
      <path d="M8 1H11V4" stroke="var(--color-success)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

/* ── Goal Setting Modal ──────────────────────────────────── */
interface GoalModalProps {
  onClose: () => void;
  initial: PlannerMonthlyGoalDetail | null;
  targetMonth: string;        // yyyy-MM
  onSaved: (saved: PlannerMonthlyGoalDetail) => void;
}

function GoalModal({ onClose, initial, targetMonth, onSaved }: GoalModalProps) {
  /** 숫자만 추출 후 천 단위 콤마. 빈 문자열은 그대로 빈 문자열. */
  const formatNumber = (s: string) => {
    const digits = s.replace(/[^0-9]/g, '');
    if (!digits) return '';
    return Number(digits).toLocaleString('ko-KR');
  };

  // 방어: axios 인터셉터가 null content 를 [] 로 변환할 수 있어 한 번 더 체크
  const validInitial = initial && !Array.isArray(initial) && initial.goalAmount != null
    ? initial : null;
  const [goalAmount, setGoalAmount] = useState<string>(
    validInitial ? validInitial.goalAmount.toLocaleString('ko-KR') : '',
  );
  const [goalContracts, setGoalContracts] = useState<string>(
    validInitial ? String(validInitial.goalContracts) : '',
  );
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const handleSave = async () => {
    const amount = parseInt(goalAmount.replace(/,/g, ''), 10);
    const contracts = parseInt(goalContracts.replace(/,/g, ''), 10);
    if (!Number.isFinite(amount) || amount < 0) {
      setError('목표 수수료를 입력해주세요.'); return;
    }
    if (!Number.isFinite(contracts) || contracts < 0) {
      setError('목표 계약 건수를 입력해주세요.'); return;
    }
    setError(null);
    setSubmitting(true);
    try {
      const res = await plannerApi.goal.upsert(targetMonth, {
        goalAmount: amount,
        goalContracts: contracts,
      });
      onSaved(res.data);
      onClose();
    } catch (e) {
      setError(e instanceof Error ? e.message : '저장 실패');
      setSubmitting(false);
    }
  };

  return (
    <div className="fcr-modal-overlay" onClick={onClose}>
      <div className="fcr-modal" onClick={(e) => e.stopPropagation()}>
        <div className="fcr-modal-header">
          <h3 className="fcr-modal-title">이번 달 목표 설정</h3>
          <button className="fcr-modal-close" onClick={onClose} aria-label="닫기">&times;</button>
        </div>
        <div className="fcr-modal-body">
          <div className="fcr-modal-field">
            <label className="fcr-modal-label">이번달 목표 수수료</label>
            <div className="fcr-modal-input-wrap">
              <input
                type="text"
                inputMode="numeric"
                className="fcr-modal-input"
                placeholder="0"
                value={goalAmount}
                onChange={(e) => setGoalAmount(formatNumber(e.target.value))}
              />
              <span className="fcr-modal-input-suffix">원</span>
            </div>
          </div>
          <div className="fcr-modal-field">
            <label className="fcr-modal-label">목표 계약 건수</label>
            <div className="fcr-modal-input-wrap">
              <input
                type="text"
                inputMode="numeric"
                className="fcr-modal-input"
                placeholder="0"
                value={goalContracts}
                onChange={(e) => setGoalContracts(formatNumber(e.target.value))}
              />
              <span className="fcr-modal-input-suffix">건</span>
            </div>
          </div>
        </div>
        {error && (
          <div style={{ padding: '0 24px 8px', color: 'var(--text-danger, #e57373)', fontSize: 13 }}>
            {error}
          </div>
        )}
        <div className="fcr-modal-footer">
          <button className="fci-modal-cancel" onClick={onClose} disabled={submitting}>취소</button>
          <button className="fci-modal-submit" onClick={handleSave} disabled={submitting}>
            {submitting ? '등록 중...' : '등록'}
          </button>
        </div>
      </div>
    </div>
  );
}

/* ── Component ───────────────────────────────────────────── */
/** 오늘 기준 yyyy-MM 문자열. */
function currentMonthYYYYMM(): string {
  const d = new Date();
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
}

export default function PlannerReport() {
  const navigate = useNavigate();
  const [search, setSearch] = useState('');
  const [activeTab, setActiveTab] = useState<FilterTab>('전체');
  const [page] = useState(1);
  const [showGoalModal, setShowGoalModal] = useState(false);
  const [monthFilter, setMonthFilter] = useState<string>(MONTH_OPTIONS[0]);

  // 이번 달 목표 (prefill + 갱신 후 KPI 갱신용)
  // 주의: axios 인터셉터가 content:null 을 [] 로 변환하므로 array 체크 필요
  const [currentGoal, setCurrentGoal] = useState<PlannerMonthlyGoalDetail | null>(null);
  const targetMonth = currentMonthYYYYMM();
  useEffect(() => {
    plannerApi.goal.getCurrent()
      .then((res) => {
        const data = res.data;
        setCurrentGoal(data && !Array.isArray(data) ? data : null);
      })
      .catch(() => setCurrentGoal(null));
  }, []);

  const filteredRows = REPORT_ROWS.filter((r) => {
    const matchesSearch =
      search.trim() === '' ||
      r.customerName.includes(search) ||
      r.productName.includes(search);
    return matchesSearch;
  });

  return (
    <div className="fc-page">
      <PlannerTopBar
        breadcrumb={[{ label: '실적 리포트' }]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fc-page-content">
      {/* ── Page header ───────────────────────────────────── */}
      <div className="fc-page-header">
        <div className="fc-page-header__left">
          <h1 className="fcr-page-title">실적 리포트</h1>
          <p className="fcr-page-desc">이번 달 나의 영업 패턴을 분석하고, 더 높은 목표를 향한 전략을 세워보세요.</p>
        </div>
        <div className="fc-page-header__right">
          <button className="fcr-goal-setting-btn" onClick={() => setShowGoalModal(true)}>
            <WriteIcon size={20} />
            목표 설정
          </button>
        </div>
      </div>

      {/* ── Metrics row (3 cards) ─────────────────────────── */}
      <div className="fcr-metrics-row">

        {/* Card 1 — 이번 달 예상 수수료 */}
        <div className="fcr-metric-card">
          <div className="fcr-metric-card__top">
            <div className="fcr-metric-card__text">
              <div className="fcr-metric-card__label">이번 달 예상 수수료</div>
              <div className="fcr-metric-card__value">
                <span className="fcr-metric-card__amount">6,500,000</span>
                <span className="fcr-metric-card__unit">원</span>
              </div>
            </div>
            <div className="fcr-metric-card__icon-wrap">
              <img src="/report/share.png" alt="" aria-hidden="true" width={48} height={48} />
            </div>
          </div>
          <div className="fcr-metric-card__trend-row">
            <span className="fcr-trend-pill">
              <TrendUpIcon />
              12.5%
            </span>
            <span className="fcr-trend-label">전월 대비</span>
          </div>
        </div>

        {/* Card 2 — 지난달 지급 수수료 */}
        <div className="fcr-metric-card">
          <div className="fcr-metric-card__top">
            <div className="fcr-metric-card__text">
              <div className="fcr-metric-card__label">지난달 지급 수수료</div>
              <div className="fcr-metric-card__value">
                <span className="fcr-metric-card__amount">5,500,000</span>
                <span className="fcr-metric-card__unit">원</span>
              </div>
            </div>
            <div className="fcr-metric-card__icon-wrap">
              <img src="/report/reciept.png" alt="" aria-hidden="true" width={48} height={48} />
            </div>
          </div>
          <div className="fcr-progress-wrap fcr-progress-wrap--row">
            <div className="fcr-progress-track">
              <div className="fcr-progress-fill" style={{ width: '68%' }} />
            </div>
            <div className="fcr-progress-rate">
              <span className="fcr-progress-rate-label">달성률</span>
              <span className="fcr-progress-rate-value">68%</span>
            </div>
          </div>
        </div>

        {/* Card 3 — 이번 달 목표 수수료 */}
        <div className="fcr-metric-card">
          <div className="fcr-metric-card__top">
            <div className="fcr-metric-card__text">
              <div className="fcr-metric-card__label">이번 달 목표 수수료</div>
              <div className="fcr-metric-card__value">
                <span className="fcr-metric-card__amount">
                  {currentGoal ? currentGoal.goalAmount.toLocaleString('ko-KR') : '미설정'}
                </span>
                {currentGoal && <span className="fcr-metric-card__unit">원</span>}
              </div>
            </div>
            <div className="fcr-metric-card__icon-wrap">
              <img src="/report/target.png" alt="" aria-hidden="true" width={48} height={48} />
            </div>
          </div>
          <div className="fcr-goal-row">
            <div className="fcr-goal-badge">
              <span className="fcr-goal-badge__label">총 </span>
              {currentGoal?.goalContracts ?? 0}건
              <span className="fcr-goal-badge__label"> 목표</span>
            </div>
          </div>
        </div>
      </div>

      {/* ── Settlement detail table ───────────────────────── */}
      <div className="fc-table-section fcr-table-section">
        {/* 탭 (나의 강의실/고객관리 패턴 — border-bottom 자동 디바이더) */}
        <div className="fcdd-tabs" role="tablist">
          {FILTER_TABS.map((tab) => (
            <button
              key={tab}
              type="button"
              role="tab"
              aria-selected={activeTab === tab}
              className={`fcdd-tab${activeTab === tab ? ' active' : ''}`}
              onClick={() => setActiveTab(tab)}
            >
              {tab}
            </button>
          ))}
        </div>

        {/* 필터 행 — 디바이더 아래에 검색/월/엑셀 */}
        <div className="fcc-filter-row">
          <div className="fcc-filter-search-wrap">
            <span className="fcc-filter-search-icon"><SearchIcon /></span>
            <input
              type="text"
              className="fcc-filter-search-input"
              placeholder="고객명, 상품명 검색..."
              value={search}
              onChange={(e) => setSearch(e.target.value)}
            />
          </div>
          <div className="fcr-filter-month">
            <FcSelect
              className="fcr-filter-select"
              value={monthFilter}
              onChange={setMonthFilter}
              options={[...MONTH_OPTIONS]}
            />
            <span className="material-symbols-rounded fcr-filter-month-icon">calendar_month</span>
          </div>
          <button className="fcr-excel-btn" type="button">
            <DownloadIcon size={12} />
            엑셀 다운로드
          </button>
        </div>

        {/* Table card */}
        <div className="fcr-table-card">
        <div className="fc-table-wrap">
          <table className="fc-table fcr-table">
            <thead>
              <tr>
                <th style={{ width: '6%' }}>NO.</th>
                <th style={{ width: '16%' }}>계약 정보</th>
                <th style={{ width: '14%' }}>연락처</th>
                <th style={{ width: '18%' }}>상품명</th>
                <th style={{ width: '12%' }}>DB 종류</th>
                <th style={{ width: '14%' }}>정산 금액 (원)</th>
                <th style={{ width: '14%' }}>등록일</th>
                <th style={{ width: '6%' }}>관리</th>
              </tr>
            </thead>
            <tbody>
              {filteredRows.length === 0 ? (
                <tr>
                  <td colSpan={8} style={{ textAlign: 'center', padding: '32px 16px', color: 'var(--fc-text-muted)' }}>
                    검색 결과가 없습니다.
                  </td>
                </tr>
              ) : (
                filteredRows.map((row) => (
                  <tr key={row.no}>
                    <td className="fcr-td-center">{row.no}</td>
                    <td>
                      <div className="fcr-contract-info">
                        <div className="fcr-contract-info__top">
                          <div className="fcr-contract-avatar" aria-label={row.customerName}>
                            {row.initial}
                          </div>
                          <span className="fcr-contract-info__name">{row.customerName}</span>
                        </div>
                        <div className="fcr-contract-info__meta">
                          {row.contractNo}
                        </div>
                      </div>
                    </td>
                    <td className="fcr-td-pad">{row.phone}</td>
                    <td className="fcr-td-pad">{row.productName}</td>
                    <td>
                      {(() => {
                        const s = getDbTagStyle(row.dbType);
                        return (
                          <span className="fcr-db-type" style={{ background: s.bg, color: s.fg }}>
                            {row.dbType}
                          </span>
                        );
                      })()}
                    </td>
                    <td className="fcr-td-pad">{row.settlementAmount}</td>
                    <td className="fcr-td-pad">{row.registeredAt}</td>
                    <td>
                      <button className="fcr-more-btn" aria-label="더보기">&#8942;</button>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>

        {/* Pagination */}
        <div className="fcr-pagination">
          <span className="fcr-pagination__info">전체 <strong>128</strong>명의 고객 중 <strong>1 - 3</strong>명 표시</span>
          <div className="fcr-pagination__pages">
            <button className="fcr-page-nav" aria-label="이전 페이지">&#8249;</button>
            {[1, 2, 3].map((n) => (
              <button key={n} className={`fcr-page-btn${page === n ? ' fcr-page-btn--active' : ''}`}>
                {n}
              </button>
            ))}
            <button className="fcr-page-btn" disabled>...</button>
            <button className="fcr-page-btn">5</button>
            <button className="fcr-page-nav" aria-label="다음 페이지">&#8250;</button>
          </div>
        </div>
        </div>
      </div>

      </div>

      {/* ── Goal Setting Modal ── */}
      {showGoalModal && (
        <GoalModal
          onClose={() => setShowGoalModal(false)}
          initial={currentGoal}
          targetMonth={targetMonth}
          onSaved={(saved) => setCurrentGoal(saved)}
        />
      )}

      {/* ── Chatbot widget ── */}
      <button className="fcr-chatbot-fab" aria-label="챗봇 열기">
        <img src="/images/robot.png" alt="chatbot" />
      </button>
    </div>
  );
}
