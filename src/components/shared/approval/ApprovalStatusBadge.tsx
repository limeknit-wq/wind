import type { ApprovalDocStatus, ApprovalStepStatus } from './types';

/**
 * 결재 상태 뱃지.
 * 문서 상태(ApprovalDocStatus)와 단계 상태(ApprovalStepStatus)를 모두 받는다.
 * 색상은 index.css의 .gw-badge--* 클래스(var(--color-*)) 로만 처리.
 */

type AnyStatus = ApprovalDocStatus | ApprovalStepStatus;

const STATUS_META: Record<AnyStatus, { label: string; tone: string }> = {
  draft: { label: '임시저장', tone: 'muted' },
  pending: { label: '대기', tone: 'muted' },
  current: { label: '결재중', tone: 'info' },
  progress: { label: '진행', tone: 'info' },
  approved: { label: '승인', tone: 'success' },
  rejected: { label: '반려', tone: 'danger' },
  returned: { label: '보완', tone: 'warning' },
};

interface Props {
  status: AnyStatus;
  size?: 'sm' | 'md';
}

export default function ApprovalStatusBadge({ status, size = 'md' }: Props) {
  const meta = STATUS_META[status] ?? { label: status, tone: 'muted' };
  return (
    <span className={`gw-badge gw-badge--${meta.tone}${size === 'sm' ? ' gw-badge--sm' : ''}`}>
      {meta.label}
    </span>
  );
}
