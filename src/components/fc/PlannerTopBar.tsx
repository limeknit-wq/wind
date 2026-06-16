import { Fragment, useEffect, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useThemeContext } from '../../contexts/ThemeContext';
import { usePlannerCart } from '../../contexts/PlannerCartContext';
import { XIcon, LayoutGridIcon } from '../shared/icons';

/* ── 알림 팝업 ── */
type NotifTag = '공지' | '일정' | '결제';
type NotifIcon = 'notice' | 'calendar' | 'point' | 'db';
interface Notif { id: string; tag: NotifTag; icon: NotifIcon; title: string; desc: string; time: string; unread?: boolean; }
const NOTIFICATIONS: Notif[] = [
  { id: 'n1', tag: '공지', icon: 'notice', title: '중요 공지사항', desc: '차주 일요일(26일) AM 02:00~06:00, 시스템 고도화를 위한 서버 점검이 예정되어 있습니다.', time: '오전 09:00', unread: true },
  { id: 'n2', tag: '일정', icon: 'calendar', title: '상담 일정', desc: '잠시 후 14:00, 김철수 고객님 보험 보장 분석 상담이 예정되어 있습니다.', time: '10분 전', unread: true },
  { id: 'n3', tag: '일정', icon: 'calendar', title: '회의 일정', desc: '금일 16:30, 2분기 실적 분석 및 전략 수립 팀 회의가 진행됩니다.', time: '30분 전' },
  { id: 'n4', tag: '결제', icon: 'point', title: '포인트 충전', desc: '포인트 50,000원이 충전되었습니다. (잔액: 124,500P)', time: '어제 오후 10:50' },
  { id: 'n5', tag: '결제', icon: 'db', title: 'DB 결제 완료', desc: '신규 가망 고객 DB 20건의 결제가 정상 완료되었습니다.', time: '어제 오후 4:00' },
];
const NOTIF_FILTERS: ('전체' | '중요알림' | '일정' | '결제')[] = ['전체', '중요알림', '일정', '결제'];

function NotificationPopup({ open, onClose }: { open: boolean; onClose: () => void }) {
  const [filter, setFilter] = useState<typeof NOTIF_FILTERS[number]>('전체');
  if (!open) return null;
  const list = NOTIFICATIONS.filter((n) => {
    if (filter === '전체') return true;
    if (filter === '중요알림') return n.tag === '공지';
    if (filter === '일정') return n.tag === '일정';
    if (filter === '결제') return n.tag === '결제';
    return true;
  });
  return (
    <div className="fc-notif-popup" role="dialog" aria-label="알림">
      <div className="fc-modal-header">
        <h2 className="fc-modal-title">알림</h2>
        <button className="fc-modal-close" type="button" onClick={onClose} aria-label="닫기">
          <XIcon size={24} />
        </button>
      </div>
      <div className="fc-notif-filterbar">
        <div className="fc-notif-chips">
          {NOTIF_FILTERS.map((f) => (
            <button
              key={f}
              type="button"
              className={`fc-notif-chip${filter === f ? ' is-active' : ''}`}
              onClick={() => setFilter(f)}
            >
              {f}
            </button>
          ))}
        </div>
        <button type="button" className="fc-notif-checkall">모두 확인</button>
      </div>
      <ul className="fc-notif-list">
        {list.map((n, i) => (
          <li
            key={n.id}
            className={`fc-notif-item${n.unread ? ' is-unread' : ''}`}
            style={{ animationDelay: `${i * 50}ms` }}
          >
            <img className="fc-notif-icon" src={`/notif/noti_${n.icon}.png`} alt="" />
            <div className="fc-notif-body">
              <div className="fc-notif-row">
                <span className="fc-notif-name">{n.title}</span>
                <span className="fc-notif-time">{n.time}</span>
              </div>
              <p className="fc-notif-desc">{n.desc}</p>
            </div>
            {n.unread && <span className="fc-notif-unread-dot" aria-hidden />}
          </li>
        ))}
      </ul>
    </div>
  );
}

function SunIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <circle cx="12" cy="12" r="4" />
      <path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M4.93 19.07l1.41-1.41M17.66 6.34l1.41-1.41" />
    </svg>
  );
}

function MoonIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" />
    </svg>
  );
}

export interface PlannerTopBarBreadcrumbItem {
  label: string;
  onClick?: () => void;
}

/* 알록달록 따뜻한 팔레트
 * rose:     primary #d97c8a / light #e6a3b0
 * mustard:  primary #d8b56e / light #e8c87a
 * sage:     primary #7ab395 / light #9ac8b0
 * sky:      primary #7ab0d4 / light #a3c5dc
 * lavender: primary #b8a3d4 / light #d0bce0
 * cherry:   primary #c95a6e / light #e08597
 * cream:    #fdf2e4 (속/하이라이트 공용)
 */

interface ColorPair { primary: string; light: string }

const PALETTE: Record<string, ColorPair> = {
  rose:     { primary: '#d97c8a', light: '#e6a3b0' },
  mustard:  { primary: '#d8b56e', light: '#e8c87a' },
  sage:     { primary: '#7ab395', light: '#9ac8b0' },
  sky:      { primary: '#7ab0d4', light: '#a3c5dc' },
  lavender: { primary: '#b8a3d4', light: '#d0bce0' },
  cherry:   { primary: '#c95a6e', light: '#e08597' },
};
const CREAM = '#fdf2e4';

function HouseHeart({ size, c }: { size: number; c: ColorPair }) {
  return (
    <svg width={size} height={size} viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
      <path d="M24 6 L6 22 L10 22 L10 42 L38 42 L38 22 L42 22 Z" fill={c.light} stroke={c.primary} strokeWidth="1.5" strokeLinejoin="round" />
      <path d="M24 36 C24 36, 14 30, 14 23 C14 19, 17 17, 20 17 C22 17, 23 18, 24 20 C25 18, 26 17, 28 17 C31 17, 34 19, 34 23 C34 30, 24 36, 24 36 Z" fill={CREAM} />
    </svg>
  );
}

function Family({ size, c }: { size: number; c: ColorPair }) {
  return (
    <svg width={size} height={(size * 48) / 60} viewBox="0 0 60 48" fill={c.light} xmlns="http://www.w3.org/2000/svg">
      <circle cx="12" cy="11" r="5.5" />
      <path d="M4 22 Q4 18 12 18 Q20 18 20 22 L20 39 Q20 42 18 42 L16 42 L16 32 L8 32 L8 42 L6 42 Q4 42 4 39 Z" />
      <circle cx="32" cy="13" r="4.5" />
      <path d="M26 23 Q26 19 32 19 Q38 19 38 23 L38 39 Q38 42 36 42 L34 42 L34 32 L30 32 L30 42 L28 42 Q26 42 26 39 Z" />
      <circle cx="50" cy="20" r="3.5" />
      <path d="M45 28 Q45 25 50 25 Q55 25 55 28 L55 40 Q55 42 54 42 L52 42 L52 35 L48 35 L48 42 L46 42 Q45 42 45 40 Z" />
    </svg>
  );
}

function Heart({ size, c }: { size: number; c: ColorPair }) {
  return (
    <svg width={size} height={size} viewBox="0 0 48 48" fill={c.primary} xmlns="http://www.w3.org/2000/svg">
      <path d="M24 42 C24 42, 4 30, 4 16 C4 10, 9 6, 14 6 C18 6, 22 8, 24 12 C26 8, 30 6, 34 6 C39 6, 44 10, 44 16 C44 30, 24 42, 24 42 Z" />
    </svg>
  );
}

function Sun({ size, c }: { size: number; c: ColorPair }) {
  return (
    <svg width={size} height={size} viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
      <g fill={c.light}>
        <rect x="22" y="1" width="4" height="9" rx="2" />
        <rect x="22" y="38" width="4" height="9" rx="2" />
        <rect x="1" y="22" width="9" height="4" rx="2" />
        <rect x="38" y="22" width="9" height="4" rx="2" />
        <rect x="22" y="1" width="4" height="9" rx="2" transform="rotate(45 24 24)" />
        <rect x="22" y="38" width="4" height="9" rx="2" transform="rotate(45 24 24)" />
        <rect x="22" y="1" width="4" height="9" rx="2" transform="rotate(-45 24 24)" />
        <rect x="22" y="38" width="4" height="9" rx="2" transform="rotate(-45 24 24)" />
      </g>
      <circle cx="24" cy="24" r="10" fill={c.primary} />
      <circle cx="24" cy="24" r="6" fill={CREAM} />
    </svg>
  );
}

function Blossom({ size, c, center }: { size: number; c: ColorPair; center: ColorPair }) {
  return (
    <svg width={size} height={size} viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
      <circle cx="24" cy="10" r="7.5" fill={c.light} />
      <circle cx="11" cy="20" r="7.5" fill={c.light} />
      <circle cx="17" cy="36" r="7.5" fill={c.light} />
      <circle cx="31" cy="36" r="7.5" fill={c.light} />
      <circle cx="37" cy="20" r="7.5" fill={c.light} />
      <circle cx="24" cy="24" r="5.5" fill={center.light} />
    </svg>
  );
}

function Balloon({ size, c }: { size: number; c: ColorPair }) {
  return (
    <svg width={size} height={(size * 56) / 32} viewBox="0 0 32 56" fill="none" xmlns="http://www.w3.org/2000/svg">
      <ellipse cx="16" cy="16" rx="12" ry="14" fill={c.light} />
      <ellipse cx="11" cy="11" rx="3" ry="4" fill={CREAM} opacity="0.85" />
      <path d="M14 30 L18 30 L16 33 Z" fill={c.primary} />
      <path d="M16 33 Q13 40 17 46 Q14 50 16 54" stroke={c.light} strokeWidth="1" fill="none" strokeLinecap="round" />
    </svg>
  );
}

function Gift({ size, body, ribbon }: { size: number; body: ColorPair; ribbon: ColorPair }) {
  return (
    <svg width={size} height={size} viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
      <rect x="5" y="16" width="30" height="20" rx="1.5" fill={body.light} />
      <rect x="17" y="16" width="6" height="20" fill={ribbon.primary} />
      <rect x="3" y="12" width="34" height="6" rx="1" fill={body.light} />
      <rect x="17" y="12" width="6" height="6" fill={ribbon.primary} />
      <path d="M14 12 Q11 4 16 3 Q21 4 20 12" stroke={ribbon.primary} strokeWidth="2" fill="none" strokeLinecap="round" />
      <path d="M26 12 Q29 4 24 3 Q19 4 20 12" stroke={ribbon.primary} strokeWidth="2" fill="none" strokeLinecap="round" />
    </svg>
  );
}

function Sparkle({ size, c }: { size: number; c: ColorPair }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill={c.light} xmlns="http://www.w3.org/2000/svg">
      <path d="M12 0 L13.5 10.5 L24 12 L13.5 13.5 L12 24 L10.5 13.5 L0 12 L10.5 10.5 Z" />
    </svg>
  );
}

function ParentChild({ size, c }: { size: number; c: ColorPair }) {
  return (
    <svg width={size} height={(size * 48) / 40} viewBox="0 0 40 48" fill={c.light} xmlns="http://www.w3.org/2000/svg">
      <circle cx="13" cy="11" r="5.5" />
      <path d="M5 22 Q5 18 13 18 Q21 18 21 22 L21 39 Q21 42 19 42 L17 42 L17 32 L9 32 L9 42 L7 42 Q5 42 5 39 Z" />
      <circle cx="31" cy="20" r="3.5" />
      <path d="M26 28 Q26 25 31 25 Q36 25 36 28 L36 40 Q36 42 35 42 L33 42 L33 35 L29 35 L29 42 L27 42 Q26 42 26 40 Z" />
    </svg>
  );
}

function MayFamilyMonthDecoration() {
  const { rose, mustard, sage, sky, lavender, cherry } = PALETTE;
  return (
    <div className="fc-topbar-may" aria-hidden="true">
      <span className="fc-topbar-may-flower fc-topbar-may-flower--1"><Sun size={22} c={mustard} /></span>
      <span className="fc-topbar-may-flower fc-topbar-may-flower--2"><HouseHeart size={24} c={sage} /></span>
      <span className="fc-topbar-may-flower fc-topbar-may-flower--3"><Sparkle size={12} c={mustard} /></span>
      <span className="fc-topbar-may-flower fc-topbar-may-flower--4"><Family size={32} c={rose} /></span>
      <span className="fc-topbar-may-flower fc-topbar-may-flower--5"><Blossom size={32} c={lavender} center={mustard} /></span>
      <span className="fc-topbar-may-flower fc-topbar-may-flower--6"><Heart size={28} c={cherry} /></span>
      <span className="fc-topbar-may-flower fc-topbar-may-flower--7"><Balloon size={32} c={sky} /></span>
      <span className="fc-topbar-may-flower fc-topbar-may-flower--8"><Gift size={36} body={lavender} ribbon={rose} /></span>
      <span className="fc-topbar-may-flower fc-topbar-may-flower--9"><Heart size={20} c={mustard} /></span>
      <span className="fc-topbar-may-flower fc-topbar-may-flower--10"><ParentChild size={42} c={sage} /></span>
      <span className="fc-topbar-may-flower fc-topbar-may-flower--11"><HouseHeart size={32} c={sky} /></span>
      <span className="fc-topbar-may-flower fc-topbar-may-flower--12"><Sparkle size={14} c={rose} /></span>
      <span className="fc-topbar-may-flower fc-topbar-may-flower--13"><Blossom size={26} c={rose} center={mustard} /></span>
      <span className="fc-topbar-may-flower fc-topbar-may-flower--14"><Balloon size={26} c={mustard} /></span>
      <span className="fc-topbar-may-flower fc-topbar-may-flower--15"><Family size={40} c={lavender} /></span>
      <span className="fc-topbar-may-flower fc-topbar-may-flower--16"><Sun size={28} c={cherry} /></span>
      <span className="fc-topbar-may-flower fc-topbar-may-flower--17"><Sparkle size={16} c={sage} /></span>
    </div>
  );
}

export interface PlannerTopBarProps {
  breadcrumb: PlannerTopBarBreadcrumbItem[];
  searchPlaceholder?: string;
  searchValue?: string;
  onSearchChange?: (value: string) => void;
  cartCount?: number;
  onCartClick?: () => void;
  onNotificationClick?: () => void;
  showSearch?: boolean;
  showCart?: boolean;
  showNotification?: boolean;
}

export default function PlannerTopBar({
  breadcrumb,
  searchPlaceholder = '통합 검색 (공지, 상품, 고객)...',
  searchValue,
  onSearchChange,
  cartCount,
  onCartClick,
  onNotificationClick,
  showSearch = true,
  showCart = true,
  showNotification = true,
}: PlannerTopBarProps) {
  const isMay = new Date().getMonth() === 4;
  const { theme, toggleTheme } = useThemeContext();
  const navigate = useNavigate();
  const [notifOpen, setNotifOpen] = useState(false);
  const notifWrapRef = useRef<HTMLDivElement>(null);
  // prop 미전달 시 Context 의 글로벌 카트 카운트 사용 — 모든 planner 페이지 통일.
  const cartCtx = usePlannerCart();
  const effectiveCartCount = cartCount ?? cartCtx?.count;

  // 모든 페이지의 breadcrumb 앞에 '홈' 자동 prepend → 어디서든 한 번에 홈 복귀.
  // 이미 첫 항목이 '홈'(예: Dashboard) 이면 onClick 만 보장하고 중복 prepend X.
  const homeClick = () => navigate('/planner/dashboard');
  const finalBreadcrumb: PlannerTopBarBreadcrumbItem[] =
    breadcrumb[0]?.label === '홈'
      ? [{ label: '홈', onClick: breadcrumb[0].onClick ?? homeClick }, ...breadcrumb.slice(1)]
      : [{ label: '홈', onClick: homeClick }, ...breadcrumb];

  useEffect(() => {
    if (!notifOpen) return;
    const handler = (e: MouseEvent) => {
      if (notifWrapRef.current && !notifWrapRef.current.contains(e.target as Node)) {
        setNotifOpen(false);
      }
    };
    document.addEventListener('mousedown', handler);
    return () => document.removeEventListener('mousedown', handler);
  }, [notifOpen]);
  return (
    <div className="fc-topbar">
      {isMay && <MayFamilyMonthDecoration />}
      <div className="fc-topbar-breadcrumb">
        {finalBreadcrumb.map((item, idx) => {
          const isLast = idx === finalBreadcrumb.length - 1;
          return (
            <Fragment key={`${item.label}-${idx}`}>
              {idx > 0 && <span className="fc-topbar-breadcrumb-sep">/</span>}
              <span
                className={isLast ? 'fc-topbar-breadcrumb-current' : 'fc-topbar-breadcrumb-home'}
                onClick={item.onClick}
              >
                {item.label}
              </span>
            </Fragment>
          );
        })}
      </div>
      <div className="fc-topbar-right">
        {showSearch && (
          <div className="fc-topbar-search-wrap">
            <input
              type="text"
              className="fc-topbar-search-input"
              placeholder={searchPlaceholder}
              value={searchValue ?? ''}
              onChange={(e) => onSearchChange?.(e.target.value)}
            />
            <span
              className="fc-topbar-search-icon"
              style={{ WebkitMaskImage: 'url(/header/header_search.svg)', maskImage: 'url(/header/header_search.svg)' }}
            />
          </div>
        )}
        <button
          className="fc-topbar-icon-btn"
          aria-label="화면 선택으로"
          title="화면 선택으로"
          onClick={() => {
            if (window.confirm('화면 선택으로 돌아가시겠습니까?')) {
              localStorage.removeItem('selectedRole');
              // FC 자동 진입 1회 비활성화 — 사용자가 명시적으로 선택화면을 원함
              sessionStorage.setItem('skipFcAutoEntry', '1');
              window.location.reload();
            }
          }}
        >
          <LayoutGridIcon size={18} />
        </button>
        <button
          className="fc-topbar-icon-btn"
          aria-label={theme === 'light' ? '다크 모드' : '라이트 모드'}
          title={theme === 'light' ? '다크 모드' : '라이트 모드'}
          onClick={toggleTheme}
        >
          {theme === 'light' ? <MoonIcon /> : <SunIcon />}
        </button>
        {showCart && (
          <button
            className={
              effectiveCartCount !== undefined && effectiveCartCount > 0
                ? 'fc-topbar-icon-btn fc-topbar-icon-btn--badge'
                : 'fc-topbar-icon-btn'
            }
            aria-label="장바구니"
            onClick={onCartClick ?? (() => navigate('/planner/cart'))}
          >
            <span
              className="fc-topbar-icon-img"
              style={{ WebkitMaskImage: 'url(/header/header_cart.svg)', maskImage: 'url(/header/header_cart.svg)' }}
            />
            {effectiveCartCount !== undefined && effectiveCartCount > 0 && (
              <span className="fc-topbar-badge">{effectiveCartCount > 9 ? '9+' : effectiveCartCount}</span>
            )}
          </button>
        )}
        {showNotification && (
          <div className="fc-topbar-notif-wrap" ref={notifWrapRef}>
            <button
              className={`fc-topbar-icon-btn${notifOpen ? ' is-active' : ''}`}
              aria-label="알림"
              aria-expanded={notifOpen}
              onClick={() => setNotifOpen((v) => !v)}
            >
              <span
                className="fc-topbar-icon-img"
                style={{ WebkitMaskImage: 'url(/header/header_notification.svg)', maskImage: 'url(/header/header_notification.svg)' }}
              />
            </button>
            <NotificationPopup open={notifOpen} onClose={() => setNotifOpen(false)} />
          </div>
        )}
      </div>
    </div>
  );
}
