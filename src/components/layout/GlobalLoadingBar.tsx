import { useLoading, loadingStore } from '../../store/loadingStore';

export default function GlobalLoadingBar() {
  const loading = useLoading();
  if (!loading) return null;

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
        gap: 16,
      }}>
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
