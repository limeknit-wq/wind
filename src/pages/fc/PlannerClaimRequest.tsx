import { useEffect, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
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
          { label: '팩스 전송' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fccl-content">
        <PlannerPageHeader
          title="팩스 전송"
          subtitle="수신처와 자료를 확인하고 팩스로 전송하세요."
        />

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
