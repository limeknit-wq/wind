import { Navigate } from 'react-router-dom';
import { useSubscription } from '../../contexts/SubscriptionContext';

/**
 * 구독 게이트 라우트 래퍼. 미구독 시 업그레이드 페이지로 리다이렉트.
 *
 * 직접 URL 접근/북마크로 게이트 페이지에 들어오는 경우를 막는다.
 * (사이드바 자물쇠는 클릭을 막지만, URL 직접 진입은 이 가드가 처리)
 */
export default function SubscriptionGate({ children }: { children: React.ReactNode }) {
  const { subscribed, loading } = useSubscription();
  if (loading) return null; // 상태 로딩 중에는 깜빡임 방지로 아무것도 안 그림
  if (!subscribed) {
    return <Navigate to="/planner/subscription/upgrade" replace state={{ requireSubscription: true }} />;
  }
  return <>{children}</>;
}
