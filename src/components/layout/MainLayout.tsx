import { useState, useCallback, useMemo, useEffect } from 'react';
import { useNavigate, useLocation } from 'react-router-dom';
import Header from './Header';
import Sidebar from './Sidebar';
import TabBar from './TabBar';
import GlobalLoadingBar from './GlobalLoadingBar';
import { topMenuItems, sideMenuData } from '../../store/menuData';
import { orgStore } from '../../store/orgStore';
import { storeStore } from '../../store/storeStore';
import { useFontScale } from '../../hooks/useFontScale';
import KeepAliveOutlet from './KeepAliveOutlet';
import type { TabItem } from '../../types';

/** Build a breadcrumb path array for a given route path, e.g.
 *  ["My루트", "마이페이지", "내정보"]
 */
function buildBreadcrumb(topMenuId: string, path: string): string[] {
  const topItem = topMenuItems.find((m) => m.id === topMenuId);
  const topLabel = topItem?.label ?? '';

  const groups = sideMenuData[topMenuId] || [];
  for (const group of groups) {
    if (group.children) {
      for (const child of group.children) {
        if (child.path === path) {
          return [topLabel, group.label, child.label];
        }
        // 3단계 지원
        if (child.children) {
          for (const sub of child.children) {
            if (sub.path === path) {
              return [topLabel, group.label, child.label, sub.label];
            }
          }
        }
      }
    }
  }

  return topLabel ? [topLabel] : [];
}

/** Detect which top-menu a given path belongs to. */
function detectTopMenu(path: string): string | undefined {
  for (const [topId, groups] of Object.entries(sideMenuData)) {
    for (const group of groups) {
      if (group.children) {
        for (const child of group.children) {
          if (child.path === path) return topId;
          if (child.children) {
            for (const sub of child.children) {
              if (sub.path === path) return topId;
            }
          }
        }
      }
    }
  }
  return undefined;
}

/** Find the menu label for a given path. */
function findMenuLabel(path: string): string | undefined {
  for (const groups of Object.values(sideMenuData)) {
    for (const group of groups) {
      if (group.children) {
        for (const child of group.children) {
          if (child.path === path) return child.label;
          if (child.children) {
            for (const sub of child.children) {
              if (sub.path === path) return sub.label;
            }
          }
        }
      }
    }
  }
  return undefined;
}

const HOME_TAB: TabItem = {
  id: 'home',
  label: '홈',
  path: '/admin/dashboard',
  closable: false,
};

export default function MainLayout() {
  const navigate = useNavigate();
  const location = useLocation();

  const [activeTopMenu, setActiveTopMenu] = useState<string>(
    () => detectTopMenu(location.pathname) || topMenuItems[0].id,
  );
  const [tabs, setTabs] = useState<TabItem[]>(() => {
    const path = location.pathname;
    if (path === '/' || path === HOME_TAB.path) return [HOME_TAB];
    const label = findMenuLabel(path);
    if (!label) return [HOME_TAB];
    return [HOME_TAB, { id: path, label, path, closable: true }];
  });
  const [activeTabId, setActiveTabId] = useState<string>(() => {
    const path = location.pathname;
    if (path === '/' || path === HOME_TAB.path) return 'home';
    return findMenuLabel(path) ? path : 'home';
  });

  const activePath = location.pathname;

  // 글자 크기 배율 (사이드바 + 본문 공통)
  const { scale } = useFontScale('fontScale:global', 1);

  // URL 변경 시 해당 탭이 없으면 자동 추가 (브라우저 뒤로가기/앞으로가기 대응)
  useEffect(() => {
    const path = location.pathname;
    if (path === '/' || path === HOME_TAB.path) {
      setActiveTabId('home');
      return;
    }
    const label = findMenuLabel(path);
    if (!label) return;
    setTabs((prev) => {
      if (prev.some((t) => t.id === path)) return prev;
      return [...prev, { id: path, label, path, closable: true }];
    });
    setActiveTabId(path);
    const topId = detectTopMenu(path);
    if (topId) setActiveTopMenu(topId);
  }, [location.pathname]);

  // 앱 로드 시 조직 + 점포 데이터 가져오기
  useEffect(() => {
    orgStore.fetch();
    storeStore.fetch();
  }, []);

  // --- Top menu click ---
  const handleTopMenuClick = useCallback((menuId: string) => {
    setActiveTopMenu(menuId);
  }, []);

  // --- Logo click: go to dashboard ---
  const handleLogoClick = useCallback(() => {
    setActiveTopMenu('my-root');
    setActiveTabId('home');
    navigate('/admin/dashboard');
  }, [navigate]);

  // --- Sidebar item click: open a tab and navigate ---
  const handleSidebarMenuClick = useCallback(
    (path: string, label: string) => {
      // Determine the top menu this path belongs to (it should be the current one)
      const topId = detectTopMenu(path) || activeTopMenu;

      // Build a stable tab id from the path
      const tabId = path;

      setTabs((prev) => {
        const exists = prev.find((t) => t.id === tabId);
        if (exists) return prev;
        return [...prev, { id: tabId, label, path, closable: true }];
      });
      setActiveTabId(tabId);
      setActiveTopMenu(topId);
      navigate(path);
    },
    [navigate, activeTopMenu],
  );

  // --- Tab click ---
  const handleTabClick = useCallback(
    (tab: TabItem) => {
      setActiveTabId(tab.id);
      const topId = detectTopMenu(tab.path);
      if (topId) setActiveTopMenu(topId);
      navigate(tab.path);
    },
    [navigate],
  );

  // --- Tab close ---
  const handleTabClose = useCallback(
    (tabId: string) => {
      setTabs((prev) => {
        const newTabs = prev.filter((t) => t.id !== tabId);

        // If the closed tab was active, activate the previous tab or home
        if (activeTabId === tabId) {
          const closedIndex = prev.findIndex((t) => t.id === tabId);
          const nextTab =
            newTabs[Math.min(closedIndex, newTabs.length - 1)] || HOME_TAB;
          setActiveTabId(nextTab.id);
          const topId = detectTopMenu(nextTab.path);
          if (topId) setActiveTopMenu(topId);
          navigate(nextTab.path);
        }

        return newTabs;
      });
    },
    [activeTabId, navigate],
  );

  // --- Go back: navigate to previous tab ---
  const handleGoBack = useCallback(() => {
    const currentIndex = tabs.findIndex((t) => t.id === activeTabId);
    if (currentIndex > 0) {
      const prevTab = tabs[currentIndex - 1];
      setActiveTabId(prevTab.id);
      const topId = detectTopMenu(prevTab.path);
      if (topId) setActiveTopMenu(topId);
      navigate(prevTab.path);
    }
  }, [tabs, activeTabId, navigate]);

  // --- Breadcrumb ---
  const breadcrumbPaths = useMemo(
    () => buildBreadcrumb(activeTopMenu, activePath),
    [activeTopMenu, activePath],
  );

  return (
    <div className="app-container">
      <GlobalLoadingBar />
      <Header
        activeTopMenu={activeTopMenu}
        onTopMenuClick={handleTopMenuClick}
        onLogoClick={handleLogoClick}
      />

      <div className="app-body">
        <Sidebar
          activeTopMenu={activeTopMenu}
          activePath={activePath}
          onMenuClick={handleSidebarMenuClick}
        />

        <div className="main-content-area">
          <TabBar
            tabs={tabs}
            activeTabId={activeTabId}
            breadcrumbPaths={breadcrumbPaths}
            onTabClick={handleTabClick}
            onTabClose={handleTabClose}
            onGoBack={handleGoBack}
          />

          <div className="page-content" style={{ ['--font-scale' as string]: scale } as React.CSSProperties}>
            <KeepAliveOutlet tabs={tabs} activeTabId={activeTabId} />
          </div>
        </div>
      </div>
    </div>
  );
}
