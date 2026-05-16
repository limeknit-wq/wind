import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { authApi } from '../../api/auth';

type UserRole = 'admin' | 'fc' | 'general';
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

const ROLE_OPTIONS: { value: UserRole; label: string; desc: string }[] = [
  { value: 'admin', label: '관리자', desc: '조직 및 시스템 설정, 전체 데이터 통계를 관리합니다.' },
  { value: 'fc', label: 'FC', desc: '고객 상담, 계약 현황 및 영업 활동을 관리합니다.' },
  { value: 'general', label: '일반', desc: '개인 정보 확인 및 기본 서비스를 이용합니다.' },
];

export default function SignUpPage() {
  const navigate = useNavigate();
  const [step, setStep] = useState(1);

  /* Step 1 */
  const [selectedRole, setSelectedRole] = useState<UserRole | null>(null);

  /* Step 2 */
  const [name, setName] = useState('');
  const [userId, setUserId] = useState('');
  const [idChecked, setIdChecked] = useState(false);
  const [phoneNo, setPhoneNo] = useState('');
  const [smsCode, setSmsCode] = useState('');
  const [smsSent, setSmsSent] = useState(false);
  const [smsCountdown, setSmsCountdown] = useState(0);
  const [phoneVerified, setPhoneVerified] = useState(false);
  const [smsLoading, setSmsLoading] = useState(false);
  const [smsError, setSmsError] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [confirmPw, setConfirmPw] = useState('');
  const [error, setError] = useState('');

  useEffect(() => {
    if (smsCountdown <= 0) return;
    const t = setTimeout(() => setSmsCountdown((c) => c - 1), 1000);
    return () => clearTimeout(t);
  }, [smsCountdown]);

  const formatCountdown = (s: number) =>
    `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`;

  const formatPhone = (v: string) => {
    const d = v.replace(/\D/g, '').slice(0, 11);
    if (d.length < 4) return d;
    if (d.length < 8) return `${d.slice(0, 3)}-${d.slice(3)}`;
    return `${d.slice(0, 3)}-${d.slice(3, 7)}-${d.slice(7)}`;
  };

  const handleCheckDuplicate = () => {
    if (!userId) return;
    setIdChecked(true);
  };

  const handleSendSms = async () => {
    setSmsError('');
    const digits = phoneNo.replace(/\D/g, '');
    if (digits.length < 10) {
      setSmsError('휴대폰 번호를 정확히 입력해주세요.');
      return;
    }
    if (smsCountdown > 0) return;
    try {
      setSmsLoading(true);
      const res = await authApi.sendSms(digits);
      if (!res.data.result) {
        setSmsError(res.data.message || '인증번호 발송에 실패했습니다.');
        return;
      }
      setSmsSent(true);
      setSmsCountdown(180);
      setSmsCode('');
    } catch (e: any) {
      setSmsError(e?.response?.data?.message || '인증번호 발송 중 오류가 발생했습니다.');
    } finally {
      setSmsLoading(false);
    }
  };

  const handleVerifySms = async () => {
    setSmsError('');
    if (!smsCode) {
      setSmsError('인증번호를 입력해주세요.');
      return;
    }
    try {
      setSmsLoading(true);
      const digits = phoneNo.replace(/\D/g, '');
      const res = await authApi.verifySms(digits, smsCode);
      if (!res.data.result) {
        setSmsError(res.data.message || '인증번호가 일치하지 않습니다.');
        return;
      }
      setPhoneVerified(true);
      setSmsCountdown(0);
    } catch (e: any) {
      setSmsError(e?.response?.data?.message || '인증 중 오류가 발생했습니다.');
    } finally {
      setSmsLoading(false);
    }
  };

  const handleNext = () => {
    if (step === 1) {
      if (!selectedRole) return;
      setStep(2);
      return;
    }

    setError('');
    if (!name || !userId || !email || !password || !confirmPw) {
      setError('모든 항목을 입력해주세요.');
      return;
    }
    if (!idChecked) {
      setError('아이디 중복 확인을 해주세요.');
      return;
    }
    if (!phoneVerified) {
      setError('휴대폰 인증을 완료해주세요.');
      return;
    }
    if (password !== confirmPw) {
      setError('비밀번호가 일치하지 않습니다.');
      return;
    }
    alert('회원가입이 완료되었습니다.');
    navigate('/');
  };

  const pwMismatch = confirmPw.length > 0 && password !== confirmPw;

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
          <button className="auth-back-btn" onClick={() => (step === 1 ? navigate('/') : setStep(1))}>
            <span className="material-symbols-rounded">arrow_back</span>
            {step === 1 ? '로그인으로 돌아가기' : '이전 단계'}
          </button>

          {/* 스텝 표시 */}
          <div className="auth-step-indicator">
            <div className={`auth-step${step >= 1 ? ' active' : ''}`}>
              <div className="auth-step-num">1</div>
              <span className="auth-step-label">유형 선택</span>
            </div>
            <div className="auth-step-divider" />
            <div className={`auth-step${step >= 2 ? ' active' : ''}`}>
              <div className="auth-step-num">2</div>
              <span className="auth-step-label">정보 입력</span>
            </div>
          </div>

          <h1 className="auth-title">
            {step === 1 ? '회원가입을 환영합니다.' : '가입 정보를 입력해 주세요.'}
          </h1>
          <p className="auth-desc">
            {step === 1
              ? '본인 인증을 위한 본인 명의 휴대폰을 준비하시고,\nROOT 회원가입을 진행해주세요.'
              : ''}
          </p>

          {/* Step 1: 회원 유형 선택 */}
          {step === 1 && (
            <>
              <div className="auth-radio-cards">
                {ROLE_OPTIONS.map((opt) => (
                  <div
                    key={opt.value}
                    className={`auth-radio-card${selectedRole === opt.value ? ' selected' : ''}`}
                    onClick={() => setSelectedRole(opt.value)}
                  >
                    <div className="auth-radio-dot">
                      <div className="auth-radio-dot-inner" />
                    </div>
                    <div>
                      <div className="auth-radio-label">{opt.label}</div>
                      <div className="auth-radio-desc">{opt.desc}</div>
                    </div>
                  </div>
                ))}
              </div>
              <button className="auth-btn" onClick={handleNext} disabled={!selectedRole}>
                가입 시작
              </button>
            </>
          )}

          {/* Step 2: 정보 입력 */}
          {step === 2 && (
            <>
              <div className="auth-field">
                <label className="auth-label">이름</label>
                <input
                  className="auth-input"
                  type="text"
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  placeholder="이름을 입력하세요"
                />
              </div>

              <div className="auth-field">
                <label className="auth-label">아이디</label>
                <div className="auth-input-with-btn">
                  <input
                    className="auth-input"
                    type="text"
                    value={userId}
                    onChange={(e) => { setUserId(e.target.value); setIdChecked(false); }}
                    placeholder="아이디를 입력하세요"
                  />
                  <button className="auth-check-btn" onClick={handleCheckDuplicate}>
                    중복확인
                  </button>
                </div>
                {idChecked && (
                  <span className="auth-field-success">사용 가능한 아이디입니다.</span>
                )}
              </div>

              <div className="auth-field">
                <label className="auth-label">휴대폰 번호</label>
                <div className="auth-input-with-btn">
                  <input
                    className="auth-input"
                    type="tel"
                    value={phoneNo}
                    onChange={(e) => {
                      if (phoneVerified) return;
                      setPhoneNo(formatPhone(e.target.value));
                      setSmsSent(false);
                      setSmsError('');
                    }}
                    placeholder="010-0000-0000"
                    disabled={phoneVerified}
                    inputMode="numeric"
                  />
                  <button
                    type="button"
                    className="auth-check-btn"
                    onClick={handleSendSms}
                    disabled={phoneVerified || smsLoading || smsCountdown > 0}
                  >
                    {phoneVerified
                      ? '인증완료'
                      : smsCountdown > 0
                        ? `재발송 ${formatCountdown(smsCountdown)}`
                        : smsSent
                          ? '재발송'
                          : '인증번호 받기'}
                  </button>
                </div>
                {smsSent && !phoneVerified && (
                  <div className="auth-input-with-btn" style={{ marginTop: 8 }}>
                    <input
                      className="auth-input"
                      type="text"
                      value={smsCode}
                      onChange={(e) => {
                        setSmsCode(e.target.value.replace(/\D/g, '').slice(0, 6));
                        setSmsError('');
                      }}
                      placeholder="인증번호 6자리"
                      inputMode="numeric"
                      maxLength={6}
                    />
                    <button
                      type="button"
                      className="auth-check-btn"
                      onClick={handleVerifySms}
                      disabled={smsLoading || smsCode.length < 6}
                    >
                      확인
                    </button>
                  </div>
                )}
                {phoneVerified && (
                  <span className="auth-field-success">인증이 완료되었습니다.</span>
                )}
                {smsError && (
                  <span className="auth-field-error">{smsError}</span>
                )}
              </div>

              <div className="auth-field">
                <label className="auth-label">이메일</label>
                <input
                  className="auth-input"
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="이메일을 입력하세요"
                />
              </div>

              <div className="auth-field">
                <label className="auth-label">비밀번호</label>
                <input
                  className="auth-input"
                  type="password"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="비밀번호 입력"
                />
                <PasswordStrengthGauge password={password} />
              </div>

              <div className="auth-field">
                <label className="auth-label">비밀번호 확인</label>
                <input
                  className={`auth-input${pwMismatch ? ' error' : ''}`}
                  type="password"
                  value={confirmPw}
                  onChange={(e) => setConfirmPw(e.target.value)}
                  placeholder="비밀번호를 다시 입력하세요"
                />
                {pwMismatch && (
                  <span className="auth-field-error">비밀번호가 일치하지 않습니다.</span>
                )}
              </div>

              {error && <div className="auth-error">{error}</div>}

              <div className="auth-btn-group">
                <button className="auth-btn auth-btn-outline" onClick={() => setStep(1)}>
                  이전으로
                </button>
                <button className="auth-btn" onClick={handleNext}>
                  다음 단계로
                </button>
              </div>
            </>
          )}
        </div>
      </div>
    </div>
  );
}
