import ApprovalInbox from '../_shared/ApprovalInbox';

/**
 * 지출결의 승인 (관리자/결재자용 화면).
 *
 * 상신된 '지출결의서' 문서를 조회 → 상세 → 승인/반려/보완 처리한다.
 * 현재는 전체 노출. 추후 역할(권한) 부여 시 라우트/메뉴 게이팅만 추가하면 된다.
 */
export default function ExpenseApproval() {
  return (
    <div className="page-content">
      <ApprovalInbox docType="지출결의서" title="지출결의 승인" />
    </div>
  );
}
