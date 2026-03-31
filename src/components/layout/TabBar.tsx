import type { TabItem } from '../../types';

interface TabBarProps {
  tabs: TabItem[];
  activeTabId: string;
  onTabClick: (tab: TabItem) => void;
  onTabClose: (tabId: string) => void;
  onGoBack: () => void;
  onGoHome: () => void;
}

export default function TabBar({
  tabs,
  activeTabId,
  onTabClick,
  onTabClose,
  onGoBack,
  onGoHome,
}: TabBarProps) {
  return (
    <div className="toolbar">
      <button className="toolbar-btn star" title="즐겨찾기">
        ★
      </button>
      <button className="toolbar-btn back" title="뒤로" onClick={onGoBack}>
        ◀
      </button>
      <button className="toolbar-btn" title="홈" onClick={onGoHome}>
        🏠
      </button>

      <div className="tab-bar">
        {tabs.map((tab) => (
          <div
            key={tab.id}
            className={`tab-item${activeTabId === tab.id ? ' active' : ''}${tab.id === 'home' ? ' home-tab' : ''}`}
            onClick={() => onTabClick(tab)}
          >
            <span>{tab.label}</span>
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
    </div>
  );
}
