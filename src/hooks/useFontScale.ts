import { useState, useCallback, useEffect } from 'react';

const MIN_SCALE = 0.7;
const MAX_SCALE = 1.8;
const STEP = 0.1;

const clamp = (v: number) =>
  Math.min(MAX_SCALE, Math.max(MIN_SCALE, Math.round(v * 100) / 100));

/**
 * 글자 크기 배율을 관리하고 localStorage에 저장한다.
 * @param storageKey localStorage 키
 * @param defaultScale 기본 배율 (기본값 1)
 */
export function useFontScale(storageKey: string, defaultScale = 1) {
  const [scale, setScaleState] = useState<number>(() => {
    try {
      const saved = localStorage.getItem(storageKey);
      if (saved != null) {
        const parsed = parseFloat(saved);
        if (!Number.isNaN(parsed)) return clamp(parsed);
      }
    } catch {
      /* ignore */
    }
    return defaultScale;
  });

  useEffect(() => {
    try {
      localStorage.setItem(storageKey, String(scale));
    } catch {
      /* ignore */
    }
  }, [storageKey, scale]);

  const setScale = useCallback((v: number) => setScaleState(clamp(v)), []);
  const increase = useCallback(
    () => setScaleState((prev) => clamp(prev + STEP)),
    [],
  );
  const decrease = useCallback(
    () => setScaleState((prev) => clamp(prev - STEP)),
    [],
  );
  const reset = useCallback(() => setScaleState(defaultScale), [defaultScale]);

  return { scale, setScale, increase, decrease, reset };
}
