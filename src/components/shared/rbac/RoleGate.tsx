interface Props {
  /** 이 역할들에게만 children을 노출 */
  allow: string[];
  /** 현재 역할 */
  role: string;
  children: React.ReactNode;
  /** 권한 없을 때 대체 렌더 (기본: 안내 박스) */
  fallback?: React.ReactNode;
  /** fallback 미지정 시 표시할 안내 문구 */
  deniedText?: string;
}

/** 역할 기반 조건부 렌더 (권한분리) */
export default function RoleGate({ allow, role, children, fallback, deniedText = '이 메뉴에 접근할 권한이 없습니다.' }: Props) {
  if (allow.includes(role)) return <>{children}</>;
  if (fallback !== undefined) return <>{fallback}</>;
  return <div className="rbac-denied">{deniedText}</div>;
}
