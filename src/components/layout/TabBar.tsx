import type { TabItem } from '../../types';

interface TabBarProps {
  tabs: TabItem[];
  activeTabId: string;
  breadcrumbPaths: string[];
  onTabClick: (tab: TabItem) => void;
  onTabClose: (tabId: string) => void;
  onGoBack: () => void;
}

const StarIcon = () => (
  <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
    <polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2" />
  </svg>
);

const ArrowLeftIcon = () => (
  <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
    <line x1="19" y1="12" x2="5" y2="12" />
    <polyline points="12 19 5 12 12 5" />
  </svg>
);

const HomeIcon = () => (
  <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
    <path d="m3 9 9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" />
    <polyline points="9 22 9 12 15 12 15 22" />
  </svg>
);

export default function TabBar({
  tabs,
  activeTabId,
  breadcrumbPaths,
  onTabClick,
  onTabClose,
  onGoBack,
}: TabBarProps) {
  return (
    <div className="toolbar">
      <button type="button" className="toolbar-btn star" title="즐겨찾기">
        <StarIcon />
      </button>
      <button type="button" className="toolbar-btn back" title="뒤로" onClick={onGoBack}>
        <ArrowLeftIcon />
      </button>
      <div className="tab-bar">
        {tabs.map((tab) => (
          <div
            key={tab.id}
            className={`tab-item${activeTabId === tab.id ? ' active' : ''}${tab.id === 'home' ? ' home-tab' : ''}`}
            onClick={() => onTabClick(tab)}
            title={tab.label}
          >
            {tab.id === 'home' ? <HomeIcon /> : <span>{tab.label}</span>}
            {tab.closable !== false && (
              <span
                className="tab-close"
                onClick={(e) => {
                  e.stopPropagation();
                  onTabClose(tab.id);
                }}
              >
                &times;
              </span>
            )}
          </div>
        ))}
      </div>

      {breadcrumbPaths.length > 0 && (
        <div className="toolbar-breadcrumb">
          {breadcrumbPaths.map((segment, index) => {
            const isLast = index === breadcrumbPaths.length - 1;
            return (
              <span key={index}>
                {index > 0 && <span className="toolbar-bc-sep"> &gt; </span>}
                <span className={isLast ? 'toolbar-bc-current' : ''}>{segment}</span>
              </span>
            );
          })}
        </div>
      )}

      <div className="toolbar-right-actions">
        <button className="breadcrumb-btn">★ 즐겨찾기</button>
        <button className="breadcrumb-btn"># [필독]사용방법</button>
      </div>
    </div>
  );
}
