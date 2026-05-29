import { useLoading, useProgress, loadingStore } from '../../store/loadingStore';

export default function GlobalLoadingBar() {
  const loading = useLoading();
  const progress = useProgress();
  if (!loading) return null;

  const pct = progress && progress.total > 0
    ? Math.round((progress.current / progress.total) * 100)
    : null;

  return (
    <div style={{
      position: 'fixed',
      top: 0,
      left: 0,
      width: '100vw',
      height: '100vh',
      zIndex: 99999,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      backgroundColor: 'rgba(0,0,0,0.15)',
      pointerEvents: 'all',
    }}>
      <div style={{
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        gap: 12,
      }}>
        {/* 진행률 표시 (optional) */}
        {progress && (
          <div style={{
            display: 'flex',
            flexDirection: 'column',
            alignItems: 'center',
            gap: 6,
            backgroundColor: 'rgba(0,0,0,0.6)',
            padding: '12px 24px',
            borderRadius: 8,
            minWidth: 180,
          }}>
            {progress.label && (
              <div style={{ color: '#d1d5db', fontSize: 12 }}>
                {progress.label}
              </div>
            )}
            <div style={{ color: '#fff', fontSize: 16, fontWeight: 700, fontVariantNumeric: 'tabular-nums' }}>
              {progress.current.toLocaleString()} / {progress.total.toLocaleString()}
            </div>
            {pct !== null && (
              <div style={{ width: '100%', height: 4, backgroundColor: 'rgba(255,255,255,0.2)', borderRadius: 2, overflow: 'hidden' }}>
                <div style={{
                  width: `${pct}%`,
                  height: '100%',
                  backgroundColor: '#3b82f6',
                  borderRadius: 2,
                  transition: 'width 0.3s ease',
                }} />
              </div>
            )}
          </div>
        )}

        <div style={{
          width: 48,
          height: 48,
          border: '4px solid #e5e7eb',
          borderTop: '4px solid #3b82f6',
          borderRadius: '50%',
          animation: 'global-spinner 0.8s linear infinite',
        }} />
        <button
          type="button"
          onClick={() => loadingStore.cancelAll()}
          style={{
            padding: '6px 20px',
            backgroundColor: '#fff',
            border: '1px solid #d1d5db',
            borderRadius: 4,
            fontSize: 13,
            color: '#374151',
            cursor: 'pointer',
            boxShadow: '0 1px 3px rgba(0,0,0,0.1)',
          }}
        >
          요청 취소
        </button>
      </div>
      <style>{`
        @keyframes global-spinner {
          0% { transform: rotate(0deg); }
          100% { transform: rotate(360deg); }
        }
      `}</style>
    </div>
  );
}
