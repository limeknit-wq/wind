// 인슈에이지 보고서 디자인 토큰. PDF는 다크모드가 없어서 고정 색상 사용.

export const COLORS = {
  primary: '#003284',         // 메인 딥 네이비
  primaryDark: '#001F5C',
  primaryLight: '#E0E7F2',
  primarySubtle: '#F2F5FA',
  primaryAccent: '#3367C8',

  text: '#1F2937',
  textSecondary: '#4B5563',
  textMuted: '#9CA3AF',
  textOnPrimary: '#FFFFFF',

  border: '#E5E7EB',
  borderDark: '#D1D5DB',

  bgPrimary: '#FFFFFF',
  bgSecondary: '#F9FAFB',
  bgTertiary: '#F3F4F6',

  // 위험도 8단계 (양호 → 고위험)
  risk: {
    safe: '#0B9B8E',      // 1. 양호
    normal: '#7DC242',    // 2. 보통
    interest: '#A6CE39',  // 3. 관심
    caution: '#F9C414',   // 4. 주의
    watch: '#F89610',     // 5. 경계
    warning: '#F26521',   // 6. 경고
    danger: '#E5302C',    // 7. 위험
    critical: '#B71C1C',  // 8. 고위험
  },

  // 암 위험도 5단계
  cancer: {
    safe: '#0B9B8E',      // 양호
    caution: '#F9C414',   // 주의
    warning: '#F89610',   // 경고
    danger: '#F26521',    // 위험
    critical: '#E5302C',  // 고위험
  },

  status: {
    success: '#0B9B8E',
    info: '#3498DB',
    warning: '#F89610',
    danger: '#E5302C',
  },
} as const;

export const FONT = {
  family: 'NanumGothic',
  size: {
    caption: 9,
    small: 10,
    body: 11,
    bodyLg: 12,
    subtitle: 14,
    sectionLabel: 16,
    sectionTitle: 22,
    pageTitle: 32,
    hero: 64,
  },
  weight: {
    regular: 400,
    medium: 500,
    semibold: 600,
    bold: 700,
    extrabold: 800,
  },
} as const;

export const SPACE = {
  xs: 4,
  sm: 8,
  md: 12,
  lg: 16,
  xl: 24,
  xxl: 32,
  xxxl: 48,
  xxxxl: 64,
} as const;

// A4 페이지 기본 마진
export const PAGE_MARGIN = { top: 50, right: 50, bottom: 50, left: 50 };
