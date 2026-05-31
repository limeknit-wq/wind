import { useRef, useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { PlannerTopBar, PlannerPageHeader, FcSelect, FcModal, PlannerCustomerPickerModal } from '../../components/fc';
import { plannerApi } from '../../api/100_planner';
import { TrashIcon, PaperclipIcon } from '../../components/shared/icons';
import {
  processNhisBundle,
  type NhisBundleAuthInput,
  type SimpleAuthProvider,
  type Telecom,
} from '../../api/codef';

const BIRTH_MONTHS = Array.from({ length: 12 }, (_, i) => String(i + 1).padStart(2, '0'));
const BIRTH_YEARS = Array.from({ length: 90 }, (_, i) => String(new Date().getFullYear() - i));
function daysIn(year: string, month: string): string[] {
  const days = new Date(Number(year), Number(month), 0).getDate();
  return Array.from({ length: days }, (_, i) => String(i + 1).padStart(2, '0'));
}

export default function PlannerInsuranceDesign() {
  const navigate = useNavigate();
  const [params] = useSearchParams();
  const isAdvanced = params.get('analysis') === 'advanced';
  const [uploadedFiles, setUploadedFiles] = useState<{ name: string; size: string }[]>([]);
  const removeFile = (idx: number) => {
    setUploadedFiles((prev) => prev.filter((_, i) => i !== idx));
  };

  const fileInputRef = useRef<HTMLInputElement>(null);
  const openFilePicker = () => fileInputRef.current?.click();
  const formatSize = (bytes: number) => {
    if (bytes < 1024) return `${bytes}B`;
    if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)}KB`;
    return `${(bytes / (1024 * 1024)).toFixed(1)}MB`;
  };
  const onFilesPicked = (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = Array.from(e.target.files ?? []);
    if (!files.length) return;
    setUploadedFiles((prev) => [...prev, ...files.map((f) => ({ name: f.name, size: formatSize(f.size) }))]);
    e.target.value = '';
  };
  const [name, setName] = useState('');
  const [birth, setBirth] = useState('');
  const [gender, setGender] = useState('');
  const [carrier, setCarrier] = useState('');
  const [phone, setPhone] = useState('');
  const [pickerOpen, setPickerOpen] = useState(false);

  const [birthOpen, setBirthOpen] = useState(false);
  const [authOpen, setAuthOpen] = useState(false);
  const [authMethod, setAuthMethod] = useState<string>('');

  /* NHIS 다건요청 흐름 state.
   *
   * 새 흐름 (가이드 sequential 처리):
   * 1. 모달에서 본인정보+인증사 선택 → "인증 요청" 클릭
   * 2. 모달 즉시 닫고 카드에 "데이터 가져오는 중" + "휴대폰 인증 진행하세요" 안내
   * 3. 백엔드 process endpoint 호출 (30~120초 대기, 백엔드가 사이클 전체 처리)
   * 4. 사용자는 그 사이 휴대폰 PASS 인증 진행 + 보험계약 카드 입력
   * 5. 응답 도착 → 카드 결과 표시 (성공/미인증/실패 분기)
   */
  type HealthStatus = 'idle' | 'success' | 'fetching' | 'error';
  const [healthStatus, setHealthStatus] = useState<HealthStatus>('idle');
  const [healthError, setHealthError] = useState<string | null>(null);
  const [healthSummary, setHealthSummary] = useState<string | null>(null);
  const [authError, setAuthError] = useState<string | null>(null);
  const [authBusy, setAuthBusy] = useState(false);

  const openAuthModal = () => {
    setAuthError(null);
    setAuthOpen(true);
  };

  // 폰 번호 → 숫자만
  const phoneDigits = () => phone.replace(/\D/g, '');
  // 생년월일 YYYY-MM-DD → YYYYMMDD
  const birthDigits = () => birth.replace(/\D/g, '');

  // 사용자 입력 → bundle API input 변환
  const buildAuthInput = (): NhisBundleAuthInput => ({
    userName: name,
    birthDate: birthDigits(),
    phoneNo: phoneDigits(),
    telecom: ({ SKT: '0', KT: '1', 'LG U+': '2', '알뜰폰': '0' } as Record<string, Telecom>)[carrier] ?? '0',
    loginTypeLevel: authMethod as SimpleAuthProvider,
  });

  // 모달 [인증 요청] — 검증 후 즉시 모달 닫고 백엔드 process 호출. 카드 fetching 상태로.
  // 사용자가 휴대폰 PASS 인증 완료하면 백엔드가 자동 감지해서 결과 반환.
  const handleAuthRequest = () => {
    setAuthError(null);
    if (!name || !birth || !gender || !carrier || !phone || !authMethod) {
      setAuthError('모든 항목을 입력해주세요.');
      return;
    }
    // 즉시 모달 닫고 카드 fetching
    setAuthOpen(false);
    setHealthError(null);
    setHealthSummary(null);
    setHealthStatus('fetching');
    setAuthBusy(true);

    processNhisBundle(buildAuthInput()).then((res) => {
      const tCode = res.treatment?.result?.code;
      const hCode = res.healthCheckup?.result?.code;
      const tOk = tCode === 'CF-00000';
      const hOk = hCode === 'CF-00000';

      if (!tOk && !hOk) {
        const codes = [tCode, hCode].filter(Boolean);
        const isNotVerified =
          codes.some((c) => c && /CF-(12872|03002|12100)/.test(c)) ||
          (res.treatment?.data as { continue2Way?: boolean } | undefined)?.continue2Way === true ||
          (res.healthCheckup?.data as { continue2Way?: boolean } | undefined)?.continue2Way === true;
        const msg = isNotVerified
          ? '인증이 완료되지 않았습니다. 다시 시도해 주세요.'
          : (res.errors
              ? Object.values(res.errors).join(' / ')
              : `${res.treatment?.result?.message ?? ''} ${res.healthCheckup?.result?.message ?? ''}`.trim()
              || '조회에 실패했습니다.');
        setHealthError(msg);
        setHealthStatus('error');
        return;
      }

      const tList = Array.isArray(res.treatment?.data) ? res.treatment!.data as unknown[] : [];
      const hList = (res.healthCheckup?.data as { resResultList?: unknown[] } | undefined)?.resResultList ?? [];
      setHealthSummary(`건강검진 ${hList.length}건 · 진료/투약 ${tList.length}건`);
      setHealthStatus('success');
    }).catch((e: any) => {
      setHealthError(e?.response?.data?.message || e?.message || '조회 중 오류가 발생했습니다.');
      setHealthStatus('error');
    }).finally(() => {
      setAuthBusy(false);
    });
  };
  const [bdYear, setBdYear] = useState(() => String(new Date().getFullYear() - 30));
  const [bdMonth, setBdMonth] = useState('01');
  const [bdDay, setBdDay] = useState('01');
  const bdDayOptions = daysIn(bdYear, bdMonth);
  const onBdYearChange = (v: string) => {
    const max = daysIn(v, bdMonth).length;
    setBdYear(v);
    if (Number(bdDay) > max) setBdDay(String(max).padStart(2, '0'));
  };
  const onBdMonthChange = (v: string) => {
    const max = daysIn(bdYear, v).length;
    setBdMonth(v);
    if (Number(bdDay) > max) setBdDay(String(max).padStart(2, '0'));
  };

  return (
    <div className="fcid-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '설계 요청', onClick: () => navigate('/planner/claim/ai-analysis') },
          { label: 'AI 보험 분석', onClick: () => navigate('/planner/claim/ai-analysis') },
          { label: '보고서 출력' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcid-content">
        <PlannerPageHeader
          title="AI 보험분석 보고서 출력"
          subtitle="고객 정보와 건강 데이터를 연결하세요."
        />

        <div className="fcid-layout">
          {/* 좌: 고객 정보 */}
          <div className="fcid-card fcid-card--customer">
            <div className="fcid-card-header">
              <h2 className="fcid-card-title">고객 정보</h2>
              <button type="button" className="fcid-search-btn" onClick={() => setPickerOpen(true)}>고객 검색</button>
            </div>
            <div className="fcid-form">
              <div className="fcid-form-row">
                <div className="fcid-form-field">
                  <label className="fcid-form-label">이름</label>
                  <input
                    type="text"
                    className="fcid-form-input"
                    placeholder="이름"
                    value={name}
                    onChange={(e) => setName(e.target.value)}
                  />
                </div>
                <div className="fcid-form-field">
                  <label className="fcid-form-label">생년월일</label>
                  <button
                    type="button"
                    className={`fcid-form-input fcid-form-input--picker${birth ? '' : ' is-placeholder'}`}
                    onClick={() => setBirthOpen(true)}
                  >
                    {birth || '생년월일을 선택해주세요'}
                  </button>
                </div>
              </div>
              <div className="fcid-form-row">
                <div className="fcid-form-field">
                  <label className="fcid-form-label">성별</label>
                  <FcSelect
                    value={gender}
                    onChange={setGender}
                    options={['남자', '여자']}
                    placeholder="선택"
                  />
                </div>
                <div className="fcid-form-field">
                  <label className="fcid-form-label">통신사</label>
                  <FcSelect
                    value={carrier}
                    onChange={setCarrier}
                    options={['SKT', 'KT', 'LG U+', '알뜰폰']}
                    placeholder="선택"
                  />
                </div>
              </div>
              <div className="fcid-form-field">
                <label className="fcid-form-label">휴대전화</label>
                <input
                  type="tel"
                  className="fcid-form-input"
                  placeholder="010-0000-0000"
                  value={phone}
                  onChange={(e) => setPhone(e.target.value)}
                />
              </div>
            </div>

            {isAdvanced && (
              <div className="fcid-survey-box">
                <h3 className="fcid-survey-title">AI 멘토링 고객 사전 설문지</h3>
                <p className="fcid-survey-desc">설문지를 제출하시면 응답이 자동으로 보고서에 반영됩니다.</p>
                <button type="button" className="fcid-survey-btn">
                  설문지 작성하기
                  <img src="/insurance-analysis/open.svg" alt="" className="fcid-survey-btn-icon" />
                </button>
              </div>
            )}
          </div>

          {/* 우: 건강검진 데이터 연결 */}
          <div className="fcid-right-col">
          <div className="fcid-card fcid-card--health">
            <h2 className="fcid-card-title">건강검진 데이터 연결</h2>

            {/* 인증 후 진행/완료/실패 상태 배너 */}
            {healthStatus === 'fetching' && (
              <div className="fcid-status-banner fcid-status-banner--loading">
                <span className="fcid-status-spinner" />
                <span>휴대폰에서 인증을 완료해 주세요. 인증 후 자동으로 데이터를 가져옵니다. (최대 2분 소요)</span>
              </div>
            )}
            {healthStatus === 'success' && (
              <div className="fcid-status-banner fcid-status-banner--success">
                <span>✓ 건강검진 + 진료/투약 데이터를 가져왔습니다.</span>
                {healthSummary && <span className="fcid-status-summary">{healthSummary}</span>}
              </div>
            )}
            {healthStatus === 'error' && (
              <div className="fcid-status-banner fcid-status-banner--error">
                <span>조회에 실패했어요{healthError ? ` — ${healthError}` : ''}</span>
                <button type="button" className="fcid-status-retry" onClick={openAuthModal}>다시 시도</button>
              </div>
            )}

            <div className="fcid-health-list">
              <button type="button" className="fcid-health-item" onClick={openFilePicker}>
                <img src="/insurance-analysis/file.png" alt="" className="fcid-health-item-icon" />
                <div className="fcid-health-item-text">
                  <div className="fcid-health-item-title">건강검진 파일 업로드</div>
                  <div className="fcid-health-item-desc">고객의 건강검진 파일을 직접 업로드합니다.<br />(PDF · JPG · PNG · 최대 20MB)</div>
                </div>
                <span className="fcid-health-item-arrow" />
              </button>
              <input
                ref={fileInputRef}
                type="file"
                accept=".pdf,.jpg,.jpeg,.png"
                multiple
                style={{ display: 'none' }}
                onChange={onFilesPicked}
              />
              <button type="button" className="fcid-health-item" onClick={openAuthModal}>
                <img src="/insurance-analysis/gookmin.png" alt="" className="fcid-health-item-icon" />
                <div className="fcid-health-item-text">
                  <div className="fcid-health-item-title">국민건강공단 본인인증</div>
                  <div className="fcid-health-item-desc">네이버, 카카오, 또는 금융기관 등으로 간편 인증을 진행합니다.</div>
                </div>
                <span className="fcid-health-item-arrow" />
              </button>
            </div>

            {uploadedFiles.length > 0 && (
              <div className="fcid-uploaded-card">
                <div className="fcid-uploaded-label">업로드된 파일</div>
                <div className="fcid-uploaded-list">
                  {uploadedFiles.map((f, i) => (
                    <div key={i} className="fcid-uploaded-row">
                      <span className="fcid-uploaded-icon"><PaperclipIcon size={16} /></span>
                      <div className="fcid-uploaded-meta">
                        <span className="fcid-uploaded-name">{f.name}</span>
                        <span className="fcid-uploaded-size">{f.size}</span>
                      </div>
                      <button
                        type="button"
                        className="fcid-uploaded-remove"
                        aria-label="삭제"
                        onClick={() => removeFile(i)}
                      >
                        <TrashIcon size={16} />
                      </button>
                    </div>
                  ))}
                </div>
              </div>
            )}
          </div>

          {/* 보험계약 데이터 연결 (선택) */}
          <div className="fcid-card fcid-card--contract">
            <div className="fcid-card-header">
              <h2 className="fcid-card-title">보험계약 데이터 연결</h2>
              <span className="fcid-credit-badge">선택</span>
            </div>
            <p className="fcid-credit-desc">
              크레딧포유(한국신용정보원) 자체 ID/비밀번호가 필요합니다. 비워두면 건강검진만 조회됩니다.
            </p>
            <div className="fcid-contract-form">
              <div className="fcid-form-field">
                <label className="fcid-form-label">크레딧포유 ID</label>
                <input type="text" className="fcid-form-input" placeholder="아이디" />
              </div>
              <div className="fcid-form-field">
                <label className="fcid-form-label">비밀번호</label>
                <input type="password" className="fcid-form-input" placeholder="비밀번호" />
              </div>
              <div className="fcid-form-field fcid-form-field--full">
                <label className="fcid-form-label">본인인증 방식</label>
                <FcSelect
                  value=""
                  onChange={() => {}}
                  options={['카카오', '네이버', '토스', 'PASS']}
                  placeholder="선택"
                />
              </div>
            </div>
          </div>

          <button
            type="button"
            className="fcid-generate-btn"
            onClick={() => navigate('/planner/claim/ai-analysis/report')}
          >
            <img src="/insurance-analysis/create.svg" alt="" className="fcid-generate-btn-icon" />
            <span className="fcid-generate-btn-text">보고서 생성하기</span>
          </button>
          </div>
        </div>
      </div>

      <FcModal
        open={birthOpen}
        onClose={() => setBirthOpen(false)}
        title="생년월일 선택"
        size="md"
        className="fcst-picker-modal"
      >
        <div className="fcst-picker-grid">
          <div className="fcst-picker-field">
            <label className="fcc-reg-label">년</label>
            <FcSelect value={bdYear} options={BIRTH_YEARS} onChange={onBdYearChange} />
          </div>
          <div className="fcst-picker-field">
            <label className="fcc-reg-label">월</label>
            <FcSelect value={bdMonth} options={BIRTH_MONTHS} onChange={onBdMonthChange} />
          </div>
          <div className="fcst-picker-field">
            <label className="fcc-reg-label">일</label>
            <FcSelect value={bdDay} options={bdDayOptions} onChange={setBdDay} />
          </div>
        </div>
        <div className="fcst-picker-actions">
          <button type="button" className="fcst-btn-cancel" onClick={() => setBirthOpen(false)}>취소</button>
          <button
            type="button"
            className="fcst-btn-save"
            onClick={() => {
              setBirth(`${bdYear}-${bdMonth}-${bdDay}`);
              setBirthOpen(false);
            }}
          >
            확인
          </button>
        </div>
      </FcModal>

      <FcModal
        open={authOpen}
        onClose={() => setAuthOpen(false)}
        title="국민건강공단 본인인증"
        size="md"
        className="fcid-auth-modal"
        footer={
          <>
            <button type="button" className="fcia-modal-cancel" onClick={() => setAuthOpen(false)}>닫기</button>
            <button
              type="button"
              className="fcia-modal-confirm"
              onClick={handleAuthRequest}
              disabled={!authMethod || authBusy}
            >
              인증 요청
            </button>
          </>
        }
      >
        <div className="fcid-auth-section">
          <h4 className="fcid-auth-section-title">고객 정보</h4>
          <div className="fcid-auth-info">
            <div className="fcid-auth-info-row">
              <span className="fcid-auth-info-label">이름</span>
              <span className="fcid-auth-info-value">{name || '-'}</span>
            </div>
            <div className="fcid-auth-info-row">
              <span className="fcid-auth-info-label">생년월일</span>
              <span className="fcid-auth-info-value">{birth || '-'}</span>
            </div>
            <div className="fcid-auth-info-row">
              <span className="fcid-auth-info-label">성별</span>
              <span className="fcid-auth-info-value">{gender || '-'}</span>
            </div>
            <div className="fcid-auth-info-row">
              <span className="fcid-auth-info-label">통신사</span>
              <span className="fcid-auth-info-value">{carrier || '-'}</span>
            </div>
            <div className="fcid-auth-info-row">
              <span className="fcid-auth-info-label">휴대전화</span>
              <span className="fcid-auth-info-value">{phone || '-'}</span>
            </div>
          </div>
        </div>

        <div className="fcid-auth-section">
          <h4 className="fcid-auth-section-title">본인인증 방법</h4>
          {/* CODEF loginTypeLevel 코드값 그대로 state 에 저장. FcSelect 가 오버레이로 stack 리스트 표시. */}
          <FcSelect
            value={authMethod}
            onChange={setAuthMethod}
            options={[
              { value: '1', label: '카카오톡' },
              { value: '3', label: '삼성패스' },
              { value: '4', label: 'KB모바일' },
              { value: '5', label: '통신사(PASS)' },
              { value: '6', label: '네이버' },
              { value: '7', label: '신한인증서' },
              { value: '8', label: 'toss' },
              { value: '10', label: 'NH인증서' },
            ]}
            placeholder="인증사 선택"
          />
        </div>

        <div className="fcid-auth-notice fcid-auth-notice--info">
          [인증 요청] 버튼을 누르면 모달이 닫히고 선택한 인증사 앱(또는 PASS)으로 인증 요청이 전송됩니다.<br />
          휴대폰에서 인증을 완료하면 자동으로 데이터 조회가 시작됩니다. (그동안 보험계약 정보를 입력해 주세요)
        </div>
        {authError && (
          <div className="fcid-auth-notice fcid-auth-notice--error">{authError}</div>
        )}
      </FcModal>

      {/* 고객 검색 모달 — 영업궁합 변경 모달과 동일 컴포넌트 재사용 */}
      <PlannerCustomerPickerModal
        open={pickerOpen}
        onClose={() => setPickerOpen(false)}
        onPick={(customerId) => {
          plannerApi.customer.getDetail(customerId)
            .then((res) => {
              const c = res.data as any;
              if (!c || Array.isArray(c)) return;
              setName(c.name ?? '');
              setBirth(c.birthDate ?? '');                     // yyyy-MM-dd 그대로 호환
              setGender(c.gender === '남성' ? '남자' : c.gender === '여성' ? '여자' : '');
              setPhone(c.phone ?? '');
              // carrier 는 고객 정보에 없어 채우지 않음
            })
            .catch(() => { /* 무시 — 사용자가 직접 입력 가능 */ });
        }}
        description="AI 보험분석에 사용할 고객을 선택하세요."
      />
    </div>
  );
}
