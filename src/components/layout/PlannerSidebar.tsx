import { useEffect, useState } from 'react';
import { useNavigate, useLocation } from 'react-router-dom';
import { useAuth } from '../../contexts/AuthContext';
import { useThemeContext } from '../../contexts/ThemeContext';
import { useSubscription, isSubscriptionGatedPath } from '../../contexts/SubscriptionContext';
import { plannerApi } from '../../api/100_planner';

interface SubItem {
  label: string;
  key: string;
  path?: string;
}

interface MenuItem {
  icon: string;
  label: string;
  path: string;
  badge?: number;
  subItems?: SubItem[];
}

const menuItems: MenuItem[] = [
  { icon: '/sidebar/dashboard.svg', label: '홈', path: '/planner/dashboard' },
  { icon: '/sidebar/sales.svg', label: '오늘의 세일즈', path: '/planner/today-sales' },
  {
    icon: '/sidebar/notice.svg',
    label: '주요 소식 & 공지사항',
    path: '/planner/notice',
    subItems: [
      { label: '공지사항', key: 'notice', path: '/planner/notice' },
      { label: '뉴스', key: 'news', path: '/planner/news' },
      { label: '1:1 문의', key: 'inquiry', path: '/planner/inquiry' },
    ],
  },
  { icon: '/sidebar/customer.svg', label: '고객 관리', path: '/planner/customers' },
  { icon: '/sidebar/db.svg', label: 'DB 스토어', path: '/planner/db-store' },
  { icon: '/sidebar/calendar.svg', label: '일정 관리', path: '/planner/schedule' },
  {
    icon: '/sidebar/edu.svg',
    label: '교육/특강',
    path: '/planner/education',
    subItems: [
      { label: '교육/특강', key: 'all', path: '/planner/education' },
      { label: '나의 강의실', key: 'my', path: '/planner/education/my-classroom' },
    ],
  },
  {
    icon: '/sidebar/graph.svg',
    label: '설계 요청',
    path: '/planner/claim/ai-analysis',
    subItems: [
      { label: 'AI 보험 분석', key: 'ai-analysis', path: '/planner/claim/ai-analysis' },
      { label: '보험료 비교', key: 'premium-compare', path: '/planner/claim/premium-compare' },
    ],
  },
  {
    icon: '/sidebar/claim.svg',
    label: '보험 청구',
    path: '/planner/claim',
    subItems: [
      { label: '보험 청구 & 검토', key: 'request', path: '/planner/claim/request' },
      { label: '전체 이력', key: 'list', path: '/planner/claim' },
      { label: '보험사 번호', key: 'insurer-numbers', path: '/planner/claim/insurer-numbers' },
    ],
  },
  {
    icon: '/sidebar/tools.svg',
    label: '편의 기능',
    path: '/planner/convenience',
    subItems: [
      { label: '사주풀이', key: 'saju', path: '/planner/convenience/saju' },
      { label: '진료내역 청구분석', key: 'treatment-claim', path: '/planner/convenience/treatment-claim' },
      { label: 'ROOT Talk', key: 'root-talk', path: '/planner/convenience/root-talk' },
      { label: '계산기 모음', key: 'calculators', path: '/planner/convenience/calculators' },
      { label: '보험사 사이트', key: 'insurer-sites', path: '/planner/convenience/insurer-sites' },
    ],
  },
  { icon: '/sidebar/report.svg', label: '실적 리포트', path: '/planner/report' },
  {
    icon: '/sidebar/ex.svg',
    label: '실험실',
    path: '/planner/dev-test',
    subItems: [
      { label: '보고서 산출', key: 'jongwan', path: '/planner/dev-test/jongwan' },
      { label: '상담 경로 최적화', key: 'consultation', path: '/planner/dev-test/consultation' },
      { label: '설계사 정보 조회', key: 'employee', path: '/planner/dev-test/employee' },
    ],
  },
  { icon: '/sidebar/subscription.svg', label: '구독 관리', path: '/planner/subscription' },
  { icon: '/sidebar/settings.svg', label: '환경 설정', path: '/planner/settings' },
];

export default function PlannerSidebar() {
  const navigate = useNavigate();
  const location = useLocation();
  const { user, logout } = useAuth();
  const { theme } = useThemeContext();
  const { subscribed } = useSubscription();

  // 미구독 시 잠금 대상(설계요청/보험청구/실적리포트). 클릭하면 업그레이드로 유도.
  const isLocked = (path: string) => !subscribed && isSubscriptionGatedPath(path);

  const [openMenus, setOpenMenus] = useState<Record<string, boolean>>({});

  // 사이드바 "일정 관리" 옆 뱃지 — 오늘 일정 개수. 0이면 표시 안 함.
  const [todayScheduleCount, setTodayScheduleCount] = useState(0);
  useEffect(() => {
    let aborted = false;
    const load = async () => {
      try {
        const res = await plannerApi.schedule.getByDate();
        const items = res.data as unknown as Array<unknown>;
        if (!aborted) setTodayScheduleCount(Array.isArray(items) ? items.length : 0);
      } catch {
        if (!aborted) setTodayScheduleCount(0);
      }
    };
    void load();
    // 1분 주기 폴링 + 페이지 이동 시 자동 refetch (location.pathname 의존성)
    const timer = setInterval(load, 60_000);
    return () => { aborted = true; clearInterval(timer); };
  }, [location.pathname]);

  useEffect(() => {
    const next: Record<string, boolean> = {};
    for (const m of menuItems) {
      if (!m.subItems) continue;
      const allPaths = [m.path, ...m.subItems.map((s) => s.path).filter((p): p is string => !!p)];
      const otherExactPaths = menuItems.filter((mm) => mm.path !== m.path).map((mm) => mm.path);
      const isPathClaimedByOther = otherExactPaths.some(
        (op) => op.length > m.path.length && (location.pathname === op || location.pathname.startsWith(op + '/'))
      );
      if (allPaths.some((p) => location.pathname.startsWith(p)) && !isPathClaimedByOther) {
        next[m.path] = true;
      }
    }
    setOpenMenus((prev) => ({ ...prev, ...next }));
  }, [location.pathname]);

  const searchParams = new URLSearchParams(location.search);
  const activeSubKey = searchParams.get('item') ?? 'market';

  function toggleMenu(path: string) {
    setOpenMenus((prev) => ({ ...prev, [path]: !prev[path] }));
  }

  function handleItemClick(item: MenuItem) {
    // 잠긴 메뉴(미구독)는 펼치지 않고 업그레이드 페이지로 유도
    if (isLocked(item.path)) {
      navigate('/planner/subscription/upgrade', { state: { requireSubscription: true } });
      return;
    }
    if (item.subItems) {
      toggleMenu(item.path);
      return;
    }
    navigate(item.path);
  }

  function handleSubItemClick(item: MenuItem, sub: SubItem) {
    if (sub.path && isLocked(sub.path)) {
      navigate('/planner/subscription/upgrade', { state: { requireSubscription: true } });
      return;
    }
    if (sub.path) {
      navigate(sub.path);
    } else {
      navigate(`${item.path}?item=${sub.key}`);
    }
  }

  const leaves = Array.from({ length: 10 }, (_, i) => {
    // 3 leaf shapes for variety
    const shapes = [
      // 5-petal blossom
      <svg key={i} width="28" height="28" viewBox="0 0 24 24" fill="none">
        <circle cx="12" cy="7" r="4" fill="rgba(255,183,197,0.85)" />
        <circle cx="7" cy="11" r="4" fill="rgba(255,175,190,0.8)" />
        <circle cx="10" cy="17" r="4" fill="rgba(255,190,200,0.8)" />
        <circle cx="14" cy="17" r="4" fill="rgba(255,185,195,0.8)" />
        <circle cx="17" cy="11" r="4" fill="rgba(255,178,192,0.8)" />
        <circle cx="12" cy="12" r="2.5" fill="rgba(255,220,230,0.9)" />
      </svg>,
      // small petal
      <svg key={i} width="18" height="18" viewBox="0 0 24 24" fill="none">
        <ellipse cx="12" cy="8" rx="5" ry="7" fill="rgba(255,192,203,0.8)" />
        <ellipse cx="12" cy="8" rx="2" ry="7" fill="rgba(255,220,230,0.6)" />
      </svg>,
      // round blossom
      <svg key={i} width="22" height="22" viewBox="0 0 24 24" fill="none">
        <circle cx="12" cy="6" r="3.5" fill="rgba(255,175,190,0.8)" />
        <circle cx="7.5" cy="10.5" r="3.5" fill="rgba(255,185,200,0.75)" />
        <circle cx="16.5" cy="10.5" r="3.5" fill="rgba(255,180,195,0.75)" />
        <circle cx="9" cy="16" r="3.5" fill="rgba(255,190,205,0.75)" />
        <circle cx="15" cy="16" r="3.5" fill="rgba(255,188,200,0.75)" />
        <circle cx="12" cy="11" r="2" fill="rgba(255,230,235,0.9)" />
      </svg>,
    ];
    return (
      <div key={i} className="ps-leaf">
        {shapes[i % shapes.length]}
      </div>
    );
  });

  return (
    <aside className="planner-sidebar">
      <div className="ps-tree-bg" />
      <div className="ps-leaves">{leaves}</div>
      <div className="ps-logo" onClick={() => navigate('/planner/dashboard')}>
        <img
          className="ps-logo-mark"
          src={theme === 'light' ? '/logo-light-mark.svg' : '/logo_img.svg'}
          alt="ROOT 로고 마크"
          width={28}
          height={28}
        />
        <img
          className="ps-logo-word"
          src={theme === 'light' ? '/logo-light.svg' : '/logo.svg'}
          alt="ROOT"
        />
      </div>

      <nav className="ps-nav">
        {menuItems.map((item) => {
          const hasSub = !!item.subItems;
          const subPaths = item.subItems?.map((s) => s.path).filter((p): p is string => !!p) ?? [];
          const allPaths = [item.path, ...subPaths];

          // 다른 top-level item의 정확한 path는 isOnPath 매칭에서 제외 (예: /planner/claim 이 /planner/claim/ai-analysis 까지 매칭하지 않도록).
          const otherExactPaths = menuItems
            .filter((m) => m.path !== item.path)
            .map((m) => m.path);
          // 다른 메뉴의 top-level path + sub-item path 모두 비교 대상에 포함
          const otherAllPaths: string[] = [];
          for (const m of menuItems) {
            if (m.path === item.path) continue;
            otherAllPaths.push(m.path);
            for (const s of m.subItems ?? []) {
              if (s.path) otherAllPaths.push(s.path);
            }
          }
          const isPathClaimedByOther = otherAllPaths.some(
            (op) => op.length > item.path.length && (location.pathname === op || location.pathname.startsWith(op + '/'))
          );

          const isOnPath = hasSub
            ? allPaths.some((p) => location.pathname.startsWith(p)) && !isPathClaimedByOther
            : location.pathname.startsWith(item.path);
          const isActive = hasSub ? isOnPath : location.pathname === item.path;
          const isOpen = hasSub && (openMenus[item.path] ?? isOnPath);

          return (
            <div key={item.path} className="ps-group">
              <button
                className={`ps-item${isActive ? ' active' : ''}${hasSub ? ' has-sub' : ''}`}
                onClick={() => handleItemClick(item)}
              >
                <span
                  className="ps-item-icon"
                  style={{ WebkitMaskImage: `url(${item.icon})`, maskImage: `url(${item.icon})` }}
                />
                <span className="ps-item-label">{item.label}</span>
                {isLocked(item.path) && (
                  <span className="material-symbols-rounded ps-item-lock" title="구독 후 이용 가능">
                    lock
                  </span>
                )}
                {(() => {
                  // 일정 관리는 오늘 일정 개수 동적, 0이면 미표시. 그 외는 정적 badge.
                  const dynamicCount = item.path === '/planner/schedule' ? todayScheduleCount : null;
                  const value = dynamicCount != null ? dynamicCount : item.badge;
                  return value != null && value > 0 ? (
                    <span className="ps-badge">{value}</span>
                  ) : null;
                })()}
                {hasSub && !isLocked(item.path) && (
                  <span className={`material-symbols-rounded ps-item-caret${isOpen ? ' open' : ''}`}>
                    keyboard_arrow_down
                  </span>
                )}
              </button>

              {hasSub && isOpen && (() => {
                const subItems = item.subItems!;
                // 특수 경로 매핑 — URL 구조상 부모 메뉴와 1:1 매칭이 안 되는 화면을 명시적으로 sub-item key 로 보냄.
                // (예: 학습 플레이어 /planner/education/{id}/play 는 '나의 강의실' 로 표시)
                const isPlayerPath = /^\/planner\/education\/\d+\/play/.test(location.pathname);
                if (isPlayerPath) {
                  const myKey = subItems.find((s) => s.path === '/planner/education/my-classroom')?.key;
                  if (myKey) return (
                    <div className="ps-submenu">
                      {subItems.map((sub) => (
                        <button
                          key={sub.key}
                          className={`ps-subitem${sub.key === myKey ? ' active' : ''}`}
                          onClick={() => handleSubItemClick(item, sub)}
                        >
                          <span className="ps-subitem-label">{sub.label}</span>
                        </button>
                      ))}
                    </div>
                  );
                }
                // 가장 구체적(긴 path)인 sub-item 하나만 활성으로 처리.
                // 예: /planner/education/my-classroom 에서 /planner/education 으로 시작하는 '전체 강의'와
                // /planner/education/my-classroom 으로 시작하는 '나의 강의실'이 동시에 startsWith 매칭되는 것을 방지.
                // 또한 현재 경로가 다른 top-level 메뉴에 의해 점유된 경우(예: /planner/claim/ai-analysis는
                // '설계 요청'이 점유) sub-item을 활성화하지 않음.
                const longestMatchKey = subItems
                  .filter((s) => {
                    if (!s.path) return false;
                    if (!location.pathname.startsWith(s.path)) return false;
                    const sPath = s.path;
                    // 모든 다른 menu의 path + sub path 중 더 구체적인 매칭이 있으면 양보
                    const allOtherPaths: string[] = [];
                    for (const m of menuItems) {
                      if (m.path !== item.path) allOtherPaths.push(m.path);
                      for (const ss of m.subItems ?? []) {
                        if (ss.path && ss.path !== sPath) allOtherPaths.push(ss.path);
                      }
                    }
                    const claimedByOther = allOtherPaths.some(
                      (op) => op.length > sPath.length && (location.pathname === op || location.pathname.startsWith(op + '/')),
                    );
                    return !claimedByOther;
                  })
                  .sort((a, b) => (b.path?.length ?? 0) - (a.path?.length ?? 0))[0]?.key;
                return (
                  <div className="ps-submenu">
                    {subItems.map((sub) => {
                      const isSubActive = sub.path
                        ? sub.key === longestMatchKey
                        : isOnPath && activeSubKey === sub.key;
                      return (
                        <button
                          key={sub.key}
                          className={`ps-subitem${isSubActive ? ' active' : ''}`}
                          onClick={() => handleSubItemClick(item, sub)}
                        >
                          <span className="ps-subitem-label">{sub.label}</span>
                        </button>
                      );
                    })}
                  </div>
                );
              })()}

              {(item.path === '/planner/db-store' || item.path === '/planner/report') && (
                <div className="ps-divider" />
              )}
            </div>
          );
        })}
      </nav>

      <div className="ps-bottom">
        <div className="ps-user">
          <div className="ps-avatar">
            <img src="/claim/fccl-user-avatar.png" alt="사용자 프로필" width={40} height={40} style={{ borderRadius: '50%', objectFit: 'cover', display: 'block' }} />
          </div>
          <div className="ps-user-info">
            <span className="ps-user-name">{user?.name || '김사라'}</span>
            <span className="ps-user-role">{user?.position || '-'}</span>
          </div>
          <button
            className="ps-logout-btn"
            onClick={() => {
              if (window.confirm('로그아웃 하시겠습니까?')) logout();
            }}
            title="로그아웃"
          >
            <span
              className="ps-logout-icon"
              style={{ WebkitMaskImage: 'url(/sidebar/logout.svg)', maskImage: 'url(/sidebar/logout.svg)' }}
            />
          </button>
        </div>
      </div>
    </aside>
  );
}
