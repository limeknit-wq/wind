import { useState, useEffect, useRef, useCallback } from 'react';
import { sideMenuData } from '../../store/menuData';
import type { MenuItem } from '../../store/menuData';
import FontSizeControl from '../shared/FontSizeControl';

interface SidebarProps {
  activeTopMenu: string;
  activePath: string;
  onMenuClick: (path: string, label: string) => void;
  fontScale: number;
  onFontIncrease: () => void;
  onFontDecrease: () => void;
  onFontReset: () => void;
}

const MIN_WIDTH = 100;
const MAX_WIDTH = 400;
const DEFAULT_WIDTH = 158;

export default function Sidebar({ activeTopMenu, activePath, onMenuClick, fontScale, onFontIncrease, onFontDecrease, onFontReset }: SidebarProps) {
  const menuGroups: MenuItem[] = sideMenuData[activeTopMenu] || [];

  // Track which groups are open/closed. Default: all open.
  const [openGroups, setOpenGroups] = useState<Record<string, boolean>>({});
  const [width, setWidth] = useState(DEFAULT_WIDTH);
  const isResizing = useRef(false);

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

      <div className="sidebar-font-control">
        <FontSizeControl
          scale={fontScale}
          onIncrease={onFontIncrease}
          onDecrease={onFontDecrease}
          onReset={onFontReset}
          title="글자 크기"
        />
      </div>

      <div className="sidebar-resize-handle" onMouseDown={handleMouseDown} />
    </aside>
  );
}
