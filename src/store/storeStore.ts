import { useSyncExternalStore } from 'react';
import { hrApi } from '../api/2_hr';

export interface StoreOption {
  label: string;
  value: string;
}

let listeners: Array<() => void> = [];
let buOptions: StoreOption[] = [];
let loaded = false;

function notify() {
  listeners.forEach((l) => l());
}

export const storeStore = {
  getBuOptions: () => buOptions,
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
          const res = await hrApi.getStores({ storeClassification: '01', size: 100 });
          const data: any = res.data;
          const list = data?.content ?? data ?? [];
          buOptions = [
            { label: '-전체-', value: '' },
            ...list.map((s: any) => ({ label: s.storeName?.trim(), value: s.storeCode })),
          ];
          loaded = true;
          notify();
        } catch (e) {
          console.error('Failed to fetch stores:', e);
        } finally {
          fetching = null;
        }
      })();
      return fetching;
    };
  })(),
};

export function useBuOptions() {
  return useSyncExternalStore(storeStore.subscribe, storeStore.getBuOptions);
}
