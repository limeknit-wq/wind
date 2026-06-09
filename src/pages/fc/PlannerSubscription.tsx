import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, PlannerPageHeader } from '../../components/fc';

const TABS = ['구독 정보', '결제 내역', '부가 설정'] as const;
type Tab = (typeof TABS)[number];

const STATUS_CHIPS = ['전체', '결제대기', '결제완료', '결제실패'] as const;
type StatusChip = (typeof STATUS_CHIPS)[number];
type PaymentStatus = '결제대기' | '결제완료' | '결제실패';

interface PaymentRow {
  paidDate: string;          // 결제일
  periodFrom: string;        // 사용기간 시작
  periodTo: string;          // 사용기간 종료
  itemName: string;          // 항목 (예: Pro (월간))
  method: string;            // 결제수단 (국민카드 ****0886 / 네이버페이)
  headcount: number;         // 결제인원
  perPersonAmount: number;   // 인당 금액
  totalAmount: number;       // 총 결제 금액
  status: PaymentStatus;
}

// mock — 백엔드 미구현. 스크린샷 그대로.
const MOCK_PAYMENTS: PaymentRow[] = [
  { paidDate: '2026-05-11', periodFrom: '2026-05-11', periodTo: '2027-05-11', itemName: 'Enterprise (연간)', method: '국민카드 ****0886', headcount: 12, perPersonAmount: 120000, totalAmount: 12000000, status: '결제대기' },
  { paidDate: '2026-05-11', periodFrom: '2025-05-11', periodTo: '2026-05-11', itemName: 'Pro (월간)', method: '국민카드 ****0886', headcount: 5, perPersonAmount: 120000, totalAmount: 12000000, status: '결제완료' },
  { paidDate: '2026-05-11', periodFrom: '2025-05-11', periodTo: '2025-06-11', itemName: 'Pro (월간)', method: '국민카드 ****0886', headcount: 5, perPersonAmount: 120000, totalAmount: 12000000, status: '결제완료' },
  { paidDate: '2026-05-11', periodFrom: '2025-04-01', periodTo: '2025-05-01', itemName: 'Pro (월간)', method: '국민카드 ****0886', headcount: 5, perPersonAmount: 120000, totalAmount: 12000000, status: '결제완료' },
  { paidDate: '2026-05-11', periodFrom: '2025-02-24', periodTo: '2026-03-24', itemName: 'Pro (월간)', method: '국민카드 ****0886', headcount: 5, perPersonAmount: 120000, totalAmount: 12000000, status: '결제완료' },
  { paidDate: '2026-05-11', periodFrom: '2025-02-24', periodTo: '2026-03-24', itemName: 'Pro (월간)', method: '국민카드 ****0886', headcount: 5, perPersonAmount: 120000, totalAmount: 12000000, status: '결제완료' },
  { paidDate: '2026-05-11', periodFrom: '2025-02-24', periodTo: '2026-03-24', itemName: 'Pro (월간)', method: '네이버페이', headcount: 5, perPersonAmount: 120000, totalAmount: 12000000, status: '결제실패' },
  { paidDate: '2026-05-11', periodFrom: '2025-02-24', periodTo: '2026-03-24', itemName: 'Basic (월간)', method: '네이버페이', headcount: 5, perPersonAmount: 120000, totalAmount: 12000000, status: '결제완료' },
];

const fmtNumber = (n: number) => n.toLocaleString('ko-KR');

export default function PlannerSubscription() {
  const navigate = useNavigate();
  const [activeTab, setActiveTab] = useState<Tab>('구독 정보');
  const [statusChip, setStatusChip] = useState<StatusChip>('전체');
  const [dateFrom, setDateFrom] = useState('2026-04-29');
  const [dateTo, setDateTo] = useState('2026-05-22');
  const [page, setPage] = useState(1);

  const filteredPayments = MOCK_PAYMENTS.filter((p) =>
    statusChip === '전체' ? true : p.status === statusChip,
  );

  return (
    <div className="fcsub-page">
      <PlannerTopBar
        breadcrumb={[{ label: '구독 관리' }]}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcsub-content">
        <PlannerPageHeader
          title="구독 관리"
          subtitle="현재 이용 중인 구독 상품과 결제 정보를 확인하고 관리할 수 있습니다."
        />

        {/* 탭 — 고객관리와 동일한 fcdd-tabs 스타일 (라이트/다크 분기는 fcdd-tab 공통 룰) */}
        <div className="fcdd-tabs fcsub-tabs">
          {TABS.map((t) => (
            <button
              key={t}
              type="button"
              className={`fcdd-tab${activeTab === t ? ' active' : ''}`}
              onClick={() => setActiveTab(t)}
            >
              {t}
            </button>
          ))}
        </div>

        <div className="fcsub-tab-panel">
          {activeTab === '결제 내역' && (
            <div className="fcsub-pay">
              {/* 상단 필터: 상태 chip + 날짜 범위 + CSV */}
              <div className="fcsub-pay-filter">
                <div className="fcsub-pay-chips">
                  {STATUS_CHIPS.map((c) => (
                    <button
                      key={c}
                      type="button"
                      className={`fcsub-pay-chip${statusChip === c ? ' is-active' : ''}`}
                      onClick={() => { setStatusChip(c); setPage(1); }}
                    >
                      {c}
                    </button>
                  ))}
                </div>
                <div className="fcsub-pay-filter-right">
                  <div className="fcsub-pay-date">
                    <input type="date" value={dateFrom} onChange={(e) => setDateFrom(e.target.value)} />
                    <span className="fcsub-pay-date-sep">~</span>
                    <input type="date" value={dateTo} onChange={(e) => setDateTo(e.target.value)} />
                  </div>
                  <button type="button" className="fcsub-pay-csv">
                    <span className="fcsub-pay-csv-icon" aria-hidden />
                    다운로드(CSV)
                  </button>
                </div>
              </div>

              {/* 테이블 */}
              <div className="fcsub-pay-table-wrap">
                <table className="fcsub-pay-table">
                  <thead>
                    <tr>
                      <th><span className="fcsub-pay-th-sort">결제일<span className="fcsub-pay-sort-icon" /></span></th>
                      <th><span className="fcsub-pay-th-sort">사용기간<span className="fcsub-pay-sort-icon" /></span></th>
                      <th>항목</th>
                      <th>결제인원</th>
                      <th>인당 금액</th>
                      <th>총 결제 금액 (원)</th>
                      <th>상태</th>
                      <th>상세정보</th>
                    </tr>
                  </thead>
                  <tbody>
                    {filteredPayments.map((row, i) => (
                      <tr key={i}>
                        <td>{row.paidDate}</td>
                        <td>{row.periodFrom} ~ {row.periodTo}</td>
                        <td>
                          <div className="fcsub-pay-item-name">{row.itemName}</div>
                          <div className="fcsub-pay-item-method">{row.method}</div>
                        </td>
                        <td>{row.headcount}</td>
                        <td>{fmtNumber(row.perPersonAmount)}</td>
                        <td>{fmtNumber(row.totalAmount)}</td>
                        <td>
                          <span className={`fcsub-pay-status fcsub-pay-status--${
                            row.status === '결제완료' ? 'done' : row.status === '결제실패' ? 'fail' : 'pending'
                          }`}>
                            {row.status}
                          </span>
                        </td>
                        <td>
                          <div className="fcsub-pay-actions">
                            <button type="button" className="fcsub-pay-action-btn">영수증</button>
                            <button type="button" className="fcsub-pay-action-btn">세금계산서</button>
                          </div>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>

              {/* 페이지네이션 */}
              <div className="fcsub-pay-pager">
                <button type="button" className="fcsub-pay-pager-btn" onClick={() => setPage((p) => Math.max(1, p - 1))} aria-label="이전">‹</button>
                {[1, 2, 3].map((n) => (
                  <button
                    key={n}
                    type="button"
                    className={`fcsub-pay-pager-num${page === n ? ' is-active' : ''}`}
                    onClick={() => setPage(n)}
                  >
                    {n}
                  </button>
                ))}
                <span className="fcsub-pay-pager-ellipsis">...</span>
                <button
                  type="button"
                  className={`fcsub-pay-pager-num${page === 5 ? ' is-active' : ''}`}
                  onClick={() => setPage(5)}
                >
                  5
                </button>
                <button type="button" className="fcsub-pay-pager-btn" onClick={() => setPage((p) => Math.min(5, p + 1))} aria-label="다음">›</button>
              </div>
            </div>
          )}

          {activeTab === '구독 정보' && (
            <div className="fcsub-grid">
              {/* 구독 정보 카드 */}
              <div className="fcsub-card">
                <h3 className="fcsub-card-title">구독 정보</h3>
                <div className="fcsub-plan-row">
                  <span className="fcsub-plan-name">ROOT Pro 연간 구독</span>
                  <span className="fcsub-plan-badge">이용중</span>
                </div>
                <div className="fcsub-info-list">
                  <div className="fcsub-info-row">
                    <span className="fcsub-info-label">라이선스</span>
                    <span className="fcsub-info-value">영업팀 전용 · 5인 라이선스</span>
                  </div>
                  <div className="fcsub-info-row">
                    <span className="fcsub-info-label">월 결제 금액</span>
                    <span className="fcsub-info-value">89,000원/월</span>
                  </div>
                  <div className="fcsub-info-row">
                    <span className="fcsub-info-label">연 결제 금액</span>
                    <span className="fcsub-info-value">1,068,000원/년</span>
                  </div>
                </div>
                <div className="fcsub-actions">
                  <button
                    type="button"
                    className="fcsub-btn fcsub-btn--primary"
                    onClick={() => navigate('/planner/subscription/upgrade')}
                  >
                    플랜 업그레이드
                  </button>
                  <button type="button" className="fcsub-btn fcsub-btn--outline">팀원 관리</button>
                </div>
              </div>

              {/* 결제 상세 정보 카드 */}
              <div className="fcsub-card">
                <h3 className="fcsub-card-title">결제 상세 정보</h3>
                <div className="fcsub-info-list">
                  <div className="fcsub-info-row">
                    <span className="fcsub-info-label">결제 수단</span>
                    <span className="fcsub-info-value">국민카드 ****0886</span>
                  </div>
                  <div className="fcsub-info-row">
                    <span className="fcsub-info-label">결제 주기</span>
                    <span className="fcsub-info-value">매월 11일 (자동 결제)</span>
                  </div>
                  <div className="fcsub-info-row">
                    <span className="fcsub-info-label">누적 결제 금액</span>
                    <span className="fcsub-info-value">534,000원 (6회 결제)</span>
                  </div>
                  <div className="fcsub-info-row">
                    <span className="fcsub-info-label">잔여 결제 금액</span>
                    <span className="fcsub-info-value">534,000원 (6회 예정)</span>
                  </div>
                </div>
                <div className="fcsub-actions">
                  <button type="button" className="fcsub-btn fcsub-btn--outline">결제 수단 변경</button>
                  <button type="button" className="fcsub-btn fcsub-btn--outline">구독 해지</button>
                </div>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
