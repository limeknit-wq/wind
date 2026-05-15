import { useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../../contexts/AuthContext';
import {
  requestHealthCheckup,
  resumeHealthCheckup,
  requestContractInfo,
  resumeContractInfo,
  requestTreatment,
  resumeTreatment,
  requestNhisBundle,
  resumeNhisBundle,
  isSuccess,
  isContinue2Way,
  type HealthCheckupAuthInput,
  type HealthCheckupData,
  type ContractInfoAuthInput,
  type ContractInfoData,
  type ContractAuthMethod,
  type ContractTelecom,
  type TwoWayContext,
  type Telecom,
  type SimpleAuthProvider,
  type ResPreview,
  type ContractVerifyValue,
  type TreatmentAuthInput,
  type TreatmentData,
  type NhisBundleAuthInput,
  type NhisBundleContent,
} from '../../api/codef';
import { pdf } from '@react-pdf/renderer';
import { PlannerTopBar } from '../../components/fc';
import ReportPreviewPanel from '../../components/fc/insurance_report/PreviewPanel';
import Report from '../../components/fc/insurance_report/Report';
import { loadFixtureFor, hasFixtures, AVAILABLE_FIXTURES } from '../../components/fc/insurance_report/loadFixtures';
import { buildReport } from '../../components/fc/insurance_report/mapper';
import { computeSaju } from '../../components/fc/insurance_report/engines/saju-engine';
import type { InsuranceReport, SajuResult } from '../../types/insurance_report';

const ANONYMIZED_FIXTURES: ReadonlyArray<string> = ['third', 'fourth'];

type Gender = '남' | '여' | '';

type Status =
  | 'idle'
  | 'health_submitting'
  | 'health_awaiting_2way'
  | 'health_verifying'
  | 'contract_submitting'
  | 'contract_awaiting_sms'
  | 'contract_awaiting_pass'
  | 'contract_verifying'
  | 'saju_loading'
  | 'success'
  | 'error'
  // 진료/투약 — 독립 흐름 (메인 조회 status 와 별개)
  | 'treatment_submitting'
  | 'treatment_awaiting_2way'
  | 'treatment_verifying'
  | 'treatment_success'
  | 'treatment_error';

const TELECOM_OPTIONS: { value: ContractTelecom; label: string }[] = [
  { value: '0', label: 'SKT' },
  { value: '1', label: 'KT' },
  { value: '2', label: 'LG U+' },
  { value: '3', label: '알뜰폰 (SKT)' },
  { value: '4', label: '알뜰폰 (KT)' },
  { value: '5', label: '알뜰폰 (LG U+)' },
];

const PROVIDER_OPTIONS: { value: SimpleAuthProvider; label: string }[] = [
  { value: '1', label: '카카오톡' },
  { value: '5', label: '휴대폰 문자(PASS)' },
  { value: '6', label: '네이버' },
  { value: '8', label: 'toss' },
  { value: '4', label: 'KB모바일' },
  { value: '3', label: '삼성패스' },
  { value: '7', label: '신한인증서' },
  { value: '10', label: 'NH인증서' },
];

const AUTH_METHOD_OPTIONS: { value: ContractAuthMethod; label: string }[] = [
  { value: '0', label: 'SMS 인증' },
  { value: '1', label: 'PASS 인증' },
];

const PREVIEW_FIELDS: { key: keyof ResPreview; label: string; unit?: string }[] = [
  { key: 'resCheckupYear', label: '검진년도' },
  { key: 'resCheckupDate', label: '검진일자' },
  { key: 'resOrganizationName', label: '검진기관' },
  { key: 'resHeight', label: '신장', unit: 'cm' },
  { key: 'resWeight', label: '체중', unit: 'kg' },
  { key: 'resWaist', label: '허리둘레', unit: 'cm' },
  { key: 'resBMI', label: '체질량지수' },
  { key: 'resBloodPressure', label: '혈압', unit: 'mmHg' },
  { key: 'resFastingBloodSuger', label: '식전혈당', unit: 'mg/dL' },
  { key: 'resHemoglobin', label: '혈색소', unit: 'g/dL' },
  { key: 'resUrinaryProtein', label: '요단백' },
  { key: 'resTotalCholesterol', label: '총콜레스테롤', unit: 'mg/dL' },
  { key: 'resHDLCholesterol', label: 'HDL', unit: 'mg/dL' },
  { key: 'resLDLCholesterol', label: 'LDL', unit: 'mg/dL' },
  { key: 'resTriglyceride', label: '중성지방', unit: 'mg/dL' },
  { key: 'resSerumCreatinine', label: '혈청크레아티닌', unit: 'mg/dL' },
  { key: 'resGFR', label: 'GFR', unit: 'mL/min' },
  { key: 'resAST', label: 'AST', unit: 'U/L' },
  { key: 'resALT', label: 'ALT', unit: 'U/L' },
  { key: 'resyGPT', label: 'γ-GTP', unit: 'U/L' },
  { key: 'resJudgement', label: '판정' },
  { key: 'resOpinion', label: '소견' },
];

// NHIS는 telecom 0~2만 받음. 알뜰폰이면 모회사 통신사로 매핑.
function nhisTelecom(t: ContractTelecom): Telecom {
  if (t === '3') return '0';
  if (t === '4') return '1';
  if (t === '5') return '2';
  return t as Telecom;
}

export default function PlannerDevTestJongwan() {
  const navigate = useNavigate();
  const { user } = useAuth();

  // 공통 본인 정보
  const [userName, setUserName] = useState('');
  const [birthDate, setBirthDate] = useState('');
  const [gender, setGender] = useState<Gender>('');
  const [phoneNo, setPhoneNo] = useState('');
  const [telecom, setTelecom] = useState<ContractTelecom>('0');
  const [provider, setProvider] = useState<SimpleAuthProvider>('1');

  // 크레딧포유 정보 (옵션)
  const [creditId, setCreditId] = useState('');
  const [creditPw, setCreditPw] = useState('');
  const [authMethod, setAuthMethod] = useState<ContractAuthMethod>('0');
  const [smsAuthNo, setSmsAuthNo] = useState('');

  const [status, setStatus] = useState<Status>('idle');
  const [error, setError] = useState<string | null>(null);

  // 결과 / 추가인증 컨텍스트
  const [healthTwoWay, setHealthTwoWay] = useState<TwoWayContext | null>(null);
  const [contractTwoWay, setContractTwoWay] = useState<TwoWayContext | null>(null);
  const [health, setHealth] = useState<HealthCheckupData | null>(null);
  const [contract, setContract] = useState<ContractInfoData | null>(null);

  // 진료 및 투약 (독립 흐름)
  const [treatmentStartDate, setTreatmentStartDate] = useState('');
  const [treatmentEndDate, setTreatmentEndDate] = useState('');
  const [treatmentTwoWay, setTreatmentTwoWay] = useState<TwoWayContext | null>(null);
  const [treatment, setTreatment] = useState<TreatmentData | null>(null);
  const [treatmentStatus, setTreatmentStatus] = useState<
    'idle' | 'submitting' | 'awaiting_2way' | 'verifying' | 'success' | 'error'
  >('idle');
  const [treatmentError, setTreatmentError] = useState<string | null>(null);

  // NHIS Bundle (PASS 1번으로 3종)
  const [bundleId, setBundleId] = useState<string | null>(null);
  // 3개 API 각각의 twoWay 컨텍스트 (start 응답에서 추출)
  const [bundleTreatmentTwoWay, setBundleTreatmentTwoWay] = useState<TwoWayContext | null>(null);
  const [bundleHealthTwoWay, setBundleHealthTwoWay] = useState<TwoWayContext | null>(null);
  const [bundleHealthAgeTwoWay, setBundleHealthAgeTwoWay] = useState<TwoWayContext | null>(null);
  const [bundleResult, setBundleResult] = useState<NhisBundleContent | null>(null);
  const [bundleStatus, setBundleStatus] = useState<
    'idle' | 'submitting' | 'awaiting_2way' | 'verifying' | 'success' | 'error'
  >('idle');
  const [bundleError, setBundleError] = useState<string | null>(null);
  const [bundleStartInfo, setBundleStartInfo] = useState<{ treatment: boolean; health: boolean; healthAge: boolean } | null>(null);

  const [previewIndex, setPreviewIndex] = useState(0);

  const sortedPreviews = useMemo(() => {
    if (!health?.resPreviewList) return [];
    return [...health.resPreviewList].sort((a, b) => {
      const da = (a.resCheckupYear ?? '') + (a.resCheckupDate ?? '');
      const db = (b.resCheckupYear ?? '') + (b.resCheckupDate ?? '');
      return db.localeCompare(da);
    });
  }, [health]);

  useEffect(() => { setPreviewIndex(0); }, [health]);

  const baseReport: InsuranceReport | null = useMemo(() => {
    if (!health) return null;
    const validBirth = /^\d{8}$/.test(birthDate) ? birthDate : undefined;
    return buildReport({
      health,
      contract: contract ?? undefined,
      customer: {
        name: userName || undefined,
        gender: gender || undefined,
        birthDate: validBirth,
        managerName: user?.name ?? undefined,
        branchName: '주식회사 SBT',
      },
    });
  }, [health, contract, userName, birthDate, gender, user]);

  // 사주풀이 — Gemini 비동기 호출. 결과 도착 시 enrichedReport에 주입.
  // 조회 경로(saju_loading 상태)는 결과 도착 후 success로 전환하여 조회 단계의 일부로 처리.
  // 픽스처 경로는 success 상태에서 백그라운드로 채우고 download 버튼만 비활성화.
  const [saju, setSaju] = useState<SajuResult | null>(null);
  const [sajuLoading, setSajuLoading] = useState(false);
  useEffect(() => {
    if (!baseReport) return;
    let cancelled = false;
    // 비동기 시작 시점을 microtask로 미뤄 cascading render lint 회피
    Promise.resolve().then(() => {
      if (cancelled) return;
      setSajuLoading(true);
      computeSaju(baseReport)
        .then((result) => {
          if (cancelled) return;
          setSaju(result ?? null);
        })
        .finally(() => {
          if (cancelled) return;
          setSajuLoading(false);
          // 조회 경로: saju_loading → success 전환
          setStatus((prev) => (prev === 'saju_loading' ? 'success' : prev));
        });
    });
    return () => { cancelled = true; };
  }, [baseReport]);

  const reportDomain: InsuranceReport | null = useMemo(() => {
    if (!baseReport) return null;
    if (!saju) return baseReport;
    return { ...baseReport, estimates: { ...baseReport.estimates, saju } };
  }, [baseReport, saju]);

  const healthInput: HealthCheckupAuthInput = {
    userName,
    birthDate,
    phoneNo,
    telecom: nhisTelecom(telecom),
    loginTypeLevel: provider,
    inquiryType: '5',
    type: '1',
  };

  const contractInput: ContractInfoAuthInput = {
    id: creditId,
    password: creditPw,
    userName,
    birthDate,
    phoneNo,
    telecom,
    authMethod,
  };

  const treatmentInput: TreatmentAuthInput = {
    userName,
    birthDate,
    phoneNo,
    telecom: nhisTelecom(telecom),
    loginTypeLevel: provider,
    startDate: treatmentStartDate || undefined,
    endDate: treatmentEndDate || undefined,
    type: '0',                  // 0:전체 (본인 + 영유아)
    drugImageYN: '0',
    medicationDirectionYN: '0',
    detailYN: '1',              // 상세 포함 — 어떤 데이터가 오는지 확인용
  };

  const wantsContract = !!(creditId && creditPw);
  const formDisabled = status !== 'idle' && status !== 'error' && status !== 'success';
  const canSubmit = !!(userName && birthDate && phoneNo) && (!wantsContract || (creditId && creditPw));
  const canSubmitTreatment = !!(userName && birthDate && phoneNo) && treatmentStatus !== 'submitting' && treatmentStatus !== 'verifying';

  // ───────────── 핸들러 ─────────────

  function asMessage(e: unknown): string {
    return e instanceof Error ? e.message : String(e);
  }

  async function handleSubmit() {
    setStatus('health_submitting');
    setError(null);
    setHealth(null);
    setContract(null);
    setHealthTwoWay(null);
    setContractTwoWay(null);
    try {
      const res = await requestHealthCheckup(healthInput);
      await processHealth(res);
    } catch (e) {
      setError(asMessage(e));
      setStatus('error');
    }
  }

  async function processHealth(res: Awaited<ReturnType<typeof requestHealthCheckup>>) {
    if (isSuccess(res)) {
      setHealth(res.data);
      await proceedToContract();
      return;
    }
    if (isContinue2Way(res)) {
      const d = res.data ?? {};
      if (d.jobIndex == null || d.threadIndex == null || !d.jti || d.twoWayTimestamp == null) {
        throw new Error(`추가인증 정보 누락: ${JSON.stringify(d)}`);
      }
      setHealthTwoWay({
        jobIndex: d.jobIndex,
        threadIndex: d.threadIndex,
        jti: d.jti,
        twoWayTimestamp: d.twoWayTimestamp,
      });
      setStatus('health_awaiting_2way');
      return;
    }
    throw new Error(`[${res?.result?.code}] ${res?.result?.message ?? '알 수 없는 오류'}`);
  }

  async function handleVerifyHealth() {
    if (!healthTwoWay) return;
    setStatus('health_verifying');
    setError(null);
    try {
      const res = await resumeHealthCheckup(healthInput, healthTwoWay);
      await processHealth(res);
    } catch (e) {
      setError(asMessage(e));
      setStatus('error');
    }
  }

  async function proceedToContract() {
    if (!wantsContract) {
      setStatus('saju_loading');
      return;
    }
    setStatus('contract_submitting');
    try {
      const res = await requestContractInfo(contractInput);
      await processContract(res);
    } catch (e) {
      setError(asMessage(e));
      setStatus('error');
    }
  }

  async function processContract(res: Awaited<ReturnType<typeof requestContractInfo>>) {
    if (isSuccess(res)) {
      setContract(res.data);
      setStatus('saju_loading');
      return;
    }
    if (isContinue2Way(res)) {
      const d = res.data ?? {};
      if (d.jobIndex == null || d.threadIndex == null || !d.jti || d.twoWayTimestamp == null) {
        throw new Error(`추가인증 정보 누락: ${JSON.stringify(d)}`);
      }
      setContractTwoWay({
        jobIndex: d.jobIndex,
        threadIndex: d.threadIndex,
        jti: d.jti,
        twoWayTimestamp: d.twoWayTimestamp,
      });
      setSmsAuthNo('');
      setStatus(authMethod === '1' ? 'contract_awaiting_pass' : 'contract_awaiting_sms');
      return;
    }
    throw new Error(`[${res?.result?.code}] ${res?.result?.message ?? '알 수 없는 오류'}`);
  }

  async function handleVerifyContract() {
    if (!contractTwoWay) return;
    if (authMethod === '0' && !smsAuthNo) {
      setError('SMS 인증번호를 입력해주세요.');
      return;
    }
    setStatus('contract_verifying');
    setError(null);
    try {
      const verify: ContractVerifyValue = authMethod === '1'
        ? { kind: 'simple', ok: true }
        : { kind: 'sms', smsAuthNo };
      const res = await resumeContractInfo(contractInput, contractTwoWay, verify);
      await processContract(res);
    } catch (e) {
      setError(asMessage(e));
      setStatus('error');
    }
  }

  function handleReset() {
    setStatus('idle');
    setError(null);
    setHealthTwoWay(null);
    setContractTwoWay(null);
    setHealth(null);
    setContract(null);
    setSmsAuthNo('');
  }

  // ───────────── 진료 및 투약 (독립 흐름) ─────────────

  async function handleSubmitTreatment() {
    setTreatmentStatus('submitting');
    setTreatmentError(null);
    setTreatment(null);
    setTreatmentTwoWay(null);
    try {
      const res = await requestTreatment(treatmentInput);
      await processTreatment(res);
    } catch (e) {
      setTreatmentError(asMessage(e));
      setTreatmentStatus('error');
    }
  }

  async function processTreatment(res: Awaited<ReturnType<typeof requestTreatment>>) {
    if (isSuccess(res)) {
      setTreatment(res.data);
      setTreatmentStatus('success');
      return;
    }
    if (isContinue2Way(res)) {
      const d = (res.data ?? {}) as Record<string, unknown>;
      const jobIndex = d.jobIndex as number | undefined;
      const threadIndex = d.threadIndex as number | undefined;
      const jti = d.jti as string | undefined;
      const twoWayTimestamp = d.twoWayTimestamp as number | undefined;
      if (jobIndex == null || threadIndex == null || !jti || twoWayTimestamp == null) {
        throw new Error(`추가인증 정보 누락: ${JSON.stringify(d)}`);
      }
      setTreatmentTwoWay({ jobIndex, threadIndex, jti, twoWayTimestamp });
      setTreatmentStatus('awaiting_2way');
      return;
    }
    throw new Error(`[${res?.result?.code}] ${res?.result?.message ?? '알 수 없는 오류'}`);
  }

  async function handleVerifyTreatment() {
    if (!treatmentTwoWay) return;
    setTreatmentStatus('verifying');
    setTreatmentError(null);
    try {
      const res = await resumeTreatment(treatmentInput, treatmentTwoWay);
      await processTreatment(res);
    } catch (e) {
      setTreatmentError(asMessage(e));
      setTreatmentStatus('error');
    }
  }

  function handleResetTreatment() {
    setTreatmentStatus('idle');
    setTreatmentError(null);
    setTreatmentTwoWay(null);
    setTreatment(null);
  }

  // ───────────── NHIS Bundle 핸들러 (PASS 1번으로 3종) ─────────────

  const bundleInput: NhisBundleAuthInput = {
    userName,
    birthDate,
    phoneNo,
    telecom: nhisTelecom(telecom),
    loginTypeLevel: provider,
  };

  const canSubmitBundle = !!(userName && birthDate && phoneNo)
    && bundleStatus !== 'submitting' && bundleStatus !== 'verifying';

  /** CODEF 1차 응답에서 twoWay 컨텍스트 추출 — continue2Way=true 일 때만. */
  function extractTwoWay(first: { result?: { code?: string }; data?: unknown } | null | undefined): TwoWayContext | null {
    if (!first) return null;
    const d = (first.data ?? {}) as Record<string, unknown>;
    const continue2 = first.result?.code === 'CF-03002' || d.continue2Way === true;
    if (!continue2) return null;
    const jobIndex = d.jobIndex as number | undefined;
    const threadIndex = d.threadIndex as number | undefined;
    const jti = d.jti as string | undefined;
    const twoWayTimestamp = d.twoWayTimestamp as number | undefined;
    if (jobIndex == null || threadIndex == null || !jti || twoWayTimestamp == null) return null;
    return { jobIndex, threadIndex, jti, twoWayTimestamp };
  }

  async function handleSubmitBundle() {
    setBundleStatus('submitting');
    setBundleError(null);
    setBundleResult(null);
    setBundleId(null);
    setBundleTreatmentTwoWay(null);
    setBundleHealthTwoWay(null);
    setBundleHealthAgeTwoWay(null);
    setBundleStartInfo(null);
    try {
      const res = await requestNhisBundle(bundleInput);
      setBundleId(res.id);
      const tTw = extractTwoWay(res.treatmentFirst);
      const hTw = extractTwoWay(res.healthCheckupFirst);
      const aTw = extractTwoWay(res.healthAgeFirst);
      setBundleTreatmentTwoWay(tTw);
      setBundleHealthTwoWay(hTw);
      setBundleHealthAgeTwoWay(aTw);
      setBundleStartInfo({ treatment: !!tTw, health: !!hTw, healthAge: !!aTw });
      // 최소 1개라도 twoWay 가 추출됐으면 인증 대기 진입
      if (tTw || hTw || aTw) {
        setBundleStatus('awaiting_2way');
      } else {
        // 3개 모두 실패 — start 응답의 첫 result.code 보여주기
        const firstCode = res.treatmentFirst?.result?.code
          ?? res.healthCheckupFirst?.result?.code
          ?? res.healthAgeFirst?.result?.code
          ?? '?';
        const firstMsg = res.treatmentFirst?.result?.message
          ?? res.healthCheckupFirst?.result?.message
          ?? res.healthAgeFirst?.result?.message
          ?? '추가인증 컨텍스트가 없습니다';
        throw new Error(`[${firstCode}] ${firstMsg}`);
      }
    } catch (e) {
      setBundleError(asMessage(e));
      setBundleStatus('error');
    }
  }

  async function handleVerifyBundle() {
    if (!bundleId) return;
    setBundleStatus('verifying');
    setBundleError(null);
    try {
      const res = await resumeNhisBundle(bundleInput, bundleId, {
        treatmentTwoWay: bundleTreatmentTwoWay,
        healthCheckupTwoWay: bundleHealthTwoWay,
        healthAgeTwoWay: bundleHealthAgeTwoWay,
      });
      setBundleResult(res);
      setBundleStatus('success');
    } catch (e) {
      setBundleError(asMessage(e));
      setBundleStatus('error');
    }
  }

  function handleResetBundle() {
    setBundleStatus('idle');
    setBundleError(null);
    setBundleId(null);
    setBundleTreatmentTwoWay(null);
    setBundleHealthTwoWay(null);
    setBundleHealthAgeTwoWay(null);
    setBundleStartInfo(null);
    setBundleResult(null);
  }

  async function handleLoadFixture(name: string) {
    setError(null);
    try {
      const { profile, health: h, contract: c } = await loadFixtureFor(name);
      setHealth(h);
      setContract(c);
      setUserName(profile.name);
      setBirthDate(profile.birthDate);
      setGender(profile.gender);
      setStatus('success');
    } catch (e) {
      setError(asMessage(e));
      setStatus('error');
    }
  }

  // 익명 다운로드 — 실제 데이터로 보고서 생성 후 이름/생년월일 마스킹해서 PDF 다운로드
  const [anonDownloading, setAnonDownloading] = useState<string | null>(null);

  async function handleAnonymizedDownload(name: string) {
    setAnonDownloading(name);
    setError(null);
    try {
      const { profile, health: h, contract: c } = await loadFixtureFor(name);
      const validBirth = /^\d{8}$/.test(profile.birthDate) ? profile.birthDate : undefined;
      const baseReport = buildReport({
        health: h,
        contract: c,
        customer: {
          name: profile.name,
          gender: profile.gender,
          birthDate: validBirth,
          managerName: user?.name ?? undefined,
          branchName: '주식회사 SBT',
        },
      });
      const saju = await computeSaju(baseReport);
      const maskedReport: InsuranceReport = {
        ...baseReport,
        estimates: { ...baseReport.estimates, saju: saju ?? undefined },
        customer: {
          ...baseReport.customer,
          name: '고객',
          birthDate: undefined,
          insuredAgeDate: undefined,
        },
      };
      const blob = await pdf(<Report report={maskedReport} />).toBlob();
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = `보장분석_익명_${name}_${new Date().toISOString().slice(0, 10).replace(/-/g, '')}.pdf`;
      document.body.appendChild(a);
      a.click();
      document.body.removeChild(a);
      URL.revokeObjectURL(url);
    } catch (e) {
      setError(asMessage(e));
    } finally {
      setAnonDownloading(null);
    }
  }

  // ───────────── render ─────────────

  return (
    <div className="fch-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '실험실', onClick: () => navigate('/planner/dev-test') },
          { label: '보고서 산출' },
        ]}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />
      <div className="fch-content">
        <div className="fch-page-header">
          <div>
            <h1 className="fch-title">보고서 산출</h1>
            <p className="fch-subtitle">
              건강검진 + 보유 보험계약 (CODEF · 데모) — 한 폼 두 인증 흐름
            </p>
          </div>
        </div>

        {/* 본인 정보 카드 */}
        <section style={cardStyle}>
          <h2 style={sectionTitleStyle}>본인 정보 (양 API 공통)</h2>
          <div style={formGridStyle}>
            <Field label="이름">
              <input style={inputStyle} value={userName}
                onChange={(e) => setUserName(e.target.value)} placeholder="홍길동" disabled={formDisabled} />
            </Field>
            <Field label="생년월일 (YYYYMMDD)">
              <input style={inputStyle} value={birthDate}
                onChange={(e) => setBirthDate(e.target.value.replace(/\D/g, '').slice(0, 8))}
                placeholder="19910507" disabled={formDisabled} />
            </Field>
            <Field label="성별">
              <select style={inputStyle} value={gender}
                onChange={(e) => setGender(e.target.value as Gender)} disabled={formDisabled}>
                <option value="">선택</option>
                <option value="남">남</option>
                <option value="여">여</option>
              </select>
            </Field>
            <Field label="휴대폰">
              <input style={inputStyle} value={phoneNo}
                onChange={(e) => setPhoneNo(e.target.value.replace(/\D/g, '').slice(0, 11))}
                placeholder="01012345678" disabled={formDisabled} />
            </Field>
            <Field label="통신사">
              <select style={inputStyle} value={telecom}
                onChange={(e) => setTelecom(e.target.value as ContractTelecom)} disabled={formDisabled}>
                {TELECOM_OPTIONS.map((o) => (
                  <option key={o.value} value={o.value}>{o.label}</option>
                ))}
              </select>
            </Field>
          </div>
        </section>

        {/* 1단계 — 건강검진 인증 */}
        <section style={{ ...cardStyle, marginTop: 16 }}>
          <h2 style={sectionTitleStyle}>① 건강검진 — 간편인증 제공처</h2>
          <div style={formGridStyle}>
            <Field label="제공처">
              <select style={inputStyle} value={provider}
                onChange={(e) => setProvider(e.target.value as SimpleAuthProvider)} disabled={formDisabled}>
                {PROVIDER_OPTIONS.map((o) => (
                  <option key={o.value} value={o.value}>{o.label}</option>
                ))}
              </select>
            </Field>
          </div>
        </section>

        {/* 2단계 — 보험계약 인증 (옵션) */}
        <section style={{ ...cardStyle, marginTop: 16 }}>
          <h2 style={sectionTitleStyle}>② 보험계약 — 크레딧포유 (선택)</h2>
          <p style={hintStyle}>
            크레딧포유(한국신용정보원) 자체 ID/비번이 필요합니다. 비워두면 건강검진만 조회됩니다.
          </p>
          <div style={formGridStyle}>
            <Field label="크레딧포유 ID">
              <input style={inputStyle} value={creditId} autoComplete="off"
                onChange={(e) => setCreditId(e.target.value)} placeholder="ID (6~12자)" disabled={formDisabled} />
            </Field>
            <Field label="비밀번호">
              <input style={inputStyle} value={creditPw} type="password" autoComplete="new-password"
                onChange={(e) => setCreditPw(e.target.value)} placeholder="비밀번호 (9~20자)" disabled={formDisabled} />
            </Field>
            <Field label="본인인증 방식">
              <select style={inputStyle} value={authMethod}
                onChange={(e) => setAuthMethod(e.target.value as ContractAuthMethod)} disabled={formDisabled}>
                {AUTH_METHOD_OPTIONS.map((o) => (
                  <option key={o.value} value={o.value}>{o.label}</option>
                ))}
              </select>
            </Field>
          </div>
        </section>

        {/* 액션 버튼 */}
        <div style={{ display: 'flex', gap: 8, marginTop: 16, flexWrap: 'wrap' }}>
          <button type="button" style={primaryBtn(!canSubmit || formDisabled)}
            onClick={handleSubmit} disabled={!canSubmit || formDisabled}>
            {status === 'health_submitting' || status === 'contract_submitting'
              ? '요청 중...'
              : status === 'saju_loading'
                ? '사주풀이 분석 중...'
                : '조회'}
          </button>
          {hasFixtures() && AVAILABLE_FIXTURES.map((name) => (
            <button key={name} type="button" style={secondaryBtn}
              onClick={() => handleLoadFixture(name)}
              disabled={formDisabled || anonDownloading != null}>
              픽스처: {name}
            </button>
          ))}
          {hasFixtures() && AVAILABLE_FIXTURES.filter((n) => ANONYMIZED_FIXTURES.includes(n)).map((name) => (
            <button key={`anon-${name}`} type="button" style={secondaryBtn}
              onClick={() => handleAnonymizedDownload(name)}
              disabled={formDisabled || anonDownloading != null}>
              {anonDownloading === name ? `${name} 익명 다운 중...` : `🔒 ${name} 익명 다운`}
            </button>
          ))}
          {status !== 'idle' && (
            <button type="button" style={secondaryBtn} onClick={handleReset}>초기화</button>
          )}
        </div>

        {/* ───────────── ③ 진료 및 투약 정보 (독립 호출) ───────────── */}
        <section style={{ ...cardStyle, marginTop: 16, borderColor: '#5a4b95' }}>
          <h2 style={sectionTitleStyle}>③ 진료 및 투약 정보 — 어떤 데이터가 오는지 확인</h2>
          <p style={hintStyle}>
            건강보험공단 진료 및 투약정보 API 호출 (CODEF · 간편인증). 본인 정보 + 위에서 선택한 간편인증 제공처로 조회.
            응답 JSON을 그대로 보여줍니다 (보고서 통합 전 검증용).
          </p>
          <div style={formGridStyle}>
            <Field label="시작일 (yyyyMMdd, 미입력 시 1년 전)">
              <input style={inputStyle} value={treatmentStartDate}
                onChange={(e) => setTreatmentStartDate(e.target.value.replace(/[^0-9]/g, '').slice(0, 8))}
                placeholder="예: 20240101" disabled={treatmentStatus === 'submitting' || treatmentStatus === 'verifying'} />
            </Field>
            <Field label="종료일 (yyyyMMdd, 미입력 시 당일)">
              <input style={inputStyle} value={treatmentEndDate}
                onChange={(e) => setTreatmentEndDate(e.target.value.replace(/[^0-9]/g, '').slice(0, 8))}
                placeholder="예: 20260515" disabled={treatmentStatus === 'submitting' || treatmentStatus === 'verifying'} />
            </Field>
          </div>
          <div style={{ display: 'flex', gap: 8, marginTop: 12, flexWrap: 'wrap' }}>
            <button type="button" style={primaryBtn(!canSubmitTreatment)}
              onClick={handleSubmitTreatment} disabled={!canSubmitTreatment}>
              {treatmentStatus === 'submitting' ? '요청 중...' :
                treatmentStatus === 'verifying' ? '인증 확인 중...' : '진료/투약 조회'}
            </button>
            {treatmentStatus !== 'idle' && treatmentStatus !== 'submitting' && treatmentStatus !== 'verifying' && (
              <button type="button" style={secondaryBtn} onClick={handleResetTreatment}>초기화</button>
            )}
          </div>

          {treatmentStatus === 'awaiting_2way' && (
            <div style={{ marginTop: 12, padding: 12, background: 'rgba(108,114,255,0.08)', borderRadius: 6 }}>
              <p style={infoTextStyle}>
                📱 {PROVIDER_OPTIONS.find((o) => o.value === provider)?.label} 앱에서 인증 요청이 도착했습니다.
                앱에서 인증을 완료한 뒤 아래 버튼을 눌러주세요. (제한 4분 30초)
              </p>
              <button type="button" style={{ ...primaryBtn(false), marginTop: 8 }} onClick={handleVerifyTreatment}>
                인증 완료
              </button>
            </div>
          )}

          {treatmentStatus === 'error' && treatmentError && (
            <div style={{ marginTop: 12, padding: 12, background: 'rgba(229,115,115,0.1)', borderRadius: 6, borderLeft: '3px solid var(--color-danger)' }}>
              <pre style={errorPreStyle}>{treatmentError}</pre>
            </div>
          )}

          {treatmentStatus === 'success' && treatment && (
            <div style={{ marginTop: 16 }}>
              <h3 style={{ fontSize: 14, fontWeight: 600, marginBottom: 6, color: 'var(--text-default)' }}>
                응답 데이터 (resType/resTreatStartDate/resHospitalName/resMediDetailList ...)
              </h3>
              {Array.isArray(treatment)
                ? <p style={{ fontSize: 12, color: 'var(--text-muted)', marginBottom: 6 }}>총 {treatment.length}건 (배열)</p>
                : <p style={{ fontSize: 12, color: 'var(--text-muted)', marginBottom: 6 }}>1건 (단일 객체)</p>}
              <pre style={{
                background: '#0f1219', color: '#e6edf3', padding: 14, borderRadius: 6,
                fontSize: 11, lineHeight: 1.5, maxHeight: 500, overflow: 'auto',
                fontFamily: 'ui-monospace, SFMono-Regular, Menlo, monospace',
              }}>{JSON.stringify(treatment, null, 2)}</pre>
            </div>
          )}
        </section>

        {/* ───────────── ④ NHIS 묶음 — PASS 1번으로 3종 받기 ───────────── */}
        <section style={{ ...cardStyle, marginTop: 16, borderColor: '#4b7295' }}>
          <h2 style={sectionTitleStyle}>④ NHIS 묶음 — PASS 1번 인증으로 3종 데이터 받기</h2>
          <p style={hintStyle}>
            CODEF 다건요청 (id 묶음) 패턴 활용. 본인 정보 + 위 간편인증 제공처로 1번만 인증하면
            <strong> 진료/투약(1년) + 건강검진 + 건강나이</strong> 결과를 한 번에 받아옵니다.
          </p>
          <div style={{ display: 'flex', gap: 8, marginTop: 8, flexWrap: 'wrap' }}>
            <button type="button" style={primaryBtn(!canSubmitBundle)}
              onClick={handleSubmitBundle} disabled={!canSubmitBundle}>
              {bundleStatus === 'submitting' ? '요청 중...' :
                bundleStatus === 'verifying' ? '3종 호출 중...' : 'NHIS 3종 묶음 조회'}
            </button>
            {bundleStatus !== 'idle' && bundleStatus !== 'submitting' && bundleStatus !== 'verifying' && (
              <button type="button" style={secondaryBtn} onClick={handleResetBundle}>초기화</button>
            )}
          </div>

          {bundleStatus === 'awaiting_2way' && (
            <div style={{ marginTop: 12, padding: 12, background: 'rgba(75,114,149,0.12)', borderRadius: 6 }}>
              <p style={infoTextStyle}>
                📱 {PROVIDER_OPTIONS.find((o) => o.value === provider)?.label} 앱에서 인증 요청이 도착했습니다.
                인증 완료 후 버튼을 눌러주세요. 같은 id 로 묶인 3개 API 가 1번 인증으로 충족됩니다.
              </p>
              {bundleStartInfo && (
                <p style={{ ...infoTextStyle, fontSize: 12, marginTop: 6, color: 'var(--text-muted)' }}>
                  1차 응답: 진료/투약 {bundleStartInfo.treatment ? '✓' : '✗'} · 건강검진 {bundleStartInfo.health ? '✓' : '✗'} · 건강나이 {bundleStartInfo.healthAge ? '✓' : '✗'}
                </p>
              )}
              <p style={{ ...infoTextStyle, fontSize: 11, color: 'var(--text-muted)', marginTop: 4 }}>
                bundle id: <code>{bundleId}</code>
              </p>
              <button type="button" style={{ ...primaryBtn(false), marginTop: 8 }} onClick={handleVerifyBundle}>
                인증 완료 — 3종 데이터 받기
              </button>
            </div>
          )}

          {bundleStatus === 'error' && bundleError && (
            <div style={{ marginTop: 12, padding: 12, background: 'rgba(229,115,115,0.1)', borderRadius: 6, borderLeft: '3px solid var(--color-danger)' }}>
              <pre style={errorPreStyle}>{bundleError}</pre>
            </div>
          )}

          {bundleStatus === 'success' && bundleResult && (
            <div style={{ marginTop: 16, display: 'flex', flexDirection: 'column', gap: 14 }}>
              <h3 style={{ fontSize: 14, fontWeight: 600, color: 'var(--text-default)', margin: 0 }}>
                묶음 응답 (bundle id: <code>{bundleResult.id}</code>)
              </h3>
              {bundleResult.errors && Object.keys(bundleResult.errors).length > 0 && (
                <div style={{ padding: 10, background: 'rgba(229,165,75,0.12)', borderRadius: 6, fontSize: 12 }}>
                  <strong style={{ color: '#d97706' }}>부분 실패:</strong>
                  <pre style={{ margin: '4px 0 0', fontSize: 11, color: 'var(--text-default)' }}>
                    {JSON.stringify(bundleResult.errors, null, 2)}
                  </pre>
                </div>
              )}
              {(['treatment', 'healthCheckup', 'healthAge'] as const).map((key) => {
                const v = bundleResult[key];
                const label = key === 'treatment' ? '① 진료 및 투약' :
                  key === 'healthCheckup' ? '② 건강검진' : '③ 건강나이';
                return (
                  <details key={key} open>
                    <summary style={{ cursor: 'pointer', fontSize: 13, fontWeight: 600, color: 'var(--accent)', marginBottom: 4 }}>
                      {label} — {v?.result?.code ?? 'null'} {v?.result?.message ? `(${v.result.message})` : ''}
                    </summary>
                    <pre style={{
                      background: '#0f1219', color: '#e6edf3', padding: 14, borderRadius: 6,
                      fontSize: 11, lineHeight: 1.5, maxHeight: 350, overflow: 'auto',
                      fontFamily: 'ui-monospace, SFMono-Regular, Menlo, monospace',
                    }}>{JSON.stringify(v, null, 2)}</pre>
                  </details>
                );
              })}
            </div>
          )}
        </section>

        {/* 인증 안내 / 진행 상태 */}
        {status === 'health_awaiting_2way' && (
          <section style={{ ...cardStyle, marginTop: 16 }}>
            <h2 style={sectionTitleStyle}>📱 1단계 — 건강검진 인증 대기 중</h2>
            <p style={infoTextStyle}>
              {PROVIDER_OPTIONS.find((o) => o.value === provider)?.label} 앱에서 인증 요청이 도착했습니다.
              앱에서 인증을 완료한 뒤 아래 버튼을 눌러주세요. (제한 4분 30초)
            </p>
            <button type="button" style={{ ...primaryBtn(false), marginTop: 12 }} onClick={handleVerifyHealth}>
              인증 완료
            </button>
          </section>
        )}

        {status === 'health_verifying' && (
          <section style={{ ...cardStyle, marginTop: 16 }}>
            <p style={infoTextStyle}>건강검진 결과 수신 중...</p>
          </section>
        )}

        {status === 'contract_submitting' && (
          <section style={{ ...cardStyle, marginTop: 16 }}>
            <p style={infoTextStyle}>건강검진 완료 ✓ — 이어서 보험 정보 조회 시작...</p>
          </section>
        )}

        {status === 'saju_loading' && (
          <section style={{ ...cardStyle, marginTop: 16 }}>
            <p style={infoTextStyle}>건강·계약 정보 수신 완료 ✓ — 사주풀이 분석 중...</p>
          </section>
        )}

        {status === 'contract_awaiting_sms' && (
          <section style={{ ...cardStyle, marginTop: 16 }}>
            <h2 style={sectionTitleStyle}>📱 2단계 — SMS 인증번호 입력</h2>
            <p style={infoTextStyle}>
              {phoneNo}로 발송된 SMS 인증번호를 입력해주세요.
            </p>
            <div style={{ display: 'flex', gap: 8, marginTop: 12 }}>
              <input
                style={{ ...inputStyle, flex: 1, maxWidth: 200 }}
                value={smsAuthNo}
                onChange={(e) => setSmsAuthNo(e.target.value.replace(/\D/g, '').slice(0, 6))}
                placeholder="6자리 숫자"
                inputMode="numeric"
              />
              <button type="button" style={primaryBtn(!smsAuthNo)} onClick={handleVerifyContract} disabled={!smsAuthNo}>
                인증 확인
              </button>
            </div>
          </section>
        )}

        {status === 'contract_awaiting_pass' && (
          <section style={{ ...cardStyle, marginTop: 16 }}>
            <h2 style={sectionTitleStyle}>📱 2단계 — PASS 앱 인증 대기 중</h2>
            <p style={infoTextStyle}>
              PASS 앱에서 인증 요청이 도착했습니다. 인증을 완료한 뒤 아래 버튼을 눌러주세요.
            </p>
            <button type="button" style={{ ...primaryBtn(false), marginTop: 12 }} onClick={handleVerifyContract}>
              인증 완료
            </button>
          </section>
        )}

        {status === 'contract_verifying' && (
          <section style={{ ...cardStyle, marginTop: 16 }}>
            <p style={infoTextStyle}>보험 계약 정보 수신 중...</p>
          </section>
        )}

        {status === 'error' && error && (
          <section style={{ ...cardStyle, marginTop: 16, borderColor: 'var(--color-danger)' }}>
            <h2 style={{ ...sectionTitleStyle, color: 'var(--color-danger)' }}>오류</h2>
            <pre style={errorPreStyle}>{error}</pre>
          </section>
        )}

        {/* 결과 — 보고서 */}
        {status === 'success' && reportDomain && (
          <section style={{ ...cardStyle, marginTop: 16 }}>
            <h2 style={sectionTitleStyle}>보장분석 보고서</h2>
            <ReportPreviewPanel report={reportDomain} enriching={sajuLoading} />
          </section>
        )}

        {/* 결과 — 검진 디버그 */}
        {status === 'success' && health && (
          <section style={{ ...cardStyle, marginTop: 16 }}>
            <h2 style={sectionTitleStyle}>
              검진 데이터 (디버그){health.resCheckupTarget ? ` · ${health.resCheckupTarget}` : ''}
            </h2>
            {sortedPreviews.length > 0 && (
              <PreviewTimeline
                previews={sortedPreviews}
                index={previewIndex}
                onPrev={() => setPreviewIndex((i) => Math.max(0, i - 1))}
                onNext={() => setPreviewIndex((i) => Math.min(sortedPreviews.length - 1, i + 1))}
              />
            )}
            <details style={{ marginTop: 20 }}>
              <summary style={summaryStyle}>건강검진 원본 응답 (JSON)</summary>
              <pre style={jsonPreStyle}>{JSON.stringify(health, null, 2)}</pre>
            </details>
          </section>
        )}

        {/* 결과 — 보험 디버그 */}
        {status === 'success' && contract && (
          <section style={{ ...cardStyle, marginTop: 16 }}>
            <h2 style={sectionTitleStyle}>보험 계약 데이터 (디버그)</h2>
            <ContractSummary contract={contract} />
            <details style={{ marginTop: 20 }}>
              <summary style={summaryStyle}>보험 원본 응답 (JSON)</summary>
              <pre style={jsonPreStyle}>{JSON.stringify(contract, null, 2)}</pre>
            </details>
          </section>
        )}

        {/* 결과 — 보고서 도메인 모델 (매퍼 검증) */}
        {status === 'success' && reportDomain && (
          <section style={{ ...cardStyle, marginTop: 16 }}>
            <h2 style={sectionTitleStyle}>보고서 도메인 모델 (매퍼 결과)</h2>
            <ReportDomainSummary report={reportDomain} />
            <details style={{ marginTop: 20 }}>
              <summary style={summaryStyle}>도메인 모델 전체 (JSON)</summary>
              <pre style={jsonPreStyle}>{JSON.stringify(reportDomain, null, 2)}</pre>
            </details>
          </section>
        )}

        {/* 결과 — 산출 엔진 검증표 (메디에이지 vs 우리) */}
        {status === 'success' && reportDomain && (
          <section style={{ ...cardStyle, marginTop: 16 }}>
            <h2 style={sectionTitleStyle}>산출 엔진 검증 — 메디에이지 vs 우리 산출</h2>
            <EstimateValidationTable report={reportDomain} />
          </section>
        )}
      </div>
    </div>
  );
}

function ReportDomainSummary({ report }: { report: InsuranceReport }) {
  const { customer, health, insurance } = report;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
      <div style={summaryRowStyle}>
        <span style={summaryRowLabel}>고객</span>
        <span style={summaryRowValue}>
          {customer.name}
          {customer.age != null ? ` · ${customer.age}세` : ''}
          {customer.gender ? ` · ${customer.gender}` : ''}
          {customer.examDate ? ` · 최근검진 ${customer.examDate}` : ''}
        </span>
      </div>
      <div style={summaryRowStyle}>
        <span style={summaryRowLabel}>검진 시계열</span>
        <span style={summaryRowValue}>
          {health.series.length}건 ·{' '}
          {health.series.map((s) => s.year).join(' / ')}
        </span>
      </div>
      <div style={summaryRowStyle}>
        <span style={summaryRowLabel}>최근 BMI/혈압</span>
        <span style={summaryRowValue}>
          {health.latest?.bmi ?? '-'} ·{' '}
          {health.latest?.bloodPressure
            ? `${health.latest.bloodPressure.systolic}/${health.latest.bloodPressure.diastolic}`
            : '-'}
        </span>
      </div>
      <div style={summaryRowStyle}>
        <span style={summaryRowLabel}>질환력</span>
        <span style={summaryRowValue}>
          {(() => {
            const diagnosed = health.questions?.diseases.filter((d) => d.diagnosed).map((d) => d.disease) ?? [];
            const family = health.questions?.diseases.filter((d) => d.familyHistory).map((d) => d.disease) ?? [];
            return [
              `진단 ${diagnosed.length}건${diagnosed.length ? ` (${diagnosed.join(', ')})` : ''}`,
              `가족력 ${family.length}건${family.length ? ` (${family.join(', ')})` : ''}`,
            ].join(' · ');
          })()}
        </span>
      </div>
      <div style={summaryRowStyle}>
        <span style={summaryRowLabel}>계약 합계</span>
        <span style={summaryRowValue}>
          정상 {insurance.totals.activeContractCount}건 / 정액 {insurance.totals.byType.flatRate} ·{' '}
          실손 {insurance.totals.byType.actualLoss} · 자동차 {insurance.totals.byType.car} ·{' '}
          화재 {insurance.totals.byType.property} · 저축 {insurance.totals.byType.savings}
        </span>
      </div>
      <div style={summaryRowStyle}>
        <span style={summaryRowLabel}>실손 지급내역</span>
        <span style={summaryRowValue}>{insurance.payments.length}건</span>
      </div>
      <div style={summaryRowStyle}>
        <span style={summaryRowLabel}>통계</span>
        <span style={summaryRowValue}>
          정액 비교 {insurance.flatRateStats.length}항목 · 실손 가입율 {insurance.actualLossStats.length}항목
        </span>
      </div>

    </div>
  );
}

/** 메디에이지 김종완 PDF 결과 (hardcoded) — 우리 산출과 비교 검증용 */
const MEDIAGE_REFERENCE = {
  bioAge: 31.5,
  organAges: { heart: 31.4, kidney: 30.9, liver: 35.7, pancreas: 41.8, body: 30.2 },
  diseases: {
    obesity: -0.71, hyperlipidemia: -0.27, hypertension: -0.42, diabetes: 0.54,
    ischemicHeart: -0.14, acuteMI: -0.23, cerebrovascular: -0.11, stroke: -0.16, dementia: -0.15,
  },
  cancers: {
    lung: -0.22, liver: 0.04, gallbladder: -0.66, pancreas: 1.11, prostate: -0.28,
    thyroid: -0.24, stomach: -0.11, kidney: -0.38, colon: -0.08, bladder: -0.16,
  },
  expectedAge: 85.5,
  agingRank: 25,
  agingPace: 0.90,
};

function EstimateValidationTable({ report }: { report: InsuranceReport }) {
  const e = report.estimates;
  const m = MEDIAGE_REFERENCE;

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
      <ValidationGroup title="생체나이">
        <ValidationRow label="종합 BA" mediage={`${m.bioAge}세`} ours={e.bioAge ? `${e.bioAge.biologicalAge}세` : '-'} />
        <ValidationRow label="심장 나이" mediage={`${m.organAges.heart}세`} ours={e.organAges?.heart ? `${e.organAges.heart.age}세` : '-'} />
        <ValidationRow label="신장 나이" mediage={`${m.organAges.kidney}세`} ours={e.organAges?.kidney ? `${e.organAges.kidney.age}세` : '-'} />
        <ValidationRow label="간 나이" mediage={`${m.organAges.liver}세`} ours={e.organAges?.liver ? `${e.organAges.liver.age}세` : '-'} />
        <ValidationRow label="췌장 나이" mediage={`${m.organAges.pancreas}세`} ours={e.organAges?.pancreas ? `${e.organAges.pancreas.age}세` : '-'} />
        <ValidationRow label="비만체형 나이" mediage={`${m.organAges.body}세`} ours={e.organAges?.body ? `${e.organAges.body.age}세` : '-'} />
      </ValidationGroup>

      <ValidationGroup title="9종 질병 위험도 (동년배 대비 %)">
        {(['obesity', 'hyperlipidemia', 'hypertension', 'diabetes', 'ischemicHeart', 'acuteMI', 'cerebrovascular', 'stroke', 'dementia'] as const).map((k) => (
          <ValidationRow key={k} label={DISEASE_LABEL[k]}
            mediage={fmtPct(m.diseases[k])}
            ours={e.diseaseRisks?.[k] ? fmtPct(e.diseaseRisks[k]!.relativeRisk) : '-'} />
        ))}
      </ValidationGroup>

      <ValidationGroup title="10종 암 위험도 (동년배 대비 %)">
        {(['lung', 'liver', 'gallbladder', 'pancreas', 'prostate', 'thyroid', 'stomach', 'kidney', 'colon', 'bladder'] as const).map((k) => (
          <ValidationRow key={k} label={CANCER_LABEL[k]}
            mediage={fmtPct(m.cancers[k])}
            ours={e.cancerRisks?.[k] ? fmtPct(e.cancerRisks[k]!.relativeRisk) : '-'} />
        ))}
      </ValidationGroup>

      <ValidationGroup title="노후/사망">
        <ValidationRow label="기대수명" mediage={`${m.expectedAge}세`} ours={e.lifespan ? `${e.lifespan.expectedAge}세` : '-'} />
        <ValidationRow label="노화등수" mediage={`${m.agingRank}등`} ours={e.lifespan?.agingRank != null ? `${e.lifespan.agingRank}등` : '-'} />
        <ValidationRow label="노화속도" mediage={`${m.agingPace}배`} ours={e.lifespan?.agingPace != null ? `${e.lifespan.agingPace}배` : '-'} />
      </ValidationGroup>

      {e.medicalCosts && (
        <ValidationGroup title="의료비 예측 (참고)">
          <ValidationRow label="내년 (본인)" mediage="-" ours={e.medicalCosts.nextYear.self.toLocaleString() + '원'} />
          <ValidationRow label="10년 누적" mediage="-" ours={e.medicalCosts.tenYear.self.toLocaleString() + '원'} />
          <ValidationRow label="생애 누적" mediage="-" ours={e.medicalCosts.lifetime.self.toLocaleString() + '원'} />
        </ValidationGroup>
      )}
    </div>
  );
}

const DISEASE_LABEL: Record<string, string> = {
  obesity: '비만', hyperlipidemia: '고지혈증', hypertension: '고혈압', diabetes: '당뇨병',
  ischemicHeart: '허혈심장질환', acuteMI: '급성심근경색', cerebrovascular: '뇌혈관질환', stroke: '뇌졸중', dementia: '치매',
};
const CANCER_LABEL: Record<string, string> = {
  lung: '폐암', liver: '간암', gallbladder: '담낭암', pancreas: '췌장암', prostate: '전립선암',
  thyroid: '갑상선암', stomach: '위암', kidney: '신장암', colon: '대장암', bladder: '방광암',
};

function fmtPct(rr: number): string {
  return (rr >= 0 ? '+' : '') + (rr * 100).toFixed(0) + '%';
}

function ValidationGroup({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <div>
      <div style={{ fontSize: 13, fontWeight: 600, color: 'var(--text-secondary)', marginBottom: 6 }}>{title}</div>
      <div style={{ display: 'flex', flexDirection: 'column', border: '1px solid var(--border-primary)', borderRadius: 6 }}>
        <div style={{ display: 'flex', padding: '6px 12px', background: 'var(--bg-table-head)', fontSize: 11, fontWeight: 600 }}>
          <div style={{ flex: 2 }}>항목</div>
          <div style={{ flex: 1, textAlign: 'right' }}>메디에이지</div>
          <div style={{ flex: 1, textAlign: 'right' }}>우리 산출</div>
        </div>
        {children}
      </div>
    </div>
  );
}

function ValidationRow({ label, mediage, ours }: { label: string; mediage: string; ours: string }) {
  return (
    <div style={{ display: 'flex', padding: '5px 12px', borderTop: '1px solid var(--border-primary)', fontSize: 12 }}>
      <div style={{ flex: 2 }}>{label}</div>
      <div style={{ flex: 1, textAlign: 'right', color: 'var(--text-muted)' }}>{mediage}</div>
      <div style={{ flex: 1, textAlign: 'right', color: 'var(--accent)', fontWeight: 600 }}>{ours}</div>
    </div>
  );
}

// ───────────── sub components ─────────────

function Field({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <label style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
      <span style={{ fontSize: 13, color: 'var(--text-secondary)' }}>{label}</span>
      {children}
    </label>
  );
}

function PreviewTimeline({
  previews, index, onPrev, onNext,
}: {
  previews: ResPreview[];
  index: number;
  onPrev: () => void;
  onNext: () => void;
}) {
  const current = previews[index];
  const total = previews.length;
  const dateLabel = formatCheckupDate(current?.resCheckupYear, current?.resCheckupDate);
  return (
    <>
      <div style={timelineNavStyle}>
        <button type="button" style={arrowBtn(index === 0)} onClick={onPrev} disabled={index === 0} aria-label="이전">◀</button>
        <div style={{ textAlign: 'center', minWidth: 240 }}>
          <div style={{ fontSize: 16, fontWeight: 600, color: 'var(--text-primary)' }}>{dateLabel}</div>
          {current?.resOrganizationName && (
            <div style={{ fontSize: 12, color: 'var(--text-secondary)', marginTop: 2 }}>
              {current.resOrganizationName}
            </div>
          )}
          <div style={{ fontSize: 11, color: 'var(--text-muted)', marginTop: 4 }}>{index + 1} / {total}</div>
        </div>
        <button type="button" style={arrowBtn(index === total - 1)} onClick={onNext} disabled={index === total - 1} aria-label="다음">▶</button>
      </div>
      <PreviewTable preview={current} />
    </>
  );
}

function PreviewTable({ preview }: { preview?: ResPreview }) {
  if (!preview) return <p style={{ color: 'var(--text-muted)', fontSize: 14 }}>한눈에보기 데이터가 없습니다.</p>;
  return (
    <table style={tableStyle}>
      <tbody>
        {PREVIEW_FIELDS.map((f) => {
          const value = preview[f.key];
          if (!value) return null;
          return (
            <tr key={f.key}>
              <td style={tableLabelStyle}>{f.label}</td>
              <td style={tableValueStyle}>{value}{f.unit ? ` ${f.unit}` : ''}</td>
            </tr>
          );
        })}
      </tbody>
    </table>
  );
}

function ContractSummary({ contract }: { contract: ContractInfoData }) {
  const counts = {
    실손형: contract.resActualLossContractList?.length ?? 0,
    정액형: contract.resFlatRateContractList?.length ?? 0,
    자동차: contract.resCarContractList?.length ?? 0,
    화재특종: contract.resPropertyContractList?.length ?? 0,
    저축성: contract.resSavingsContractList?.length ?? 0,
    실손지급: contract.resActualLossPaymentList?.length ?? 0,
  };
  return (
    <div style={{ display: 'flex', flexWrap: 'wrap', gap: 12 }}>
      {Object.entries(counts).map(([label, count]) => (
        <div key={label} style={summaryChipStyle}>
          <div style={{ fontSize: 12, color: 'var(--text-secondary)' }}>{label}</div>
          <div style={{ fontSize: 20, fontWeight: 700, color: 'var(--text-primary)', marginTop: 2 }}>
            {count}<span style={{ fontSize: 13, color: 'var(--text-muted)', marginLeft: 4 }}>건</span>
          </div>
        </div>
      ))}
    </div>
  );
}

function formatCheckupDate(year?: string, date?: string): string {
  if (!year) return '';
  if (!date) return `${year}년`;
  const md = date.length >= 4 ? date.slice(-4) : date;
  return `${year}.${md.slice(0, 2)}.${md.slice(2, 4)} 검진`;
}

// ───────────── styles ─────────────

const cardStyle: React.CSSProperties = {
  background: 'var(--bg-secondary)',
  border: '1px solid var(--border-primary)',
  borderRadius: 12,
  padding: 20,
};

const sectionTitleStyle: React.CSSProperties = {
  fontSize: 16,
  fontWeight: 600,
  color: 'var(--text-primary)',
  marginBottom: 16,
};

const formGridStyle: React.CSSProperties = {
  display: 'grid',
  gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))',
  gap: 12,
};

const inputStyle: React.CSSProperties = {
  height: 36,
  padding: '0 12px',
  fontSize: 14,
  background: 'var(--bg-input)',
  color: 'var(--text-primary)',
  border: '1px solid var(--border-input)',
  borderRadius: 6,
};

const hintStyle: React.CSSProperties = {
  fontSize: 13,
  color: 'var(--text-muted)',
  marginBottom: 12,
  marginTop: -4,
};

const infoTextStyle: React.CSSProperties = {
  color: 'var(--text-secondary)',
  fontSize: 14,
  lineHeight: 1.6,
};

function primaryBtn(disabled: boolean): React.CSSProperties {
  return {
    height: 38,
    padding: '0 20px',
    fontSize: 14,
    fontWeight: 600,
    background: disabled ? 'var(--bg-tertiary)' : 'var(--accent)',
    color: disabled ? 'var(--text-muted)' : 'var(--text-on-accent)',
    border: 'none',
    borderRadius: 6,
    cursor: disabled ? 'not-allowed' : 'pointer',
  };
}

const secondaryBtn: React.CSSProperties = {
  height: 38,
  padding: '0 16px',
  fontSize: 14,
  background: 'transparent',
  color: 'var(--text-secondary)',
  border: '1px solid var(--border-primary)',
  borderRadius: 6,
  cursor: 'pointer',
};

const timelineNavStyle: React.CSSProperties = {
  display: 'flex',
  alignItems: 'center',
  justifyContent: 'center',
  gap: 16,
  padding: '12px 0 20px',
  borderBottom: '1px solid var(--border-primary)',
  marginBottom: 16,
};

function arrowBtn(disabled: boolean): React.CSSProperties {
  return {
    width: 36,
    height: 36,
    fontSize: 14,
    background: 'var(--bg-input)',
    color: disabled ? 'var(--text-muted)' : 'var(--text-primary)',
    border: '1px solid var(--border-input)',
    borderRadius: '50%',
    cursor: disabled ? 'not-allowed' : 'pointer',
    opacity: disabled ? 0.4 : 1,
  };
}

const tableStyle: React.CSSProperties = {
  width: '100%',
  borderCollapse: 'collapse',
  fontSize: 14,
};

const tableLabelStyle: React.CSSProperties = {
  width: 160,
  padding: '8px 12px',
  background: 'var(--bg-table-head)',
  color: 'var(--text-secondary)',
  borderBottom: '1px solid var(--border-table)',
  textAlign: 'left',
  fontWeight: 500,
};

const tableValueStyle: React.CSSProperties = {
  padding: '8px 12px',
  color: 'var(--text-primary)',
  borderBottom: '1px solid var(--border-table)',
};

const errorPreStyle: React.CSSProperties = {
  fontSize: 13,
  color: 'var(--color-danger)',
  background: 'var(--bg-tertiary)',
  padding: 12,
  borderRadius: 6,
  whiteSpace: 'pre-wrap',
  wordBreak: 'break-all',
};

const summaryStyle: React.CSSProperties = {
  cursor: 'pointer',
  color: 'var(--text-secondary)',
  fontSize: 13,
};

const jsonPreStyle: React.CSSProperties = {
  marginTop: 8,
  fontSize: 12,
  color: 'var(--text-secondary)',
  background: 'var(--bg-tertiary)',
  padding: 12,
  borderRadius: 6,
  maxHeight: 400,
  overflow: 'auto',
};

const summaryRowStyle: React.CSSProperties = {
  display: 'flex',
  gap: 12,
  alignItems: 'baseline',
  fontSize: 14,
  lineHeight: 1.5,
};

const summaryRowLabel: React.CSSProperties = {
  flex: '0 0 110px',
  color: 'var(--text-secondary)',
  fontWeight: 500,
};

const summaryRowValue: React.CSSProperties = {
  color: 'var(--text-primary)',
  flex: 1,
};

const summaryChipStyle: React.CSSProperties = {
  flex: '0 0 auto',
  minWidth: 100,
  padding: '12px 16px',
  background: 'var(--bg-input)',
  border: '1px solid var(--border-input)',
  borderRadius: 8,
};
