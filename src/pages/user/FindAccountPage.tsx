import { useState, useEffect } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { useThemeContext } from '../../contexts/ThemeContext';
import { authApi } from '../../api/auth';

type AuthTab = 'find-id' | 'reset-pw';
type PasswordStrength = 'weak' | 'medium' | 'strong';

function getPasswordStrength(pw: string): PasswordStrength {
  if (!pw) return 'weak';
  let score = 0;
  if (pw.length >= 8) score++;
  if (/[A-Za-z]/.test(pw)) score++;
  if (/[0-9]/.test(pw)) score++;
  if (/[^A-Za-z0-9]/.test(pw)) score++;
  if (score <= 2) return 'weak';
  if (score === 3) return 'medium';
  return 'strong';
}

function PasswordStrengthGauge({ password }: { password: string }) {
  const strength = getPasswordStrength(password);
  const labelMap: Record<PasswordStrength, string> = { weak: '약함', medium: '보통', strong: '높음' };
  const colorMap: Record<PasswordStrength, string> = { weak: '#ef4444', medium: '#f59e0b', strong: '#22c55e' };
  const widthMap: Record<PasswordStrength, string> = { weak: '33%', medium: '66%', strong: '100%' };

  if (!password) return null;

  const criteria = [
    { ok: password.length >= 8, label: '8자 이상' },
    { ok: /[A-Za-z]/.test(password), label: '영문' },
    { ok: /[0-9]/.test(password), label: '숫자' },
    { ok: /[^A-Za-z0-9]/.test(password), label: '특수문자' },
  ];

  return (
    <>
      <div className="fa-pw-gauge">
        <div className="fa-pw-gauge-track">
          <div
            className="fa-pw-gauge-fill"
            style={{ width: widthMap[strength], background: colorMap[strength] }}
          />
        </div>
        <span className="fa-pw-gauge-label" style={{ color: colorMap[strength] }}>
          {labelMap[strength]}
        </span>
      </div>
      <ul className="fa-pw-criteria">
        {criteria.map(({ ok, label }) => (
          <li key={label} className={ok ? 'met' : ''}>
            <span className="material-symbols-rounded">
              {ok ? 'check_circle' : 'radio_button_unchecked'}
            </span>
            {label}
          </li>
        ))}
      </ul>
    </>
  );
}

export default function FindAccountPage() {
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
  const { theme } = useThemeContext();
  const initialTab = searchParams.get('tab') === 'reset-pw' ? 'reset-pw' : 'find-id';
  const [tab, setTab] = useState<AuthTab>(initialTab);

  /* ── 아이디 찾기 ── */
  const [fiName, setFiName] = useState('');
  const [fiPhone, setFiPhone] = useState('');
  const [fiVerCode, setFiVerCode] = useState('');
  const [fiStep, setFiStep] = useState(1);
  const [fiTimer, setFiTimer] = useState(0);
  const [fiResult, setFiResult] = useState('');
  const [fiSending, setFiSending] = useState(false);
  const [fiError, setFiError] = useState('');

  /* ── 비밀번호 재설정 ── */
  const [rpId, setRpId] = useState('');
  const [rpNewPw, setRpNewPw] = useState('');
  const [rpConfirmPw, setRpConfirmPw] = useState('');
  const [rpError, setRpError] = useState('');
  const [rpSuccess, setRpSuccess] = useState(false);
  const [showNewPw, setShowNewPw] = useState(false);
  const [showConfirmPw, setShowConfirmPw] = useState(false);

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

  const handleRequestVerification = async () => {
    setFiError('');
    if (!fiName || !fiPhone) {
      setFiError('이름과 휴대전화 번호를 입력해주세요.');
      return;
    }
    const digits = fiPhone.replace(/\D/g, '');
    if (digits.length < 10) {
      setFiError('휴대전화 번호를 정확히 입력해주세요.');
      return;
    }
    if (fiTimer > 0) return;
    try {
      setFiSending(true);
      const res = await authApi.sendSms(digits);
      if (!res.data.result) {
        setFiError(res.data.message || '인증번호 발송에 실패했습니다.');
        return;
      }
      setFiStep(2);
      setFiTimer(180);
      setFiVerCode('');
    } catch (e: any) {
      setFiError(e?.response?.data?.message || '인증번호 발송 중 오류가 발생했습니다.');
    } finally {
      setFiSending(false);
    }
  };

  const handleFindId = async () => {
    setFiError('');
    if (!fiVerCode) {
      setFiError('인증번호를 입력해주세요.');
      return;
    }
    try {
      setFiSending(true);
      const digits = fiPhone.replace(/\D/g, '');
      const verifyRes = await authApi.verifySms(digits, fiVerCode);
      if (!verifyRes.data.result) {
        setFiError(verifyRes.data.message || '인증번호가 일치하지 않습니다.');
        return;
      }
      setFiResult('root_***');
    } catch (e: any) {
      setFiError(e?.response?.data?.message || '인증 중 오류가 발생했습니다.');
    } finally {
      setFiSending(false);
    }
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

  const goResetTab = () => {
    setFiResult('');
    setFiStep(1);
    setFiName('');
    setFiPhone('');
    setFiVerCode('');
    setTab('reset-pw');
  };

  const pwMismatch = rpConfirmPw.length > 0 && rpNewPw !== rpConfirmPw;
  const showResult = (tab === 'find-id' && !!fiResult) || (tab === 'reset-pw' && rpSuccess);

  return (
    <div className="fa-page">
      {/* 좌측 비주얼 */}
      <div className="fa-visual">
        <div className="fa-visual-bg" />

        {/* 회사 정보 (토스페이먼츠 가맹점 심사용 — 사업자등록증 기준) */}
        <div className="login-company">
          <div className="login-company-name">주식회사 에스비티 (SBT)</div>
          <div className="login-company-row"><span>대표자</span><span>황옥이</span></div>
          <div className="login-company-row"><span>사업자등록번호</span><span>487-87-03466</span></div>
          <div className="login-company-row"><span>통신판매업신고</span><span>제 2025-경기오산-0324 호</span></div>
          <div className="login-company-row"><span>주소</span><span>서울특별시 금천구 벚꽃로 298</span></div>
        </div>
      </div>

      {/* 우측 콘텐츠 */}
      <div className="fa-body">
        <header className="fa-header">
          <button className="fa-back" onClick={() => navigate('/')} aria-label="뒤로 가기">
            <span className="material-symbols-rounded">arrow_back</span>
          </button>
          <img
            src={theme === 'light' ? '/logo-light.svg' : '/logo.svg'}
            alt="ROOT"
            className="fa-logo"
          />
        </header>

        <div className="fa-content">
          {/* 결과 화면 (탭별) */}
          {showResult ? (
            tab === 'find-id' ? (
              <div className="fa-result">
                <div className="fa-result-icon">
                  <span className="material-symbols-rounded">check_circle</span>
                </div>
                <h2 className="fa-result-title">아이디 찾기가 완료되었습니다.</h2>
                <div className="fa-result-card">
                  <p className="fa-result-line">{fiName} 님의 아이디는</p>
                  <p className="fa-result-line">
                    <span className="fa-result-id">{fiResult}</span> 입니다.
                  </p>
                </div>
                <button className="fa-link" onClick={goResetTab}>비밀번호 재설정하기</button>
                <button className="fa-btn" onClick={() => navigate('/')}>로그인하기</button>
              </div>
            ) : (
              <div className="fa-result">
                <div className="fa-result-icon">
                  <span className="material-symbols-rounded">check_circle</span>
                </div>
                <h2 className="fa-result-title">비밀번호가 성공적으로 변경되었습니다.</h2>
                <button className="fa-btn" onClick={() => navigate('/')}>로그인하기</button>
              </div>
            )
          ) : (
            <>
              <h1 className="fa-title">
                {tab === 'find-id' ? '아이디 찾기' : '비밀번호 찾기'}
              </h1>

              <div className="fa-tabs">
                <button
                  className={`fa-tab${tab === 'find-id' ? ' active' : ''}`}
                  onClick={() => setTab('find-id')}
                >
                  아이디 찾기
                </button>
                <button
                  className={`fa-tab${tab === 'reset-pw' ? ' active' : ''}`}
                  onClick={() => setTab('reset-pw')}
                >
                  비밀번호 찾기
                </button>
              </div>

              {/* 아이디 찾기 탭 */}
              {tab === 'find-id' && (
                <>
                  <div className="fa-field">
                    <div className="fa-input-wrap">
                      <input
                        id="fa-name"
                        className="fa-input"
                        type="text"
                        value={fiName}
                        onChange={(e) => setFiName(e.target.value)}
                        placeholder=" "
                      />
                      <label htmlFor="fa-name" className="fa-input-label">이름</label>
                      {fiName && (
                        <button type="button" className="fa-input-clear" onClick={() => setFiName('')}>
                          <span className="material-symbols-rounded">cancel</span>
                        </button>
                      )}
                    </div>
                  </div>

                  <div className="fa-field">
                    <div className="fa-input-wrap">
                      <input
                        id="fa-phone"
                        className="fa-input"
                        type="tel"
                        value={fiPhone}
                        onChange={(e) => setFiPhone(e.target.value)}
                        placeholder=" "
                      />
                      <label htmlFor="fa-phone" className="fa-input-label">휴대전화 번호</label>
                      {fiPhone && (
                        <button type="button" className="fa-input-clear" onClick={() => setFiPhone('')}>
                          <span className="material-symbols-rounded">cancel</span>
                        </button>
                      )}
                    </div>
                  </div>

                  {fiStep === 2 && (
                    <div className="fa-field">
                      <div className="fa-input-wrap">
                        <input
                          id="fa-vercode"
                          className="fa-input"
                          type="text"
                          value={fiVerCode}
                          onChange={(e) => setFiVerCode(e.target.value)}
                          placeholder=" "
                          maxLength={6}
                        />
                        <label htmlFor="fa-vercode" className="fa-input-label">인증번호</label>
                        {fiVerCode && (
                          <button type="button" className="fa-input-clear" onClick={() => setFiVerCode('')}>
                            <span className="material-symbols-rounded">cancel</span>
                          </button>
                        )}
                      </div>
                      <div className="fa-timer-row">
                        <button
                          type="button"
                          className="fa-resend"
                          onClick={handleRequestVerification}
                          disabled={fiSending || fiTimer > 0}
                        >
                          인증번호 재전송
                        </button>
                        {fiTimer > 0 && <span className="fa-timer">{formatTimer(fiTimer)}</span>}
                      </div>
                    </div>
                  )}

                  {fiError && <div className="fa-error">{fiError}</div>}

                  {fiStep === 1 ? (
                    <button className="fa-btn" onClick={handleRequestVerification} disabled={fiSending}>
                      {fiSending ? '발송 중...' : '인증번호 요청하기'}
                    </button>
                  ) : (
                    <button className="fa-btn" onClick={handleFindId} disabled={fiSending}>
                      {fiSending ? '확인 중...' : '아이디 찾기'}
                    </button>
                  )}
                </>
              )}

              {/* 비밀번호 재설정 탭 */}
              {tab === 'reset-pw' && (
                <>
                  <div className="fa-field">
                    <div className="fa-input-wrap">
                      <input
                        id="fa-rp-id"
                        className="fa-input"
                        type="text"
                        value={rpId}
                        onChange={(e) => { setRpId(e.target.value); setRpError(''); }}
                        placeholder=" "
                      />
                      <label htmlFor="fa-rp-id" className="fa-input-label">아이디</label>
                      {rpId && (
                        <button type="button" className="fa-input-clear" onClick={() => setRpId('')}>
                          <span className="material-symbols-rounded">cancel</span>
                        </button>
                      )}
                    </div>
                  </div>

                  <div className="fa-field">
                    <div className="fa-input-wrap fa-input-wrap--floating fa-input-wrap--pw">
                      <input
                        id="fa-rp-newpw"
                        className="fa-input"
                        type={showNewPw ? 'text' : 'password'}
                        value={rpNewPw}
                        onChange={(e) => { setRpNewPw(e.target.value); setRpError(''); }}
                        placeholder="8자 이상 비밀번호 (영문, 숫자, 특수문자)"
                      />
                      <label htmlFor="fa-rp-newpw" className="fa-input-label">새 비밀번호</label>
                      {rpNewPw && (
                        <>
                          <button
                            type="button"
                            className="fa-input-pw-toggle"
                            onClick={() => setShowNewPw((v) => !v)}
                            aria-label={showNewPw ? '비밀번호 숨기기' : '비밀번호 보기'}
                          >
                            <span className="material-symbols-rounded">
                              {showNewPw ? 'visibility_off' : 'visibility'}
                            </span>
                          </button>
                          <button type="button" className="fa-input-clear" onClick={() => setRpNewPw('')}>
                            <span className="material-symbols-rounded">cancel</span>
                          </button>
                        </>
                      )}
                    </div>
                    <PasswordStrengthGauge password={rpNewPw} />
                  </div>

                  <div className="fa-field">
                    <div className={`fa-input-wrap fa-input-wrap--floating fa-input-wrap--pw${pwMismatch ? ' error' : ''}`}>
                      <input
                        id="fa-rp-confirm"
                        className="fa-input"
                        type={showConfirmPw ? 'text' : 'password'}
                        value={rpConfirmPw}
                        onChange={(e) => { setRpConfirmPw(e.target.value); setRpError(''); }}
                        placeholder="비밀번호를 다시 입력하세요"
                      />
                      <label htmlFor="fa-rp-confirm" className="fa-input-label">새 비밀번호 확인</label>
                      {rpConfirmPw && (
                        <>
                          <button
                            type="button"
                            className="fa-input-pw-toggle"
                            onClick={() => setShowConfirmPw((v) => !v)}
                            aria-label={showConfirmPw ? '비밀번호 숨기기' : '비밀번호 보기'}
                          >
                            <span className="material-symbols-rounded">
                              {showConfirmPw ? 'visibility_off' : 'visibility'}
                            </span>
                          </button>
                          <button type="button" className="fa-input-clear" onClick={() => setRpConfirmPw('')}>
                            <span className="material-symbols-rounded">cancel</span>
                          </button>
                        </>
                      )}
                    </div>
                    {pwMismatch && (
                      <span className="fa-field-error">입력한 비밀번호가 일치하지 않습니다.</span>
                    )}
                  </div>

                  {rpError && <div className="fa-error">{rpError}</div>}

                  <button className="fa-btn" onClick={handleResetPassword}>
                    비밀번호 재설정
                  </button>
                </>
              )}
            </>
          )}
        </div>
      </div>
    </div>
  );
}
