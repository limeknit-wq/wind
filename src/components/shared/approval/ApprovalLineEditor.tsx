import { useState } from 'react';
import EmployeeSearchDialog from '../EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../EmployeeSearchDialog';
import { PlusIcon, TrashIcon, ChevronUpIcon, ChevronDownIcon, UsersIcon } from '../icons';
import type { ApprovalLineStep } from './types';

/**
 * 결재선 편집기 — 결재자 N명을 추가/삭제/순서변경.
 * - 결재자 추가는 EmployeeSearchDialog 연동.
 * - 제어 컴포넌트: value / onChange.
 * - 다른 화면(기안작성·전결규정 템플릿 등)에서 그대로 재사용.
 */

function uid(): string {
  try {
    if (typeof crypto !== 'undefined' && crypto.randomUUID) return crypto.randomUUID();
  } catch {
    /* ignore */
  }
  return `line-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`;
}

const KIND_LABEL: Record<NonNullable<ApprovalLineStep['kind']>, string> = {
  approval: '결재',
  agreement: '합의',
  reference: '참조',
};

interface Props {
  value: ApprovalLineStep[];
  onChange: (value: ApprovalLineStep[]) => void;
  /** 읽기전용 (상세보기 등) */
  readOnly?: boolean;
}

export default function ApprovalLineEditor({ value, onChange, readOnly }: Props) {
  const [dialogOpen, setDialogOpen] = useState(false);

  const steps = Array.isArray(value) ? value : [];

  const handleAdd = (emp: EmployeeSearchResult) => {
    if (steps.some((s) => s.employeeCode === emp.employeeCode)) return;
    onChange([
      ...steps,
      {
        id: uid(),
        employeeCode: emp.employeeCode,
        employeeName: emp.employeeName,
        kind: 'approval',
        status: 'pending',
      },
    ]);
  };

  const handleRemove = (id: string) => {
    onChange(steps.filter((s) => s.id !== id));
  };

  const handleMove = (index: number, dir: -1 | 1) => {
    const next = index + dir;
    if (next < 0 || next >= steps.length) return;
    const copy = [...steps];
    [copy[index], copy[next]] = [copy[next], copy[index]];
    onChange(copy);
  };

  const handleKindChange = (id: string, kind: ApprovalLineStep['kind']) => {
    onChange(steps.map((s) => (s.id === id ? { ...s, kind } : s)));
  };

  return (
    <div className="gw-line-editor">
      {!readOnly && (
        <div className="gw-line-editor-head">
          <button type="button" className="btn btn-sm btn-primary" onClick={() => setDialogOpen(true)}>
            <PlusIcon /> 결재자 추가
          </button>
          <span className="info-text">※ 위에서부터 결재 순서대로 진행됩니다.</span>
        </div>
      )}

      {steps.length === 0 ? (
        <div className="gw-line-empty">
          <UsersIcon size={18} /> 지정된 결재자가 없습니다.
        </div>
      ) : (
        <ol className="gw-line-list">
          {steps.map((step, idx) => (
            <li className="gw-line-item" key={step.id}>
              <span className="gw-line-order">{idx + 1}</span>
              <span className="gw-line-name">
                {step.employeeName}
                {step.rankName ? <span className="gw-line-rank"> {step.rankName}</span> : null}
                <span className="gw-line-code">({step.employeeCode})</span>
              </span>
              {readOnly ? (
                <span className="gw-line-kind-text">{KIND_LABEL[step.kind || 'approval']}</span>
              ) : (
                <select
                  className="filter-select w-100"
                  value={step.kind || 'approval'}
                  onChange={(e) => handleKindChange(step.id, e.target.value as ApprovalLineStep['kind'])}
                >
                  <option value="approval">결재</option>
                  <option value="agreement">합의</option>
                  <option value="reference">참조</option>
                </select>
              )}
              {!readOnly && (
                <span className="gw-line-actions">
                  <button type="button" className="btn btn-sm" disabled={idx === 0} onClick={() => handleMove(idx, -1)} aria-label="위로">
                    <ChevronUpIcon />
                  </button>
                  <button type="button" className="btn btn-sm" disabled={idx === steps.length - 1} onClick={() => handleMove(idx, 1)} aria-label="아래로">
                    <ChevronDownIcon />
                  </button>
                  <button type="button" className="btn btn-sm btn-danger" onClick={() => handleRemove(step.id)} aria-label="삭제">
                    <TrashIcon size={14} />
                  </button>
                </span>
              )}
            </li>
          ))}
        </ol>
      )}

      <EmployeeSearchDialog
        open={dialogOpen}
        onClose={() => setDialogOpen(false)}
        onSelect={handleAdd}
        title="결재자 선택"
      />
    </div>
  );
}
