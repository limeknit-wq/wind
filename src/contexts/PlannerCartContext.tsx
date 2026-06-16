import { createContext, useCallback, useContext, useEffect, useRef, useState } from 'react';
import type { ReactNode } from 'react';
import { plannerApi } from '../api/100_planner';

/**
 * Planner 전 영역 공용 카트 카운트.
 *
 * <p>{@link PlannerLayout} 이 Provider 로 감싸서 모든 planner 페이지의 {@link PlannerTopBar} 가
 * 동일 카운트를 표시. mutation 후엔 `refresh()` 호출해 즉시 갱신. 실패/미인증은 0 으로 폴백.
 *
 * <p>prop 으로 직접 cartCount 를 넘기면 그게 우선 — 카트 페이지처럼 로컬 상태가 더 정확한 경우 대비.
 */
interface PlannerCartContextValue {
  count: number;
  refresh: () => Promise<void>;
}

const PlannerCartContext = createContext<PlannerCartContextValue | null>(null);

export function PlannerCartProvider({ children }: { children: ReactNode }) {
  const [count, setCount] = useState(0);
  const inflight = useRef<Promise<void> | null>(null);

  const refresh = useCallback(async () => {
    // 동시 다중 호출 dedupe — 한 번에 하나만 in-flight
    if (inflight.current) return inflight.current;
    const p = (async () => {
      try {
        const res = await plannerApi.cart.list();
        setCount(Array.isArray(res.data) ? res.data.length : 0);
      } catch {
        setCount(0);
      } finally {
        inflight.current = null;
      }
    })();
    inflight.current = p;
    return p;
  }, []);

  useEffect(() => {
    void refresh();
  }, [refresh]);

  return (
    <PlannerCartContext.Provider value={{ count, refresh }}>
      {children}
    </PlannerCartContext.Provider>
  );
}

/** Provider 안에서만 사용. 외부에서는 null 반환 → PlannerTopBar 의 fallback 로직이 처리. */
export function usePlannerCart(): PlannerCartContextValue | null {
  return useContext(PlannerCartContext);
}
