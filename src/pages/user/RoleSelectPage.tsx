import { useState, useEffect } from 'react';
import { useThemeContext } from '../../contexts/ThemeContext';

type Role = 'user' | 'planner' | 'admin';

interface RoleOption {
  key: Role;
  icon: string;
  label: string;
  desc1: string;
  desc2: string;
}

const roles: RoleOption[] = [
  {
    key: 'admin',
    icon: '/login_admin.svg',
    label: '관리자',
    desc1: '조직 및 시스템 설정,',
    desc2: '전체 데이터 통계를 관리합니다.',
  },
  {
    key: 'planner',
    icon: '/login_fc.svg',
    label: 'FC',
    desc1: '고객 상담, 계약 현황 및',
    desc2: '영업 활동을 관리합니다.',
  },
  {
    key: 'user',
    icon: '/login_normal.svg',
    label: '일반',
    desc1: '개인 정보 확인 및',
    desc2: '기본 서비스를 이용합니다.',
  },
];

interface Props {
  onSelect: (role: Role) => void;
}

export default function RoleSelectPage({ onSelect }: Props) {
  const [show, setShow] = useState(false);
  const [hoveredRole, setHoveredRole] = useState<Role | null>(null);
  const { theme } = useThemeContext();

  useEffect(() => {
    const t = setTimeout(() => setShow(true), 100);
    return () => clearTimeout(t);
  }, []);

  return (
    <div className="role-select-page">
      {/* Background circle pattern */}
      <div className="rs-bg" />

      <div className={`role-select-header${show ? ' show' : ''}`}>
        <img
          src={theme === 'light' ? '/logo-light.svg' : '/logo.svg'}
          alt="ROOT"
          className="rs-logo-img"
        />
        <h1 className="rs-title">어떤 목적으로 로그인하시나요?</h1>
        <p className="rs-subtitle">업무 목적에 맞는 유형을 선택하면 전용 대시보드로 이동합니다.</p>
      </div>

      <div className={`role-select-cards${show ? ' show' : ''}`}>
        {roles.map((role, i) => (
          <button
            key={role.key}
            className={`role-card${hoveredRole === role.key ? ' hovered' : ''}`}
            style={{ transitionDelay: `${i * 0.08}s` }}
            onClick={() => {
              if (role.key === 'user') {
                alert('준비중입니다');
                return;
              }
              onSelect(role.key);
            }}
            onMouseEnter={() => setHoveredRole(role.key)}
            onMouseLeave={() => setHoveredRole(null)}
          >
            <img src={role.icon} alt={role.label} className="role-card-icon" />
            <span className="role-card-label">{role.label}</span>
            <span className="role-card-desc">
              {role.desc1}<br />{role.desc2}
            </span>
          </button>
        ))}
      </div>
    </div>
  );
}
