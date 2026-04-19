import { useState, useEffect } from 'react';
// import { useAuth } from '../contexts/AuthContext';
import { useThemeContext } from '../contexts/ThemeContext';

export default function LoginPage() {
  // TODO: 기존 로직 복원 시 주석 해제
  // const { login } = useAuth();  // import도 함께 복원
  const { theme, toggleTheme } = useThemeContext();
  const [id, setId] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [phase, setPhase] = useState(0);
  // phase 0: 초기 (빈 화면)
  // phase 1: ROOT 글자 등장
  // phase 2: 오른쪽 아이콘 fade in
  // phase 3: 밑줄 + 서브타이틀
  // phase 4: 폼 등장

  useEffect(() => {
    const t1 = setTimeout(() => setPhase(1), 200);
    const t2 = setTimeout(() => setPhase(2), 1000);
    const t3 = setTimeout(() => setPhase(3), 1600);
    const t4 = setTimeout(() => setPhase(4), 2400);
    return () => { clearTimeout(t1); clearTimeout(t2); clearTimeout(t3); clearTimeout(t4); };
  }, []);

  // const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!id || !password) {
      setError('아이디와 비밀번호를 입력해주세요.');
      return;
    }
    // TODO: 개발 완료 후 아래 임시 로그인 제거하고 기존 로직 복원
    // --- 임시 로그인 (admin / Rlarlska1!) ---
    if (id === 'admin' && password === 'Rlarlska1!') {
      const devUser = { idUser: 'admin', noEmp: 'ADM001', name: '관리자', authority: 'ADMIN', admin: true };
      sessionStorage.setItem('token', 'dev-token');
      sessionStorage.setItem('user', JSON.stringify(devUser));
      sessionStorage.setItem('splashType', 'video');
      window.location.href = '/';
      return;
    }
    setError('아이디 또는 비밀번호가 올바르지 않습니다.');
    // --- 기존 로그인 로직 (비활성화) ---
    // setLoading(true);
    // const errorMsg = await login(id, password);
    // setLoading(false);
    // if (errorMsg) {
    //   setError(errorMsg);
    // } else {
    //   sessionStorage.setItem('splashType', 'video');
    // }
  };

  const letters = ['R', 'O', 'O', 'T'];

  return (
    <div className="login-page">
      <button
        className="theme-toggle login-theme-toggle"
        onClick={toggleTheme}
        title={theme === 'light' ? '다크 모드' : '라이트 모드'}
      >
        {theme === 'light' ? '🌙' : '☀️'}
      </button>

      <div className="login-intro">
        {/* ROOT 글자 + 로고 이미지 (가로 배치) */}
        <div className="login-logo-row">
          <div className="login-letters">
            {letters.map((ch, i) => (
              <span
                key={i}
                className={`login-letter${phase >= 1 ? ' show' : ''}`}
                style={{ transitionDelay: `${i * 0.12 + 0.2}s` }}
              >
                {ch}
              </span>
            ))}
          </div>

          {/* 로고 아이콘 - ROOT 글자 뒤에 fade in */}
          <img
            src="/sbt_img_logo_only.svg"
            alt="ROOT"
            className={`login-logo-img${phase >= 2 ? ' show' : ''}`}
          />
        </div>

        {/* 밑줄 라인 */}
        <div className={`login-line${phase >= 3 ? ' show' : ''}`} />

        {/* 서브타이틀 */}
        <div className={`login-subtitle${phase >= 3 ? ' show' : ''}`}>
          System beyond Technology
        </div>
      </div>

      {/* 로그인 폼 */}
      <form className={`login-form${phase >= 4 ? ' show' : ''}`} onSubmit={handleSubmit}>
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
          <span>|</span>
          <span>회원가입 문의</span>
        </div>

        {import.meta.env.DEV && (
          <div style={{ display: 'flex', gap: 8, marginTop: 8 }}>
            <button
              type="button"
              className="login-btn"
              style={{ flex: 1, background: 'var(--color-info)', opacity: 0.8 }}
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
              className="login-btn"
              style={{ flex: 1, background: 'var(--color-success)', opacity: 0.8 }}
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
      </form>

      <div className={`login-copyright${phase >= 4 ? ' show' : ''}`}>
        &copy; 2025 ROOT. All rights reserved.
      </div>
    </div>
  );
}
