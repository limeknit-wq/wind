/**
 * 전자결재 공용 모듈 배럴.
 *
 * 다른 작업자(에이전트)는 아래 한 경로에서 모두 import 한다:
 *   import {
 *     ApprovalLineEditor, ApprovalActionBar, ApprovalStatusBadge,
 *     ApprovalTimeline, useApproval,
 *   } from '../../../components/shared/approval';
 *   import type { ApprovalDocument, ApprovalLineStep, ... } from '../../../components/shared/approval';
 */

export { default as ApprovalLineEditor } from './ApprovalLineEditor';
export { default as ApprovalActionBar } from './ApprovalActionBar';
export { default as ApprovalStatusBadge } from './ApprovalStatusBadge';
export { default as ApprovalTimeline } from './ApprovalTimeline';
export { useApproval } from './useApproval';

export type {
  ApprovalStepStatus,
  ApprovalDocStatus,
  ApprovalActionType,
  ApprovalLineStep,
  ApprovalAttachment,
  ApprovalDocument,
  ApprovalDraftInput,
  ApprovalLineTemplate,
  DelegationRule,
  ApprovalBoxType,
  NotificationCategory,
  NotificationItem,
} from './types';
