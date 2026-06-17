import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PDFViewer, pdf } from '@react-pdf/renderer';
import { PlannerTopBar } from '../../components/fc';
import { plannerApi } from '../../api/100_planner';
import { EcleanReport } from '../../components/fc/eclean/EcleanReport';
import type { KniaCleanAgentInfo } from '../../types';

/**
 * 실험실 — e-클린 보험설계사 정보 조회.
 *
 * <p>이름 + 고유번호 입력 → 백엔드 스크래핑(`POST /api/v1/fc/lab/eclean/lookup`) → react-pdf 미리보기 + 다운로드.
 * 캐시 없음. 모집실적/교육정보는 본인인증 흐름이라 자동화 대상 아님.
 */
export default function PlannerDevTestEmployee() {
  const navigate = useNavigate();
  const [name, setName] = useState('');
  const [uno, setUno] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [info, setInfo] = useState<KniaCleanAgentInfo | null>(null);
  const [downloading, setDownloading] = useState(false);

  const onLookup = async () => {
    setError(null);
    if (!name.trim() || !uno.trim()) {
      setError('이름과 고유번호를 모두 입력하세요.');
      return;
    }
    setLoading(true);
    setInfo(null);
    try {
      const res = await plannerApi.lab.eclean.lookup({ name: name.trim(), uno: uno.trim() });
      setInfo(res.data);
    } catch (e) {
      setError(e instanceof Error ? e.message : '조회 실패');
    } finally {
      setLoading(false);
    }
  };

  const onDownload = async () => {
    if (!info) return;
    setDownloading(true);
    try {
      const blob = await pdf(<EcleanReport info={info} />).toBlob();
      const url = URL.createObjectURL(blob);
      const short = (info.name || '설계사').replace(/\s*\(.*$/, '').trim();
      const a = document.createElement('a');
      a.href = url;
      a.download = `이클린서비스_${short}.pdf`;
      document.body.appendChild(a);
      a.click();
      document.body.removeChild(a);
      setTimeout(() => URL.revokeObjectURL(url), 1000);
    } catch (e) {
      console.error(e);
      alert('PDF 생성에 실패했습니다.');
    } finally {
      setDownloading(false);
    }
  };

  return (
    <div className="fch-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '실험실', onClick: () => navigate('/planner/dev-test') },
          { label: '설계사 정보 조회' },
        ]}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />
      <div className="fch-content">
        <div className="fch-page-header">
          <h1 className="fch-title">설계사 정보 조회</h1>
          <p className="fch-subtitle">
            e-클린보험서비스(eclean.knia.or.kr)에서 이름과 고유번호로 본인정보(기본정보 + 신뢰도 정보)를 조회합니다.
            모집실적·교육정보는 본인 인증이 필요해 자동 조회 대상이 아닙니다.
          </p>
        </div>

        <div className="fch-form-row" style={{ display: 'flex', gap: 12, flexWrap: 'wrap', marginBottom: 12 }}>
          <input
            className="fch-input"
            placeholder="이름 (예: 민경호)"
            value={name}
            onChange={(e) => setName(e.target.value)}
            disabled={loading}
            style={{ flex: '1 1 200px', padding: '10px 14px', fontSize: 14, borderRadius: 8 }}
          />
          <input
            className="fch-input"
            placeholder="고유번호 14자리"
            value={uno}
            onChange={(e) => setUno(e.target.value.replace(/[^0-9]/g, '').slice(0, 14))}
            disabled={loading}
            inputMode="numeric"
            style={{ flex: '1 1 220px', padding: '10px 14px', fontSize: 14, borderRadius: 8 }}
          />
          <button
            type="button"
            className="fch-primary-btn"
            onClick={() => void onLookup()}
            disabled={loading}
            style={{ padding: '10px 20px', fontSize: 14, borderRadius: 8, cursor: loading ? 'progress' : 'pointer' }}
          >
            {loading ? '조회 중…' : '조회'}
          </button>
          {info && (
            <button
              type="button"
              className="fch-secondary-btn"
              onClick={() => void onDownload()}
              disabled={downloading}
              style={{ padding: '10px 20px', fontSize: 14, borderRadius: 8, cursor: downloading ? 'progress' : 'pointer' }}
            >
              {downloading ? '생성 중…' : 'PDF 다운로드'}
            </button>
          )}
        </div>

        {error && (
          <p style={{ color: 'var(--color-danger, #e57373)', fontSize: 13, margin: '8px 0' }}>{error}</p>
        )}

        {!info && !loading && (
          <p style={{ color: 'var(--text-secondary)', fontSize: 13, marginTop: 8 }}>
            조회 결과가 여기에 PDF 미리보기로 표시됩니다.
          </p>
        )}

        {info && (
          <div style={{ marginTop: 8, height: 'calc(100vh - 280px)', minHeight: 600, border: '1px solid var(--border-soft, #2d2d44)', borderRadius: 8, overflow: 'hidden' }}>
            <PDFViewer width="100%" height="100%" showToolbar={true}>
              <EcleanReport info={info} />
            </PDFViewer>
          </div>
        )}
      </div>
    </div>
  );
}
