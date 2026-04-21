import { useState } from 'react';

/* ── Types ── */
type Step = 1 | 2 | 3;

interface ClaimForm {
  customerName: string;
  gender: '남성' | '여성' | '';
  ssn1: string;
  policyNumber: string;
  claimReason: string;
  accidentMonth: string;
  accidentDay: string;
  accidentYear: string;
  accidentDetail: string;
}

const CLAIM_REASON_OPTIONS = [
  '선택해주세요',
  '질병 입원',
  '질병 수술',
  '상해 입원',
  '상해 수술',
  '교통사고',
  '화재/재물 피해',
  '사망',
  '기타',
];

/* ── Step indicator ── */
const STEPS = ['기본 정보', '서류 제출', '최종 확인'] as const;

function Stepper({ current }: { current: Step }) {
  return (
    <div className="fccl-stepper">
      {STEPS.map((label, i) => {
        const step = (i + 1) as Step;
        const done = step < current;
        const active = step === current;
        return (
          <div key={label} className="fccl-step-item">
            <div className={`fccl-step-circle${done ? ' done' : active ? ' active' : ''}`}>
              {done ? <span className="material-symbols-rounded">check</span> : step}
            </div>
            <span className={`fccl-step-label${active ? ' active' : done ? ' done' : ''}`}>
              {label}
            </span>
            {i < STEPS.length - 1 && (
              <div className={`fccl-step-line${done ? ' done' : ''}`} />
            )}
          </div>
        );
      })}
    </div>
  );
}

/* ── Step 1: 기본 정보 ── */
function Step1Form({
  form,
  onChange,
  onNext,
}: {
  form: ClaimForm;
  onChange: (k: keyof ClaimForm, v: string) => void;
  onNext: () => void;
}) {
  return (
    <div className="fccl-form-body">
      {/* 고객 정보 */}
      <div className="fccl-section">
        <div className="fccl-section-header">
          <h3 className="fccl-section-title">고객 정보</h3>
          <button className="fccl-lookup-btn">조회</button>
        </div>
        <div className="fccl-fields-grid">
          <div className="fccl-field">
            <label className="fccl-label">고객명</label>
            <input
              className="fccl-input"
              placeholder="이름을 입력하세요"
              value={form.customerName}
              onChange={(e) => onChange('customerName', e.target.value)}
            />
          </div>
          <div className="fccl-field">
            <label className="fccl-label">성별</label>
            <div className="fccl-radio-group">
              {(['남성', '여성'] as const).map((g) => (
                <label key={g} className={`fccl-radio-btn${form.gender === g ? ' selected' : ''}`}>
                  <input
                    type="radio"
                    name="gender"
                    value={g}
                    checked={form.gender === g}
                    onChange={() => onChange('gender', g)}
                  />
                  {g}
                </label>
              ))}
            </div>
          </div>
          <div className="fccl-field fccl-field--wide">
            <label className="fccl-label">주민등록번호</label>
            <div className="fccl-ssn-row">
              <input
                className="fccl-input fccl-ssn-front"
                placeholder="생년월일 6자리 (YYMMDD)"
                maxLength={6}
                value={form.ssn1}
                onChange={(e) => onChange('ssn1', e.target.value)}
              />
              <span className="fccl-ssn-sep">-</span>
              <div className="fccl-ssn-back">●●●●●●●</div>
            </div>
          </div>
          <div className="fccl-field fccl-field--wide">
            <label className="fccl-label">증권번호</label>
            <input
              className="fccl-input"
              placeholder="증권번호를 입력하세요 (예: 1234567890)"
              value={form.policyNumber}
              onChange={(e) => onChange('policyNumber', e.target.value)}
            />
          </div>
        </div>
      </div>

      {/* 청구 상세내역 */}
      <div className="fccl-section">
        <h3 className="fccl-section-title">청구 상세내역</h3>
        <div className="fccl-fields-grid">
          <div className="fccl-field">
            <label className="fccl-label">청구 사유</label>
            <select
              className="fccl-select"
              value={form.claimReason}
              onChange={(e) => onChange('claimReason', e.target.value)}
            >
              {CLAIM_REASON_OPTIONS.map((opt) => (
                <option key={opt} value={opt === '선택해주세요' ? '' : opt}>
                  {opt}
                </option>
              ))}
            </select>
          </div>
          <div className="fccl-field">
            <label className="fccl-label">사고/발병 일자</label>
            <div className="fccl-date-row">
              <input
                className="fccl-input fccl-date-part"
                placeholder="mm"
                maxLength={2}
                value={form.accidentMonth}
                onChange={(e) => onChange('accidentMonth', e.target.value)}
              />
              <span className="fccl-ssn-sep">/</span>
              <input
                className="fccl-input fccl-date-part"
                placeholder="dd"
                maxLength={2}
                value={form.accidentDay}
                onChange={(e) => onChange('accidentDay', e.target.value)}
              />
              <span className="fccl-ssn-sep">/</span>
              <input
                className="fccl-input fccl-date-part fccl-date-year"
                placeholder="yyyy"
                maxLength={4}
                value={form.accidentYear}
                onChange={(e) => onChange('accidentYear', e.target.value)}
              />
            </div>
          </div>
          <div className="fccl-field fccl-field--wide">
            <label className="fccl-label">상세 사고 경위</label>
            <textarea
              className="fccl-textarea"
              placeholder="사고 경위 및 증상에 대해 상세히 기재해 주세요."
              value={form.accidentDetail}
              onChange={(e) => onChange('accidentDetail', e.target.value)}
              rows={4}
            />
          </div>
        </div>
      </div>

      <div className="fccl-sticky-nav">
        <button className="fccl-btn-save">
          <span className="material-symbols-rounded">save</span>
          임시저장
        </button>
        <button className="fccl-btn-primary" onClick={onNext}>
          다음 단계
          <span className="material-symbols-rounded">arrow_forward</span>
        </button>
      </div>
    </div>
  );
}

/* ── Step 2: 서류 제출 ── */
interface UploadedFile { name: string; size: string; }

function Step2Form({ onNext, onBack }: { onNext: () => void; onBack: () => void }) {
  const [files, setFiles] = useState<UploadedFile[]>([
    { name: '김철수_진단서_20231024.pdf', size: '2.4 MB' },
    { name: '진료비영수증_스캔본.jpg', size: '1.1 MB' },
  ]);

  function removeFile(name: string) {
    setFiles((prev) => prev.filter((f) => f.name !== name));
  }

  return (
    <div className="fccl-form-body">
      <div className="fccl-upload-bento">
        {/* Left: dropzone + uploaded list */}
        <div className="fccl-upload-main">
          {/* Dropzone */}
          <div className="fccl-dropzone">
            <span className="material-symbols-rounded fccl-dropzone-icon">cloud_upload</span>
            <p className="fccl-dropzone-title">클릭하거나 파일을 여기로 드래그하세요</p>
            <p className="fccl-dropzone-sub">진단서, 진료비 영수증, 진료 세부내역서 등...</p>
            <div className="fccl-dropzone-limits">
              <span className="fccl-dropzone-limit">최대 50MB</span>
              <span className="fccl-dropzone-limit">PDF, JPG, PNG</span>
            </div>
          </div>

          {/* Uploaded files */}
          <div className="fccl-uploaded-section">
            <div className="fccl-uploaded-header">
              <span className="fccl-uploaded-title">첨부된 파일</span>
              <span className="fccl-uploaded-badge">{files.length}</span>
            </div>
            <div className="fccl-uploaded-list">
              {files.map((f) => (
                <div key={f.name} className="fccl-uploaded-item">
                  <span className="material-symbols-rounded fccl-file-icon">description</span>
                  <div className="fccl-file-info">
                    <span className="fccl-file-name">{f.name}</span>
                    <span className="fccl-file-meta">{f.size} • 업로드 완료</span>
                  </div>
                  <button className="fccl-file-remove" onClick={() => removeFile(f.name)} aria-label="삭제">
                    <span className="material-symbols-rounded">close</span>
                  </button>
                </div>
              ))}
            </div>
          </div>
        </div>

        {/* Right: guide panel */}
        <div className="fccl-upload-guide">
          <h3 className="fccl-guide-title">필수 제출 서류 안내</h3>
          <div className="fccl-guide-section">
            <p className="fccl-guide-category">입원/수술 청구 시</p>
            <ul className="fccl-guide-list">
              <li>진단서 (질병분류코드 포함)</li>
              <li>진료비 계산서 (영수증)</li>
              <li>진료비 세부내역서</li>
            </ul>
          </div>
          <div className="fccl-guide-section">
            <p className="fccl-guide-category">실손 의료비 (통원)</p>
            <ul className="fccl-guide-list">
              <li>진료비 영수증</li>
              <li>약제비 영수증 (처방 시)</li>
            </ul>
          </div>
          <a className="fccl-guide-link" href="#">상세 서류 가이드 보기</a>
        </div>
      </div>

      <div className="fccl-sticky-nav">
        <button className="fccl-btn-save">
          <span className="material-symbols-rounded">save</span>
          임시저장
        </button>
        <div className="fccl-sticky-nav-right">
          <button className="fccl-btn-secondary" onClick={onBack}>
            <span className="material-symbols-rounded">arrow_back</span>
            이전 단계
          </button>
          <button className="fccl-btn-primary" onClick={onNext}>
            서류 제출
            <span className="material-symbols-rounded">arrow_forward</span>
          </button>
        </div>
      </div>
    </div>
  );
}

/* ── Step 3: 완료 ── */
function Step3Complete({ onHome }: { onHome: () => void }) {
  return (
    <div className="fccl-complete">
      <div className="fccl-complete-icon">
        <span className="material-symbols-rounded">check_circle</span>
      </div>
      <h2 className="fccl-complete-title">보험금 청구가 완료되었습니다.</h2>
      <p className="fccl-complete-desc">
        팩스 전송이 성공적으로 완료되었으며, 심사가 시작될 예정입니다.
      </p>

      <div className="fccl-summary">
        <h3 className="fccl-summary-title">청구 내역 요약</h3>
        <div className="fccl-summary-table">
          <div className="fccl-summary-row">
            <span className="fccl-summary-key">청구 번호</span>
            <span className="fccl-summary-val">CLM-20241024-001</span>
          </div>
          <div className="fccl-summary-row">
            <span className="fccl-summary-key">접수 일시</span>
            <span className="fccl-summary-val">2024년 10월 24일</span>
          </div>
          <div className="fccl-summary-row">
            <span className="fccl-summary-key">보험 종류</span>
            <span className="fccl-summary-val">실손의료보험</span>
          </div>
          <div className="fccl-summary-row">
            <span className="fccl-summary-key">팩스 번호</span>
            <span className="fccl-summary-val">02-123-4567</span>
          </div>
        </div>
      </div>

      <div className="fccl-complete-actions">
        <button className="fccl-btn-secondary" onClick={onHome}>
          홈으로 이동
        </button>
        <button className="fccl-btn-primary">
          청구 내역 확인
        </button>
      </div>
    </div>
  );
}

/* ── Main Component ── */
export default function PlannerClaim() {
  const [step, setStep] = useState<Step>(1);
  const [form, setForm] = useState<ClaimForm>({
    customerName: '',
    gender: '',
    ssn1: '',
    policyNumber: '',
    claimReason: '',
    accidentMonth: '',
    accidentDay: '',
    accidentYear: '',
    accidentDetail: '',
  });

  function handleChange(key: keyof ClaimForm, value: string) {
    setForm((prev) => ({ ...prev, [key]: value }));
  }

  return (
    <div className="fccl-page">
      {/* ── Top Header ── */}
      <div className="fccl-topheader">
        <div className="fccl-breadcrumb">
          <span className="fccl-breadcrumb-item">홈</span>
          <span className="fccl-breadcrumb-sep">/</span>
          <span className="fccl-breadcrumb-item">보험 청구</span>
          <span className="fccl-breadcrumb-sep">/</span>
          <span className="fccl-breadcrumb-item active">보험 청구 요청</span>
        </div>
        <div className="fccl-topheader-right">
          <div className="fccl-search-wrap">
            <span className="material-symbols-rounded fccl-search-icon">search</span>
            <input
              type="text"
              className="fccl-search-input"
              placeholder="통합 검색 (공지, 상품, 고객)..."
            />
          </div>
          <button className="fccl-icon-btn" aria-label="알림">
            <span className="material-symbols-rounded">notifications_none</span>
          </button>
        </div>
      </div>

      {/* ── Content ── */}
      <div className="fccl-content">
        {/* Page header */}
        <div className="fccl-page-header">
          <div>
            <h1 className="fccl-title">보험청구 요청</h1>
            <p className="fccl-subtitle">정확한 서류를 첨부하시면 심사가 빠르게 진행됩니다.</p>
          </div>
        </div>

        {/* Stepper */}
        <Stepper current={step} />

        {/* Form card */}
        <div className="fccl-card">
          {step === 1 && (
            <Step1Form form={form} onChange={handleChange} onNext={() => setStep(2)} />
          )}
          {step === 2 && (
            <Step2Form onNext={() => setStep(3)} onBack={() => setStep(1)} />
          )}
          {step === 3 && (
            <Step3Complete onHome={() => setStep(1)} />
          )}
        </div>
      </div>
    </div>
  );
}
