import { createContext, useCallback, useContext, useEffect, useState } from 'react';
import { plannerApi } from '../api/100_planner';
import { useAuth } from './AuthContext';

/**
 * FC 구독 상태 컨텍스트.
 *
 * "Basic 이상" 활성 구독이 있어야 설계요청/보험청구/실적리포트 사용 가능.
 * 사이드바 자물쇠 + 라우트 가드가 이 값을 소비한다. 백엔드(`/subscription/me`)가 단일 진실 소스.
 */
interface SubscriptionState {
  subscribed: boolean;
  plan: string | null;
  billingCycle: string | null;
  startedAt: string | null;
  expiresAt: string | null;
  loading: boolean;
  refetch: () => void;
}

const DEFAULT: SubscriptionState = {
  subscribed: false,
  plan: null,
  billingCycle: null,
  startedAt: null,
  expiresAt: null,
  loading: true,
  refetch: () => {},
};

const SubscriptionContext = createContext<SubscriptionState>(DEFAULT);

/** 구독이 있어야 접근 가능한 경로 prefix (설계요청·보험청구는 /claim, 실적리포트는 /report). */
export const SUBSCRIPTION_GATED_PREFIXES = ['/planner/claim', '/planner/report'];

/** 해당 경로가 구독 게이트 대상인지. */
export function isSubscriptionGatedPath(pathname: string): boolean {
  return SUBSCRIPTION_GATED_PREFIXES.some(
    (p) => pathname === p || pathname.startsWith(p + '/')
  );
}

export function SubscriptionProvider({ children }: { children: React.ReactNode }) {
  const { isLoggedIn } = useAuth();
  const [state, setState] = useState<Omit<SubscriptionState, 'refetch'>>({
    subscribed: false,
    plan: null,
    billingCycle: null,
    startedAt: null,
    expiresAt: null,
    loading: true,
  });

  const fetchStatus = useCallback(async () => {
    if (!isLoggedIn) {
      setState({ subscribed: false, plan: null, billingCycle: null, startedAt: null, expiresAt: null, loading: false });
      return;
    }
    try {
      const res = await plannerApi.subscription.me();
      const d = res.data as unknown as {
        subscribed?: boolean;
        plan?: string | null;
        billingCycle?: string | null;
        startedAt?: string | null;
        expiresAt?: string | null;
      } | null;
      setState({
        subscribed: !!d?.subscribed,
        plan: d?.plan ?? null,
        billingCycle: d?.billingCycle ?? null,
        startedAt: d?.startedAt ?? null,
        expiresAt: d?.expiresAt ?? null,
        loading: false,
      });
    } catch {
      // 조회 실패 시 보수적으로 미구독 처리 (게이트 우회 방지)
      setState({ subscribed: false, plan: null, billingCycle: null, startedAt: null, expiresAt: null, loading: false });
    }
  }, [isLoggedIn]);

  useEffect(() => {
    void fetchStatus();
  }, [fetchStatus]);

  return (
    <SubscriptionContext.Provider value={{ ...state, refetch: fetchStatus }}>
      {children}
    </SubscriptionContext.Provider>
  );
}

export function useSubscription(): SubscriptionState {
  return useContext(SubscriptionContext);
}
