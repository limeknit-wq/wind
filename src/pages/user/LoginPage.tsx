import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { authApi } from '../../api/auth';

// FC 테스트 계정의 표시명 매핑 (백엔드 사원마스터에 한글성명이 없어 임시로 프론트에서 처리)
const FC_DISPLAY_NAMES: Record<string, string> = {
  'fc-admin': 'FC 관리자',
  'fc-test1': 'FC 테스트계정01',
  'fc-test2': 'FC 테스트계정02',
  'fc-test3': 'FC 테스트계정03',
};

export default function LoginPage() {
  const navigate = useNavigate();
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
    // 개발용 admin 우회 (백엔드 호출 안 함)
    if (id === 'admin' && password === 'Rlarlska1!') {
      const devUser = { idUser: 'admin', noEmp: 'ADM001', name: '관리자', authority: 'ADMIN', admin: true };
      sessionStorage.setItem('token', 'dev-token');
      sessionStorage.setItem('user', JSON.stringify(devUser));
      sessionStorage.setItem('splashType', 'video');
      window.location.href = '/';
      return;
    }
    // 실제 백엔드 로그인
    try {
      const res = await authApi.login(id, password);
      const data = res.data;
      if (!data.result) {
        setError(data.message || '아이디 또는 비밀번호가 올바르지 않습니다.');
        return;
      }
      sessionStorage.setItem('token', data.token);
      sessionStorage.setItem('user', JSON.stringify({
        idUser: data.idUser,
        noEmp: data.noEmp,
        name: FC_DISPLAY_NAMES[data.idUser] || data.name,
        authority: data.authority,
        admin: data.admin,
      }));
      // FC 계정(authority가 FC_*)이면 역할 선택 건너뛰고 바로 planner 진입
      if (typeof data.authority === 'string' && data.authority.startsWith('FC_')) {
        sessionStorage.setItem('selectedRole', 'planner');
      }
      sessionStorage.setItem('splashType', 'video');
      window.location.href = '/';
    } catch (err: any) {
      setError(err?.response?.data?.message || err?.message || '서버 연결에 실패했습니다.');
    }
  };

  return (
    <div className="login-page">
      {/* 좌측 비주얼 */}
      <div className="login-visual">
        <div className="login-visual-bg" />
        <div className="login-visual-footer">
          <span>대표 황욱이 &nbsp;|&nbsp; 사업장 주소</span>
          <span>사업자등록번호 111-222-33333 &nbsp;|&nbsp; 통신판매업신고번호 111-222-33333</span>
        </div>
      </div>

      {/* 우측 로그인 폼 */}
      <div className="login-body">
        <form className="login-card" onSubmit={handleSubmit}>
          <img src="/logo.svg" alt="ROOT" className="login-logo-img" />

          <div className="login-field">
            <div className="login-input-wrap">
              <span className="material-symbols-rounded login-input-icon">alternate_email</span>
              <input
                className="login-input"
                type="text"
                value={id}
                onChange={(e) => { setId(e.target.value); setError(''); }}
                placeholder="아이디"
                autoFocus
              />
              {id && (
                <button type="button" className="login-input-clear" onClick={() => setId('')}>
                  <span className="material-symbols-rounded">cancel</span>
                </button>
              )}
            </div>
          </div>

          <div className="login-field">
            <div className="login-input-wrap">
              <span className="material-symbols-rounded login-input-icon">lock</span>
              <input
                className="login-input"
                type="password"
                value={password}
                onChange={(e) => { setPassword(e.target.value); setError(''); }}
                placeholder="비밀번호"
              />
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
