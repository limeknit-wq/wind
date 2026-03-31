import type { TabItem } from '../types';

let tabListeners: Array<() => void> = [];
let tabs: TabItem[] = [];
let activeTabId: string = '';

export const tabStore = {
  getTabs: () => tabs,
  getActiveTabId: () => activeTabId,
  subscribe: (listener: () => void) => {
    tabListeners.push(listener);
    return () => {
      tabListeners = tabListeners.filter((l) => l !== listener);
    };
  },
  openTab: (tab: TabItem) => {
    const exists = tabs.find((t) => t.id === tab.id);
    if (!exists) {
      tabs = [...tabs, { ...tab, closable: true }];
    }
    activeTabId = tab.id;
    tabListeners.forEach((l) => l());
  },
  closeTab: (tabId: string) => {
    const idx = tabs.findIndex((t) => t.id === tabId);
    tabs = tabs.filter((t) => t.id !== tabId);
    if (activeTabId === tabId) {
      activeTabId = tabs[Math.min(idx, tabs.length - 1)]?.id || '';
    }
    tabListeners.forEach((l) => l());
  },
  setActiveTab: (tabId: string) => {
    activeTabId = tabId;
    tabListeners.forEach((l) => l());
  },
};
