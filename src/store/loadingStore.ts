import { useSyncExternalStore } from 'react';

let listeners: Array<() => void> = [];
let activeRequests = 0;
const activeControllers = new Set<AbortController>();
let progressInfo: { current: number; total: number; label?: string } | null = null;

function notify() {
  listeners.forEach((l) => l());
}

export const loadingStore = {
  increment() {
    activeRequests++;
    notify();
  },
  decrement() {
    activeRequests = Math.max(0, activeRequests - 1);
    notify();
  },
  getSnapshot() {
    return activeRequests > 0;
  },
  subscribe(listener: () => void) {
    listeners = [...listeners, listener];
    return () => {
      listeners = listeners.filter((l) => l !== listener);
    };
  },
  registerController(controller: AbortController) {
    activeControllers.add(controller);
  },
  unregisterController(controller: AbortController) {
    activeControllers.delete(controller);
  },
  cancelAll() {
    activeControllers.forEach((c) => c.abort());
    activeControllers.clear();
    activeRequests = 0;
    progressInfo = null;
    notify();
  },
  /** 진행률 설정 (로딩바 위에 "current / total" 표시) */
  setProgress(info: { current: number; total: number; label?: string } | null) {
    progressInfo = info;
    notify();
  },
  /** 진행률 초기화 */
  clearProgress() {
    progressInfo = null;
    notify();
  },
  getProgressSnapshot() {
    return progressInfo;
  },
};

export function useLoading(): boolean {
  return useSyncExternalStore(
    loadingStore.subscribe,
    loadingStore.getSnapshot,
  );
}

/** 진행률 정보 훅 (GlobalLoadingBar에서 사용) */
export function useProgress() {
  return useSyncExternalStore(
    loadingStore.subscribe,
    loadingStore.getProgressSnapshot,
  );
}
