import { useState } from 'react';
import { FormTextarea } from '../FormField';

/**
 * 결재 액션 바 — 승인/반려/보완 버튼 + 의견 입력.
 * 결재자 본인 차례일 때만 노출(렌더 여부는 호출측에서 판단).
 */

interface Props {
  onApprove: (comment: string) => void;
  onReject: (comment: string) => void;
  onReturn: (comment: string) => void;
  disabled?: boolean;
}

export default function ApprovalActionBar({ onApprove, onReject, onReturn, disabled }: Props) {
  const [comment, setComment] = useState('');

  return (
    <div className="gw-action-bar">
      <div className="section-title">결재 처리</div>
      <FormTextarea
        value={comment}
        onChange={setComment}
        rows={3}
        placeholder="결재 의견을 입력하세요. (반려·보완 시 사유 입력 권장)"
      />
      <div className="page-actions-center mt-1">
        <button type="button" className="btn btn-outline-secondary" disabled={disabled} onClick={() => onReturn(comment)}>
          보완요청
        </button>
        <button type="button" className="btn btn-danger" disabled={disabled} onClick={() => onReject(comment)}>
          반려
        </button>
        <button type="button" className="btn btn-primary" disabled={disabled} onClick={() => onApprove(comment)}>
          승인
        </button>
      </div>
    </div>
  );
}
