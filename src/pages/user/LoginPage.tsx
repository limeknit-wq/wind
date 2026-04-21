import { useState, useEffect } from 'react';

export default function LoginPage() {
  const [id, setId] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [phase, setPhase] = useState(0);

  useEffect(() => {
    const t1 = setTimeout(() => setPhase(1), 200);
    const t2 = setTimeout(() => setPhase(2), 900);
    const t3 = setTimeout(() => setPhase(3), 1500);
    return () => { clearTimeout(t1); clearTimeout(t2); clearTimeout(t3); };
  }, []);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!id || !password) {
      setError('아이디와 비밀번호를 입력해주세요.');
      return;
    }
    if (id === 'admin' && password === 'Rlarlska1!') {
      const devUser = { idUser: 'admin', noEmp: 'ADM001', name: '관리자', authority: 'ADMIN', admin: true };
      sessionStorage.setItem('token', 'dev-token');
      sessionStorage.setItem('user', JSON.stringify(devUser));
      sessionStorage.setItem('splashType', 'video');
      window.location.href = '/';
      return;
    }
    setError('아이디 또는 비밀번호가 올바르지 않습니다.');
  };

  return (
    <div className="login-page">
      <div className="login-bg" />

      {/* Logo + subtitle */}
      <div className={`login-intro${phase >= 1 ? ' show' : ''}`}>
        <img src="/logo.svg" alt="ROOT" className="login-logo-img" />
        <div className={`login-line${phase >= 2 ? ' show' : ''}`} />
        <div className={`login-subtitle${phase >= 2 ? ' show' : ''}`}>
          System beyond Technology
        </div>
      </div>

      {/* Form */}
      <form className={`login-form${phase >= 3 ? ' show' : ''}`} onSubmit={handleSubmit}>
        <div className="login-card">
          <div className="login-field">
            <label className="login-label">아이디</label>
            <input
              className="login-input"
              type="text"
              value={id}
              onChange={(e) => { setId(e.target.value); setError(''); }}
              placeholder="아이디 입력"
              autoFocus
            />
          </div>

          <div className="login-field">
            <label className="login-label">비밀번호</label>
            <input
              className="login-input"
              type="password"
              value={password}
              onChange={(e) => { setPassword(e.target.value); setError(''); }}
              placeholder="비밀번호 입력"
            />
          </div>

          {error && <div className="login-error">{error}</div>}

          <button className="login-btn" type="submit">
            로그인
          </button>

          <div className="login-footer">
            <span>비밀번호 찾기</span>
            <span className="login-footer-divider">|</span>
            <span>회원가입 문의</span>
          </div>

          {import.meta.env.DEV && (
            <div style={{ display: 'flex', gap: 8, marginTop: 8 }}>
              <button
                type="button"
                className="login-btn login-btn-dev"
                onClick={() => {
                  const devUser = { idUser: 'dev', noEmp: 'DEV001', name: '개발자', authority: 'ADMIN', admin: true };
                  sessionStorage.setItem('token', 'dev-token');
                  sessionStorage.setItem('user', JSON.stringify(devUser));
                  sessionStorage.setItem('splashType', 'video');
                  window.location.href = '/';
                }}
              >
                개발로그인 mp4
              </button>
              <button
                type="button"
                className="login-btn login-btn-dev"
                onClick={() => {
                  const devUser = { idUser: 'dev', noEmp: 'DEV001', name: '개발자', authority: 'ADMIN', admin: true };
                  sessionStorage.setItem('token', 'dev-token');
                  sessionStorage.setItem('user', JSON.stringify(devUser));
                  sessionStorage.setItem('splashType', 'anim');
                  window.location.href = '/';
                }}
              >
                개발로그인 splash
              </button>
            </div>
          )}
        </div>
      </form>

      <div className={`login-copyright${phase >= 3 ? ' show' : ''}`}>
        &copy; 2025 ROOT. All rights reserved.
      </div>
    </div>
  );
}
