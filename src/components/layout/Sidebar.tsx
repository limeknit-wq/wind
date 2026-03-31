import { useState, useEffect } from 'react';
import { sideMenuData } from '../../store/menuData';
import type { MenuItem } from '../../store/menuData';

interface SidebarProps {
  activeTopMenu: string;
  activePath: string;
  onMenuClick: (path: string, label: string) => void;
}

export default function Sidebar({ activeTopMenu, activePath, onMenuClick }: SidebarProps) {
  const menuGroups: MenuItem[] = sideMenuData[activeTopMenu] || [];

  // Track which groups are open/closed. Default: all open.
  const [openGroups, setOpenGroups] = useState<Record<string, boolean>>({});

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

  return (
    <aside className="sidebar">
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
        <div style={{ padding: '20px 10px', color: '#999', fontSize: '11px', textAlign: 'center' }}>
          메뉴가 없습니다.
        </div>
      )}
    </aside>
  );
}
