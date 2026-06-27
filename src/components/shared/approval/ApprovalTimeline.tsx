import type { ApprovalLineStep } from './types';
import ApprovalStatusBadge from './ApprovalStatusBadge';
import { CheckIcon, XIcon, ClockIcon, PersonIcon } from '../icons';

/**
 * 결재 진행 단계 시각화 (가로 타임라인).
 * 기안자 → 결재자 N명 순으로 노드를 그리고, 각 단계의 상태를 표시한다.
 */

interface Props {
  steps: ApprovalLineStep[];
  drafterName?: string;
  drafterOrgName?: string;
}

function stepIcon(status?: ApprovalLineStep['status']) {
  switch (status) {
    case 'approved':
      return <CheckIcon size={14} />;
    case 'rejected':
      return <XIcon size={14} />;
    case 'returned':
      return <ClockIcon size={14} />;
    case 'current':
      return <ClockIcon size={14} />;
    default:
      return <PersonIcon size={14} />;
  }
}

function stepTone(status?: ApprovalLineStep['status']): string {
  switch (status) {
    case 'approved':
      return 'success';
    case 'rejected':
      return 'danger';
    case 'returned':
      return 'warning';
    case 'current':
      return 'info';
    default:
      return 'muted';
  }
}

export default function ApprovalTimeline({ steps, drafterName, drafterOrgName }: Props) {
  return (
    <div className="gw-timeline">
      {drafterName && (
        <div className="gw-timeline-node">
          <div className="gw-timeline-dot gw-timeline-dot--success">
            <PersonIcon size={14} />
          </div>
          <div className="gw-timeline-label">
            <div className="gw-timeline-name">{drafterName}</div>
            <div className="gw-timeline-sub">기안{drafterOrgName ? ` · ${drafterOrgName}` : ''}</div>
          </div>
        </div>
      )}
      {steps.map((step, idx) => (
        <div className="gw-timeline-node" key={step.id || idx}>
          <div className={`gw-timeline-dot gw-timeline-dot--${stepTone(step.status)}`}>
            {stepIcon(step.status)}
          </div>
          <div className="gw-timeline-label">
            <div className="gw-timeline-name">
              {step.employeeName || '미지정'}
              {step.rankName ? <span className="gw-timeline-rank"> {step.rankName}</span> : null}
            </div>
            <div className="gw-timeline-sub">
              {step.status ? <ApprovalStatusBadge status={step.status} size="sm" /> : `${idx + 1}차 결재`}
            </div>
          </div>
        </div>
      ))}
    </div>
  );
}
