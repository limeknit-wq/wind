import { useState, useEffect } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';

type AuthTab = 'find-id' | 'reset-pw';
type PasswordStrength = 'weak' | 'medium' | 'strong';

function getPasswordStrength(pw: string): PasswordStrength {
  if (!pw) return 'weak';
  let score = 0;
  if (pw.length >= 8) score++;
  if (/[A-Z]/.test(pw)) score++;
  if (/[0-9]/.test(pw)) score++;
  if (/[^A-Za-z0-9]/.test(pw)) score++;
  if (pw.length >= 12) score++;
  if (score <= 2) return 'weak';
  if (score <= 3) return 'medium';
  return 'strong';
}

function PasswordStrengthGauge({ password }: { password: string }) {
  const strength = getPasswordStrength(password);
  const labelMap: Record<PasswordStrength, string> = { weak: '약함', medium: '보통', strong: '높음' };
  const colorMap: Record<PasswordStrength, string> = { weak: '#ef4444', medium: '#f59e0b', strong: '#22c55e' };
  const widthMap: Record<PasswordStrength, string> = { weak: '33%', medium: '66%', strong: '100%' };

  if (!password) return null;

  return (
    <div className="auth-pw-gauge">
      <div className="auth-pw-gauge-track">
        <div
          className="auth-pw-gauge-fill"
          style={{ width: widthMap[strength], background: colorMap[strength] }}
        />
      </div>
      <span className="auth-pw-gauge-label" style={{ color: colorMap[strength] }}>
        {labelMap[strength]}
      </span>
    </div>
  );
}

export default function FindAccountPage() {
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
  const initialTab = searchParams.get('tab') === 'reset-pw' ? 'reset-pw' : 'find-id';
  const [tab, setTab] = useState<AuthTab>(initialTab);

  /* ── 아이디 찾기 ── */
  const [fiName, setFiName] = useState('');
  const [fiPhone, setFiPhone] = useState('');
  const [fiVerCode, setFiVerCode] = useState('');
  const [fiStep, setFiStep] = useState(1);
  const [fiTimer, setFiTimer] = useState(0);
  const [fiResult, setFiResult] = useState('');

  /* ── 비밀번호 재설정 ── */
  const [rpId, setRpId] = useState('');
  const [rpNewPw, setRpNewPw] = useState('');
  const [rpConfirmPw, setRpConfirmPw] = useState('');
  const [rpError, setRpError] = useState('');
  const [rpSuccess, setRpSuccess] = useState(false);

  /* 타이머 */
  useEffect(() => {
    if (fiTimer <= 0) return;
    const interval = setInterval(() => setFiTimer((t) => t - 1), 1000);
    return () => clearInterval(interval);
  }, [fiTimer]);

  const formatTimer = (sec: number) => {
    const m = Math.floor(sec / 60);
    const s = sec % 60;
    return `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`;
  };

  const handleRequestVerification = () => {
    if (!fiName || !fiPhone) return;
    setFiStep(2);
    setFiTimer(179);
  };

  const handleFindId = () => {
    if (!fiVerCode) return;
    setFiResult('조회된 아이디: root_***');
  };

  const handleResetPassword = () => {
    setRpError('');
    if (!rpId || !rpNewPw || !rpConfirmPw) {
      setRpError('모든 항목을 입력해주세요.');
      return;
    }
    if (rpNewPw !== rpConfirmPw) {
      setRpError('비밀번호가 일치하지 않습니다.');
      return;
    }
    setRpSuccess(true);
  };

  const pwMismatch = rpConfirmPw.length > 0 && rpNewPw !== rpConfirmPw;

  return (
    <div className="auth-page">
      {/* 좌측 비주얼 */}
      <div className="auth-visual">
        <div className="auth-visual-content">
          <img src="/logo.svg" alt="ROOT" className="auth-visual-logo" />
          <div className="auth-visual-line" />
          <p className="auth-visual-tagline">System beyond Technology</p>
        </div>
        <div className="auth-visual-bg" />
      </div>

      {/* 우측 바디 */}
      <div className="auth-body">
        <div className="auth-card">
          <button className="auth-back-btn" onClick={() => navigate('/')}>
            <span className="material-symbols-rounded">arrow_back</span>
            로그인으로 돌아가기
          </button>

          <h1 className="auth-title">계정 찾기</h1>
          <p className="auth-desc">아이디 또는 비밀번호를 잊으셨나요?</p>

          {/* 탭 */}
          <div className="auth-tabs">
            <button
              className={`auth-tab${tab === 'find-id' ? ' active' : ''}`}
              onClick={() => setTab('find-id')}
            >
              아이디 찾기
            </button>
            <button
              className={`auth-tab${tab === 'reset-pw' ? ' active' : ''}`}
              onClick={() => setTab('reset-pw')}
            >
              비밀번호 재설정
            </button>
          </div>

          {/* 아이디 찾기 탭 */}
          {tab === 'find-id' && (
            <div className="auth-tab-content">
              {fiStep === 1 && (
                <>
                  <div className="auth-field">
                    <label className="auth-label">이름</label>
                    <input
                      className="auth-input"
                      type="text"
                      value={fiName}
                      onChange={(e) => setFiName(e.target.value)}
                      placeholder="이름을 입력하세요"
                    />
                  </div>
                  <div className="auth-field">
                    <label className="auth-label">휴대전화 번호</label>
                    <input
                      className="auth-input"
                      type="tel"
                      value={fiPhone}
                      onChange={(e) => setFiPhone(e.target.value)}
                      placeholder="010-0000-0000"
                    />
                  </div>
                  <button className="auth-btn" onClick={handleRequestVerification}>
                    인증번호 요청하기
                  </button>
                </>
              )}

              {fiStep === 2 && !fiResult && (
                <>
                  <div className="auth-field">
                    <label className="auth-label">
                      인증번호
                      {fiTimer > 0 && (
                        <span className="auth-timer">{formatTimer(fiTimer)}</span>
                      )}
                    </label>
                    <input
                      className="auth-input"
                      type="text"
                      value={fiVerCode}
                      onChange={(e) => setFiVerCode(e.target.value)}
                      placeholder="인증번호 6자리 입력"
                      maxLength={6}
                    />
                  </div>
                  <button className="auth-btn" onClick={handleFindId}>
                    아이디 찾기
                  </button>
                </>
              )}

              {fiResult && (
                <div className="auth-result-box">
                  <span className="material-symbols-rounded auth-result-icon">check_circle</span>
                  <p className="auth-result-text">{fiResult}</p>
                  <button className="auth-btn" onClick={() => navigate('/')}>
                    로그인하기
                  </button>
                </div>
              )}
            </div>
          )}

          {/* 비밀번호 재설정 탭 */}
          {tab === 'reset-pw' && (
            <div className="auth-tab-content">
              {!rpSuccess ? (
                <>
                  <div className="auth-field">
                    <label className="auth-label">아이디</label>
                    <input
                      className="auth-input"
                      type="text"
                      value={rpId}
                      onChange={(e) => { setRpId(e.target.value); setRpError(''); }}
                      placeholder="아이디를 입력하세요"
                    />
                  </div>
                  <div className="auth-field">
                    <label className="auth-label">새 비밀번호</label>
                    <input
                      className="auth-input"
                      type="password"
                      value={rpNewPw}
                      onChange={(e) => { setRpNewPw(e.target.value); setRpError(''); }}
                      placeholder="새 비밀번호 입력"
                    />
                    <PasswordStrengthGauge password={rpNewPw} />
                  </div>
                  <div className="auth-field">
                    <label className="auth-label">새 비밀번호 확인</label>
                    <input
                      className={`auth-input${pwMismatch ? ' error' : ''}`}
                      type="password"
                      value={rpConfirmPw}
                      onChange={(e) => { setRpConfirmPw(e.target.value); setRpError(''); }}
                      placeholder="비밀번호를 다시 입력하세요"
                    />
                    {pwMismatch && (
                      <span className="auth-field-error">비밀번호가 일치하지 않습니다.</span>
                    )}
                  </div>
                  {rpError && <div className="auth-error">{rpError}</div>}
                  <button className="auth-btn" onClick={handleResetPassword}>
                    비밀번호 재설정
                  </button>
                </>
              ) : (
                <div className="auth-result-box">
                  <span className="material-symbols-rounded auth-result-icon">check_circle</span>
                  <p className="auth-result-text">비밀번호가 성공적으로 변경되었습니다.</p>
                  <button className="auth-btn" onClick={() => navigate('/')}>
                    로그인하기
                  </button>
                </div>
              )}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
