import { useSyncExternalStore } from 'react';

/**
 * 센터별 역할(RBAC) 상태 — 백엔드 연동 전 프로토타입.
 * 선택한 역할을 localStorage에 보관해 같은 센터의 여러 화면에서 일관되게 유지한다.
 * 실서비스에서는 이 값을 AuthContext/JWT 권한으로 대체하면 게이팅 로직은 그대로 동작한다.
 */
export interface RoleOption {
  value: string;
  label: string;
}

type Listener = () => void;
const listeners = new Set<Listener>();
const key = (center: string) => `centerRole:${center}`;

function emit() {
  listeners.forEach((l) => l());
}

export function setCenterRole(center: string, role: string) {
  localStorage.setItem(key(center), role);
  emit();
}

export function getCenterRole(center: string, fallback: string): string {
  return localStorage.getItem(key(center)) || fallback;
}

export function useCenterRole(center: string, roles: RoleOption[]) {
  const fallback = roles[0]?.value ?? '';
  const role = useSyncExternalStore(
    (cb) => {
      listeners.add(cb);
      return () => {
        listeners.delete(cb);
      };
    },
    () => getCenterRole(center, fallback),
    () => fallback,
  );
  return { role, setRole: (r: string) => setCenterRole(center, r), roles };
}
