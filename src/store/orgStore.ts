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
let orgTreeWithRoot: OrgTreeNode[] = [];
let loaded = false;

function notify() {
  listeners.forEach((l) => l());
}

/** 숫자가 포함된 문자열을 자연 정렬 (씨제이1본부 < 씨제이2본부 < 씨제이11본부) */
function naturalCompare(a: string, b: string): number {
  let i = 0, j = 0;
  while (i < a.length && j < b.length) {
    const ca = a.charCodeAt(i), cb = b.charCodeAt(j);
    const aDigit = ca >= 48 && ca <= 57, bDigit = cb >= 48 && cb <= 57;
    if (aDigit && bDigit) {
      let numA = 0, numB = 0;
      while (i < a.length && a.charCodeAt(i) >= 48 && a.charCodeAt(i) <= 57) {
        numA = numA * 10 + (a.charCodeAt(i) - 48); i++;
      }
      while (j < b.length && b.charCodeAt(j) >= 48 && b.charCodeAt(j) <= 57) {
        numB = numB * 10 + (b.charCodeAt(j) - 48); j++;
      }
      if (numA !== numB) return numA - numB;
    } else {
      if (ca !== cb) return ca - cb;
      i++; j++;
    }
  }
  return a.length - b.length;
}

function buildTree(list: StoreMaster[]): { roots: OrgTreeNode[]; withRoot: OrgTreeNode[] } {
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

  // 모든 레벨의 children을 자연 정렬
  for (const node of map.values()) {
    if (node.children.length > 1) {
      node.children.sort((a, b) => naturalCompare(a.storeName, b.storeName));
    }
  }

  // 루트(메가(주))의 직계 자식을 1단계로 반환 (OrgFilter 드롭다운용)
  if (trueRoot && trueRoot.children.length > 0) {
    return { roots: trueRoot.children, withRoot: [trueRoot] };
  }

  // fallback: directStoreCode가 자기 자신인 루트가 없는 경우
  const roots: OrgTreeNode[] = [];
  for (const node of map.values()) {
    if (!node.directStoreCode || !map.has(node.directStoreCode)) {
      roots.push(node);
    }
  }
  roots.sort((a, b) => naturalCompare(a.storeName, b.storeName));
  return { roots, withRoot: roots };
}

export const orgStore = {
  getOrgList: () => orgList,
  getOrgTree: () => orgTree,
  getOrgTreeWithRoot: () => orgTreeWithRoot,
  isLoaded: () => loaded,

  subscribe: (listener: () => void) => {
    listeners.push(listener);
    return () => {
      listeners = listeners.filter((l) => l !== listener);
    };
  },

  fetch: (() => {
    let fetching: Promise<void> | null = null;
    return () => {
      if (loaded) return Promise.resolve();
      if (fetching) return fetching;
      fetching = (async () => {
        try {
          const res = await hrApi.getOrganizations();
          const data: any = res.data;
          orgList = Array.isArray(data) ? data : (data?.content ?? []);
          const built = buildTree(orgList);
          orgTree = built.roots;
          orgTreeWithRoot = built.withRoot;
          loaded = true;
          notify();
        } catch (e) {
          console.error('Failed to fetch organizations:', e);
        } finally {
          fetching = null;
        }
      })();
      return fetching;
    };
  })(),
};

export function useOrgTree() {
  return useSyncExternalStore(orgStore.subscribe, orgStore.getOrgTree);
}

export function useOrgList() {
  return useSyncExternalStore(orgStore.subscribe, orgStore.getOrgList);
}

/** 루트 노드(메가(주)) 포함 전체 트리 — OrgTree 컴포넌트용 */
export function useOrgTreeWithRoot() {
  return useSyncExternalStore(orgStore.subscribe, orgStore.getOrgTreeWithRoot);
}
