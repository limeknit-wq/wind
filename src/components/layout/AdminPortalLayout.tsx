import { useState, useCallback, useEffect, useMemo } from 'react';
import { useNavigate, useLocation } from 'react-router-dom';
import PortalRail from './PortalRail';
import PortalFlyout from './PortalFlyout';
import GlobalLoadingBar from './GlobalLoadingBar';
import KeepAliveOutlet from './KeepAliveOutlet';
import { orgStore } from '../../store/orgStore';
import { storeStore } from '../../store/storeStore';
import { portalMenu, portalSections } from '../../store/menuData';
import { useFontScale } from '../../hooks/useFontScale';
import type { TabItem } from '../../types';
import './adminPortal.css';

const HOME_TAB: TabItem = {
  id: 'home',
  label: '홈',
  path: '/admin/dashboard',
  closable: false,
};

/** Find the menu label for a given path across portalMenu. */
function findLabel(path: string): string | undefined {
  for (const groups of Object.values(portalMenu)) {
    for (const g of groups) {
      for (const c of g.children || []) {
        if (c.path === path) return c.label;
      }
    }
  }
  return undefined;
}

/** Build breadcrumb labels for a path, e.g. ["계약관리", "본사", "미유지(연체,실효)"]. */
function buildBreadcrumb(path: string): string[] {
  for (const [topKey, groups] of Object.entries(portalMenu)) {
    for (const g of groups) {
      for (const c of g.children || []) {
        if (c.path === path) {
          const topLabel = portalSections[topKey]?.label ?? '';
          return [topLabel, g.label, c.label].filter(Boolean);
        }
      }
    }
  }
  return [];
}

export default function AdminPortalLayout() {
  const navigate = useNavigate();
  const location = useLocation();
  const { scale } = useFontScale('fontScale:global', 1);
  const { scale: sidebarScale } = useFontScale('fontScale:sidebar', 1);

  // ── Flyout state ──
  const [activeMenu, setActiveMenu] = useState<string | null>(null);
  const [flyoutOpen, setFlyoutOpen] = useState(false);

  // ── Tab state (internal, no visible TabBar) ──
  const [tabs, setTabs] = useState<TabItem[]>(() => {
    const path = location.pathname;
    if (path === '/' || path === HOME_TAB.path) return [HOME_TAB];
    const label = findLabel(path);
    if (!label) return [HOME_TAB];
    return [HOME_TAB, { id: path, label, path, closable: true }];
  });
  const [activeTabId, setActiveTabId] = useState<string>(() => {
    const path = location.pathname;
    if (path === '/' || path === HOME_TAB.path) return 'home';
    return findLabel(path) ? path : 'home';
  });

  // Load org + store data on mount
  useEffect(() => {
    orgStore.fetch();
    storeStore.fetch();
  }, []);

  // URL change → sync tabs
  useEffect(() => {
    const path = location.pathname;
    if (path === '/' || path === HOME_TAB.path) {
      setActiveTabId('home');
      return;
    }
    const label = findLabel(path);
    if (!label) return;
    setTabs((prev) => {
      if (prev.some((t) => t.id === path)) return prev;
      return [...prev, { id: path, label, path, closable: true }];
    });
    setActiveTabId(path);
  }, [location.pathname]);

  // ── Rail click ──
  const handleRailClick = useCallback((key: string) => {
    if (activeMenu === key && flyoutOpen) {
      setFlyoutOpen(false);
      setActiveMenu(null);
    } else {
      setActiveMenu(key);
      setFlyoutOpen(true);
    }
  }, [activeMenu, flyoutOpen]);

  // ── Logo click ──
  const handleLogoClick = useCallback(() => {
    setFlyoutOpen(false);
    setActiveMenu(null);
    setActiveTabId('home');
    navigate('/admin/dashboard');
  }, [navigate]);

  // ── Flyout close ──
  const handleFlyoutClose = useCallback(() => {
    setFlyoutOpen(false);
    setActiveMenu(null);
  }, []);

  // ── Flyout link click ──
  const handleLinkClick = useCallback((path: string, label: string) => {
    setTabs((prev) => {
      if (prev.some((t) => t.id === path)) return prev;
      return [...prev, { id: path, label, path, closable: true }];
    });
    setActiveTabId(path);
    navigate(path);
    setFlyoutOpen(false);
    setActiveMenu(null);
  }, [navigate]);

  // ── Tab click ──
  const handleTabClick = useCallback((tab: TabItem) => {
    setActiveTabId(tab.id);
    navigate(tab.path);
  }, [navigate]);

  // ── Tab close ──
  const handleTabClose = useCallback((tabId: string) => {
    setTabs((prev) => {
      const newTabs = prev.filter((t) => t.id !== tabId);
      if (activeTabId === tabId) {
        const closedIndex = prev.findIndex((t) => t.id === tabId);
        const nextTab = newTabs[Math.min(closedIndex, newTabs.length - 1)] || HOME_TAB;
        setActiveTabId(nextTab.id);
        navigate(nextTab.path);
      }
      return newTabs;
    });
  }, [activeTabId, navigate]);

  // ── Go back: 이전 탭으로 ──
  const handleGoBack = useCallback(() => {
    const currentIndex = tabs.findIndex((t) => t.id === activeTabId);
    if (currentIndex > 0) {
      const prevTab = tabs[currentIndex - 1];
      setActiveTabId(prevTab.id);
      navigate(prevTab.path);
    }
  }, [tabs, activeTabId, navigate]);

  // ── Breadcrumb (현재 화면 경로) ──
  const breadcrumbPaths = useMemo(() => buildBreadcrumb(location.pathname), [location.pathname]);

  // ── Outside click → close flyout ──
  useEffect(() => {
    const handleClick = (e: MouseEvent) => {
      if (!flyoutOpen) return;
      const target = e.target as HTMLElement;
      if (target.closest('.portal-flyout')) return;
      if (target.closest('.portal-rail-item')) return;
      setFlyoutOpen(false);
      setActiveMenu(null);
    };
    document.addEventListener('click', handleClick);
    return () => document.removeEventListener('click', handleClick);
  }, [flyoutOpen]);

  // ── ESC → close flyout ──
  useEffect(() => {
    const handleKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        setFlyoutOpen(false);
        setActiveMenu(null);
      }
    };
    document.addEventListener('keydown', handleKey);
    return () => document.removeEventListener('keydown', handleKey);
  }, []);

  return (
    <div className="portal-layout" style={{ ['--sidebar-font-scale' as string]: sidebarScale } as React.CSSProperties}>
      <GlobalLoadingBar />
      <PortalRail
        activeMenu={activeMenu}
        onMenuClick={handleRailClick}
        onLogoClick={handleLogoClick}
      />
      <PortalFlyout
        menuKey={activeMenu}
        open={flyoutOpen}
        activePath={location.pathname}
        onClose={handleFlyoutClose}
        onLinkClick={handleLinkClick}
      />
      <div className="portal-wrap" style={{ ['--font-scale' as string]: scale } as React.CSSProperties}>
        {(tabs.some((t) => t.id !== 'home') || breadcrumbPaths.length > 0) && (
        <div className="portal-tabbar">
          <div className="portal-tabbar-list">
            {tabs.filter((t) => t.id !== 'home').map((tab) => (
              <button
                key={tab.id}
                type="button"
                className={`portal-tab${activeTabId === tab.id ? ' active' : ''}`}
                onClick={() => handleTabClick(tab)}
              >
                <span>{tab.label}</span>
                {tab.closable && (
                  <span
                    className="portal-tab-x"
                    onClick={(e) => { e.stopPropagation(); handleTabClose(tab.id); }}
                  >
                    ×
                  </span>
                )}
              </button>
            ))}
          </div>
          {breadcrumbPaths.length > 0 && (
            <div className="portal-bc">
              {breadcrumbPaths.map((p, i) => (
                <span key={i} className={i === breadcrumbPaths.length - 1 ? 'portal-bc-cur' : undefined}>
                  {i > 0 && <span className="portal-bc-sep">›</span>}
                  {p}
                </span>
              ))}
            </div>
          )}
        </div>
        )}
        <KeepAliveOutlet tabs={tabs} activeTabId={activeTabId} />
      </div>
    </div>
  );
}
