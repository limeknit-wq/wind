import { useLoading } from '../../store/loadingStore';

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
        width: 48,
        height: 48,
        border: '4px solid #e5e7eb',
        borderTop: '4px solid #3b82f6',
        borderRadius: '50%',
        animation: 'global-spinner 0.8s linear infinite',
      }} />
      <style>{`
        @keyframes global-spinner {
          0% { transform: rotate(0deg); }
          100% { transform: rotate(360deg); }
        }
      `}</style>
    </div>
  );
}
