import { useRef, useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { PlannerTopBar, PlannerPageHeader, FcSelect, FcModal, PlannerCustomerPickerModal, PlannerSurveyModal } from '../../components/fc';
import { plannerApi } from '../../api/100_planner';
import { TrashIcon, PaperclipIcon } from '../../components/shared/icons';
import type { PlannerSurveyDetail } from '../../types';
import {
  processNhisBundle,
  requestContractInfo,
  resumeContractInfo,
  type ContractInfoAuthInput,
  type ContractInfoData,
  type ContractTelecom,
  type ContractVerifyValue,
  type HealthCheckupData,
  type NhisBundleAuthInput,
  type SimpleAuthProvider,
  type Telecom,
  type TwoWayContext,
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
  /** 고객 검색 모달에서 선택한 FC_고객.id — 보고서 저장 시 customerId 매칭에 사용 */
  const [selectedCustomerId, setSelectedCustomerId] = useState<number | null>(null);
  const [pickerOpen, setPickerOpen] = useState(false);

  // ── 고급 분석 — AI 사전 설문지 (적용된 응답 보관) ──
  // mode=null 이면 모달 닫힘. 카드의 [알림톡 보내기] / [응답 불러오기] 버튼이 mode 직접 set.
  const [surveyMode, setSurveyMode] = useState<'send' | 'load' | null>(null);
  const [appliedSurvey, setAppliedSurvey] = useState<PlannerSurveyDetail | null>(null);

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
  // 보고서 생성용으로 보관 — NHIS healthCheckup.data, treatment.data, credit4u ContractInfoData
  const [healthData, setHealthData] = useState<HealthCheckupData | null>(null);
  const [treatmentData, setTreatmentData] = useState<unknown>(null);
  const [contractData, setContractData] = useState<ContractInfoData | null>(null);
  const [authError, setAuthError] = useState<string | null>(null);
  const [authBusy, setAuthBusy] = useState(false);

  // 보험계약 (credit4u) 2-way 인증 흐름.
  //   1차: requestContractInfo → CF-12872(continue2Way) 추가인증 응답 + twoWay 컨텍스트
  //   2차: SMS 인증번호 입력 또는 PASS 완료 후 resumeContractInfo → CF-00000 데이터
  // 상태 머신:
  //   idle → pending → (awaitingSms | awaitingPass) → verifying → (success | error)
  type ContractStatus =
    | 'idle' | 'pending' | 'awaitingSms' | 'awaitingPass' | 'verifying' | 'success' | 'error';
  const [creditId, setCreditId] = useState('');
  const [creditPassword, setCreditPassword] = useState('');
  // 'SMS'/'PASS' 라벨로 보관 (DB 저장 형식과 동일). CODEF 호출 직전 '0'/'1' 로 변환.
  const [creditAuthMethod, setCreditAuthMethod] = useState<'SMS' | 'PASS' | ''>('');
  const [contractStatus, setContractStatus] = useState<ContractStatus>('idle');
  const [contractError, setContractError] = useState<string | null>(null);
  const [contractSummary, setContractSummary] = useState<string | null>(null);
  const [contractBusy, setContractBusy] = useState(false);
  // 2차 인증 컨텍스트 — 1차 응답에서 추출, resume 호출 시 그대로 전달
  const [contractTwoWay, setContractTwoWay] = useState<TwoWayContext | null>(null);
  const [contractPendingInput, setContractPendingInput] = useState<ContractInfoAuthInput | null>(null);
  const [smsCode, setSmsCode] = useState('');
  // 클라이언트 검증 실패 경고 팝업
  const [alertOpen, setAlertOpen] = useState(false);
  const [alertMessage, setAlertMessage] = useState('');
  const showAlert = (msg: string) => { setAlertMessage(msg); setAlertOpen(true); };

  // 좌측 고객정보 4종(이름/생년월일/통신사/휴대전화) 모두 채워졌는지.
  // CODEF NHIS / credit4u 모두 본인인증에 이 4개를 필수로 요구하므로
  // 비어 있으면 양쪽 카드의 인증요청/본인인증 버튼을 disabled 처리.
  const customerInfoReady = Boolean(name && birth && carrier && phone);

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
      const hData = res.healthCheckup?.data as HealthCheckupData | undefined;
      const hList = hData?.resResultList ?? [];
      setHealthSummary(`건강검진 ${hList.length}건 · 진료/투약 ${tList.length}건`);
      if (hOk && hData) setHealthData(hData);
      if (tOk && res.treatment?.data != null) setTreatmentData(res.treatment.data);
      setHealthStatus('success');
    }).catch((e: any) => {
      setHealthError(e?.response?.data?.message || e?.message || '조회 중 오류가 발생했습니다.');
      setHealthStatus('error');
    }).finally(() => {
      setAuthBusy(false);
    });
  };
  // ContractInfoData 에서 2차 인증에 필요한 twoWay 컨텍스트 추출
  const extractContractTwoWay = (d: ContractInfoData | undefined): TwoWayContext | null => {
    if (!d) return null;
    if (d.jobIndex == null || d.threadIndex == null || !d.jti || d.twoWayTimestamp == null) return null;
    return {
      jobIndex: d.jobIndex,
      threadIndex: d.threadIndex,
      jti: d.jti,
      twoWayTimestamp: d.twoWayTimestamp,
    };
  };

  const countContracts = (d: ContractInfoData | undefined) => {
    if (!d) return 0;
    return (d.resActualLossContractList?.length ?? 0)
      + (d.resFlatRateContractList?.length ?? 0)
      + (d.resCarContractList?.length ?? 0)
      + (d.resPropertyContractList?.length ?? 0)
      + (d.resSavingsContractList?.length ?? 0);
  };

  // 보험계약 데이터 수신 성공 시 크레딧포유 ID/비번을 고객 DB에 저장 (AES 암호화).
  // 본인 담당 고객 매칭 1건일 때만 갱신, 그 외 skip. fire-and-forget.
  const persistCredit4uIfMatched = (id: string, password: string) => {
    if (!name || !phone || !id || !password) return;
    plannerApi.customer.upsertCredit4u({
      name,
      phone,
      birthDate: birth || undefined,
      credit4uId: id,
      credit4uPassword: password,
      credit4uAuthMethod: creditAuthMethod || undefined,
    }).catch(() => { /* 매칭 실패/네트워크 무시 — 보고서 흐름과 분리 */ });
  };

  // 보험계약 인증요청 — 좌측 고객정보 + 카드 입력값 검증 후 credit4u 1차 호출.
  // 통신사는 좌측 고객정보에서 가져옴 (NHIS 와 동일 소스).
  const handleContractAuthRequest = () => {
    setContractError(null);
    if (!name || !birth || !carrier || !phone) {
      setContractError('좌측 고객정보를 먼저 입력해 주세요 (이름/생년월일/통신사/휴대전화).');
      return;
    }
    if (!creditId && !creditPassword) {
      showAlert('아이디와 비밀번호를 입력해 주세요.');
      return;
    }
    if (!creditId) {
      showAlert('아이디를 입력해 주세요.');
      return;
    }
    if (!creditPassword) {
      showAlert('비밀번호를 입력해 주세요.');
      return;
    }
    if (!creditAuthMethod) {
      setContractError('본인인증 방식을 선택해 주세요.');
      return;
    }
    const telecomMap: Record<string, ContractTelecom> = {
      SKT: '0', KT: '1', 'LG U+': '2', '알뜰폰': '3',
    };
    const input: ContractInfoAuthInput = {
      id: creditId,
      password: creditPassword,
      userName: name,
      birthDate: birthDigits(),
      phoneNo: phoneDigits(),
      telecom: telecomMap[carrier] ?? '0',
      // CODEF 표준 코드값 변환 — UI/DB 는 'SMS'/'PASS' 라벨, CODEF 호출은 '0'/'1'
      authMethod: creditAuthMethod === 'SMS' ? '0' : '1',
    };
    setContractStatus('pending');
    setContractSummary(null);
    setContractTwoWay(null);
    setContractPendingInput(null);
    setSmsCode('');
    setContractBusy(true);
    requestContractInfo(input).then((res) => {
      const code = res?.result?.code;
      const data = res?.data;
      if (code === 'CF-00000') {
        setContractSummary(`보험계약 ${countContracts(data)}건`);
        if (data) setContractData(data);
        setContractStatus('success');
        persistCredit4uIfMatched(creditId, creditPassword);
        return;
      }
      if (code === 'CF-03002' || code === 'CF-12872' || data?.continue2Way === true) {
        const tw = extractContractTwoWay(data);
        if (!tw) {
          setContractError('추가인증 컨텍스트를 받지 못했습니다. 잠시 후 다시 시도해 주세요.');
          setContractStatus('error');
          return;
        }
        setContractTwoWay(tw);
        setContractPendingInput(input);
        setContractStatus(creditAuthMethod === 'SMS' ? 'awaitingSms' : 'awaitingPass');
        return;
      }
      setContractError(res?.result?.message || `조회 실패 (${code ?? 'unknown'})`);
      setContractStatus('error');
    }).catch((e: any) => {
      setContractError(e?.response?.data?.message || e?.message || '조회 중 오류가 발생했습니다.');
      setContractStatus('error');
    }).finally(() => {
      setContractBusy(false);
    });
  };

  // 2차 인증 — SMS 코드 제출 또는 PASS 완료 알림. resume 호출 후 결과 분기.
  const handleContractVerify = (kind: 'sms' | 'simple') => {
    if (!contractPendingInput || !contractTwoWay) {
      setContractError('인증 컨텍스트가 만료되었습니다. 인증요청부터 다시 진행해 주세요.');
      setContractStatus('error');
      return;
    }
    if (kind === 'sms' && !smsCode.trim()) {
      setContractError('SMS 인증번호를 입력해 주세요.');
      return;
    }
    const verify: ContractVerifyValue = kind === 'sms'
      ? { kind: 'sms', smsAuthNo: smsCode.trim() }
      : { kind: 'simple', ok: true };
    setContractError(null);
    setContractStatus('verifying');
    setContractBusy(true);
    resumeContractInfo(contractPendingInput, contractTwoWay, verify).then((res) => {
      const code = res?.result?.code;
      const data = res?.data;
      if (code === 'CF-00000') {
        setContractSummary(`보험계약 ${countContracts(data)}건`);
        if (data) setContractData(data);
        setContractStatus('success');
        persistCredit4uIfMatched(contractPendingInput.id, contractPendingInput.password);
        setContractTwoWay(null);
        setContractPendingInput(null);
        setSmsCode('');
        return;
      }
      // 일부 케이스에서 2차 응답이 또 추가인증 요구할 수 있음 (PASS 미완료 등)
      if (code === 'CF-03002' || code === 'CF-12872' || data?.continue2Way === true) {
        const tw = extractContractTwoWay(data);
        if (tw) setContractTwoWay(tw);
        setContractError('아직 인증이 확인되지 않았습니다. 휴대폰 인증 완료 후 다시 시도해 주세요.');
        setContractStatus(kind === 'sms' ? 'awaitingSms' : 'awaitingPass');
        return;
      }
      setContractError(res?.result?.message || `조회 실패 (${code ?? 'unknown'})`);
      setContractStatus('error');
    }).catch((e: any) => {
      setContractError(e?.response?.data?.message || e?.message || '조회 중 오류가 발생했습니다.');
      setContractStatus('error');
    }).finally(() => {
      setContractBusy(false);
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
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcid-content">
        <PlannerPageHeader
          title={isAdvanced ? 'AI · 빅데이터 기반 복합융질 퍼스널 멘토링 보고서' : 'AI · 빅데이터 기반 복합융질 보장분석 보고서'}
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
                    onChange={(e) => { setName(e.target.value); setAppliedSurvey(null); }}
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
                  onChange={(e) => { setPhone(e.target.value); setAppliedSurvey(null); }}
                />
              </div>
            </div>

            {isAdvanced && (
              <div className="fcid-survey-box">
                <h3 className="fcid-survey-title">AI 멘토링 고객 사전 설문지</h3>
                <p className="fcid-survey-desc">
                  알림톡으로 고객에게 설문지를 보내거나, 이전 응답을 불러올 수 있어요.
                </p>
                <div className="fcid-survey-actions">
                  <button
                    type="button"
                    className="fcid-survey-btn fcid-survey-btn--send"
                    onClick={() => setSurveyMode('send')}
                  >
                    알림톡 보내기
                  </button>
                  <button
                    type="button"
                    className="fcid-survey-btn fcid-survey-btn--load"
                    onClick={() => setSurveyMode('load')}
                  >
                    {appliedSurvey ? '응답 다시 선택' : '응답 불러오기'}
                  </button>
                </div>
                {appliedSurvey && (
                  <p className="fcid-survey-applied">✓ 응답이 적용되어 있어요</p>
                )}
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
              <button
                type="button"
                className="fcid-health-item"
                onClick={openAuthModal}
                disabled={!customerInfoReady}
                title={!customerInfoReady ? '좌측 고객정보를 먼저 입력해 주세요.' : undefined}
              >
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
              <div className="fcid-card-header-left">
                <h2 className="fcid-card-title">보험계약 데이터 연결</h2>
                <span className="fcid-credit-badge">선택</span>
              </div>
              <button
                type="button"
                className="fcid-credit-auth-btn fcid-credit-auth-btn--header"
                onClick={handleContractAuthRequest}
                disabled={contractBusy || !customerInfoReady}
                title={!customerInfoReady ? '좌측 고객정보를 먼저 입력해 주세요.' : undefined}
              >
                {contractBusy ? '요청 중...' : '인증요청'}
              </button>
            </div>
            <p className="fcid-credit-desc">
              크레딧포유(한국신용정보원) 자체 ID/비밀번호가 필요합니다. 비워두면 건강검진만 조회됩니다.
            </p>

            {contractStatus === 'pending' && (
              <div className="fcid-status-banner fcid-status-banner--loading">
                <span className="fcid-status-spinner" />
                <span>인증 요청 처리 중입니다...</span>
              </div>
            )}
            {contractStatus === 'awaitingSms' && (
              <div className="fcid-status-banner fcid-status-banner--awaiting">
                <div className="fcid-credit-verify">
                  <span className="fcid-credit-verify-text">
                    휴대폰으로 받은 인증번호를 입력해 주세요.
                  </span>
                  <div className="fcid-credit-verify-row">
                    <input
                      type="text"
                      inputMode="numeric"
                      className="fcid-form-input fcid-credit-verify-input"
                      placeholder="인증번호"
                      value={smsCode}
                      onChange={(e) => setSmsCode(e.target.value.replace(/\D/g, ''))}
                      maxLength={8}
                    />
                    <button
                      type="button"
                      className="fcid-credit-auth-btn fcid-credit-auth-btn--header"
                      onClick={() => handleContractVerify('sms')}
                      disabled={contractBusy}
                    >
                      확인
                    </button>
                  </div>
                  {contractError && (
                    <span className="fcid-credit-verify-error">{contractError}</span>
                  )}
                </div>
              </div>
            )}
            {contractStatus === 'awaitingPass' && (
              <div className="fcid-status-banner fcid-status-banner--awaiting">
                <div className="fcid-credit-verify">
                  <span className="fcid-credit-verify-text">
                    PASS 앱에서 본인인증을 완료한 뒤 [인증 완료] 버튼을 눌러주세요.
                  </span>
                  <button
                    type="button"
                    className="fcid-credit-auth-btn fcid-credit-auth-btn--header"
                    onClick={() => handleContractVerify('simple')}
                    disabled={contractBusy}
                  >
                    인증 완료
                  </button>
                  {contractError && (
                    <span className="fcid-credit-verify-error">{contractError}</span>
                  )}
                </div>
              </div>
            )}
            {contractStatus === 'verifying' && (
              <div className="fcid-status-banner fcid-status-banner--loading">
                <span className="fcid-status-spinner" />
                <span>인증 확인 중입니다...</span>
              </div>
            )}
            {contractStatus === 'success' && (
              <div className="fcid-status-banner fcid-status-banner--success">
                <span>✓ 보험계약 데이터를 가져왔습니다.</span>
                {contractSummary && <span className="fcid-status-summary">{contractSummary}</span>}
              </div>
            )}
            {contractStatus === 'error' && (
              <div className="fcid-status-banner fcid-status-banner--error">
                <span>{contractError ?? '조회에 실패했어요'}</span>
              </div>
            )}

            <div className="fcid-contract-form">
              <div className="fcid-form-field">
                <label className="fcid-form-label">크레딧포유 ID</label>
                <input
                  type="text"
                  className="fcid-form-input"
                  placeholder="아이디"
                  value={creditId}
                  onChange={(e) => setCreditId(e.target.value)}
                />
              </div>
              <div className="fcid-form-field">
                <label className="fcid-form-label">비밀번호</label>
                <input
                  type="password"
                  className="fcid-form-input"
                  placeholder="비밀번호"
                  value={creditPassword}
                  onChange={(e) => setCreditPassword(e.target.value)}
                />
              </div>
              <div className="fcid-form-field fcid-form-field--full">
                <label className="fcid-form-label">본인인증 방식</label>
                <FcSelect
                  value={creditAuthMethod}
                  onChange={(v) => setCreditAuthMethod(v as 'SMS' | 'PASS')}
                  options={[
                    { value: 'SMS', label: 'SMS 인증' },
                    { value: 'PASS', label: 'PASS 인증' },
                  ]}
                  placeholder="선택"
                />
              </div>
            </div>
          </div>

          <button
            type="button"
            className="fcid-generate-btn"
            onClick={() => {
              if (!healthData) {
                showAlert('건강검진 데이터를 먼저 가져와주세요. (국민건강공단 본인인증 → 인증 완료 후)');
                return;
              }
              // 고급 분석은 사전 설문지 응답이 적용돼 있어야 미리보기 가능
              if (isAdvanced && !appliedSurvey) {
                showAlert('AI 멘토링 사전 설문지 응답을 먼저 불러와 주세요. (사전 설문지 → 응답 불러오기)');
                return;
              }
              // 통신사 upsert — 본인 담당 고객 매칭 1건일 때 갱신. 결과 무관 진행 (fire-and-forget).
              // 다음에 같은 고객 검색해서 폼 채울 때 통신사가 자동으로 들어옴.
              const carrierValue = carrier as 'SKT' | 'KT' | 'LG U+' | '알뜰폰' | '';
              if (name && phone && carrierValue) {
                plannerApi.customer.upsertCarrier({
                  name,
                  phone,
                  birthDate: birth || undefined,
                  mobileCarrier: carrierValue,
                }).catch(() => { /* 매칭 실패/네트워크 무시 — 보고서 진행에 영향 X */ });
              }
              navigate('/planner/claim/ai-analysis/report', {
                state: {
                  health: healthData,
                  treatment: treatmentData,
                  contract: contractData,
                  customer: {
                    name: name || undefined,
                    gender: gender === '남자' ? '남' : gender === '여자' ? '여' : undefined,
                    birthDate: birthDigits() || undefined,
                    phone: phone || undefined,
                    customerId: selectedCustomerId ?? undefined,
                  },
                  // 고급 분석 — 사전 설문지 응답 (적용된 경우만 전달).
                  // surveyToken 은 AdvancedReport 캐시 키 (백엔드 호출 시 사용).
                  survey: isAdvanced && appliedSurvey ? appliedSurvey.response : undefined,
                  surveyToken: isAdvanced && appliedSurvey ? appliedSurvey.token : undefined,
                  analysisLevel: isAdvanced ? 'advanced' : 'basic',
                },
              });
            }}
          >
            <img src="/insurance-analysis/create.svg" alt="" className="fcid-generate-btn-icon" />
            <span className="fcid-generate-btn-text">보고서 미리보기</span>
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
              setAppliedSurvey(null);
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
              { value: '5', label: '통신사(PASS)' },
              { value: '6', label: '네이버' },
              { value: '8', label: 'toss' },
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

      {/* 입력 누락 경고 팝업 */}
      <FcModal
        open={alertOpen}
        onClose={() => setAlertOpen(false)}
        title="입력 확인"
        size="md"
        footer={
          <button
            type="button"
            className="fcia-modal-confirm"
            onClick={() => setAlertOpen(false)}
          >
            확인
          </button>
        }
      >
        <p className="fcid-alert-message">{alertMessage}</p>
      </FcModal>

      {/* AI 멘토링 사전 설문지 — 고급 분석 전용. mode 로 진입한 모드 분기 */}
      <PlannerSurveyModal
        open={surveyMode !== null}
        mode={surveyMode}
        onClose={() => setSurveyMode(null)}
        prefillName={name}
        prefillPhone={phone}
        prefillBirth={birth}
        appliedId={appliedSurvey?.id ?? null}
        onApply={(detail) => {
          setAppliedSurvey(detail);
          // 설문에 크레딧포유 ID/비번이 있으면 폼에 채움 — 단, 현재 값이 비었을 때만.
          // 고객 픽 시 getDetail 이 서버 저장값을 먼저 채우므로, 서버 데이터가 항상 우선한다.
          const cred = detail.response?.credentials;
          if (cred?.credit4uId) setCreditId((prev) => prev || cred.credit4uId || '');
          if (cred?.credit4uPassword) setCreditPassword((prev) => prev || cred.credit4uPassword || '');
        }}
      />

      {/* 고객 검색 모달 — 영업궁합 변경 모달과 동일 컴포넌트 재사용 */}
      <PlannerCustomerPickerModal
        open={pickerOpen}
        onClose={() => setPickerOpen(false)}
        onPick={(customerId) => {
          setSelectedCustomerId(customerId);
          // 고객을 바꾸면 적용된 사전 설문지 응답은 무효 (이전 고객의 응답이므로)
          setAppliedSurvey(null);
          plannerApi.customer.getDetail(customerId)
            .then((res) => {
              const c = res.data as any;
              if (!c || Array.isArray(c)) return;
              setName(c.name ?? '');
              setBirth(c.birthDate ?? '');                     // yyyy-MM-dd 그대로 호환
              setGender(c.gender === '남성' ? '남자' : c.gender === '여성' ? '여자' : '');
              setPhone(c.phone ?? '');
              // 통신사 — 이전 인증 때 저장됐으면 자동 채움 (사용자가 다시 고를 필요 없음)
              if (c.mobileCarrier) setCarrier(c.mobileCarrier);
              // 크레딧포유 ID/비번/인증방식 — 보험계약 인증 성공 후 저장된 게 있으면 폼 자동 채움
              if (c.credit4uId) setCreditId(c.credit4uId);
              if (c.credit4uPassword) setCreditPassword(c.credit4uPassword);
              if (c.credit4uAuthMethod) setCreditAuthMethod(c.credit4uAuthMethod);
            })
            .catch(() => { /* 무시 — 사용자가 직접 입력 가능 */ });
        }}
        description="AI 보험분석에 사용할 고객을 선택하세요."
      />
    </div>
  );
}
