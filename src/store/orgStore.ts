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

  // 진짜 루트 찾기: directStoreCode가 자기 자신이거나 map에 없는 값을 가리키는 노드
  let trueRoot: OrgTreeNode | undefined;
  for (const node of map.values()) {
    if (
      node.directStoreCode === node.storeCode ||
      (node.directStoreCode && !map.has(node.directStoreCode))
    ) {
      trueRoot = node;
      break;
    }
  }

  // 부모-자식 관계 구축
  for (const node of map.values()) {
    if (node === trueRoot) continue;
    if (!node.directStoreCode) continue;
    const parent = map.get(node.directStoreCode);
    if (parent) {
      parent.children.push(node);
    }
  }

  // 루트(메가(주))의 직계 자식을 1단계로 반환
  if (trueRoot && trueRoot.children.length > 0) {
    return trueRoot.children;
  }

  // fallback: directStoreCode가 자기 자신인 루트가 없는 경우
  const roots: OrgTreeNode[] = [];
  for (const node of map.values()) {
    if (!node.directStoreCode || !map.has(node.directStoreCode)) {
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
