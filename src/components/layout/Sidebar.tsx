import { useState, useEffect, useRef, useCallback } from 'react';
import { sideMenuData } from '../../store/menuData';
import type { MenuItem } from '../../store/menuData';
import { useFontScale } from '../../hooks/useFontScale';
import FontSizeControl from '../shared/FontSizeControl';

interface SidebarProps {
  activeTopMenu: string;
  activePath: string;
  onMenuClick: (path: string, label: string) => void;
}

const MIN_WIDTH = 100;
const MAX_WIDTH = 400;
const DEFAULT_WIDTH = 158;

export default function Sidebar({ activeTopMenu, activePath, onMenuClick }: SidebarProps) {
  const menuGroups: MenuItem[] = sideMenuData[activeTopMenu] || [];

  // Track which groups are open/closed. Default: all open.
  const [openGroups, setOpenGroups] = useState<Record<string, boolean>>({});
  const [width, setWidth] = useState(DEFAULT_WIDTH);
  const isResizing = useRef(false);

  // 글자 크기 배율 (localStorage 영속화)
  const { scale, increase, decrease, reset } = useFontScale('fontScale:sidebar', 1);

  // When the top menu changes, open all groups by default
  useEffect(() => {
    const initial: Record<string, boolean> = {};
    menuGroups.forEach((group) => {
      initial[group.id] = true;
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
      setWidth(newWidth);
    };

    const handleMouseUp = () => {
      isResizing.current = false;
      document.body.style.cursor = '';
      document.body.style.userSelect = '';
      document.removeEventListener('mousemove', handleMouseMove);
      document.removeEventListener('mouseup', handleMouseUp);
    };

    document.addEventListener('mousemove', handleMouseMove);
    document.addEventListener('mouseup', handleMouseUp);
  }, []);

  return (
    <aside
      className="sidebar"
      style={{ width, ['--font-scale' as string]: scale } as React.CSSProperties}
    >
      <div className="sidebar-font-control">
        <FontSizeControl
          scale={scale}
          onIncrease={increase}
          onDecrease={decrease}
          onReset={reset}
          title="사이드바 글자 크기"
        />
      </div>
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

          {openGroups[group.id] && group.children?.map((item) => (
            <div
              key={item.id}
              className={`sidebar-item${activePath === item.path ? ' active' : ''}`}
              onClick={() => {
                if (item.path) {
                  onMenuClick(item.path, item.label);
                }
              }}
            >
              {item.label}
            </div>
          ))}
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
