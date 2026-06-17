import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useThemeContext } from '../../contexts/ThemeContext';
import { authApi } from '../../api/auth';
import AddressSearchModal from '../../components/fc/maps/AddressSearchModal';

type UserRole = 'admin' | 'fc' | 'general';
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

const ROLE_OPTIONS: { value: UserRole; label: string; desc: string }[] = [
  { value: 'admin', label: '관리자', desc: '조직 및 시스템 설정, 전체 데이터 통계를 관리합니다.' },
  { value: 'fc', label: 'FC', desc: '고객 상담, 계약 현황 및 영업 활동을 관리합니다.' },
  { value: 'general', label: '일반', desc: '개인 정보 확인 및 기본 서비스를 이용합니다.' },
];

interface TermItem {
  key: string;
  label: string;
  required: boolean;
}
const TERMS: TermItem[] = [
  { key: 'service', label: '서비스 이용약관', required: true },
  { key: 'privacy', label: '개인정보 처리방침', required: true },
  { key: 'marketing', label: '마케팅 정보 제공', required: false },
];

export default function SignUpPage() {
  const navigate = useNavigate();
  const { theme } = useThemeContext();
  const [step, setStep] = useState(1);

  /* Step 1: 유형 */
  const [selectedRole, setSelectedRole] = useState<UserRole | null>(null);

  /* Step 2: 약관 */
  const [agreed, setAgreed] = useState<Record<string, boolean>>({ service: false, privacy: false, marketing: false });
  const allChecked = TERMS.every((t) => agreed[t.key]);
  const requiredOk = TERMS.filter((t) => t.required).every((t) => agreed[t.key]);

  /* Step 3: 정보 */
  const [name, setName] = useState('');
  const [userId, setUserId] = useState('');
  const [idStatus, setIdStatus] = useState<'idle' | 'checking' | 'available' | 'taken'>('idle');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [confirmPw, setConfirmPw] = useState('');
  const [showPw, setShowPw] = useState(false);
  const [showConfirmPw, setShowConfirmPw] = useState(false);

  /* Step 4: 주소 */
  const [zipcode, setZipcode] = useState('');
  const [mainAddress, setMainAddress] = useState('');
  const [detailAddress, setDetailAddress] = useState('');
  const [addressModalOpen, setAddressModalOpen] = useState(false);

  /* Step 5: 휴대전화 인증 */
  const [phone, setPhone] = useState('');
  const [verCode, setVerCode] = useState('');
  const [verTimer, setVerTimer] = useState(0);
  const [verSending, setVerSending] = useState(false);
  const [verSent, setVerSent] = useState(false);
  const [verVerifying, setVerVerifying] = useState(false);
  const [verVerified, setVerVerified] = useState(false);

  const [error, setError] = useState('');

  /* 인증번호 카운트다운 */
  useEffect(() => {
    if (verTimer <= 0) return;
    const id = setInterval(() => setVerTimer((t) => t - 1), 1000);
    return () => clearInterval(id);
  }, [verTimer]);

  const formatTimer = (s: number) => `${String(Math.floor(s / 60)).padStart(2, '0')}:${String(s % 60).padStart(2, '0')}`;

  /* userId 입력 디바운스 — 500ms 후 백엔드에 중복 검사 (GET /v1/auth/check-duplicate) */
  useEffect(() => {
    const trimmed = userId.trim();
    if (!trimmed || trimmed.length < 4) {
      setIdStatus('idle');
      return;
    }
    setIdStatus('checking');
    let cancelled = false;
    const t = setTimeout(() => {
      authApi
        .checkIdDuplicate(trimmed)
        .then((res) => {
          if (cancelled) return;
          setIdStatus(res.data.duplicate ? 'taken' : 'available');
        })
        .catch((err) => {
          if (cancelled) return;
          // 백엔드 미가용/에러 시 fail-open (사용 가능) — 콘솔에만 기록
          console.warn('[checkIdDuplicate] 실패, 사용 가능으로 처리:', err);
          setIdStatus('available');
        });
    }, 500);
    return () => {
      cancelled = true;
      clearTimeout(t);
    };
  }, [userId]);

  const [submitting, setSubmitting] = useState(false);

  const handleNext = async () => {
    setError('');
    if (step === 1) {
      if (!selectedRole) return;
      setStep(2);
    } else if (step === 2) {
      if (!requiredOk) {
        setError('필수 약관에 동의해주세요.');
        return;
      }
      setStep(3);
    } else if (step === 3) {
      if (!name || !userId || !email || !password || !confirmPw) {
        setError('모든 항목을 입력해주세요.');
        return;
      }
      if (idStatus !== 'available') {
        setError('사용 가능한 아이디를 입력해주세요.');
        return;
      }
      if (password !== confirmPw) {
        setError('비밀번호가 일치하지 않습니다.');
        return;
      }
      setStep(4);
    } else if (step === 4) {
      if (!zipcode || !mainAddress) {
        setError('주소를 입력해주세요.');
        return;
      }
      setStep(5);
    } else {
      // Step 5 — 최종 회원가입 처리 (휴대전화 인증 검증 + signUp API 호출)
      if (!phone) {
        setError('휴대전화 번호를 입력해주세요.');
        return;
      }
      if (!verVerified) {
        setError('인증번호 확인을 완료해주세요.');
        return;
      }
      try {
        setSubmitting(true);
        const res = await authApi.signUp({
          name,
          idUser: userId,
          email,
          password,
          role: selectedRole || 'fc',
          phone: phone.replace(/\D/g, ''),
          zipcode,
          mainAddress,
          detailAddress: detailAddress || undefined,
        });
        if (!res.data.result) {
          setError(res.data.message || '회원가입에 실패했습니다.');
          return;
        }
        setStep(6);
      } catch (e: any) {
        setError(e?.response?.data?.message || '회원가입 중 오류가 발생했습니다.');
      } finally {
        setSubmitting(false);
      }
    }
  };

  const handleSendCode = async () => {
    setError('');
    const digits = phone.replace(/\D/g, '');
    if (digits.length < 10) {
      setError('휴대전화 번호를 정확히 입력해주세요.');
      return;
    }
    if (verTimer > 0) return;
    try {
      setVerSending(true);
      const res = await authApi.sendSms(digits);
      if (!res.data.result) {
        setError(res.data.message || '인증번호 발송에 실패했습니다.');
        return;
      }
      setVerSent(true);
      setVerTimer(179);
      setVerCode('');
      setVerVerified(false);
    } catch (e: any) {
      setError(e?.response?.data?.message || '인증번호 발송 중 오류가 발생했습니다.');
    } finally {
      setVerSending(false);
    }
  };

  const handleVerifyCode = async () => {
    setError('');
    const digits = phone.replace(/\D/g, '');
    if (!verCode || verCode.length < 4) {
      setError('인증번호를 정확히 입력해주세요.');
      return;
    }
    try {
      setVerVerifying(true);
      const res = await authApi.verifySms(digits, verCode);
      if (!res.data.result) {
        setError(res.data.message || '인증번호가 일치하지 않습니다.');
        return;
      }
      setVerVerified(true);
      setVerTimer(0);
    } catch (e: any) {
      setError(e?.response?.data?.message || '인증번호 검증 중 오류가 발생했습니다.');
    } finally {
      setVerVerifying(false);
    }
  };

  const handleBack = () => {
    if (step === 1) navigate('/');
    else setStep(step - 1);
  };

  const toggleTerm = (key: string) =>
    setAgreed((prev) => ({ ...prev, [key]: !prev[key] }));

  const toggleAll = () => {
    const next = !allChecked;
    setAgreed({ service: next, privacy: next, marketing: next });
  };

  const pwMismatch = confirmPw.length > 0 && password !== confirmPw;
  const step3Valid =
    !!name.trim() &&
    !!userId.trim() &&
    idStatus === 'available' &&
    !!email.trim() &&
    password.length > 0 &&
    confirmPw.length > 0 &&
    password === confirmPw;
  const step4Valid = !!zipcode && !!mainAddress;
  const step5Valid = !!phone && verVerified;

  return (
    <div className="auth-page">
      <div className="auth-visual">
        <div className="auth-visual-content">
          <img src="/logo.svg" alt="ROOT" className="auth-visual-logo" />
          <div className="auth-visual-line" />
          <p className="auth-visual-tagline">System beyond Technology</p>
        </div>
        <div className="auth-visual-bg" />

        {/* 회사 정보 (토스페이먼츠 가맹점 심사용 — 사업자등록증 기준) */}
        <div className="login-company">
          <div className="login-company-name">주식회사 에스비티 (SBT)</div>
          <div className="login-company-row"><span>대표자</span><span>황옥이</span></div>
          <div className="login-company-row"><span>사업자등록번호</span><span>487-87-03466</span></div>
          <div className="login-company-row"><span>통신판매업신고</span><span>제 2026-서울금천-1321 호</span></div>
          <div className="login-company-row"><span>주소</span><span>서울특별시 금천구 벚꽃로 298</span></div>
        </div>
      </div>

      <div className="auth-body">
        <header className="signup-header">
          <button className="fa-back" onClick={handleBack} aria-label="뒤로 가기">
            <span className="material-symbols-rounded">arrow_back</span>
          </button>
          <img
            src={theme === 'light' ? '/logo-light.svg' : '/logo.svg'}
            alt="ROOT"
            className="fa-logo"
          />
        </header>

        <div className="signup-card">
          {/* Step 1: 유형 선택 */}
          {step === 1 && (
            <>
              <h1 className="signup-title">회원가입을 환영합니다.</h1>
              <p className="signup-desc">
                본인 인증을 위한 본인 명의 휴대폰을 준비하시고,<br />
                ROOT 회원가입을 진행해주세요.
              </p>
              <div className="signup-role-list">
                {ROLE_OPTIONS.map((opt) => (
                  <button
                    type="button"
                    key={opt.value}
                    className={`signup-role-card${selectedRole === opt.value ? ' selected' : ''}`}
                    onClick={() => setSelectedRole(opt.value)}
                  >
                    <span className="signup-role-radio">
                      <span className="signup-role-radio-inner" />
                    </span>
                    <div className="signup-role-info">
                      <div className="signup-role-label">{opt.label}</div>
                      <div className="signup-role-desc">{opt.desc}</div>
                    </div>
                  </button>
                ))}
              </div>
              <button className="fa-btn signup-btn-primary" onClick={handleNext} disabled={!selectedRole}>
                가입 시작 →
              </button>
            </>
          )}

          {/* Step 2: 이용약관 */}
          {step === 2 && (
            <>
              <h1 className="signup-title signup-title--solo">이용약관에 동의해주세요.</h1>
              <div className="signup-terms">
                <label className="signup-term signup-term--all">
                  <input type="checkbox" className="signup-check" checked={allChecked} onChange={toggleAll} />
                  <span className="signup-term-label">전체동의</span>
                </label>
                <div className="signup-term-list">
                  {TERMS.map((t) => (
                    <label key={t.key} className="signup-term">
                      <input
                        type="checkbox"
                        className="signup-check"
                        checked={agreed[t.key]}
                        onChange={() => toggleTerm(t.key)}
                      />
                      <span className="signup-term-label">
                        {t.label} ({t.required ? '필수' : '선택'})
                      </span>
                      <button type="button" className="signup-term-view">
                        보기
                        <span className="material-symbols-rounded">chevron_right</span>
                      </button>
                    </label>
                  ))}
                </div>
              </div>
              {error && <div className="signup-error">{error}</div>}
              <div className="signup-actions">
                <button className="signup-btn-secondary" onClick={() => setStep(1)}>처음으로</button>
                <button className="signup-btn-primary" onClick={handleNext} disabled={!requiredOk}>다음 단계로</button>
              </div>
            </>
          )}

          {/* Step 3: 정보 입력 */}
          {step === 3 && (
            <>
              <h1 className="signup-title signup-title--solo">가입 정보를 입력해 주세요.</h1>

              <div className="fa-field">
                <div className="fa-input-wrap">
                  <input
                    id="su-name"
                    className="fa-input"
                    type="text"
                    value={name}
                    onChange={(e) => setName(e.target.value)}
                    placeholder=" "
                  />
                  <label htmlFor="su-name" className="fa-input-label">이름</label>
                  {name && (
                    <button type="button" className="fa-input-clear" onClick={() => setName('')}>
                      <span className="material-symbols-rounded">cancel</span>
                    </button>
                  )}
                </div>
              </div>

              <div className="fa-field">
                <div className="fa-input-wrap">
                  <input
                    id="su-id"
                    className="fa-input"
                    type="text"
                    value={userId}
                    onChange={(e) => setUserId(e.target.value)}
                    placeholder=" "
                  />
                  <label htmlFor="su-id" className="fa-input-label">아이디</label>
                  {userId && (
                    <button type="button" className="fa-input-clear" onClick={() => setUserId('')}>
                      <span className="material-symbols-rounded">cancel</span>
                    </button>
                  )}
                </div>
                {idStatus === 'checking' && <p className="signup-hint signup-hint--muted">확인 중...</p>}
                {idStatus === 'available' && <p className="signup-hint signup-hint--ok">사용 가능한 아이디입니다.</p>}
                {idStatus === 'taken' && <p className="signup-hint signup-hint--err">이미 사용 중인 아이디입니다.</p>}
              </div>

              <div className="fa-field">
                <div className="fa-input-wrap">
                  <input
                    id="su-email"
                    className="fa-input"
                    type="email"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    placeholder=" "
                  />
                  <label htmlFor="su-email" className="fa-input-label">이메일</label>
                  {email && (
                    <button type="button" className="fa-input-clear" onClick={() => setEmail('')}>
                      <span className="material-symbols-rounded">cancel</span>
                    </button>
                  )}
                </div>
              </div>

              <div className="fa-field">
                <div className="fa-input-wrap fa-input-wrap--floating fa-input-wrap--pw">
                  <input
                    id="su-pw"
                    className="fa-input"
                    type={showPw ? 'text' : 'password'}
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    placeholder="8자 이상 비밀번호 (영문, 숫자, 특수문자)"
                  />
                  <label htmlFor="su-pw" className="fa-input-label">비밀번호</label>
                  {password && (
                    <>
                      <button
                        type="button"
                        className="fa-input-pw-toggle"
                        onClick={() => setShowPw((v) => !v)}
                        aria-label={showPw ? '비밀번호 숨기기' : '비밀번호 보기'}
                      >
                        <span className="material-symbols-rounded">
                          {showPw ? 'visibility_off' : 'visibility'}
                        </span>
                      </button>
                      <button type="button" className="fa-input-clear" onClick={() => setPassword('')}>
                        <span className="material-symbols-rounded">cancel</span>
                      </button>
                    </>
                  )}
                </div>
                <PasswordStrengthGauge password={password} />
              </div>

              <div className="fa-field">
                <div className={`fa-input-wrap fa-input-wrap--floating fa-input-wrap--pw${pwMismatch ? ' error' : ''}`}>
                  <input
                    id="su-pw-confirm"
                    className="fa-input"
                    type={showConfirmPw ? 'text' : 'password'}
                    value={confirmPw}
                    onChange={(e) => setConfirmPw(e.target.value)}
                    placeholder="비밀번호를 다시 입력해 주세요"
                  />
                  <label htmlFor="su-pw-confirm" className="fa-input-label">비밀번호 재입력</label>
                  {confirmPw && (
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
                      <button type="button" className="fa-input-clear" onClick={() => setConfirmPw('')}>
                        <span className="material-symbols-rounded">cancel</span>
                      </button>
                    </>
                  )}
                </div>
                {pwMismatch && <span className="fa-field-error">입력한 비밀번호가 일치하지 않습니다.</span>}
              </div>

              {error && <div className="signup-error">{error}</div>}
              <div className="signup-actions">
                <button className="signup-btn-secondary" onClick={() => setStep(2)}>이전으로</button>
                <button className="signup-btn-primary" onClick={handleNext} disabled={!step3Valid}>다음 단계로</button>
              </div>
            </>
          )}

          {/* Step 4: 주소 */}
          {step === 4 && (
            <>
              <h1 className="signup-title signup-title--solo">주소를 입력해 주세요.</h1>

              <div className="fa-field">
                <div className="signup-zip-row">
                  <div className={`signup-static${zipcode ? ' signup-static--filled' : ''}`}>
                    {zipcode ? (
                      <>
                        <span className="signup-static-label">우편번호 검색</span>
                        <span className="signup-static-value">{zipcode}</span>
                      </>
                    ) : (
                      <span className="signup-static-placeholder">우편번호 검색</span>
                    )}
                  </div>
                  <button
                    type="button"
                    className="signup-btn-secondary signup-zip-btn"
                    onClick={() => setAddressModalOpen(true)}
                  >
                    검색
                  </button>
                </div>
              </div>

              <div className="fa-field">
                <div className={`signup-static${mainAddress ? ' signup-static--filled' : ''}`}>
                  {mainAddress ? (
                    <>
                      <span className="signup-static-label">기본주소</span>
                      <span className="signup-static-value">{mainAddress}</span>
                    </>
                  ) : (
                    <span className="signup-static-placeholder">기본주소</span>
                  )}
                </div>
              </div>

              <div className="fa-field">
                <div className="fa-input-wrap">
                  <input
                    id="su-addr-detail"
                    className="fa-input"
                    type="text"
                    value={detailAddress}
                    onChange={(e) => setDetailAddress(e.target.value)}
                    placeholder=" "
                  />
                  <label htmlFor="su-addr-detail" className="fa-input-label">상세주소 (선택)</label>
                  {detailAddress && (
                    <button type="button" className="fa-input-clear" onClick={() => setDetailAddress('')}>
                      <span className="material-symbols-rounded">cancel</span>
                    </button>
                  )}
                </div>
              </div>

              {error && <div className="signup-error">{error}</div>}
              <div className="signup-actions">
                <button className="signup-btn-secondary" onClick={() => setStep(3)}>이전으로</button>
                <button className="signup-btn-primary" onClick={handleNext} disabled={!step4Valid}>다음 단계로</button>
              </div>
            </>
          )}

          {/* Step 5: 휴대전화 인증 */}
          {step === 5 && (
            <>
              <h1 className="signup-title signup-title--solo">휴대전화 번호를<br />인증해 주세요.</h1>

              <div className="fa-field">
                <div className="signup-phone-row">
                  <div className="fa-input-wrap" style={{ flex: 1 }}>
                    <input
                      id="su-phone"
                      className="fa-input"
                      type="tel"
                      value={phone}
                      onChange={(e) => {
                        setPhone(e.target.value);
                        // 폰 번호가 바뀌면 이전 인증은 무효 — 인증요청부터 다시
                        if (verSent || verVerified) {
                          setVerSent(false);
                          setVerVerified(false);
                          setVerCode('');
                          setVerTimer(0);
                        }
                      }}
                      placeholder=" "
                    />
                    <label htmlFor="su-phone" className="fa-input-label">휴대전화 번호</label>
                    {phone && (
                      <button
                        type="button"
                        className="fa-input-clear"
                        onClick={() => {
                          setPhone('');
                          setVerSent(false);
                          setVerVerified(false);
                          setVerCode('');
                          setVerTimer(0);
                        }}
                      >
                        <span className="material-symbols-rounded">cancel</span>
                      </button>
                    )}
                  </div>
                  <button
                    type="button"
                    className="signup-btn-secondary signup-zip-btn"
                    onClick={handleSendCode}
                    disabled={verSending || verTimer > 0 || !phone}
                  >
                    인증요청
                  </button>
                </div>
              </div>

              {verSent && (
                <div className="fa-field">
                  <div className="signup-phone-row">
                    <div className="fa-input-wrap" style={{ flex: 1 }}>
                      <input
                        id="su-vercode"
                        className="fa-input"
                        type="text"
                        value={verCode}
                        onChange={(e) => { setVerCode(e.target.value); if (verVerified) setVerVerified(false); }}
                        placeholder=" "
                        maxLength={6}
                        disabled={verVerified}
                      />
                      <label htmlFor="su-vercode" className="fa-input-label">인증번호</label>
                      {verCode && !verVerified && (
                        <button type="button" className="fa-input-clear" onClick={() => setVerCode('')}>
                          <span className="material-symbols-rounded">cancel</span>
                        </button>
                      )}
                    </div>
                    <button
                      type="button"
                      className="signup-btn-secondary signup-zip-btn"
                      onClick={handleVerifyCode}
                      disabled={verVerifying || verVerified || !verCode}
                    >
                      {verVerified ? '확인완료' : verVerifying ? '확인중' : '확인'}
                    </button>
                  </div>
                  {!verVerified && (
                    <div className="fa-timer-row">
                      <button type="button" className="fa-resend" onClick={handleSendCode}>인증번호 재전송</button>
                      {verTimer > 0 && <span className="fa-timer">{formatTimer(verTimer)}</span>}
                    </div>
                  )}
                </div>
              )}

              {error && <div className="signup-error">{error}</div>}
              <div className="signup-actions">
                <button className="signup-btn-secondary" onClick={() => setStep(4)}>이전으로</button>
                <button className="signup-btn-primary" onClick={handleNext} disabled={!step5Valid || submitting}>
                  {submitting ? '가입 중...' : '가입하기'}
                </button>
              </div>
            </>
          )}

          {/* Step 6: 가입 완료 — 결제 완료(.fcpay-check-circle)와 동일한 체크 원 사용 */}
          {step === 6 && (
            <div className="fa-result">
              <div className="fa-result-icon">
                <svg width="45" height="45" viewBox="0 0 24 24" fill="none">
                  <path d="M5 12l5 5 9-9" stroke="#FFFFFF" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" />
                </svg>
              </div>
              <h2 className="fa-result-title">회원가입을 환영합니다.</h2>
              <p className="signup-complete-desc">
                ROOT 가입이 성공적으로 완료되었습니다!<br />
                로그인 후 서비스를 이용해주세요.
              </p>
              <button className="fa-btn signup-btn-full" onClick={() => navigate('/')}>로그인하기</button>
            </div>
          )}
        </div>
      </div>

      <AddressSearchModal
        open={addressModalOpen}
        onClose={() => setAddressModalOpen(false)}
        onSelect={(item) => {
          if (item.zipNo) setZipcode(item.zipNo);
          if (item.roadAddr) setMainAddress(item.roadAddr);
          setAddressModalOpen(false);
        }}
      />
    </div>
  );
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
