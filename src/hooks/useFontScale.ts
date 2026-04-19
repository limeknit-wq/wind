import { useCallback, useSyncExternalStore } from 'react';

const STEP = 0.1;
const DEFAULT_MIN = 0.7;
const DEFAULT_MAX = 1.8;

/** 키별 최대값 제한 — 상단메뉴는 너무 커지면 화면을 벗어남 */
const MAX_BY_KEY: Record<string, number> = {
  'fontScale:headerNav': 1.4,
};

const clamp = (v: number, min: number, max: number) =>
  Math.min(max, Math.max(min, Math.round(v * 100) / 100));

/** 키별 구독자 목록 */
const listeners = new Map<string, Set<() => void>>();

function notify(key: string) {
  listeners.get(key)?.forEach((fn) => fn());
}

function maxFor(key: string) {
  return MAX_BY_KEY[key] ?? DEFAULT_MAX;
}

function getSnapshot(key: string, defaultScale: number): number {
  try {
    const saved = localStorage.getItem(key);
    if (saved != null) {
      const parsed = parseFloat(saved);
      if (!Number.isNaN(parsed)) return clamp(parsed, DEFAULT_MIN, maxFor(key));
    }
  } catch { /* ignore */ }
  return defaultScale;
}

function setVal(key: string, value: number) {
  const clamped = clamp(value, DEFAULT_MIN, maxFor(key));
  try { localStorage.setItem(key, String(clamped)); } catch { /* ignore */ }
  notify(key);
}

/**
 * 글자 크기 배율을 관리하고 localStorage에 저장한다.
 * 같은 storageKey를 사용하는 모든 컴포넌트가 실시간 동기화된다.
 */
export function useFontScale(storageKey: string, defaultScale = 1) {
  const subscribe = useCallback(
    (cb: () => void) => {
      let set = listeners.get(storageKey);
      if (!set) { set = new Set(); listeners.set(storageKey, set); }
      set.add(cb);
      return () => { set!.delete(cb); };
    },
    [storageKey],
  );

  const snap = useCallback(
    () => getSnapshot(storageKey, defaultScale),
    [storageKey, defaultScale],
  );

  const scale = useSyncExternalStore(subscribe, snap);

  const setScale = useCallback((v: number) => setVal(storageKey, v), [storageKey]);
  const increase = useCallback(() => setVal(storageKey, getSnapshot(storageKey, defaultScale) + STEP), [storageKey, defaultScale]);
  const decrease = useCallback(() => setVal(storageKey, getSnapshot(storageKey, defaultScale) - STEP), [storageKey, defaultScale]);
  const reset = useCallback(() => setVal(storageKey, defaultScale), [storageKey, defaultScale]);

  return { scale, setScale, increase, decrease, reset };
}
