import { useEffect, useRef, useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import { PlannerTopBar, FcSelect, PlannerPageHeader, FcModal } from '../../components/fc';
import { TrashIcon } from '../../components/shared/icons';
import { plannerApi } from '../../api/100_planner';
import type { PlannerSenderNumberItem } from '../../types';
import { formatPhoneNumber as formatTel } from '../../utils/phone';

const MAX_TOTAL_BYTES = 20 * 1024 * 1024; // 20MB

interface AttachedFile {
  id: string;
  /** 백엔드 전송용 원본 File */
  file: File;
  name: string;
  size: number;
  /** 미리보기용 — URL.createObjectURL(file). 컴포넌트 unmount 시 revoke 필요. */
  url: string;
  /** 'image' | 'pdf' | 'other' */
  kind: 'image' | 'pdf' | 'other';
}

function formatBytes(b: number): string {
  if (b < 1024) return `${b} B`;
  if (b < 1024 * 1024) return `${(b / 1024).toFixed(1)} KB`;
  return `${(b / (1024 * 1024)).toFixed(1)} MB`;
}

function extOf(name: string): string {
  const i = name.lastIndexOf('.');
  return i >= 0 ? name.slice(i + 1).toLowerCase() : '';
}

interface CustomerSuggest {
  id: number;
  name: string;
  phone: string;
  birthDate: string | null;
}

export default function PlannerClaimRequest() {
  const navigate = useNavigate();
  const location = useLocation() as { state?: { prefilledSituation?: string; focusTab?: 'review' | 'send' } };
  const [activeTab, setActiveTab] = useState<'전송' | '검토'>(
    location.state?.focusTab === 'review' ? '검토' : '전송'
  );
  const [prefilledSituation, setPrefilledSituation] = useState<string | undefined>(location.state?.prefilledSituation);
  // navigate state 는 한번 적용 후 페이지 새로고침/재진입 시 재적용 안 되게 클리어
  useEffect(() => {
    if (location.state?.prefilledSituation || location.state?.focusTab) {
      window.history.replaceState({}, '');
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const [insurer, setInsurer] = useState('');
  const [name, setName] = useState('');
  const [files, setFiles] = useState<AttachedFile[]>([]);
  const [isDragOver, setIsDragOver] = useState(false);
  const fileInputRef = useRef<HTMLInputElement>(null);

  // 본인 등록 발신번호 풀 + 선택
  const [senderNumbers, setSenderNumbers] = useState<PlannerSenderNumberItem[]>([]);
  const [selectedSender, setSelectedSender] = useState<string>('');
  const refreshSenderNumbers = async () => {
    try {
      const res = await plannerApi.popbill.listSenderNumbers();
      const list = res.data ?? [];
      setSenderNumbers(list);
      // 자동 선택: 현재 선택값이 목록에 없으면 첫 번째로
      setSelectedSender((cur) =>
        cur && list.some((s) => s.senderNumber === cur) ? cur : (list[0]?.senderNumber ?? ''),
      );
    } catch {
      setSenderNumbers([]);
      setSelectedSender('');
    }
  };
  useEffect(() => { refreshSenderNumbers(); }, []);

  // 사용자가 등록한 보험사 번호 목록 → 수신처 드롭다운 옵션
  // (보험 청구 > 보험사 번호 메뉴에서 등록한 보험사들)
  const [insurerOptions, setInsurerOptions] = useState<string[]>([]);
  useEffect(() => {
    plannerApi.insurerNumber.getList({ size: 200 })
      .then((res) => {
        const seen = new Set<string>();
        const options: string[] = [];
        for (const r of res.data.content) {
          if (r.insurer && !seen.has(r.insurer)) {
            seen.add(r.insurer);
            options.push(r.insurer);
          }
        }
        setInsurerOptions(options);
      })
      .catch(() => { /* 무시 — 등록된 보험사 없으면 빈 옵션 */ });
  }, []);

  // 이름 자동완성 — PlannerSchedule 의 고객 미팅 검색 패턴 그대로
  // 백엔드: 이름·휴대전화 contains 매칭 → "김" → 김X 다 표시
  const [customerResults, setCustomerResults] = useState<CustomerSuggest[]>([]);
  const [customerDropdownOpen, setCustomerDropdownOpen] = useState(false);
  const [selectedCustomerId, setSelectedCustomerId] = useState<number | null>(null);
  useEffect(() => {
    // 고객 선택 직후엔 input 에 "이름(전화)" 가 들어 있으므로 검색 트리거 skip
    if (selectedCustomerId != null) return;
    const kw = name.trim();
    if (kw.length === 0) {
      setCustomerResults([]);
      return;
    }
    const handle = setTimeout(async () => {
      try {
        const res = await plannerApi.customer.getList({
          keyword: kw,
          size: 20,
          sort: '이름순',
        });
        const data = res.data as unknown as { content: CustomerSuggest[] };
        setCustomerResults(data.content ?? []);
      } catch {
        setCustomerResults([]);
      }
    }, 250);
    return () => clearTimeout(handle);
  }, [name, selectedCustomerId]);

  const totalBytes = files.reduce((acc, f) => acc + f.size, 0);

  const addFiles = (incoming: FileList | File[]) => {
    const list = Array.from(incoming);
    const next: AttachedFile[] = [...files];
    let running = totalBytes;
    for (const f of list) {
      if (running + f.size > MAX_TOTAL_BYTES) {
        alert('첨부 파일 총 용량이 20MB를 초과합니다.');
        break;
      }
      const lower = f.name.toLowerCase();
      const kind: AttachedFile['kind'] =
        /\.(jpe?g|png|gif|webp)$/i.test(lower) ? 'image'
        : /\.pdf$/i.test(lower) ? 'pdf'
        : 'other';
      next.push({
        id: `${Date.now()}-${f.name}-${Math.random().toString(36).slice(2, 6)}`,
        file: f,
        name: f.name,
        size: f.size,
        url: URL.createObjectURL(f),
        kind,
      });
      running += f.size;
    }
    setFiles(next);
  };

  const handleFileInput = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files) addFiles(e.target.files);
    e.target.value = '';
  };

  const handleDrop = (e: React.DragEvent) => {
    e.preventDefault();
    setIsDragOver(false);
    if (e.dataTransfer.files) addFiles(e.dataTransfer.files);
  };

  const removeFile = (id: string) => {
    setFiles((prev) => {
      const removed = prev.find((f) => f.id === id);
      if (removed) URL.revokeObjectURL(removed.url);
      return prev.filter((f) => f.id !== id);
    });
  };

  const resetForm = () => {
    setInsurer('');
    setName('');
    setSelectedCustomerId(null);
    setCustomerResults([]);
    files.forEach((f) => URL.revokeObjectURL(f.url));
    setFiles([]);
  };

  const [sending, setSending] = useState(false);
  const handleSend = async () => {
    if (!insurer) { alert('수신처(원수사)를 선택해 주세요.'); return; }
    if (!selectedSender) { alert('발신번호를 선택해 주세요. 등록된 발신번호가 없으면 먼저 등록하세요.'); return; }
    if (!name.trim()) { alert('이름을 입력해 주세요.'); return; }
    if (files.length === 0) { alert('전송할 자료를 1개 이상 첨부해 주세요.'); return; }
    setSending(true);
    // input 에 "이름(전화)" 형태가 들어있으면 괄호 부분 제거하여 순수 이름만 백엔드로 전송
    const cleanName = name.trim().replace(/\s*\([^)]*\)\s*$/, '').trim();
    try {
      await plannerApi.faxClaim.create({
        recipient: insurer,
        senderNumber: selectedSender,
        customerName: cleanName,
        customerId: selectedCustomerId,
        files: files.map((f) => f.file),
      });
      alert('팩스 전송이 요청되었습니다. 전체 청구 내역에서 진행 상태를 확인하세요.');
      navigate('/planner/claim');
    } catch (e: any) {
      alert(e?.response?.data?.message || '팩스 전송 요청에 실패했습니다.');
    } finally {
      setSending(false);
    }
  };

  // 발신번호 등록 모달 — 팝빌 포털 새 창 + 등록 번호 검증/저장
  const [senderRegisterOpen, setSenderRegisterOpen] = useState(false);
  const [registerNum, setRegisterNum] = useState('');
  const [registerAlias, setRegisterAlias] = useState('');
  const [registering, setRegistering] = useState(false);
  const openSenderRegister = () => {
    setRegisterNum('');
    setRegisterAlias('');
    setSenderRegisterOpen(true);
  };
  const openPopbillPortal = async () => {
    try {
      const res = await plannerApi.popbill.getSenderManagementUrl();
      window.open(res.data.url, '_blank', 'noopener,noreferrer');
    } catch (e: any) {
      alert(e?.response?.data?.message || '팝빌 관리 페이지를 열지 못했습니다.');
    }
  };
  const submitRegister = async () => {
    const digits = registerNum.replace(/\D/g, '');
    if (digits.length < 9 || digits.length > 11) {
      alert('발신번호를 9~11자리 숫자로 입력해 주세요 (지역번호 포함).');
      return;
    }
    setRegistering(true);
    try {
      const res = await plannerApi.popbill.addSenderNumber({
        senderNumber: digits,
        alias: registerAlias.trim() || null,
      });
      await refreshSenderNumbers();
      setSelectedSender(res.data.senderNumber);
      setSenderRegisterOpen(false);
    } catch (e: any) {
      alert(e?.response?.data?.message || '발신번호 등록에 실패했습니다.');
    } finally {
      setRegistering(false);
    }
  };
  const deleteSender = async (id: number) => {
    if (!confirm('이 발신번호를 삭제하시겠습니까?')) return;
    try {
      await plannerApi.popbill.deleteSenderNumber(id);
      await refreshSenderNumbers();
    } catch (e: any) {
      alert(e?.response?.data?.message || '발신번호 삭제에 실패했습니다.');
    }
  };

  // 발신번호 → FcSelect option label/value 변환
  const senderOptions = senderNumbers.map((s) => ({
    value: s.senderNumber,
    label: s.alias ? `${formatTel(s.senderNumber)} (${s.alias})` : formatTel(s.senderNumber),
  }));

  // 언마운트 시 남은 objectURL 회수 (메모리 누수 방지)
  useEffect(() => {
    return () => {
      files.forEach((f) => URL.revokeObjectURL(f.url));
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  return (
    <div className="fccl-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '보험 청구', onClick: () => navigate('/planner/claim') },
          { label: '보험 청구 & 검토' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fccl-content">
        <PlannerPageHeader
          title="보험 청구 & 검토"
          subtitle="청구 자료를 검토하고 팩스로 전송하세요."
        />

        {/* 탭 — 전체 청구 내역과 동일한 fcc-status-tabs 패턴 */}
        <div className="fcdd-tabs fcc-status-tabs">
          <button
            type="button"
            className={`fcdd-tab${activeTab === '전송' ? ' active' : ''}`}
            onClick={() => setActiveTab('전송')}
          >
            팩스 전송
          </button>
          <button
            type="button"
            className={`fcdd-tab${activeTab === '검토' ? ' active' : ''}`}
            onClick={() => setActiveTab('검토')}
          >
            청구 검토
          </button>
        </div>

        {activeTab === '검토' && (
          <ClaimReviewPanel prefilledSituation={prefilledSituation} onConsumed={() => setPrefilledSituation(undefined)} />
        )}

        {activeTab === '전송' && (
        <div className="fccl-layout fccl-layout--split">
          {/* Left — 미리보기 카드 (팩스 표지 + 전송 자료) */}
          <div className="fccl-side-col">
            <div className={`fccl-preview-card${files.length > 0 ? ' has-content' : ''}`}>
              {files.length === 0 ? (
                <div className="fccl-preview-card-content">
                  <span className="material-symbols-rounded fccl-preview-icon">find_in_page</span>
                  <p className="fccl-preview-label">팩스 표지 + 전송 자료 미리보기</p>
                </div>
              ) : (
                <div className="fccl-preview-stack">
                  {files.map((f, idx) => (
                    <div key={f.id} className="fccl-preview-item">
                      <div className="fccl-preview-item-head">
                        <span className="fccl-preview-item-no">{idx + 1}</span>
                        <span className="fccl-preview-item-name">{f.name}</span>
                      </div>
                      {f.kind === 'image' && (
                        <img src={f.url} alt={f.name} className="fccl-preview-image" />
                      )}
                      {f.kind === 'pdf' && (
                        <iframe
                          src={f.url}
                          title={f.name}
                          className="fccl-preview-pdf"
                        />
                      )}
                      {f.kind === 'other' && (
                        <div className="fccl-preview-fallback">
                          <span className="material-symbols-rounded">description</span>
                          미리보기 불가 — 첨부된 파일로 전송됩니다
                        </div>
                      )}
                    </div>
                  ))}
                </div>
              )}
            </div>
            <p className="fccl-preview-warning">
              팩스 전송 후에는 취소/수정이 불가하므로 미리보기로 한 번 더 확인해주세요.
            </p>
          </div>

          {/* Right — 수신처 + 성함 + 수신자료 첨부 */}
          <div className="fccl-main">
            <section className="fccl-section">
              <div className="fccl-form">
                <div className="fccl-field-row">
                  <div className="fccl-field">
                    <label className="fccl-label">수신처(원수사) <span className="fccl-required">*</span></label>
                    <FcSelect
                      value={insurer}
                      onChange={setInsurer}
                      options={insurerOptions}
                      placeholder={insurerOptions.length === 0 ? '등록된 보험사가 없습니다 — 보험사 번호 메뉴에서 추가하세요' : '수신처 선택'}
                    />
                  </div>

                  <div className="fccl-field">
                    <label className="fccl-label">이름 <span className="fccl-required">*</span></label>
                    <div className="fccl-customer-wrap">
                    <input
                      type="text"
                      className="fccl-input"
                      placeholder="이름을 입력하면 등록된 고객이 검색됩니다"
                      value={name}
                      onChange={(e) => {
                        setName(e.target.value);
                        setSelectedCustomerId(null);
                        setCustomerDropdownOpen(true);
                      }}
                      onFocus={() => setCustomerDropdownOpen(true)}
                      onBlur={() => setTimeout(() => setCustomerDropdownOpen(false), 150)}
                    />
                    {customerDropdownOpen && customerResults.length > 0 && (
                      <ul className="fccl-customer-list">
                        {customerResults.map((c) => (
                          <li
                            key={c.id}
                            className={`fccl-customer-item${selectedCustomerId === c.id ? ' is-active' : ''}`}
                            onMouseDown={(e) => {
                              // onBlur 보다 먼저 동작하도록 mouseDown 사용
                              e.preventDefault();
                              setSelectedCustomerId(c.id);
                              setName(c.phone ? `${c.name}(${c.phone})` : c.name);
                              setCustomerDropdownOpen(false);
                            }}
                          >
                            <span className="fccl-customer-name">{c.name}</span>
                            <span className="fccl-customer-sub">{c.birthDate ?? ''}</span>
                            <span className="fccl-customer-sub">{c.phone}</span>
                          </li>
                        ))}
                      </ul>
                    )}
                  </div>
                  </div>
                </div>

                <div className="fccl-field">
                  <div className="fccl-label-row">
                    <label className="fccl-label">발신번호 <span className="fccl-required">*</span></label>
                    <button
                      type="button"
                      className="fccl-sender-register-btn"
                      onClick={openSenderRegister}
                    >
                      + 발신번호 등록
                    </button>
                  </div>
                  <FcSelect
                    value={selectedSender}
                    onChange={setSelectedSender}
                    options={senderOptions}
                    placeholder={
                      senderOptions.length === 0
                        ? '등록된 발신번호가 없습니다 — 발신번호 등록 후 사용 가능'
                        : '발신번호 선택'
                    }
                  />
                </div>

                <div className="fccl-field">
                  <label className="fccl-label">수신자료 (청구 서류 첨부) <span className="fccl-required">*</span></label>

                  {/* Dropzone */}
                  <div
                    className={`fccl-dropzone${isDragOver ? ' is-dragover' : ''}`}
                    onDragOver={(e) => { e.preventDefault(); setIsDragOver(true); }}
                    onDragLeave={() => setIsDragOver(false)}
                    onDrop={handleDrop}
                  >
                    <p className="fccl-dropzone-title">첨부할 파일을 끌어다 놓거나, 파일 선택 버튼을 눌러주세요.</p>
                    <p className="fccl-dropzone-sub">JPG · PNG · PDF · 최대 20MB · 의무기록, 전문의 소견서 등</p>
                    <button
                      type="button"
                      className="fccl-dropzone-btn"
                      onClick={() => fileInputRef.current?.click()}
                    >
                      파일 선택
                    </button>
                    <input
                      ref={fileInputRef}
                      type="file"
                      multiple
                      accept=".jpg,.jpeg,.png,.pdf"
                      hidden
                      onChange={handleFileInput}
                    />
                  </div>

                  {/* Uploaded list */}
                  {files.length > 0 && (
                    <div className="fccl-file-list" style={{ marginBottom: 8 }}>
                      {files.map((f) => {
                        const ext = extOf(f.name);
                        const isPdf = ext === 'pdf';
                        const isImg = ['jpg', 'jpeg', 'png', 'gif', 'webp'].includes(ext);
                        return (
                          <div key={f.id} className="fccl-file-row">
                            {isPdf ? (
                              <img src="/icons/pdf-icon.png" alt="PDF" className="fccl-file-thumb-img" />
                            ) : isImg ? (
                              <img src={f.url} alt="" className="fccl-file-thumb-img fccl-file-thumb-img--photo" />
                            ) : (
                              <span className="fccl-file-thumb-icon">
                                <span className="material-symbols-rounded">draft</span>
                              </span>
                            )}
                            <div className="fccl-file-meta">
                              <div className="fccl-file-name">{f.name}</div>
                              <div className="fccl-file-sub">{formatBytes(f.size)} · 업로드 완료</div>
                            </div>
                            <button
                              type="button"
                              className="fccl-file-remove"
                              aria-label="삭제"
                              onClick={() => removeFile(f.id)}
                            >
                              <TrashIcon size={18} />
                            </button>
                          </div>
                        );
                      })}
                      <div className="fccl-file-total">
                        {files.length}개 파일 · {formatBytes(totalBytes)} / 20MB
                      </div>
                    </div>
                  )}
                </div>
              </div>

              {/* 카드 하단 액션 — 초기화 (좌) + 팩스 전송 (우) */}
              <div className="fccl-section-actions">
                <button type="button" className="fccl-reset-btn" onClick={resetForm}>
                  초기화
                </button>
                <button type="button" className="fccl-send-btn" onClick={handleSend} disabled={sending}>
                  {sending ? '전송 중...' : '팩스 전송'}
                </button>
              </div>
            </section>
          </div>
        </div>
        )}
      </div>

      <FcModal
        open={senderRegisterOpen}
        onClose={() => setSenderRegisterOpen(false)}
        title="발신번호 등록"
        closeOnBackdrop={false}
        closeOnEscape={false}
        footer={
          <>
            <button
              type="button"
              className="fcia-modal-cancel"
              onClick={() => setSenderRegisterOpen(false)}
            >
              취소
            </button>
            <button
              type="button"
              className="fcia-modal-confirm"
              onClick={submitRegister}
              disabled={registering}
            >
              {registering ? '검증 중...' : '검증 후 등록'}
            </button>
          </>
        }
      >
        <div className="fccl-sender-modal">
          <p className="fccl-sender-modal-intro">
            발신번호는 <strong>팝빌 포털에서 본인 인증을 거쳐 직접 등록</strong>해야 합니다.
            아래 두 단계를 순서대로 진행해 주세요.
          </p>

          {/* STEP 1 — 팝빌 포털에서 발신번호 등록 */}
          <section className="fccl-sender-step-card">
            <div className="fccl-sender-step-head">
              <span className="fccl-sender-step-no">STEP 1</span>
              <h3 className="fccl-sender-step-title">팝빌 포털에서 발신번호 등록</h3>
            </div>
            <p className="fccl-sender-step-desc">
              아래 버튼으로 팝빌 포털을 새 창에서 엽니다. 휴대폰 인증 또는 신분증/사업자등록증
              사본 제출로 번호 소유주임을 증명한 뒤, 사용할 발신번호를 등록해 주세요.
            </p>
            <button type="button" className="fccl-sender-portal-btn" onClick={openPopbillPortal}>
              팝빌 포털 열기
            </button>
            <p className="fccl-sender-step-hint">
              팝빌 포털에서 등록 완료 후 이 화면으로 돌아와 STEP 2 를 진행해 주세요.
            </p>
          </section>

          {/* STEP 2 — 등록한 번호 입력 → 검증 → 저장 */}
          <section className="fccl-sender-step-card">
            <div className="fccl-sender-step-head">
              <span className="fccl-sender-step-no">STEP 2</span>
              <h3 className="fccl-sender-step-title">등록한 번호 입력 → 검증</h3>
            </div>
            <p className="fccl-sender-step-desc">
              팝빌 포털에서 등록 완료한 번호를 그대로 입력하면, 시스템이 팝빌에 사용 가능한
              번호인지 즉시 검증하고 내 발신번호 목록에 추가합니다.
            </p>

            <div className="fccl-sender-modal-field">
              <label className="fccl-label">발신팩스번호 <span className="fccl-required">*</span></label>
              <input
                type="text"
                className="fccl-input"
                placeholder="숫자만 입력 (예: 0212345678)"
                value={registerNum}
                onChange={(e) => setRegisterNum(e.target.value.replace(/\D/g, ''))}
                inputMode="numeric"
                pattern="[0-9]*"
                maxLength={13}
              />
            </div>

            <div className="fccl-sender-modal-field">
              <label className="fccl-label">별칭 (선택)</label>
              <input
                type="text"
                className="fccl-input"
                placeholder="예: 내 휴대폰 / 사무실 팩스"
                value={registerAlias}
                onChange={(e) => setRegisterAlias(e.target.value)}
                maxLength={50}
              />
            </div>
          </section>

          {senderNumbers.length > 0 && (
            <div className="fccl-sender-current">
              <div className="fccl-sender-current-title">등록된 내 발신번호</div>
              <ul className="fccl-sender-current-list">
                {senderNumbers.map((s) => (
                  <li key={s.id} className="fccl-sender-current-item">
                    <span className="fccl-sender-current-num">{formatTel(s.senderNumber)}</span>
                    {s.alias && <span className="fccl-sender-current-alias">{s.alias}</span>}
                    <button
                      type="button"
                      className="fccl-sender-current-del"
                      onClick={() => deleteSender(s.id)}
                      aria-label="삭제"
                    >
                      <TrashIcon size={14} />
                    </button>
                  </li>
                ))}
              </ul>
            </div>
          )}

        </div>
      </FcModal>
    </div>
  );
}

/* ────────────────────────────────────────────────────────────────────
 * 청구 검토 (보험금 청구 사전/사후 AI 검토)
 * - 좌측: 진료내역서/약관 업로드 + 청구 상황 textarea
 * - 우측: 판정(확률/색상) + 근거 카드(약관/판례/의학/주의) + 권장 액션
 * - 현재는 mock 결과 (Step 1). Step 2 에서 백엔드 + Gemini multimodal 통합 + DB 저장.
 * ──────────────────────────────────────────────────────────────────── */

type ReviewVerdict = 'likely' | 'risky' | 'unlikely';

interface ReviewResult {
  verdict: ReviewVerdict;
  probabilityPercent: number;
  summary: string;
  groundsByCategory: {
    contract: string[];     // 약관 근거
    precedent: string[];    // 판례 근거
    medical: string[];      // 의학적 검토
    risk: string[];         // 주의/리스크
  };
  recommendations: string[];
}

const REVIEW_ACCEPT = '.jpg,.jpeg,.png,.pdf,application/pdf,image/*';
const REVIEW_MAX_TOTAL_BYTES = 50 * 1024 * 1024;

function ClaimReviewPanel({ prefilledSituation, onConsumed }: {
  prefilledSituation?: string;
  onConsumed?: () => void;
} = {}) {
  const [medicalFiles, setMedicalFiles] = useState<File[]>([]);
  const [policyFiles, setPolicyFiles] = useState<File[]>([]);
  const [situation, setSituation] = useState(prefilledSituation ?? '');
  const [analyzing, setAnalyzing] = useState(false);
  const [result, setResult] = useState<ReviewResult | null>(null);
  const [isDragMedical, setIsDragMedical] = useState(false);
  const [isDragPolicy, setIsDragPolicy] = useState(false);

  // 청구 검토 이력 모달에서 "이 상황 다시 분석" 으로 진입한 경우 한 번 채워넣고 부모에게 소비 알림
  useEffect(() => {
    if (prefilledSituation && !situation) {
      setSituation(prefilledSituation);
      onConsumed?.();
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [prefilledSituation]);

  const medicalInputRef = useRef<HTMLInputElement | null>(null);
  const policyInputRef = useRef<HTMLInputElement | null>(null);

  const totalBytes =
    medicalFiles.reduce((acc, f) => acc + f.size, 0) +
    policyFiles.reduce((acc, f) => acc + f.size, 0);
  const overSize = totalBytes > REVIEW_MAX_TOTAL_BYTES;

  const canAnalyze =
    !analyzing &&
    !overSize &&
    medicalFiles.length > 0 &&
    policyFiles.length > 0 &&
    situation.trim().length >= 10;

  const formatFileSize = (b: number): string => {
    if (b < 1024) return `${b} B`;
    if (b < 1024 * 1024) return `${(b / 1024).toFixed(1)} KB`;
    return `${(b / (1024 * 1024)).toFixed(1)} MB`;
  };

  const addFiles = (kind: 'medical' | 'policy', incoming: FileList | File[]) => {
    const arr = Array.from(incoming).filter((f) => {
      const ok = /\.(jpe?g|png|pdf)$/i.test(f.name) || f.type === 'application/pdf' || f.type.startsWith('image/');
      return ok;
    });
    if (arr.length === 0) return;
    if (kind === 'medical') setMedicalFiles((prev) => [...prev, ...arr]);
    else setPolicyFiles((prev) => [...prev, ...arr]);
  };

  const onPickMedical = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files) addFiles('medical', e.target.files);
    e.target.value = '';
  };
  const onPickPolicy = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files) addFiles('policy', e.target.files);
    e.target.value = '';
  };
  const removeMedical = (idx: number) =>
    setMedicalFiles((prev) => prev.filter((_, i) => i !== idx));
  const removePolicy = (idx: number) =>
    setPolicyFiles((prev) => prev.filter((_, i) => i !== idx));

  const startAnalyze = async () => {
    if (!canAnalyze) return;
    setAnalyzing(true);
    setResult(null);
    try {
      const res = await plannerApi.claimReview.analyze({
        situation: situation.trim(),
        medicalFiles,
        policyFiles,
      });
      const d = res.data;
      // 응답 verdict 정규화 (백엔드가 normalize 했지만 방어)
      const v: ReviewVerdict =
        d.verdict === 'likely' || d.verdict === 'risky' || d.verdict === 'unlikely'
          ? d.verdict : 'risky';
      setResult({
        verdict: v,
        probabilityPercent: d.probabilityPercent ?? 50,
        summary: d.summary ?? '',
        groundsByCategory: {
          contract: d.groundsByCategory?.contract ?? [],
          precedent: d.groundsByCategory?.precedent ?? [],
          medical: d.groundsByCategory?.medical ?? [],
          risk: d.groundsByCategory?.risk ?? [],
        },
        recommendations: d.recommendations ?? [],
      });
    } catch (e: any) {
      alert(e?.response?.data?.message || 'AI 분석에 실패했습니다.');
    } finally {
      setAnalyzing(false);
    }
  };

  const resetAll = () => {
    setMedicalFiles([]);
    setPolicyFiles([]);
    setSituation('');
    setResult(null);
  };

  const verdictMeta = (v: ReviewVerdict): { label: string; tone: 'good' | 'mid' | 'bad' } => {
    if (v === 'likely') return { label: '받을 확률 높음', tone: 'good' };
    if (v === 'risky') return { label: '받기 어려울 수 있음', tone: 'mid' };
    return { label: '받기 어려워 보임', tone: 'bad' };
  };

  return (
    <div className="fccr-layout">
      {/* 좌측 — 입력 */}
      <section className="fccr-input">
        <div className="fccr-section">
          <h3 className="fccr-section-title">진료내역서</h3>
          <p className="fccr-section-desc">진료기록, 영수증, 영상검사 결과 등</p>
          <div
            className={`fccl-dropzone${isDragMedical ? ' is-dragover' : ''}`}
            onDragOver={(e) => { e.preventDefault(); setIsDragMedical(true); }}
            onDragLeave={() => setIsDragMedical(false)}
            onDrop={(e) => {
              e.preventDefault();
              setIsDragMedical(false);
              if (e.dataTransfer.files) addFiles('medical', e.dataTransfer.files);
            }}
          >
            <p className="fccl-dropzone-title">첨부할 파일을 끌어다 놓거나, 파일 선택 버튼을 눌러주세요.</p>
            <p className="fccl-dropzone-sub">JPG · PNG · PDF · 총합 최대 50MB</p>
            <button type="button" className="fccl-dropzone-btn" onClick={() => medicalInputRef.current?.click()}>
              파일 선택
            </button>
            <input
              ref={medicalInputRef}
              type="file"
              multiple
              accept={REVIEW_ACCEPT}
              hidden
              onChange={onPickMedical}
            />
          </div>
          {medicalFiles.length > 0 && (
            <ul className="fccr-file-list">
              {medicalFiles.map((f, idx) => (
                <li key={idx} className="fccr-file-item">
                  <span className="fccr-file-name">{f.name}</span>
                  <span className="fccr-file-size">{formatFileSize(f.size)}</span>
                  <button type="button" className="fccr-file-remove" onClick={() => removeMedical(idx)} aria-label="삭제">
                    <TrashIcon size={16} />
                  </button>
                </li>
              ))}
            </ul>
          )}
        </div>

        <div className="fccr-section">
          <h3 className="fccr-section-title">가입 약관 / 보장 내역</h3>
          <p className="fccr-section-desc">증권, 약관, 보장설계서 등</p>
          <div
            className={`fccl-dropzone${isDragPolicy ? ' is-dragover' : ''}`}
            onDragOver={(e) => { e.preventDefault(); setIsDragPolicy(true); }}
            onDragLeave={() => setIsDragPolicy(false)}
            onDrop={(e) => {
              e.preventDefault();
              setIsDragPolicy(false);
              if (e.dataTransfer.files) addFiles('policy', e.dataTransfer.files);
            }}
          >
            <p className="fccl-dropzone-title">첨부할 파일을 끌어다 놓거나, 파일 선택 버튼을 눌러주세요.</p>
            <p className="fccl-dropzone-sub">JPG · PNG · PDF · 총합 최대 50MB</p>
            <button type="button" className="fccl-dropzone-btn" onClick={() => policyInputRef.current?.click()}>
              파일 선택
            </button>
            <input
              ref={policyInputRef}
              type="file"
              multiple
              accept={REVIEW_ACCEPT}
              hidden
              onChange={onPickPolicy}
            />
          </div>
          {policyFiles.length > 0 && (
            <ul className="fccr-file-list">
              {policyFiles.map((f, idx) => (
                <li key={idx} className="fccr-file-item">
                  <span className="fccr-file-name">{f.name}</span>
                  <span className="fccr-file-size">{formatFileSize(f.size)}</span>
                  <button type="button" className="fccr-file-remove" onClick={() => removePolicy(idx)} aria-label="삭제">
                    <TrashIcon size={16} />
                  </button>
                </li>
              ))}
            </ul>
          )}
        </div>

        {overSize && (
          <p style={{ margin: 0, fontSize: 12, color: '#dc2626' }}>
            첨부 총합이 50MB 를 초과했습니다. 일부 파일을 삭제해 주세요.
          </p>
        )}

        <div className="fccr-section">
          <h3 className="fccr-section-title">청구 상황 <span className="fccl-required">*</span></h3>
          <p className="fccr-section-desc">반려 사유 또는 청구하려는 내용을 자세히 적어주세요. 자세할수록 정확도가 올라갑니다.</p>
          <textarea
            className="fccr-textarea"
            rows={6}
            placeholder={`예시) 30대 여성 고객, 어깨 회전근개 손상으로 외래 도수치료 25회 받았고 잔여 5회 청구 시도 중. 최초 5회는 정상 지급, 그 후 10회분이 의료자문 회부로 반려됨. 보장 가능 여부와 보완 자료 검토 부탁드립니다.`}
            value={situation}
            onChange={(e) => setSituation(e.target.value)}
          />
        </div>

        <div className="fccr-action-row">
          <button type="button" className="fccr-reset-btn" onClick={resetAll} disabled={analyzing}>
            초기화
          </button>
          <button type="button" className="fccr-analyze-btn" onClick={startAnalyze} disabled={!canAnalyze}>
            {analyzing ? 'AI 분석 중...' : 'AI 분석 시작'}
          </button>
        </div>
      </section>

      {/* 우측 — 결과 */}
      <section className="fccr-result">
        {!result && !analyzing && (
          <div className="fccr-empty">
            <p>좌측에 진료내역서·약관을 업로드하고 청구 상황을 작성한 뒤 <strong>AI 분석 시작</strong>을 눌러주세요.</p>
            <p className="fccr-empty-sub">약관·판례·의학적 관점에서 보험금 청구 가능성을 분석해 드립니다.</p>
          </div>
        )}
        {analyzing && (
          <div className="fccr-loading">
            <div className="fccr-loading-spinner" />
            <p>약관·판례·의학적 근거를 검토하고 있습니다...</p>
            <p className="fccr-empty-sub">보통 30초~1분 소요됩니다.</p>
          </div>
        )}
        {result && !analyzing && (
          <>
            <div className={`fccr-verdict fccr-verdict--${verdictMeta(result.verdict).tone}`}>
              <div className="fccr-verdict-head">
                <span className="fccr-verdict-label">{verdictMeta(result.verdict).label}</span>
                <span className="fccr-verdict-pct">{result.probabilityPercent}%</span>
              </div>
              <p className="fccr-verdict-summary">{result.summary}</p>
            </div>

            <GroundCard title="약관 근거" items={result.groundsByCategory.contract} />
            <GroundCard title="판례·분쟁조정 근거" items={result.groundsByCategory.precedent} />
            <GroundCard title="의학적 검토" items={result.groundsByCategory.medical} />
            <GroundCard title="주의·리스크" items={result.groundsByCategory.risk} tone="warn" />

            <div className="fccr-card fccr-recommend">
              <h4 className="fccr-card-title">권장 보완 액션</h4>
              <ol className="fccr-recommend-list">
                {result.recommendations.map((r, i) => <li key={i}>{r}</li>)}
              </ol>
            </div>

            <p className="fccr-disclaimer">
              본 분석은 약관·판례 정보를 기반으로 한 참고용 의견이며, 실제 보험금 지급 여부는 보험사 심사 결과에 따라 달라질 수 있습니다.
            </p>
          </>
        )}
      </section>
    </div>
  );
}

function GroundCard({ title, items, tone }: { title: string; items: string[]; tone?: 'warn' }) {
  if (!items || items.length === 0) return null;
  return (
    <div className={`fccr-card${tone === 'warn' ? ' fccr-card--warn' : ''}`}>
      <h4 className="fccr-card-title">{title}</h4>
      <ul className="fccr-card-list">
        {items.map((it, i) => <li key={i}>{it}</li>)}
      </ul>
    </div>
  );
}
