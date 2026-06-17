import { useSyncExternalStore, useEffect } from 'react';
import { hrApi } from '../api/2_hr';
import { MEGALIFE_ONLY, MEGALIFE_ORG_CODE } from './orgStore';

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
          if (MEGALIFE_ONLY) {
            // 메가라이프 전용 모드: 사업단 옵션을 메가라이프 하나로 고정 (전체 옵션 미노출)
            const mega = list.find((s: any) => s.storeCode === MEGALIFE_ORG_CODE || s.storeName?.includes('메가라이프'));
            buOptions = mega
              ? [{ label: (mega.storeName?.trim() || '메가라이프'), value: mega.storeCode }]
              : [{ label: '메가라이프', value: MEGALIFE_ORG_CODE }];
          } else {
            buOptions = [
              { label: '-전체-', value: '' },
              ...list.map((s: any) => ({ label: s.storeName?.trim(), value: s.storeCode })),
            ];
          }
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
  const opts = useSyncExternalStore(storeStore.subscribe, storeStore.getBuOptions);
  // 소비 시점에 로드 보장 (MainLayout 1회 호출에만 의존하지 않도록)
  useEffect(() => { storeStore.fetch(); }, []);
  return opts;
}
