import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { authApi } from '../../api/auth';
import { useThemeContext } from '../../contexts/ThemeContext';
import { SunIcon, MoonIcon } from '../../components/shared/icons';

export default function LoginPage() {
  const navigate = useNavigate();
  const { theme, toggleTheme } = useThemeContext();
  const [id, setId] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [saveId, setSaveId] = useState(false);
  const [autoLogin, setAutoLogin] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!id || !password) {
      setError('아이디와 비밀번호를 입력해주세요.');
      return;
    }
    try {
      const res = await authApi.login(id, password);
      const data = res.data;
      if (!data.result) {
        setError(data.message || '아이디 또는 비밀번호가 올바르지 않습니다.');
        return;
      }
      localStorage.setItem('token', data.token);
      localStorage.setItem('user', JSON.stringify({
        idUser: data.idUser,
        noEmp: data.noEmp,
        name: data.name,
        authority: data.authority,
        admin: data.admin,
      }));
      // FC 계정(authority가 FC_*)이면 역할 선택 건너뛰고 바로 planner 진입
      if (typeof data.authority === 'string' && data.authority.startsWith('FC_')) {
        localStorage.setItem('selectedRole', 'planner');
      }
      localStorage.setItem('splashType', 'video');
      window.location.href = '/';
    } catch (err: any) {
      setError(err?.response?.data?.message || err?.message || '서버 연결에 실패했습니다.');
    }
  };

  return (
    <div className="login-page">
      <button
        type="button"
        className="login-theme-toggle"
        aria-label={theme === 'light' ? '다크 모드' : '라이트 모드'}
        title={theme === 'light' ? '다크 모드' : '라이트 모드'}
        onClick={toggleTheme}
      >
        {theme === 'light' ? <MoonIcon /> : <SunIcon />}
      </button>

      {/* 좌측 비주얼 */}
      <div className="login-visual">
        <div className="login-visual-bg" />

        {/* 회사 정보 (토스페이먼츠 가맹점 심사용 — 사업자등록증 기준) */}
        <div className="login-company">
          <div className="login-company-name">주식회사 에스비티 (SBT)</div>
          <div className="login-company-row"><span>대표자</span><span>황옥이</span></div>
          <div className="login-company-row"><span>사업자등록번호</span><span>487-87-03466</span></div>
          <div className="login-company-row"><span>통신판매업신고</span><span>제 2025-경기오산-0324 호</span></div>
          <div className="login-company-row"><span>주소</span><span>경기도 오산시 독산성로 425</span></div>
        </div>
      </div>

      {/* 우측 로그인 폼 */}
      <div className="login-body">
        <form className="login-card" onSubmit={handleSubmit}>
          <img
            src={theme === 'light' ? '/logo-light.svg' : '/logo.svg'}
            alt="ROOT"
            className="login-logo-img"
          />

          <div className="login-field">
            <div className="login-input-wrap">
              <input
                id="login-id"
                className="login-input"
                type="text"
                value={id}
                onChange={(e) => { setId(e.target.value); setError(''); }}
                placeholder=" "
                autoFocus
              />
              <label htmlFor="login-id" className="login-input-label">아이디</label>
              {id && (
                <button type="button" className="login-input-clear" onClick={() => setId('')}>
                  <span className="material-symbols-rounded">cancel</span>
                </button>
              )}
            </div>
          </div>

          <div className="login-field">
            <div className="login-input-wrap">
              <input
                id="login-pw"
                className="login-input"
                type="password"
                value={password}
                onChange={(e) => { setPassword(e.target.value); setError(''); }}
                placeholder=" "
              />
              <label htmlFor="login-pw" className="login-input-label">비밀번호</label>
              {password && (
                <button type="button" className="login-input-clear" onClick={() => setPassword('')}>
                  <span className="material-symbols-rounded">cancel</span>
                </button>
              )}
            </div>
          </div>

          <div className="login-options">
            <label className="login-checkbox">
              <input type="checkbox" checked={saveId} onChange={(e) => setSaveId(e.target.checked)} />
              <span className="login-checkbox-mark" />
              <span>아이디 저장</span>
            </label>
            <label className="login-toggle-label">
              <span>자동로그인</span>
              <div className={`login-toggle${autoLogin ? ' on' : ''}`} onClick={() => setAutoLogin(!autoLogin)}>
                <div className="login-toggle-thumb" />
              </div>
            </label>
          </div>

          {error && <div className="login-error">{error}</div>}

          <button className="login-btn" type="submit">
            로그인
          </button>

          {import.meta.env.DEV && (
            <div style={{ display: 'flex', gap: 8, marginTop: 8 }}>
              <button
                type="button"
                className="login-btn login-btn-dev"
                onClick={() => {
                  const devUser = { idUser: 'dev', noEmp: 'DEV001', name: '개발자', authority: 'ADMIN', admin: true };
                  localStorage.setItem('token', 'dev-token');
                  localStorage.setItem('user', JSON.stringify(devUser));
                  localStorage.setItem('splashType', 'video');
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
                  localStorage.setItem('token', 'dev-token');
                  localStorage.setItem('user', JSON.stringify(devUser));
                  localStorage.setItem('splashType', 'anim');
                  window.location.href = '/';
                }}
              >
                개발로그인 splash
              </button>
            </div>
          )}

          <div className="login-divider" />

          <div className="login-footer">
            <span onClick={() => navigate('/find-account')}>아이디 찾기</span>
            <span className="login-footer-sep">|</span>
            <span onClick={() => navigate('/find-account?tab=reset-pw')}>비밀번호 찾기</span>
            <span className="login-footer-sep">|</span>
            <span onClick={() => navigate('/sign-up')}>회원가입</span>
            <span className="login-footer-sep">|</span>
            <span>고객센터</span>
          </div>
        </form>
      </div>
    </div>
  );
}
