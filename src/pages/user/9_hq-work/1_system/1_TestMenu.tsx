import { useState } from 'react';
import FormTable from '../../../../components/shared/FormTable';
import FontSizeControl from '../../../../components/shared/FontSizeControl';
import { useFontScale } from '../../../../hooks/useFontScale';
import { commissionApi } from '../../../../api/5_commission';

const TEST_TABLES = [
  'TEST_수수료계약업로드_수입',
  'TEST_Pay_수수료_예외처리2',
  'TEST_수수료상세_사원',
  'TEST_수수료상세_사원_기존',
  'TEST_수수료집계_사원',
  'TEST_수수료집계_사원_기존',
  'TEST_Pay_증권번호별수수료',
  'TEST_미환수마스터',
  'TEST_수수료기유지지급액업로드',
  'TEST_수수료적립',
  'TEST_수수료기유지지급액업로드_시책',
];

export default function TestMenu() {
  const headerFont = useFontScale('fontScale:headerNav', 1);
  const sidebarFont = useFontScale('fontScale:sidebar', 1);
  const globalFont = useFontScale('fontScale:global', 1);

  const [clearing, setClearing] = useState(false);
  const [clearResult, setClearResult] = useState<any>(null);
  const [singleClearing, setSingleClearing] = useState<string | null>(null);
  const [singleResult, setSingleResult] = useState<any>(null);

  const handleClearSingle = async (tableName: string) => {
    if (!window.confirm(`${tableName} 테이블의 데이터를 삭제합니다.\n\n계속하시겠습니까?`)) return;
    setSingleClearing(tableName);
    setSingleResult(null);
    try {
      const res = await commissionApi.clearSingleTestTable(tableName);
      setSingleResult(res.data);
    } catch (err: any) {
      setSingleResult({ result: false, message: '삭제 실패: ' + (err?.message || '알 수 없는 오류') });
    } finally {
      setSingleClearing(null);
    }
  };

  const handleClearTestTables = async () => {
    if (!window.confirm(
      'TEST 테이블 ' + TEST_TABLES.length + '개의 데이터를 모두 삭제합니다.\n\n' +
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
            수수료 파이프라인 테스트에 사용된 TEST 테이블의 데이터를 일괄/개별 삭제합니다.
            <table style={{ margin: '8px 0', borderCollapse: 'collapse', width: '100%', maxWidth: 600 }}>
              <tbody>
                {TEST_TABLES.map(t => (
                  <tr key={t} style={{ borderBottom: '1px solid #eee' }}>
                    <td style={{ padding: '4px 8px', fontSize: 12, color: '#666' }}>{t}</td>
                    <td style={{ padding: '4px 8px', textAlign: 'right' }}>
                      <button
                        type="button"
                        onClick={() => handleClearSingle(t)}
                        disabled={singleClearing === t || clearing}
                        style={{
                          backgroundColor: '#f97316', color: '#fff', border: 'none',
                          padding: '3px 10px', borderRadius: 3, fontSize: 11, cursor: 'pointer',
                        }}
                      >
                        {singleClearing === t ? '삭제중...' : '삭제'}
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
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

          {singleResult && (
            <div style={{
              marginTop: 8, padding: '8px 12px', borderRadius: 4,
              background: singleResult.result ? '#fffbeb' : '#fef2f2',
              color: singleResult.result ? '#92400e' : '#991b1b',
              fontSize: 12,
            }}>
              {singleResult.message}
            </div>
          )}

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
