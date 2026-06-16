import { useSyncExternalStore } from 'react';
import apiClient from '../api/client';
import { naturalCompare } from '../utils/naturalCompare';

export interface OrgStoreItem {
  storeCode: string;
  storeName: string;
  directStoreCode: string;
  useYn?: string;
  storeLevel?: string;
  businessUnitCode?: string;
  headquartersCode?: string;
  subBranchCode?: string;
  teamCode?: string;
}

export interface OrgTreeNode {
  storeCode: string;
  storeName: string;
  storeClassification: string;
  directStoreCode: string;
  children: OrgTreeNode[];
  raw: OrgStoreItem;
}

let listeners: Array<() => void> = [];
let orgList: OrgStoreItem[] = [];
let orgTree: OrgTreeNode[] = [];
let orgTreeWithRoot: OrgTreeNode[] = [];
let loaded = false;

function notify() {
  listeners.forEach((l) => l());
}

function buildTree(list: OrgStoreItem[]): { roots: OrgTreeNode[]; withRoot: OrgTreeNode[] } {
  const map = new Map<string, OrgTreeNode>();

  for (const item of list) {
    if (!item.storeCode) continue;
    // 폐쇄 점포(useYn=F) 제외 — MegaNet과 동일
    if (item.useYn === 'F') continue;
    // 존재하지 않는 본부 제외
    if (item.storeName?.trim() === '씨제이13본부') continue;
    map.set(item.storeCode, {
      storeCode: item.storeCode,
      storeName: (item.storeName || '').trim(),
      storeClassification: item.storeLevel || '',
      directStoreCode: item.directStoreCode || '',
      children: [],
      raw: item,
    });
  }

  // 진짜 루트 찾기: directStoreCode가 자기 자신이거나 빈값인 노드
  let trueRoot: OrgTreeNode | undefined;
  for (const node of map.values()) {
    if (node.directStoreCode === node.storeCode || !node.directStoreCode) {
      trueRoot = node;
      break;
    }
  }

  // 루트가 없으면 가상 루트 생성 (SY_마감_점포마스터에는 메가(주) 미포함)
  if (!trueRoot) {
    const missingParents = new Map<string, OrgTreeNode[]>();
    for (const node of map.values()) {
      if (node.directStoreCode && !map.has(node.directStoreCode)) {
        let arr = missingParents.get(node.directStoreCode);
        if (!arr) { arr = []; missingParents.set(node.directStoreCode, arr); }
        arr.push(node);
      }
    }
    // 다수의 노드가 같은 미존재 부모를 가리키면 가상 루트로 생성
    if (missingParents.size === 1) {
      const [parentCode] = missingParents.keys();
      const virtualRoot: OrgTreeNode = {
        storeCode: parentCode,
        storeName: '메가(주)',
        storeClassification: '00',
        directStoreCode: '',
        children: [],
        raw: { storeCode: parentCode, storeName: '메가(주)', directStoreCode: '' },
      };
      map.set(parentCode, virtualRoot);
      trueRoot = virtualRoot;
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
          const res = await apiClient.get('/v1/system/generic/closing-stores/latest');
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

  /** 특정 월도 기준 조직 트리 로드 (시점별 조직 반영) */
  fetchByMonth: async (performanceMonth: string) => {
    try {
      const res = await apiClient.get(`/v1/system/generic/closing-stores?performanceMonth=${performanceMonth}`);
      const data: any = res.data;
      orgList = Array.isArray(data) ? data : (data?.content ?? []);
      const built = buildTree(orgList);
      orgTree = built.roots;
      orgTreeWithRoot = built.withRoot;
      loaded = true;
      notify();
    } catch (e) {
      console.error('Failed to fetch organizations by month:', e);
    }
  },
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

/** 최상위 회사 고정 코드 — 메가라이프 */
export const MEGALIFE_ORG_CODE = '0000000010';

/**
 * 메가라이프 전용 모드 — 앱 전체에서 메가라이프 조직 데이터만 노출하는 단일 스위치.
 * - getStoreCode(): 조직 미선택 시 메가라이프 코드를 기본 storeCode 로 강제
 * - OrgTree: 사이드바 조직트리를 메가라이프 서브트리로 한정
 * - OrgFilter 드롭다운은 이미 메가라이프만 노출/고정됨(FilterField.tsx)
 *
 * 원복: 이 값을 false 로 바꾸면 전 회사 노출로 즉시 되돌아간다.
 */
export const MEGALIFE_ONLY = true;

/**
 * 트리에서 메가라이프(서브트리)만 추출해 반환한다.
 * 인사조직 탭 조직트리에서 메가라이프만 노출할 때 사용.
 * roots 형태(회사 최상위)·withRoot 형태(메가(주) 최상위) 모두 대응(재귀 탐색).
 */
export function pickMegalifeSubtree(nodes: OrgTreeNode[]): OrgTreeNode[] {
  for (const n of nodes) {
    if (n.storeCode === MEGALIFE_ORG_CODE) return [n];
    const found = pickMegalifeSubtree(n.children);
    if (found.length) return found;
  }
  return [];
}

/**
 * 메가라이프 서브트리에 속한 모든 점포코드 Set 반환 (자기 자신 + 모든 하위 점포).
 * 사원검색 등에서 "메가라이프 소속 직원"만 프론트에서 걸러낼 때 사용.
 * 트리 미로딩 시 빈 Set.
 */
export function getMegalifeStoreCodes(): Set<string> {
  const set = new Set<string>();
  const walk = (nodes: OrgTreeNode[]) => {
    for (const n of nodes) {
      if (n.storeCode) set.add(n.storeCode);
      walk(n.children);
    }
  };
  walk(pickMegalifeSubtree(orgStore.getOrgTreeWithRoot()));
  return set;
}
