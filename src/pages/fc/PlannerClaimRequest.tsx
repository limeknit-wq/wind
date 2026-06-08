import { useEffect, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, FcSelect, PlannerPageHeader } from '../../components/fc';
import { TrashIcon } from '../../components/shared/icons';
import { plannerApi } from '../../api/100_planner';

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

  // 성함 자동완성 — PlannerSchedule 의 고객 미팅 검색 패턴 그대로
  // 백엔드: 이름·휴대전화 contains 매칭 → "김" → 김X 다 표시
  const [customerResults, setCustomerResults] = useState<CustomerSuggest[]>([]);
  const [customerDropdownOpen, setCustomerDropdownOpen] = useState(false);
  const [selectedCustomerId, setSelectedCustomerId] = useState<number | null>(null);
  useEffect(() => {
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
  }, [name]);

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
    if (!name.trim()) { alert('성함을 입력해 주세요.'); return; }
    if (files.length === 0) { alert('전송할 자료를 1개 이상 첨부해 주세요.'); return; }
    setSending(true);
    try {
      await plannerApi.faxClaim.create({
        recipient: insurer,
        customerName: name.trim(),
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
                  <label className="fccl-label">성함 <span className="fccl-required">*</span></label>
                  <div className="fccl-customer-wrap">
                    <input
                      type="text"
                      className="fccl-input"
                      placeholder="성함을 입력하면 등록된 고객이 검색됩니다"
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
                              setName(c.name);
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
    </div>
  );
}
