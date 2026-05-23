import { useRef, useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { PlannerTopBar, PlannerPageHeader, FcSelect, FcModal } from '../../components/fc';
import { TrashIcon, PaperclipIcon } from '../../components/shared/icons';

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

  const [birthOpen, setBirthOpen] = useState(false);
  const [authOpen, setAuthOpen] = useState(false);
  const [authMethod, setAuthMethod] = useState<string>('');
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
              <button type="button" className="fcid-search-btn">고객 검색</button>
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
            <div className="fcid-health-list">
              <button type="button" className="fcid-health-item" onClick={openFilePicker}>
                <img src="/insurance-analysis/file.png" alt="" className="fcid-health-item-icon" />
                <div className="fcid-health-item-text">
                  <div className="fcid-health-item-title">건강검진 파일 업로드</div>
                  <div className="fcid-health-item-desc">고객의 건강검진 파일을 직접 업로드합니다.<br />(PDF · JPG · PNG · 최대 20MB)</div>
                </div>
                <img src="/insurance-analysis/right_arrow.svg" alt="" className="fcid-health-item-arrow" />
              </button>
              <input
                ref={fileInputRef}
                type="file"
                accept=".pdf,.jpg,.jpeg,.png"
                multiple
                style={{ display: 'none' }}
                onChange={onFilesPicked}
              />
              <button type="button" className="fcid-health-item" onClick={() => setAuthOpen(true)}>
                <img src="/insurance-analysis/gookmin.png" alt="" className="fcid-health-item-icon" />
                <div className="fcid-health-item-text">
                  <div className="fcid-health-item-title">국민건강공단 본인인증</div>
                  <div className="fcid-health-item-desc">네이버, 카카오, 또는 금융기관 등으로 간편 인증을 진행합니다.</div>
                </div>
                <img src="/insurance-analysis/right_arrow.svg" alt="" className="fcid-health-item-arrow" />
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

            <div className="fcid-credit-card">
              <div className="fcid-credit-left">
                <span className="fcid-credit-badge">선택</span>
                <h3 className="fcid-credit-title">보험계약 - 크레딧 포유</h3>
                <p className="fcid-credit-desc">크레딧포유(한국신용정보원) 자체 ID/비밀번호가 필요합니다.<br />비워두면 건강검진만 조회됩니다.</p>
              </div>
              <div className="fcid-credit-right">
                <div className="fcid-form-field">
                  <label className="fcid-form-label">크레딧포유 ID</label>
                  <input type="text" className="fcid-form-input" placeholder="아이디" />
                </div>
                <div className="fcid-form-field">
                  <label className="fcid-form-label">비밀번호</label>
                  <input type="password" className="fcid-form-input" placeholder="비밀번호" />
                </div>
                <div className="fcid-form-field">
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
              onClick={() => setAuthOpen(false)}
              disabled={!authMethod}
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
          <div className="fcid-auth-methods">
            {[
              { key: 'kakao', label: '카카오' },
              { key: 'naver', label: '네이버' },
              { key: 'toss', label: '토스' },
              { key: 'pass', label: 'PASS' },
            ].map((m) => (
              <button
                key={m.key}
                type="button"
                className={`fcid-auth-method${authMethod === m.key ? ' is-active' : ''}`}
                onClick={() => setAuthMethod(m.key)}
              >
                {m.label}
              </button>
            ))}
          </div>
        </div>
      </FcModal>
    </div>
  );
}
