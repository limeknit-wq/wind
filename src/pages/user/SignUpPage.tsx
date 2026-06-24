import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useThemeContext } from '../../contexts/ThemeContext';
import { authApi } from '../../api/auth';
import AddressSearchModal from '../../components/fc/maps/AddressSearchModal';
import { pdf } from '@react-pdf/renderer';
import SignatureCanvas from '../../components/shared/SignatureCanvas';
import SignupSignedDocPdf from '../../components/shared/SignupSignedDocPdf';
import {
  CONSENT_ITEMS,
  SAFETY_CHECK_ITEMS,
  TERMS_VERSION,
  PLEDGE_DOC,
  MARKETING_DOC,
} from '../../constants/signupTerms';

/** Blob → base64 dataURL */
function blobToBase64(blob: Blob): Promise<string> {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onloadend = () => resolve(reader.result as string);
    reader.onerror = reject;
    reader.readAsDataURL(blob);
  });
}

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

export default function SignUpPage() {
  const navigate = useNavigate();
  const { theme } = useThemeContext();
  const [step, setStep] = useState(1);

  /* Step 1: 약관 동의 */
  const [agreed, setAgreed] = useState<Record<string, boolean>>(
    Object.fromEntries(CONSENT_ITEMS.map((t) => [t.key, false])),
  );
  const allChecked = CONSENT_ITEMS.every((t) => agreed[t.key]);
  const requiredOk = CONSENT_ITEMS.filter((t) => t.required).every((t) => agreed[t.key]);

  /* Step 2: 기본 정보 */
  const [name, setName] = useState('');
  const [userId, setUserId] = useState('');
  const [idStatus, setIdStatus] = useState<'idle' | 'checking' | 'available' | 'taken'>('idle');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [confirmPw, setConfirmPw] = useState('');
  const [showPw, setShowPw] = useState(false);
  const [showConfirmPw, setShowConfirmPw] = useState(false);
  const [birthDate, setBirthDate] = useState(''); // YYYY-MM-DD
  const [recruitCode, setRecruitCode] = useState('');

  /* Step 3: 주소 */
  const [zipcode, setZipcode] = useState('');
  const [mainAddress, setMainAddress] = useState('');
  const [detailAddress, setDetailAddress] = useState('');
  const [addressModalOpen, setAddressModalOpen] = useState(false);

  /* Step 4: 휴대전화 인증 */
  const [phone, setPhone] = useState('');
  const [verCode, setVerCode] = useState('');
  const [verTimer, setVerTimer] = useState(0);
  const [verSending, setVerSending] = useState(false);
  const [verSent, setVerSent] = useState(false);
  const [verVerifying, setVerVerifying] = useState(false);
  const [verVerified, setVerVerified] = useState(false);

  /* Step 5: FC 서약·약정 — 문서별로 (전문 확인 + 동의 + 서명) 완료해야 체크됨 */
  const [safety, setSafety] = useState<Record<string, boolean>>(
    Object.fromEntries(SAFETY_CHECK_ITEMS.map((s) => [s.key, false])),
  );
  const allSafetyChecked = SAFETY_CHECK_ITEMS.every((s) => safety[s.key]);
  const [pledgeAgree, setPledgeAgree] = useState(false);
  const [marketingAgree, setMarketingAgree] = useState(false);
  const [pledgeSig, setPledgeSig] = useState<string | null>(null);
  const [marketingSig, setMarketingSig] = useState<string | null>(null);
  const [openDoc, setOpenDoc] = useState<'pledge' | 'marketing' | null>(null);

  // 각 문서 "완료" = 동의 + 서명(+ 서약서는 안전조치 6개) 모두 충족
  const pledgeDone = allSafetyChecked && pledgeAgree && !!pledgeSig;
  const marketingDone = marketingAgree && !!marketingSig;
  const activeDoc = openDoc === 'pledge' ? PLEDGE_DOC : openDoc === 'marketing' ? MARKETING_DOC : null;

  // 서약일자/약정일자 = 오늘 (로컬 기준 YYYY-MM-DD)
  const todayStr = (() => {
    const d = new Date();
    const p = (n: number) => String(n).padStart(2, '0');
    return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`;
  })();

  /* 약관 전문 보기 모달 */
  const [docModal, setDocModal] = useState<{ title: string; text: string } | null>(null);

  const [error, setError] = useState('');
  const [submitting, setSubmitting] = useState(false);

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
          console.warn('[checkIdDuplicate] 실패, 사용 가능으로 처리:', err);
          setIdStatus('available');
        });
    }, 500);
    return () => {
      cancelled = true;
      clearTimeout(t);
    };
  }, [userId]);

  const pwMismatch = confirmPw.length > 0 && password !== confirmPw;
  const step2Valid =
    !!name.trim() &&
    !!userId.trim() &&
    idStatus === 'available' &&
    !!email.trim() &&
    password.length > 0 &&
    confirmPw.length > 0 &&
    password === confirmPw &&
    !!birthDate &&
    !!recruitCode.trim();
  const step3Valid = !!zipcode && !!mainAddress;
  const step4Valid = !!phone && verVerified;
  const step5Valid = pledgeDone && marketingDone;

  const submitSignUp = async () => {
    try {
      setSubmitting(true);

      // 서약서/약정서 완성본 PDF 생성(전문+식별+체크+서명). 실패해도 가입은 진행(베스트에포트)
      let signaturePledgePdf: string | undefined;
      let signatureMarketingPdf: string | undefined;
      try {
        const ident = (dateLabel: string) => ({
          name, birthDate: birthDate.replace(/\D/g, ''), recruitCode: recruitCode.trim(),
          phone: phone.replace(/\D/g, ''), date: todayStr, dateLabel,
        });
        if (pledgeSig) {
          const blob = await pdf(
            <SignupSignedDocPdf docType="pledge" identity={ident(PLEDGE_DOC.dateLabel)} safety={safety} signature={pledgeSig} />,
          ).toBlob();
          signaturePledgePdf = await blobToBase64(blob);
        }
        if (marketingSig) {
          const blob = await pdf(
            <SignupSignedDocPdf docType="marketing" identity={ident(MARKETING_DOC.dateLabel)} signature={marketingSig} />,
          ).toBlob();
          signatureMarketingPdf = await blobToBase64(blob);
        }
      } catch (e) {
        console.warn('[signup] 서명 PDF 생성 실패 — PDF 없이 진행', e);
      }

      const res = await authApi.signUp({
        name,
        idUser: userId,
        email,
        password,
        role: 'fc',
        phone: phone.replace(/\D/g, ''),
        zipcode,
        mainAddress,
        detailAddress: detailAddress || undefined,
        birthDate: birthDate.replace(/\D/g, ''),
        recruitCode: recruitCode.trim(),
        termsVersion: TERMS_VERSION,
        agreeService: agreed.service ? 'Y' : 'N',
        agreePrivacy: agreed.privacy ? 'Y' : 'N',
        agreeMarketing: agreed.marketing ? 'Y' : 'N',
        agreePledge: pledgeDone ? 'Y' : 'N',
        agreeMarketingInfo: marketingDone ? 'Y' : 'N',
        safetyChecks: JSON.stringify(safety),
        signaturePledge: pledgeSig || undefined,
        signatureMarketing: marketingSig || undefined,
        signaturePledgePdf,
        signatureMarketingPdf,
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
  };

  const handleNext = async () => {
    setError('');
    if (step === 1) {
      if (!requiredOk) {
        setError('필수 약관에 동의해주세요.');
        return;
      }
      setStep(2);
    } else if (step === 2) {
      if (!name || !userId || !email || !password || !confirmPw || !birthDate || !recruitCode.trim()) {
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
      setStep(3);
    } else if (step === 3) {
      if (!zipcode || !mainAddress) {
        setError('주소를 입력해주세요.');
        return;
      }
      setStep(4);
    } else if (step === 4) {
      if (!phone) {
        setError('휴대전화 번호를 입력해주세요.');
        return;
      }
      if (!verVerified) {
        setError('인증번호 확인을 완료해주세요.');
        return;
      }
      setStep(5);
    } else if (step === 5) {
      if (!pledgeDone) {
        setError('개인정보보호 서약서를 열어 동의·서명을 완료해주세요.');
        return;
      }
      if (!marketingDone) {
        setError('마케팅 동의 정보 이용·제공 약정서를 열어 동의·서명을 완료해주세요.');
        return;
      }
      await submitSignUp();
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

  const toggleTerm = (key: string) => setAgreed((prev) => ({ ...prev, [key]: !prev[key] }));
  const toggleAll = () => {
    const next = !allChecked;
    setAgreed(Object.fromEntries(CONSENT_ITEMS.map((t) => [t.key, next])));
  };
  const toggleSafety = (key: string) => setSafety((prev) => ({ ...prev, [key]: !prev[key] }));
  const toggleAllSafety = () => {
    const next = !allSafetyChecked;
    setSafety(Object.fromEntries(SAFETY_CHECK_ITEMS.map((s) => [s.key, next])));
  };

  const birthDisplay = birthDate ? birthDate : '미입력';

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
          {/* Step 1: 약관 동의 */}
          {step === 1 && (
            <>
              <h1 className="signup-title">회원가입을 환영합니다.</h1>
              <p className="signup-desc">
                ROOT는 보험설계사(FC) 전용 서비스입니다.<br />
                약관에 동의하고 가입을 진행해주세요.
              </p>
              <div className="signup-terms">
                <label className="signup-term signup-term--all">
                  <input type="checkbox" className="signup-check" checked={allChecked} onChange={toggleAll} />
                  <span className="signup-term-label">전체동의</span>
                </label>
                <div className="signup-term-list">
                  {CONSENT_ITEMS.map((t) => (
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
                      <button
                        type="button"
                        className="signup-term-view"
                        onClick={() => setDocModal({ title: t.label, text: t.text })}
                      >
                        보기
                        <span className="material-symbols-rounded">chevron_right</span>
                      </button>
                    </label>
                  ))}
                </div>
              </div>
              {error && <div className="signup-error">{error}</div>}
              <div className="signup-actions">
                <button className="signup-btn-secondary" onClick={() => navigate('/')}>처음으로</button>
                <button className="signup-btn-primary" onClick={handleNext} disabled={!requiredOk}>다음 단계로</button>
              </div>
            </>
          )}

          {/* Step 2: 기본 정보 입력 */}
          {step === 2 && (
            <>
              <h1 className="signup-title signup-title--solo">가입 정보를 입력해 주세요.</h1>

              <div className="fa-field">
                <div className="fa-input-wrap">
                  <input id="su-name" className="fa-input" type="text" value={name}
                    onChange={(e) => setName(e.target.value)} placeholder=" " />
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
                  <input id="su-id" className="fa-input" type="text" value={userId}
                    onChange={(e) => setUserId(e.target.value)} placeholder=" " />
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
                  <input id="su-email" className="fa-input" type="email" value={email}
                    onChange={(e) => setEmail(e.target.value)} placeholder=" " />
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
                  <input id="su-pw" className="fa-input" type={showPw ? 'text' : 'password'} value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    placeholder="8자 이상 비밀번호 (영문, 숫자, 특수문자)" />
                  <label htmlFor="su-pw" className="fa-input-label">비밀번호</label>
                  {password && (
                    <>
                      <button type="button" className="fa-input-pw-toggle" onClick={() => setShowPw((v) => !v)}
                        aria-label={showPw ? '비밀번호 숨기기' : '비밀번호 보기'}>
                        <span className="material-symbols-rounded">{showPw ? 'visibility_off' : 'visibility'}</span>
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
                  <input id="su-pw-confirm" className="fa-input" type={showConfirmPw ? 'text' : 'password'}
                    value={confirmPw} onChange={(e) => setConfirmPw(e.target.value)}
                    placeholder="비밀번호를 다시 입력해 주세요" />
                  <label htmlFor="su-pw-confirm" className="fa-input-label">비밀번호 재입력</label>
                  {confirmPw && (
                    <>
                      <button type="button" className="fa-input-pw-toggle" onClick={() => setShowConfirmPw((v) => !v)}
                        aria-label={showConfirmPw ? '비밀번호 숨기기' : '비밀번호 보기'}>
                        <span className="material-symbols-rounded">{showConfirmPw ? 'visibility_off' : 'visibility'}</span>
                      </button>
                      <button type="button" className="fa-input-clear" onClick={() => setConfirmPw('')}>
                        <span className="material-symbols-rounded">cancel</span>
                      </button>
                    </>
                  )}
                </div>
                {pwMismatch && <span className="fa-field-error">입력한 비밀번호가 일치하지 않습니다.</span>}
              </div>

              {/* 생년월일 — 달력 아이콘 제거(CSS), 빈 상태 글자색 muted(CSS) */}
              <div className="fa-field">
                <div className="fa-input-wrap fa-input-wrap--floating">
                  <input id="su-birth" className={`fa-input signup-birth${birthDate ? '' : ' signup-birth--empty'}`}
                    type="date" value={birthDate} onChange={(e) => setBirthDate(e.target.value)}
                    placeholder=" " max="9999-12-31" />
                  <label htmlFor="su-birth" className="fa-input-label">생년월일</label>
                </div>
              </div>

              {/* 위촉코드 */}
              <div className="fa-field">
                <div className="fa-input-wrap">
                  <input id="su-recruit" className="fa-input" type="text" value={recruitCode}
                    onChange={(e) => setRecruitCode(e.target.value)} placeholder=" " />
                  <label htmlFor="su-recruit" className="fa-input-label">위촉코드</label>
                  {recruitCode && (
                    <button type="button" className="fa-input-clear" onClick={() => setRecruitCode('')}>
                      <span className="material-symbols-rounded">cancel</span>
                    </button>
                  )}
                </div>
              </div>

              {error && <div className="signup-error">{error}</div>}
              <div className="signup-actions">
                <button className="signup-btn-secondary" onClick={() => setStep(1)}>이전으로</button>
                <button className="signup-btn-primary" onClick={handleNext} disabled={!step2Valid}>다음 단계로</button>
              </div>
            </>
          )}

          {/* Step 3: 주소 */}
          {step === 3 && (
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
                  <button type="button" className="signup-btn-secondary signup-zip-btn" onClick={() => setAddressModalOpen(true)}>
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
                  <input id="su-addr-detail" className="fa-input" type="text" value={detailAddress}
                    onChange={(e) => setDetailAddress(e.target.value)} placeholder=" " />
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
                <button className="signup-btn-secondary" onClick={() => setStep(2)}>이전으로</button>
                <button className="signup-btn-primary" onClick={handleNext} disabled={!step3Valid}>다음 단계로</button>
              </div>
            </>
          )}

          {/* Step 4: 휴대전화 인증 */}
          {step === 4 && (
            <>
              <h1 className="signup-title signup-title--solo">휴대전화 번호를<br />인증해 주세요.</h1>

              <div className="fa-field">
                <div className="signup-phone-row">
                  <div className="fa-input-wrap" style={{ flex: 1 }}>
                    <input id="su-phone" className="fa-input" type="tel" value={phone}
                      onChange={(e) => {
                        setPhone(e.target.value);
                        if (verSent || verVerified) {
                          setVerSent(false); setVerVerified(false); setVerCode(''); setVerTimer(0);
                        }
                      }}
                      placeholder=" " />
                    <label htmlFor="su-phone" className="fa-input-label">휴대전화 번호</label>
                    {phone && (
                      <button type="button" className="fa-input-clear"
                        onClick={() => { setPhone(''); setVerSent(false); setVerVerified(false); setVerCode(''); setVerTimer(0); }}>
                        <span className="material-symbols-rounded">cancel</span>
                      </button>
                    )}
                  </div>
                  <button type="button" className="signup-btn-secondary signup-zip-btn"
                    onClick={handleSendCode} disabled={verSending || verTimer > 0 || !phone}>
                    인증요청
                  </button>
                </div>
              </div>

              {verSent && (
                <div className="fa-field">
                  <div className="signup-phone-row">
                    <div className="fa-input-wrap" style={{ flex: 1 }}>
                      <input id="su-vercode" className="fa-input" type="text" value={verCode}
                        onChange={(e) => { setVerCode(e.target.value); if (verVerified) setVerVerified(false); }}
                        placeholder=" " maxLength={6} disabled={verVerified} />
                      <label htmlFor="su-vercode" className="fa-input-label">인증번호</label>
                      {verCode && !verVerified && (
                        <button type="button" className="fa-input-clear" onClick={() => setVerCode('')}>
                          <span className="material-symbols-rounded">cancel</span>
                        </button>
                      )}
                    </div>
                    <button type="button" className="signup-btn-secondary signup-zip-btn"
                      onClick={handleVerifyCode} disabled={verVerifying || verVerified || !verCode}>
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
                <button className="signup-btn-secondary" onClick={() => setStep(3)}>이전으로</button>
                <button className="signup-btn-primary" onClick={handleNext} disabled={!step4Valid}>다음 단계로</button>
              </div>
            </>
          )}

          {/* Step 5: FC 서약·약정 — 문서별 행 → 전문 모달에서 동의·서명 완료 */}
          {step === 5 && (
            <>
              <h1 className="signup-title signup-title--solo">서약서·약정서에<br />동의해 주세요.</h1>
              <p className="signup-desc signup-desc--tight">
                각 문서를 열어 내용을 확인하고 동의·서명을 완료해 주세요.
              </p>

              {/* 식별정보 자동 표시 */}
              <div className="signup-ident">
                <div className="signup-ident-row"><span>성명</span><strong>{name || '-'}</strong></div>
                <div className="signup-ident-row"><span>생년월일</span><strong>{birthDisplay}</strong></div>
                <div className="signup-ident-row"><span>위촉코드</span><strong>{recruitCode || '-'}</strong></div>
                <div className="signup-ident-row"><span>연락처</span><strong>{phone || '-'}</strong></div>
              </div>

              {/* 문서별 동의 행 */}
              <div className="signup-agree-list">
                <button type="button" className={`signup-agree-row${pledgeDone ? ' done' : ''}`} onClick={() => setOpenDoc('pledge')}>
                  <span className="material-symbols-rounded signup-agree-row-icon">
                    {pledgeDone ? 'check_circle' : 'radio_button_unchecked'}
                  </span>
                  <span className="signup-agree-row-text">
                    <strong>개인정보보호 서약서</strong>
                    <span className="signup-agree-row-status">{pledgeDone ? '동의·서명 완료' : '내용 확인 및 서명 필요'}</span>
                  </span>
                  <span className="material-symbols-rounded signup-agree-row-arrow">chevron_right</span>
                </button>

                <button type="button" className={`signup-agree-row${marketingDone ? ' done' : ''}`} onClick={() => setOpenDoc('marketing')}>
                  <span className="material-symbols-rounded signup-agree-row-icon">
                    {marketingDone ? 'check_circle' : 'radio_button_unchecked'}
                  </span>
                  <span className="signup-agree-row-text">
                    <strong>마케팅 동의 정보 이용·제공 약정서</strong>
                    <span className="signup-agree-row-status">{marketingDone ? '동의·서명 완료' : '내용 확인 및 서명 필요'}</span>
                  </span>
                  <span className="material-symbols-rounded signup-agree-row-arrow">chevron_right</span>
                </button>
              </div>

              {error && <div className="signup-error">{error}</div>}
              <div className="signup-actions">
                <button className="signup-btn-secondary" onClick={() => setStep(4)}>이전으로</button>
                <button className="signup-btn-primary" onClick={handleNext} disabled={!step5Valid || submitting}>
                  {submitting ? '가입 중...' : '가입하기'}
                </button>
              </div>
            </>
          )}

          {/* Step 6: 가입 완료 */}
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

      {/* 약관 전문 보기 모달 */}
      {docModal && (
        <div className="signup-doc-modal-overlay" onClick={() => setDocModal(null)}>
          <div className="signup-doc-modal" onClick={(e) => e.stopPropagation()}>
            <div className="signup-doc-modal-head">
              <span className="signup-doc-modal-title">{docModal.title}</span>
              <button type="button" className="signup-doc-modal-close" onClick={() => setDocModal(null)} aria-label="닫기">
                <span className="material-symbols-rounded">close</span>
              </button>
            </div>
            <div className="signup-doc-modal-body">
              <ServiceTermsBody text={docModal.text} />
            </div>
          </div>
        </div>
      )}

      {/* FC 서약·약정 동의·서명 모달 (구조화 전문 + 체크 + 데이터 기반 서명란) */}
      {openDoc && activeDoc && (
        <div className="signup-doc-modal-overlay" onClick={() => setOpenDoc(null)}>
          <div className="signup-doc-modal signup-agree-modal" onClick={(e) => e.stopPropagation()}>
            <div className="signup-doc-modal-head">
              <span className="signup-doc-modal-title">{activeDoc.title}</span>
              <button type="button" className="signup-doc-modal-close" onClick={() => setOpenDoc(null)} aria-label="닫기">
                <span className="material-symbols-rounded">close</span>
              </button>
            </div>

            <div className="signup-agree-scroll">
              <div className="signup-doc-meta">
                {activeDoc.meta.map((m, i) => <div key={i}>{m}</div>)}
              </div>

              {openDoc === 'pledge' ? (
                <>
                  <h3 className="signup-doc-h">서약 전문</h3>
                  <p className="signup-doc-p">{PLEDGE_DOC.preamble}</p>

                  <h3 className="signup-doc-h">서약 사항</h3>
                  <ol className="signup-doc-ol">
                    {PLEDGE_DOC.items.map((it, i) => (
                      <li key={i}><strong>{it.label}</strong> — {it.body}</li>
                    ))}
                  </ol>

                  <h3 className="signup-doc-h">안전조치 이행 확약</h3>
                  <p className="signup-doc-note">아래 항목을 확인하고 모두 동의해 주세요. (개인정보의 안전성 확보조치 기준 기반)</p>
                  <div className="signup-checkbox-box">
                    <label className="signup-checkbox-all">
                      <input type="checkbox" className="signup-check" checked={allSafetyChecked} onChange={toggleAllSafety} />
                      <span>안전조치 이행 확약 전체 동의</span>
                    </label>
                    {SAFETY_CHECK_ITEMS.map((s) => (
                      <label key={s.key} className="signup-safety-item">
                        <input type="checkbox" className="signup-check" checked={safety[s.key]} onChange={() => toggleSafety(s.key)} />
                        <span className="signup-safety-text">
                          <strong>{s.label}</strong>
                          <span>{s.desc}</span>
                        </span>
                      </label>
                    ))}
                  </div>

                  <h3 className="signup-doc-h">위반 시 벌칙 고지</h3>
                  <p className="signup-doc-p">{PLEDGE_DOC.penalty}</p>
                </>
              ) : (
                <>
                  <p className="signup-doc-p">{MARKETING_DOC.preamble}</p>
                  <h3 className="signup-doc-h">약정 내용</h3>
                  {MARKETING_DOC.articles.map((a, i) => (
                    <div key={i} className="signup-doc-art">
                      <strong className="signup-doc-art-no">{a.no}</strong>
                      <p className="signup-doc-p">{a.body}</p>
                    </div>
                  ))}
                </>
              )}

              {/* 서약/약정 및 서명 */}
              <h3 className="signup-doc-h">{openDoc === 'pledge' ? '서약 및 서명' : '동의 및 서명'}</h3>
              <p className="signup-doc-p">{activeDoc.consent}</p>

              <div className="signup-ident signup-ident--sign">
                <div className="signup-ident-row"><span>성명</span><strong>{name || '-'}</strong></div>
                <div className="signup-ident-row"><span>생년월일</span><strong>{birthDisplay}</strong></div>
                <div className="signup-ident-row"><span>위촉코드</span><strong>{recruitCode || '-'}</strong></div>
                <div className="signup-ident-row"><span>연락처</span><strong>{phone || '-'}</strong></div>
                <div className="signup-ident-row"><span>{activeDoc.dateLabel}</span><strong>{todayStr}</strong></div>
              </div>

              <label className="signup-term signup-doc-agree">
                <input
                  type="checkbox"
                  className="signup-check"
                  checked={openDoc === 'pledge' ? pledgeAgree : marketingAgree}
                  onChange={() => (openDoc === 'pledge' ? setPledgeAgree((v) => !v) : setMarketingAgree((v) => !v))}
                />
                <span className="signup-term-label">위 내용에 동의하며, 위 정보로 전자서명합니다.</span>
              </label>

              <div className="signup-sig-box">
                <div className="signup-sig-label">전자서명</div>
                <SignatureCanvas
                  initialDataUrl={openDoc === 'pledge' ? pledgeSig : marketingSig}
                  onChange={openDoc === 'pledge' ? setPledgeSig : setMarketingSig}
                />
                <p className="signup-sig-hint">성함을 또박또박 서명해 주세요. 다시 쓰려면 ‘다시 서명’을 누르세요.</p>
              </div>
            </div>

            <div className="signup-agree-foot">
              <button
                type="button"
                className="signup-btn-primary"
                disabled={openDoc === 'pledge' ? !pledgeDone : !marketingDone}
                onClick={() => setOpenDoc(null)}
              >
                동의 및 서명 완료
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}

/**
 * 약관 전문(평문)을 장/조/부칙 구조로 파싱해 스타일링 렌더.
 * - 제N장 / 부칙 → 장 제목(굵게 + 구분선)
 * - 제N조 (...) → 조 제목(굵게)
 * - ①②③… 또는 "1. " 로 시작 → 들여쓰기 항
 * - 제1장 이전 머리말(타이틀·시행일·설계원칙)은 meta 블록으로
 */
function ServiceTermsBody({ text }: { text: string }) {
  const lines = text.split('\n').map((l) => l.trim()).filter(Boolean);
  const firstChapter = lines.findIndex((l) => /^제1장/.test(l));
  const header = firstChapter > 0 ? lines.slice(0, firstChapter) : [];
  const body = firstChapter > 0 ? lines.slice(firstChapter) : lines;

  return (
    <>
      {header.length > 0 && (
        <div className="signup-doc-meta">
          {header.map((l, i) => <div key={i}>{l}</div>)}
        </div>
      )}
      {body.map((l, i) => {
        if (/^제\d+장(\s|$)/.test(l) || /^부\s*칙/.test(l)) {
          return <h3 key={i} className="signup-terms-ch">{l}</h3>;
        }
        if (/^제\d+조\s*[(（]/.test(l)) {
          return <h4 key={i} className="signup-terms-art">{l}</h4>;
        }
        const sub = /^[①-⑳]/.test(l) || /^\d+\.\s/.test(l);
        return <p key={i} className={`signup-doc-p${sub ? ' signup-terms-sub' : ''}`}>{l}</p>;
      })}
    </>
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
          <div className="fa-pw-gauge-fill" style={{ width: widthMap[strength], background: colorMap[strength] }} />
        </div>
        <span className="fa-pw-gauge-label" style={{ color: colorMap[strength] }}>
          {labelMap[strength]}
        </span>
      </div>
      <ul className="fa-pw-criteria">
        {criteria.map(({ ok, label }) => (
          <li key={label} className={ok ? 'met' : ''}>
            <span className="material-symbols-rounded">{ok ? 'check_circle' : 'radio_button_unchecked'}</span>
            {label}
          </li>
        ))}
      </ul>
    </>
  );
}
