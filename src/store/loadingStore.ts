import { useSyncExternalStore } from 'react';

let listeners: Array<() => void> = [];
let activeRequests = 0;
const activeControllers = new Set<AbortController>();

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
    notify();
  },
};

export function useLoading(): boolean {
  return useSyncExternalStore(
    loadingStore.subscribe,
    loadingStore.getSnapshot,
  );
}
