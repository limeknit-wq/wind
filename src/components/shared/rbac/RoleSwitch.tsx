import './rbac.css';
import type { RoleOption } from './useCenterRole';

interface Props {
  roles: RoleOption[];
  role: string;
  onChange: (r: string) => void;
  label?: string;
}

/** 센터 역할 전환 세그먼트 (프로토타입 — 실서비스에서는 권한으로 자동 결정) */
export default function RoleSwitch({ roles, role, onChange, label = '역할' }: Props) {
  return (
    <div className="rbac-switch">
      <span className="rbac-switch-label">{label}</span>
      <div className="rbac-switch-seg" role="tablist">
        {roles.map((r) => (
          <button
            key={r.value}
            type="button"
            role="tab"
            aria-selected={role === r.value}
            className={`rbac-switch-btn${role === r.value ? ' active' : ''}`}
            onClick={() => onChange(r.value)}
          >
            {r.label}
          </button>
        ))}
      </div>
    </div>
  );
}
