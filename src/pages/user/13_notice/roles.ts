import type { RoleOption } from '../../../components/shared/rbac';

/**
 * 채권·통지 자동화센터 RBAC 역할 정의 (센터 공용 상수).
 *
 * - 작성자(writer): 내용증명 작성·임시저장·승인요청.
 * - 결재자(approver): 결재함에서 상신 문서 승인/보완/반려.
 * - 관리자(manager): 발송·템플릿·디자인 관리 및 감사로그 조회 등 전 권한.
 *
 * useCenterRole(NOTICE_CENTER, NOTICE_ROLES) 형태로 6개 화면에서 동일하게 사용한다.
 * 실서비스에서는 이 선택값을 AuthContext/JWT 권한으로 대체하면 게이팅 로직은 그대로 동작한다.
 */
export const NOTICE_CENTER = 'notice';

export const NOTICE_ROLES: RoleOption[] = [
  { value: 'writer', label: '작성자' },
  { value: 'approver', label: '결재자' },
  { value: 'manager', label: '관리자' },
];
