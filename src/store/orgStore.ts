import { useSyncExternalStore } from 'react';
import { hrApi } from '../api/2_hr';
import type { StoreMaster } from '../types';

export interface OrgTreeNode {
  storeCode: string;
  storeName: string;
  storeClassification: string;
  directStoreCode: string;
  children: OrgTreeNode[];
  raw: StoreMaster;
}

let listeners: Array<() => void> = [];
let orgList: StoreMaster[] = [];
let orgTree: OrgTreeNode[] = [];
let loaded = false;

function notify() {
  listeners.forEach((l) => l());
}

function buildTree(list: StoreMaster[]): OrgTreeNode[] {
  const map = new Map<string, OrgTreeNode>();
  const roots: OrgTreeNode[] = [];

  for (const item of list) {
    if (!item.storeCode) continue;
    map.set(item.storeCode, {
      storeCode: item.storeCode,
      storeName: item.storeName || '',
      storeClassification: item.storeClassification || '',
      directStoreCode: item.directStoreCode || '',
      children: [],
      raw: item,
    });
  }

  for (const node of map.values()) {
    // 자기 자신을 가리키는 경우(루트) 또는 부모가 없는 경우 루트로 처리
    if (!node.directStoreCode || node.directStoreCode === node.storeCode) {
      roots.push(node);
      continue;
    }
    const parent = map.get(node.directStoreCode);
    if (parent) {
      parent.children.push(node);
    } else {
      roots.push(node);
    }
  }

  return roots;
}

export const orgStore = {
  getOrgList: () => orgList,
  getOrgTree: () => orgTree,
  isLoaded: () => loaded,

  subscribe: (listener: () => void) => {
    listeners.push(listener);
    return () => {
      listeners = listeners.filter((l) => l !== listener);
    };
  },

  fetch: async () => {
    if (loaded) return;
    try {
      const res = await hrApi.getOrganizations();
      const data: any = res.data;
      orgList = Array.isArray(data) ? data : (data?.content ?? []);
      orgTree = buildTree(orgList);
      loaded = true;
      notify();
    } catch (e) {
      console.error('Failed to fetch organizations:', e);
    }
  },
};

export function useOrgTree() {
  return useSyncExternalStore(orgStore.subscribe, orgStore.getOrgTree);
}

export function useOrgList() {
  return useSyncExternalStore(orgStore.subscribe, orgStore.getOrgList);
}
