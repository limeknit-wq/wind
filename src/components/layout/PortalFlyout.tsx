import { useState, useMemo, useRef, useEffect } from 'react';
import { portalSections, portalMenu } from '../../store/menuData';

interface Props {
  menuKey: string | null;
  open: boolean;
  activePath: string;
  onClose: () => void;
  onLinkClick: (path: string, label: string) => void;
}

export default function PortalFlyout({ menuKey, open, activePath, onClose, onLinkClick }: Props) {
  const [search, setSearch] = useState('');
  const searchRef = useRef<HTMLInputElement>(null);
  const panelRef = useRef<HTMLDivElement>(null);
  const bodyRef = useRef<HTMLDivElement>(null);

  // Reset search + scroll when menu changes
  useEffect(() => {
    setSearch('');
    if (bodyRef.current) bodyRef.current.scrollTop = 0;
  }, [menuKey]);

  // Focus search when opening
  useEffect(() => {
    if (open && searchRef.current) {
      setTimeout(() => searchRef.current?.focus(), 200);
    }
  }, [open, menuKey]);

  const section = menuKey ? portalSections[menuKey] : null;
  const groups = menuKey ? (portalMenu[menuKey] || []) : [];

  const filteredGroups = useMemo(() => {
    const q = search.trim().toLowerCase();
    if (!q) return groups;
    return groups
      .map((g) => {
        const matchGroup = g.label.toLowerCase().includes(q);
        const kids = (g.children || []).filter(
          (c) => matchGroup || c.label.toLowerCase().includes(q),
        );
        return kids.length > 0 ? { ...g, children: kids } : null;
      })
      .filter(Boolean) as typeof groups;
  }, [groups, search]);

  return (
    <aside
      ref={panelRef}
      className={`portal-flyout${open ? ' open' : ''}`}
    >
      {section && (
        <>
          <div className="portal-fly-head">
            <div className="portal-fly-icon">
              <svg viewBox="0 0 24 24" dangerouslySetInnerHTML={{ __html: section.icon }} />
            </div>
            <h3>{section.label}</h3>
            <button className="portal-fly-close" onClick={onClose}>
              <svg viewBox="0 0 24 24">
                <line x1="18" y1="6" x2="6" y2="18" />
                <line x1="6" y1="6" x2="18" y2="18" />
              </svg>
            </button>
          </div>

          <div className="portal-fly-search">
            <input
              ref={searchRef}
              placeholder="세부 메뉴 검색"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
            />
          </div>

          <div ref={bodyRef} className="portal-fly-body">
            {filteredGroups.length === 0 ? (
              <div className="portal-fly-empty">검색 결과가 없습니다.</div>
            ) : (
              filteredGroups.map((group, gi) => (
                <div key={gi} className="portal-fly-group">
                  <div className="portal-fly-gl">
                    <span className="gd" />
                    {group.label}
                  </div>
                  {group.children?.map((child, ci) => (
                    <button
                      key={ci}
                      className={`portal-fly-link${activePath === child.path ? ' cur' : ''}`}
                      onClick={() => onLinkClick(child.path, child.label)}
                    >
                      {child.label}
                    </button>
                  ))}
                </div>
              ))
            )}
          </div>
        </>
      )}
    </aside>
  );
}
