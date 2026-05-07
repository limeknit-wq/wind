import type { TabItem } from '../../types';
import { routeMap } from './routeMap';

interface Props {
  tabs: TabItem[];
  activeTabId: string;
}

export default function KeepAliveOutlet({ tabs, activeTabId }: Props) {
  return (
    <>
      {tabs.map((tab) => {
        const Component = routeMap[tab.path];
        if (!Component) return null;
        return (
          <div
            key={tab.id}
            style={{ display: tab.id === activeTabId ? 'block' : 'none' }}
          >
            <Component />
          </div>
        );
      })}
    </>
  );
}
