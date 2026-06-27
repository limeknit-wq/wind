import { useState, useCallback } from 'react';
import { groupwareApi } from '../../../api/11_groupware';
import type { ApprovalDraftInput } from './types';

/**
 * 결재 액션 호출 래퍼 훅.
 * - 각 액션은 Promise<boolean>(성공여부)을 반환하고 실패해도 throw 하지 않는다(크래시 방지).
 * - loading/error 상태를 함께 제공해 버튼 비활성화/알림에 사용.
 *
 * 사용 예:
 * ```tsx
 * const { approve, reject, returnDoc, loading } = useApproval();
 * await approve(docId, '확인했습니다');
 * ```
 */
export function useApproval() {
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const run = useCallback(async (fn: () => Promise<unknown>): Promise<boolean> => {
    setLoading(true);
    setError(null);
    try {
      await fn();
      return true;
    } catch (e) {
      setError(e instanceof Error ? e.message : '처리에 실패했습니다.');
      return false;
    } finally {
      setLoading(false);
    }
  }, []);

  const approve = useCallback(
    (id: string, comment?: string) => run(() => groupwareApi.approveDocument(id, comment)),
    [run],
  );
  const reject = useCallback(
    (id: string, comment?: string) => run(() => groupwareApi.rejectDocument(id, comment)),
    [run],
  );
  const returnDoc = useCallback(
    (id: string, comment?: string) => run(() => groupwareApi.returnDocument(id, comment)),
    [run],
  );
  const submit = useCallback(
    (data: ApprovalDraftInput) => run(() => groupwareApi.createDocument({ ...data, action: 'submit' })),
    [run],
  );
  const saveDraft = useCallback(
    (data: ApprovalDraftInput) => run(() => groupwareApi.createDocument({ ...data, action: 'draft' })),
    [run],
  );

  return { approve, reject, returnDoc, submit, saveDraft, loading, error };
}
