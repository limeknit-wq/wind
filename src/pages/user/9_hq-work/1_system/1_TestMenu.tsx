import { useState } from 'react';
import FormTable from '../../../../components/shared/FormTable';
import FontSizeControl from '../../../../components/shared/FontSizeControl';
import { useFontScale } from '../../../../hooks/useFontScale';
import { commissionApi } from '../../../../api/5_commission';

const TEST_TABLES = [
  'TEST_수수료계약업로드_수입',
  'TEST_Pay_수수료_예외처리2',
  'TEST_수수료상세_사원',
  'TEST_수수료집계_사원',
  'TEST_Pay_증권번호별수수료',
  'TEST_미환수마스터',
  'TEST_수수료기유지지급액업로드',
  'TEST_수수료적립',
];

export default function TestMenu() {
  const headerFont = useFontScale('fontScale:headerNav', 1);
  const sidebarFont = useFontScale('fontScale:sidebar', 1);
  const globalFont = useFontScale('fontScale:global', 1);

  const [clearing, setClearing] = useState(false);
  const [clearResult, setClearResult] = useState<any>(null);

  const handleClearTestTables = async () => {
    if (!window.confirm(
      'TEST 테이블 8개의 데이터를 모두 삭제합니다.\n\n' +
      TEST_TABLES.map(t => '  ' + t).join('\n') +
      '\n\n계속하시겠습니까?'
    )) return;

    setClearing(true);
    setClearResult(null);
    try {
      const res = await commissionApi.clearTestTables();
      setClearResult(res.data);
    } catch (err: any) {
      setClearResult({ result: false, message: '초기화 실패: ' + (err?.message || '알 수 없는 오류') });
    } finally {
      setClearing(false);
    }
  };

  return (
    <div className="page-content">
      <FormTable
        title="화면설정"
        fields={[
          [
            {
              label: '상단메뉴 글자크기',
              value: (
                <FontSizeControl
                  scale={headerFont.scale}
                  onIncrease={headerFont.increase}
                  onDecrease={headerFont.decrease}
                  onReset={headerFont.reset}
                  title="상단 메뉴 글자 크기"
                />
              ),
            },
          ],
          [
            {
              label: '왼쪽메뉴 글자크기',
              value: (
                <FontSizeControl
                  scale={sidebarFont.scale}
                  onIncrease={sidebarFont.increase}
                  onDecrease={sidebarFont.decrease}
                  onReset={sidebarFont.reset}
                  title="왼쪽 메뉴 글자 크기"
                />
              ),
            },
          ],
          [
            {
              label: '본문 글자크기',
              value: (
                <FontSizeControl
                  scale={globalFont.scale}
                  onIncrease={globalFont.increase}
                  onDecrease={globalFont.decrease}
                  onReset={globalFont.reset}
                  title="본문 글자 크기"
                />
              ),
            },
          ],
        ]}
      />

      {/* ── 수수료 파이프라인 TEST 테이블 초기화 ── */}
      <div style={{ marginTop: 24, border: '1px solid #e5e7eb', borderRadius: 6, overflow: 'hidden' }}>
        <div style={{ padding: '10px 16px', backgroundColor: 'var(--bg-secondary, #f9fafb)', borderBottom: '1px solid #e5e7eb', fontWeight: 600, fontSize: 14 }}>
          수수료 파이프라인 TEST 테이블 관리
        </div>
        <div style={{ padding: 16 }}>
          <div style={{ fontSize: 13, color: '#555', marginBottom: 12, lineHeight: 1.7 }}>
            수수료 파이프라인 테스트에 사용된 TEST 테이블의 데이터를 일괄 삭제합니다.
            <ul style={{ margin: '6px 0 0 16px', padding: 0 }}>
              {TEST_TABLES.map(t => <li key={t} style={{ fontSize: 12, color: '#666' }}>{t}</li>)}
            </ul>
          </div>
          <button
            type="button"
            className="btn"
            onClick={handleClearTestTables}
            disabled={clearing}
            style={{
              backgroundColor: '#dc2626', color: '#fff', border: 'none',
              padding: '8px 20px', borderRadius: 4, fontSize: 13, cursor: 'pointer',
            }}
          >
            {clearing ? '초기화 중...' : 'TEST 테이블 전체 초기화'}
          </button>

          {clearResult && (
            <div style={{
              marginTop: 12, padding: '10px 14px', borderRadius: 4,
              background: clearResult.result ? '#f0fdf4' : '#fef2f2',
              color: clearResult.result ? '#166534' : '#991b1b',
              fontSize: 13, lineHeight: 1.6,
            }}>
              <div>{clearResult.message}</div>
              {clearResult.deletedCounts && (
                <ul style={{ margin: '6px 0 0 16px', padding: 0 }}>
                  {Object.entries(clearResult.deletedCounts).map(([table, count]) => (
                    <li key={table}>{table}: {(count as number).toLocaleString()}건 삭제</li>
                  ))}
                </ul>
              )}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
