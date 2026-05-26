import { useState, useEffect, useRef, useCallback } from 'react';
import { sideMenuData } from '../../store/menuData';
import type { MenuItem } from '../../store/menuData';
import { useFontScale } from '../../hooks/useFontScale';

interface SidebarProps {
  activeTopMenu: string;
  activePath: string;
  onMenuClick: (path: string, label: string) => void;
}

const MIN_WIDTH = 100;
const MAX_WIDTH = 400;
const DEFAULT_WIDTH = 158;
const STORAGE_KEY = 'sidebarWidth';

function loadSavedWidth(): number {
  try {
    const saved = localStorage.getItem(STORAGE_KEY);
    if (saved != null) {
      const parsed = parseInt(saved, 10);
      if (!Number.isNaN(parsed)) return Math.min(MAX_WIDTH, Math.max(MIN_WIDTH, parsed));
    }
  } catch { /* ignore */ }
  return DEFAULT_WIDTH;
}

export default function Sidebar({ activeTopMenu, activePath, onMenuClick }: SidebarProps) {
  const menuGroups: MenuItem[] = sideMenuData[activeTopMenu] || [];
  const { scale: fontScale } = useFontScale('fontScale:sidebar', 1);

  // Track which groups are open/closed. Default: all open.
  const [openGroups, setOpenGroups] = useState<Record<string, boolean>>({});
  const [width, setWidth] = useState(loadSavedWidth);
  const widthRef = useRef(width);
  const isResizing = useRef(false);

  // When the top menu changes, collapse all groups by default
  useEffect(() => {
    const initial: Record<string, boolean> = {};
    menuGroups.forEach((group) => {
      initial[group.id] = false;
    });
    setOpenGroups(initial);
  }, [activeTopMenu]);

  const toggleGroup = (groupId: string) => {
    setOpenGroups((prev) => ({
      ...prev,
      [groupId]: !prev[groupId],
    }));
  };

  const handleMouseDown = useCallback((e: React.MouseEvent) => {
    e.preventDefault();
    isResizing.current = true;
    document.body.style.cursor = 'col-resize';
    document.body.style.userSelect = 'none';

    const handleMouseMove = (e: MouseEvent) => {
      if (!isResizing.current) return;
      const newWidth = Math.min(MAX_WIDTH, Math.max(MIN_WIDTH, e.clientX));
      widthRef.current = newWidth;
      setWidth(newWidth);
    };

    const handleMouseUp = () => {
      isResizing.current = false;
      document.body.style.cursor = '';
      document.body.style.userSelect = '';
      try { localStorage.setItem(STORAGE_KEY, String(Math.round(widthRef.current))); } catch { /* ignore */ }
      document.removeEventListener('mousemove', handleMouseMove);
      document.removeEventListener('mouseup', handleMouseUp);
    };

    document.addEventListener('mousemove', handleMouseMove);
    document.addEventListener('mouseup', handleMouseUp);
  }, []);

  return (
    <aside
      className="sidebar"
      style={{ width, ['--font-scale' as string]: fontScale } as React.CSSProperties}
    >
      {menuGroups.map((group) => (
        <div className="sidebar-group" key={group.id}>
          <div
            className="sidebar-group-label"
            onClick={() => toggleGroup(group.id)}
          >
            <span className="sidebar-group-icon">
              {openGroups[group.id] ? '📂' : '📁'}
            </span>
            {group.label}
          </div>

          {openGroups[group.id] && group.children?.map((item) => {
            // 3단계: item이 children을 가지면 서브그룹으로 렌더링
            if (item.children && !item.path) {
              return (
                <div key={item.id} className="sidebar-subgroup">
                  <div
                    className="sidebar-subgroup-label"
                    onClick={() => toggleGroup(item.id)}
                  >
                    <span className="sidebar-group-icon" style={{ fontSize: '10px' }}>
                      {openGroups[item.id] ? '📂' : '📁'}
                    </span>
                    {item.label}
                  </div>
                  {openGroups[item.id] && item.children.map((sub) => (
                    <div
                      key={sub.id}
                      className={`sidebar-item sidebar-item-depth2${activePath === sub.path ? ' active' : ''}`}
                      onClick={() => {
                        if (sub.path) onMenuClick(sub.path, sub.label);
                      }}
                    >
                      {sub.label}
                    </div>
                  ))}
                </div>
              );
            }
            // 2단계: 기존 아이템
            return (
              <div
                key={item.id}
                className={`sidebar-item${activePath === item.path ? ' active' : ''}`}
                onClick={() => {
                  if (item.path) onMenuClick(item.path, item.label);
                }}
              >
                {item.label}
              </div>
            );
          })}
        </div>
      ))}

      {menuGroups.length === 0 && (
        <div style={{ padding: '20px 10px', color: 'var(--text-muted)', fontSize: '11px', textAlign: 'center' }}>
          메뉴가 없습니다.
        </div>
      )}

      <div className="sidebar-resize-handle" onMouseDown={handleMouseDown} />
    </aside>
  );
}
