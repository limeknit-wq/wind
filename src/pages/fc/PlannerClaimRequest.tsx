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

/* ── Step indicator (Linear Stepper, 피그마 Header 우측) ── */
const STEPS = ['기본 정보', '서류 제출', '최종 확인'] as const;

function Stepper({ current }: { current: Step }) {
  return (
    <div className="fccl-stepper">
      {STEPS.map((label, i) => {
        const step = (i + 1) as Step;
        const active = step === current;
        return (
          <div key={label} className="fccl-step-row">
            <div className="fccl-step-item">
              <div className={`fccl-step-dot${active ? ' active' : ''}`}>{step}</div>
              <span className={`fccl-step-label${active ? ' active' : ''}`}>{label}</span>
            </div>
            {i < STEPS.length - 1 && <span className="fccl-step-divider" />}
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
    <>
    <div className="fccl-card">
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
    </>
  );
}

/* ── Guide icons (피그마 Fluent UI Regular 모양) ── */
function InfoIcon() {
  return (
    <svg className="fccl-guide-ico" width="20" height="20" viewBox="0 0 20 20" fill="none" aria-hidden="true">
      <circle cx="10" cy="10" r="8.25" stroke="currentColor" strokeWidth="1.5" />
      <circle cx="10" cy="6.25" r="0.95" fill="currentColor" />
      <path d="M10 8.75V14" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" />
    </svg>
  );
}
function CheckCircleIcon() {
  return (
    <svg className="fccl-guide-check" width="16" height="16" viewBox="0 0 16 16" fill="none" aria-hidden="true">
      <circle cx="8" cy="8" r="8" fill="#6260f6" />
      <path d="M4.75 8.25l2.2 2.2 4.3-4.3" stroke="#ffffff" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}
function HelpCircleIcon() {
  return (
    <svg className="fccl-guide-help" width="16" height="16" viewBox="0 0 16 16" fill="none" aria-hidden="true">
      <circle cx="8" cy="8" r="7.25" stroke="currentColor" strokeWidth="1.4" />
      <path
        d="M6.2 6.2c0-1 .85-1.75 1.85-1.75s1.85.75 1.85 1.7c0 .85-.55 1.3-1.1 1.65-.5.3-.85.55-.85 1.15"
        stroke="currentColor"
        strokeWidth="1.4"
        strokeLinecap="round"
        fill="none"
      />
      <circle cx="8" cy="11.25" r="0.85" fill="currentColor" />
    </svg>
  );
}
function ChevronRightIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 14 14" fill="none" aria-hidden="true">
      <path d="M5 3.5l3.5 3.5L5 10.5" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

/* ── Step 2: 서류 제출 ── */
interface UploadedFile { name: string; size: string; kind: 'pdf' | 'image'; }

/* 필수 제출 서류 안내 (피그마 142:5194 · 스샷 기준) */
interface GuideItem { label: string; kind: 'check' | 'help'; }
interface GuideSection { category: string; items: GuideItem[]; }
const GUIDE_SECTIONS: GuideSection[] = [
  {
    category: '입원/수술 청구 시',
    items: [
      { label: '진단서 (질병분류코드 포함)', kind: 'check' },
      { label: '진료비 계산서 (영수증)', kind: 'check' },
      { label: '진료비 세부내역서', kind: 'check' },
    ],
  },
  {
    category: '실손 의료비 (통원)',
    items: [
      { label: '진료비 영수증', kind: 'check' },
      { label: '약제비 영수증 (처방 시)', kind: 'help' },
    ],
  },
];

function Step2Form({ onNext, onBack }: { onNext: () => void; onBack: () => void }) {
  const [files, setFiles] = useState<UploadedFile[]>([
    { name: '김철수_진단서_20231024.pdf', size: '2.4 MB', kind: 'pdf' },
    { name: '진료비영수증_스캔본.jpg',    size: '1.1 MB', kind: 'image' },
  ]);

  function removeFile(name: string) {
    setFiles((prev) => prev.filter((f) => f.name !== name));
  }

  return (
    <>
    <div className="fccl-card">
    <div className="fccl-form-body">
      <div className="fccl-upload-bento">
        {/* Left: dropzone + uploaded list */}
        <div className="fccl-upload-main">
          {/* Dropzone */}
          <div className="fccl-dropzone">
            <img
              src="/icons/claim/upload_container.svg"
              alt=""
              className="fccl-dropzone-icon-img"
              aria-hidden="true"
            />
            <p className="fccl-dropzone-title">클릭하거나 파일을 여기로 드래그하세요</p>
            <p className="fccl-dropzone-sub">
              진단서, 진료비 영수증, 진료 세부내역서 등을 한 번에 업로드할 수 있습니다.
            </p>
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
                  <span className={`fccl-file-thumb fccl-file-thumb--${f.kind}`}>
                    <span className="material-symbols-rounded">
                      {f.kind === 'pdf' ? 'picture_as_pdf' : 'image'}
                    </span>
                  </span>
                  <div className="fccl-file-info">
                    <span className="fccl-file-name">{f.name}</span>
                    <span className="fccl-file-meta">{f.size} • 업로드 완료</span>
                  </div>
                  <button
                    className="fccl-file-remove"
                    onClick={() => removeFile(f.name)}
                    aria-label="삭제"
                  >
                    <span className="material-symbols-rounded">close</span>
                  </button>
                </div>
              ))}
            </div>
          </div>
        </div>

        {/* Right: guide panel */}
        <div className="fccl-upload-guide">
          <div className="fccl-guide-header">
            <InfoIcon />
            <h3 className="fccl-guide-title">필수 제출 서류 안내</h3>
          </div>

          {GUIDE_SECTIONS.map((section) => (
            <div key={section.category} className="fccl-guide-section">
              <div className="fccl-guide-category">{section.category}</div>
              <ul className="fccl-guide-list">
                {section.items.map((it) => (
                  <li key={it.label} className={`fccl-guide-item fccl-guide-item--${it.kind}`}>
                    {it.kind === 'check' ? <CheckCircleIcon /> : <HelpCircleIcon />}
                    <span>{it.label}</span>
                  </li>
                ))}
              </ul>
            </div>
          ))}

          <a className="fccl-guide-link" href="#">
            <span>상세 서류 가이드 보기</span>
            <ChevronRightIcon />
          </a>
        </div>
      </div>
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
    </>
  );
}

/* 완료 아이콘 (피그마 142:5382 · 보라 원 + 흰 체크) */
function CompleteCheckIcon() {
  return (
    <svg
      className="fccl-complete-check"
      width="71"
      height="71"
      viewBox="0 0 71 71"
      fill="none"
      aria-hidden="true"
    >
      <defs>
        <linearGradient id="fccl-complete-grad" x1="0" y1="0" x2="1" y2="1">
          <stop offset="0%" stopColor="#7c7af8" />
          <stop offset="100%" stopColor="#5552e8" />
        </linearGradient>
      </defs>
      <circle cx="35.5" cy="35.5" r="35.5" fill="url(#fccl-complete-grad)" />
      <path
        d="M21 36.5l9.5 9.5 20-22"
        stroke="#ffffff"
        strokeWidth="5.5"
        strokeLinecap="round"
        strokeLinejoin="round"
        fill="none"
      />
    </svg>
  );
}

/* ── Step 3: 완료 (피그마 142:5381 ─ 1080x713 센터 카드) ── */
interface SummaryItem { key: string; val: string; }
const SUMMARY_ITEMS: SummaryItem[] = [
  { key: '청구 번호', val: 'CLM-20241024-001' },
  { key: '접수 일시', val: '2024년 10월 24일' },
  { key: '보험 종류', val: '실손의료보험' },
  { key: '팩스 번호', val: '02-123-4567' },
];

function Step3Complete({ onHome }: { onHome: () => void }) {
  return (
    <div className="fccl-complete-card">
      <div className="fccl-complete-inner">
        <div className="fccl-complete-icon">
          <CompleteCheckIcon />
        </div>

        <div className="fccl-complete-text">
          <h2 className="fccl-complete-title">보험금 청구가 완료되었습니다.</h2>
          <p className="fccl-complete-desc">
            팩스 전송이 성공적으로 완료되었으며, 심사가 시작될 예정입니다.
          </p>
        </div>

        <div className="fccl-summary">
          <div className="fccl-summary-head">
            <h3 className="fccl-summary-title">청구 내역 요약</h3>
          </div>
          <div className="fccl-summary-list">
            {SUMMARY_ITEMS.map((it) => (
              <div key={it.key} className="fccl-summary-row">
                <span className="fccl-summary-key">{it.key}</span>
                <span className="fccl-summary-val">{it.val}</span>
              </div>
            ))}
          </div>
        </div>

        <div className="fccl-complete-actions">
          <button className="fccl-complete-btn fccl-complete-btn--ghost" onClick={onHome}>
            홈으로 이동
          </button>
          <button className="fccl-complete-btn fccl-complete-btn--primary">
            청구 내역 확인
          </button>
        </div>
      </div>
    </div>
  );
}

/* ── Main Component ── */
export default function PlannerClaimRequest() {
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
        {/* Page header — 좌 타이틀 / 우 Linear Stepper */}
        <div className="fccl-page-header">
          <div className="fccl-page-header-title">
            <h1 className="fccl-title">보험청구 요청</h1>
            <p className="fccl-subtitle">정확한 서류를 첨부하시면 심사가 빠르게 진행됩니다.</p>
          </div>
          <Stepper current={step} />
        </div>

        {/* Form card + Sticky bottom nav (각 Step이 직접 렌더) */}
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
  );
}
