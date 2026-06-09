/* 고객 등록/수정 공용 모달.
 * mode='create' → POST /v1/fc/customers
 * mode='edit'   → PUT /v1/fc/customers/{id} (initial 로 prefill)
 *
 * 출처/캠페인명/지역은 UI 노출 X — edit 모드에서 initial 값 그대로 carry-forward.
 */
import { useEffect, useState } from 'react';
import { CalendarIcon } from '../shared/icons';
import { FcModal, FcSelect } from './';
import AddressSearchModal from './maps/AddressSearchModal';
import { plannerApi } from '../../api/100_planner';
import { handlePhoneInput } from '../../utils/phone';
import type {
  PlannerCustomerDetail,
  PlannerCustomerProgressStatus,
  PlannerCustomerWriteRequest,
} from '../../types';

/* DB유형 — root-common-back db유형 코드 (lowercase 필수). 표시명은 "DB" 접미 제거. */
const DB_TYPE_OPTION_LIST = [
  { code: '지문적성db', label: '지문적성' },
  { code: '환급금db', label: '환급금' },
  { code: '차금차금db', label: '차금차금' },
  { code: '메가케어db', label: '메가케어' },
  { code: '다큐상조db', label: '다큐상조' },
  { code: '기타db', label: '기타' },
] as const;
const DB_TYPE_OPTIONS = DB_TYPE_OPTION_LIST.map((d) => d.label);
const DB_TYPE_LABEL_TO_CODE: Record<string, string> = Object.fromEntries(
  DB_TYPE_OPTION_LIST.map((d) => [d.label, d.code])
);
const DB_TYPE_CODE_TO_LABEL: Record<string, string> = Object.fromEntries(
  DB_TYPE_OPTION_LIST.map((d) => [d.code, d.label])
);

const PROGRESS_OPTIONS: PlannerCustomerProgressStatus[] = ['대기', '진행', '계약', '취소'];
const GENDER_OPTIONS = ['남성', '여성'] as const;

const CONSULT_YEARS = Array.from({ length: 6 }, (_, i) => String(new Date().getFullYear() + i));
const CONSULT_MONTHS = Array.from({ length: 12 }, (_, i) => String(i + 1).padStart(2, '0'));
const CONSULT_HOURS = Array.from({ length: 24 }, (_, i) => `${String(i).padStart(2, '0')}시`);
const CONSULT_MINUTES = Array.from({ length: 60 }, (_, i) => `${String(i).padStart(2, '0')}분`);
function consultDaysIn(year: string, month: string): string[] {
  const days = new Date(Number(year), Number(month), 0).getDate();
  return Array.from({ length: days }, (_, i) => String(i + 1).padStart(2, '0'));
}
const BIRTH_YEARS = Array.from({ length: 90 }, (_, i) => String(new Date().getFullYear() - i));

export interface CustomerFormModalProps {
  open: boolean;
  onClose: () => void;
  mode: 'create' | 'edit';
  /** edit 모드일 때 필수. */
  customerId?: number;
  /** edit 모드 시 prefill 용. */
  initial?: PlannerCustomerDetail | null;
  /** 등록/저장 성공 후 호출. */
  onSaved: () => void;
}

export default function CustomerFormModal({
  open,
  onClose,
  mode,
  customerId,
  initial,
  onSaved,
}: CustomerFormModalProps) {
  const isEdit = mode === 'edit';

  const [name, setName] = useState('');
  const [phone, setPhone] = useState('');
  const [dbType, setDbType] = useState<string>('');
  const [progress, setProgress] = useState<string>(PROGRESS_OPTIONS[0]);
  const [memo, setMemo] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [mainAddress, setMainAddress] = useState('');
  const [detailAddress, setDetailAddress] = useState('');
  const [addressModalOpen, setAddressModalOpen] = useState(false);
  const [tagInput, setTagInput] = useState('');
  const [tags, setTags] = useState<string[]>([]);
  const [gender, setGender] = useState('');
  const [occupation, setOccupation] = useState('');
  const [email, setEmail] = useState('');
  const [birthDateValue, setBirthDateValue] = useState('');   // input 표시용 합성 텍스트
  const [birthRawDate, setBirthRawDate] = useState('');       // 실제 yyyy-MM-dd 값 (백엔드 전송)
  const [birthPickerOpen, setBirthPickerOpen] = useState(false);
  const [calendarType, setCalendarType] = useState<'양력' | '음력'>('양력');
  const [birthHourStr, setBirthHourStr] = useState('');     // '' = 미입력, 그 외 '00'~'23'
  const [birthMinuteStr, setBirthMinuteStr] = useState(''); // '' = 미입력, 그 외 '00'~'59'

  /** 합성: "1985-03-15 (양력) 14:30" — 시·분 미입력 시 시간 부분 생략. 한쪽만 입력 시 다른 쪽 '00'. */
  const composeBirthDisplay = (
    ymd: string, cal: '양력' | '음력', hour: string, minute: string,
  ): string => {
    if (!ymd) return '';
    const base = `${ymd} (${cal})`;
    if (!hour && !minute) return base;
    const hh = hour || '00';
    const mm = minute || '00';
    return `${base} ${hh}:${mm}`;
  };
  const [bdYear, setBdYear] = useState(() => String(new Date().getFullYear() - 30));
  const [bdMonth, setBdMonth] = useState('01');
  const [bdDay, setBdDay] = useState('01');
  const [consultDateValue, setConsultDateValue] = useState('');
  const [consultPickerOpen, setConsultPickerOpen] = useState(false);
  const [cdYear, setCdYear] = useState(() => String(new Date().getFullYear()));
  const [cdMonth, setCdMonth] = useState(() => String(new Date().getMonth() + 1).padStart(2, '0'));
  const [cdDay, setCdDay] = useState(() => String(new Date().getDate()).padStart(2, '0'));
  const [cdHour, setCdHour] = useState('09시');
  const [cdMinute, setCdMinute] = useState('00분');
  // 노출 X — 주소검색에서 받은 부가정보 (백엔드로 함께 전달)
  const [region, setRegion] = useState<string | null>(null);
  const [latitude, setLatitude] = useState<number | null>(null);
  const [longitude, setLongitude] = useState<number | null>(null);

  const bdDayOptions = consultDaysIn(bdYear, bdMonth);
  const cdDayOptions = consultDaysIn(cdYear, cdMonth);
  const onBdYearChange = (v: string) => {
    setBdYear(v);
    const max = consultDaysIn(v, bdMonth).length;
    if (Number(bdDay) > max) setBdDay(String(max).padStart(2, '0'));
  };
  const onBdMonthChange = (v: string) => {
    setBdMonth(v);
    const max = consultDaysIn(bdYear, v).length;
    if (Number(bdDay) > max) setBdDay(String(max).padStart(2, '0'));
  };
  const onCdYearChange = (v: string) => {
    setCdYear(v);
    const max = consultDaysIn(v, cdMonth).length;
    if (Number(cdDay) > max) setCdDay(String(max).padStart(2, '0'));
  };
  const onCdMonthChange = (v: string) => {
    setCdMonth(v);
    const max = consultDaysIn(cdYear, v).length;
    if (Number(cdDay) > max) setCdDay(String(max).padStart(2, '0'));
  };

  const resetForm = () => {
    setName('');
    setPhone('');
    setDbType('');
    setProgress(PROGRESS_OPTIONS[0]);
    setMemo('');
    setMainAddress('');
    setDetailAddress('');
    setTagInput('');
    setTags([]);
    setGender('');
    setOccupation('');
    setEmail('');
    setBirthDateValue('');
    setBirthRawDate('');
    setConsultDateValue('');
    setRegion(null);
    setLatitude(null);
    setLongitude(null);
    setCalendarType('양력');
    setBirthHourStr('');
    setBirthMinuteStr('');
  };

  /* 모달이 열릴 때 prefill (mode/initial 변경 시 재실행) */
  useEffect(() => {
    if (!open) return;
    if (isEdit && initial) {
      setName(initial.name);
      setPhone(initial.phone);
      setBirthRawDate(initial.birthDate ?? '');
      const initCal: '양력' | '음력' = initial.calendarType === '음력' ? '음력' : '양력';
      const initHour = initial.birthHour != null ? String(initial.birthHour).padStart(2, '0') : '';
      const initMin = initial.birthMinute != null ? String(initial.birthMinute).padStart(2, '0') : '';
      setBirthDateValue(composeBirthDisplay(initial.birthDate ?? '', initCal, initHour, initMin));
      if (initial.birthDate) {
        const [y, m, d] = initial.birthDate.split('-');
        setBdYear(y);
        setBdMonth(m);
        setBdDay(d);
      }
      setGender(initial.gender === '모름' ? '' : initial.gender);
      setOccupation(initial.occupation ?? '');
      setEmail(initial.email ?? '');
      setRegion(initial.region ?? null);
      setMainAddress(initial.addressMain ?? '');
      setDetailAddress(initial.addressDetail ?? '');
      // 수정 모드에서 주소 미변경 시 좌표 carry-forward — 백엔드는 좌표 들어오면 그대로 사용
      // (DTO 응답에 lat/lng 없으므로 null로 두고, 주소 변경 시에만 재검색해서 채움)
      setLatitude(null);
      setLongitude(null);
      setDbType(DB_TYPE_CODE_TO_LABEL[initial.dbTypeCode] ?? '');
      setProgress(initial.progressStatus);
      setConsultDateValue(initial.consultAt ?? '');
      if (initial.consultAt) {
        // 'yyyy-MM-dd HH:mm' → 픽커 상태 셋
        const m = initial.consultAt.match(/^(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2})$/);
        if (m) {
          setCdYear(m[1]); setCdMonth(m[2]); setCdDay(m[3]);
          setCdHour(`${m[4]}시`); setCdMinute(`${m[5]}분`);
        }
      }
      setTags(initial.tags);
      setMemo(initial.memo ?? '');
      setCalendarType(initCal);
      setBirthHourStr(initHour);
      setBirthMinuteStr(initMin);
    } else if (!isEdit) {
      resetForm();
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [open, isEdit, initial?.id]);

  const addTag = () => {
    const v = tagInput.trim();
    if (!v || tags.includes(v)) {
      setTagInput('');
      return;
    }
    if (tags.length >= 3) {
      alert('태그는 최대 3개까지 입력 가능합니다.');
      return;
    }
    setTags([...tags, v]);
    setTagInput('');
  };
  const removeTag = (t: string) => setTags(tags.filter((x) => x !== t));

  const handleSubmit = async () => {
    if (!name.trim()) { alert('이름을 입력해주세요.'); return; }
    if (!phone.trim()) { alert('휴대전화 번호를 입력해주세요.'); return; }
    if (!birthRawDate) { alert('생년월일을 선택해주세요.'); return; }
    if (!dbType) { alert('DB 유형을 선택해주세요.'); return; }
    if (email.trim() && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim())) {
      alert('올바른 이메일 형식이 아닙니다.');
      return;
    }
    const dbTypeCode = DB_TYPE_LABEL_TO_CODE[dbType];
    if (!dbTypeCode) { alert('DB 유형 매핑 오류'); return; }

    // 상담 예정일 변환 (저장된 'yyyy-MM-dd HH:mm' 또는 '2026 05 22 09시 30분')
    let consultAt: string | null = null;
    if (consultDateValue) {
      const a = consultDateValue.match(/^(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2})$/);
      const b = consultDateValue.match(/^(\d{4})\s+(\d{2})\s+(\d{2})\s+(\d{2})시\s+(\d{2})분$/);
      const m = a ?? b;
      if (m) consultAt = `${m[1]}-${m[2]}-${m[3]}T${m[4]}:${m[5]}:00`;
    }

    const body: PlannerCustomerWriteRequest = {
      name: name.trim(),
      phone: phone.trim(),
      birthDate: birthRawDate,
      gender: gender === '남성' || gender === '여성' ? gender : null,
      occupation: occupation.trim() || null,
      email: email.trim() || null,
      region,                                    // carry-forward (DB스토어 자동등록 시 채워짐)
      addressMain: mainAddress.trim() || null,
      addressDetail: detailAddress.trim() || null,
      dbTypeCode,
      progressStatus: progress as PlannerCustomerProgressStatus,
      consultAt,
      tags,
      memo: memo.trim() || null,
      latitude,
      longitude,
      calendarType,
      // 한쪽만 입력 시 다른 쪽은 0으로 자동 채움 (UX 결정: 시·분 둘 다 비우면 진짜 미입력)
      birthHour: birthHourStr === '' && birthMinuteStr === '' ? null
        : Number(birthHourStr || '0'),
      birthMinute: birthHourStr === '' && birthMinuteStr === '' ? null
        : Number(birthMinuteStr || '0'),
    };

    try {
      setSubmitting(true);
      if (isEdit) {
        if (!customerId) throw new Error('customerId 누락');
        await plannerApi.customer.update(customerId, body);
      } else {
        await plannerApi.customer.create(body);
        resetForm();
      }
      onSaved();
      onClose();
    } catch (err) {
      console.error(err);
      const action = isEdit ? '수정' : '등록';
      alert(`고객 ${action} 실패: ` + (err instanceof Error ? err.message : '알 수 없는 오류'));
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <>
      <FcModal
        open={open}
        onClose={onClose}
        closeOnBackdrop={false}
        title={isEdit ? '고객 정보 수정' : '신규 고객 등록'}
        footer={
          <>
            <button type="button" className="fcc-reg-cancel" onClick={onClose} disabled={submitting}>취소</button>
            <button type="button" className="fcc-reg-submit" onClick={handleSubmit} disabled={submitting}>
              {submitting ? (isEdit ? '저장 중...' : '등록 중...') : (isEdit ? '저장' : '등록')}
            </button>
          </>
        }
      >
        {/* 기본 정보 */}
        <div className="fcc-reg-section">
          <div className="fcc-reg-section-title">기본 정보</div>
          <div className="fcc-reg-grid">
            <div className="fcc-reg-field">
              <label className="fcc-reg-label">이름<span className="fcc-reg-required">*</span></label>
              <input className="fcc-reg-input" type="text" value={name}
                onChange={(e) => setName(e.target.value)} placeholder="고객명을 입력해주세요" />
            </div>
            <div className="fcc-reg-field">
              <label className="fcc-reg-label">휴대전화<span className="fcc-reg-required">*</span></label>
              <input
                className="fcc-reg-input"
                type="tel"
                inputMode="numeric"
                value={phone}
                onChange={(e) => setPhone(handlePhoneInput(e.target.value))}
                placeholder="전화번호를 입력해주세요"
              />
            </div>
            <div className="fcc-reg-field">
              <label className="fcc-reg-label">생년월일<span className="fcc-reg-required">*</span></label>
              <button type="button"
                className={`fcc-reg-input fcc-reg-input--picker${birthDateValue ? '' : ' is-placeholder'}`}
                onClick={() => setBirthPickerOpen(true)}>
                <span>{birthDateValue || '생년월일을 선택해주세요'}</span>
                <span className="fcc-reg-datetime-icon"><CalendarIcon size={18} /></span>
              </button>
            </div>
            <div className="fcc-reg-field">
              <label className="fcc-reg-label">성별</label>
              <FcSelect className="fcc-reg-select-wrap" value={gender} onChange={setGender}
                options={[...GENDER_OPTIONS]} placeholder="성별 선택" />
            </div>
            <div className="fcc-reg-field">
              <label className="fcc-reg-label">직업</label>
              <input className="fcc-reg-input" type="text" value={occupation}
                onChange={(e) => setOccupation(e.target.value)} placeholder="직업을 입력해주세요" />
            </div>
            <div className="fcc-reg-field">
              <label className="fcc-reg-label">이메일</label>
              <input className="fcc-reg-input" type="email" value={email}
                onChange={(e) => setEmail(e.target.value)} placeholder="이메일을 입력해주세요" />
            </div>
            <div className="fcc-reg-field fcc-reg-field--full">
              <label className="fcc-reg-label">주소</label>
              <div className="fcc-reg-address-group">
                <div className="fcc-reg-zip-row">
                  <input className="fcc-reg-input" type="text" value={mainAddress} readOnly
                    placeholder="기본주소를 검색해주세요." />
                  <button type="button" className="fcc-reg-zip-btn"
                    onClick={() => setAddressModalOpen(true)}>검색</button>
                </div>
                <input className="fcc-reg-input" type="text" value={detailAddress}
                  onChange={(e) => setDetailAddress(e.target.value)}
                  placeholder="상세 주소를 입력해주세요" />
              </div>
            </div>
            <div className="fcc-reg-field fcc-reg-field--full">
              <label className="fcc-reg-label">태그 ({tags.length}/3)</label>
              <div className="fcc-reg-zip-row">
                <input className="fcc-reg-input" type="text" value={tagInput}
                  onChange={(e) => setTagInput(e.target.value)}
                  onKeyDown={(e) => {
                    if (e.key === 'Enter' && !e.nativeEvent.isComposing) {
                      e.preventDefault();
                      addTag();
                    }
                  }}
                  placeholder="태그를 입력하고 추가하세요 (최대 3개)" />
                <button type="button" className="fcc-reg-zip-btn" onClick={addTag}>추가</button>
              </div>
              {tags.length > 0 && (
                <div className="fcc-reg-tag-list">
                  {tags.map((t) => (
                    <span key={t} className="fcc-reg-tag">
                      #{t}
                      <button type="button" className="fcc-reg-tag-remove"
                        onClick={() => removeTag(t)} aria-label={`${t} 삭제`}>×</button>
                    </span>
                  ))}
                </div>
              )}
            </div>
          </div>
        </div>

        {/* 관리 및 일정 */}
        <div className="fcc-reg-section">
          <div className="fcc-reg-section-title">관리 및 일정</div>
          <div className="fcc-reg-manage">
            <div className="fcc-reg-manage-row">
              <label className="fcc-reg-manage-label">DB 유형<span className="fcc-reg-required">*</span></label>
              <FcSelect className="fcc-reg-select-wrap" value={dbType} onChange={setDbType}
                options={[...DB_TYPE_OPTIONS]} placeholder="DB 유형 선택" />
              <label className="fcc-reg-manage-label">진행상태</label>
              <FcSelect className="fcc-reg-select-wrap" value={progress} onChange={setProgress}
                options={[...PROGRESS_OPTIONS]} />
            </div>
            <div className="fcc-reg-manage-row">
              <label className="fcc-reg-manage-label">상담 예정일</label>
              <button type="button"
                className={`fcc-reg-input fcc-reg-input--picker${consultDateValue ? '' : ' is-placeholder'}`}
                onClick={() => setConsultPickerOpen(true)}>
                <span>{consultDateValue || '상담 예정일을 선택해주세요'}</span>
                <span className="fcc-reg-datetime-icon"><CalendarIcon size={18} /></span>
              </button>
            </div>
          </div>

          <div className="fcc-reg-note">
            <label className="fcc-reg-label">메모</label>
            <textarea className="fcc-reg-textarea" placeholder="메모를 입력하세요" rows={4}
              value={memo} onChange={(e) => setMemo(e.target.value)} />
          </div>
        </div>
      </FcModal>

      <AddressSearchModal
        open={addressModalOpen}
        onClose={() => setAddressModalOpen(false)}
        onSelect={(item) => {
          if (item.roadAddr) {
            setMainAddress(item.roadAddr);
            // roadAddr 첫 두 단어 = 지역 (예: "서울 강남구")
            const parts = item.roadAddr.trim().split(/\s+/);
            setRegion(parts.length >= 2 ? `${parts[0]} ${parts[1]}` : null);
          }
          setLatitude(item.lat ?? null);
          setLongitude(item.lng ?? null);
          setAddressModalOpen(false);
        }}
      />

      <FcModal
        open={birthPickerOpen}
        onClose={() => setBirthPickerOpen(false)}
        title="생년월일 선택"
        size="md"
        className="fcst-picker-modal fcc-consult-picker"
      >
        <div className="fcst-picker-grid">
          <div className="fcst-picker-field">
            <label className="fcc-reg-label">년</label>
            <FcSelect value={bdYear} options={BIRTH_YEARS} onChange={onBdYearChange} />
          </div>
          <div className="fcst-picker-field">
            <label className="fcc-reg-label">월</label>
            <FcSelect value={bdMonth} options={CONSULT_MONTHS} onChange={onBdMonthChange} />
          </div>
          <div className="fcst-picker-field">
            <label className="fcc-reg-label">일</label>
            <FcSelect value={bdDay} options={bdDayOptions} onChange={setBdDay} />
          </div>
        </div>

        {/* 사주풀이용 — 선택 입력 */}
        <div className="fcc-saju-block">
          <div className="fcc-reg-saju-notice">
            아래 음력/양력, 태어난 시·분은 사주풀이 등 분석에 활용됩니다. 선택 입력해주세요.
          </div>
          <div className="fcc-saju-cal-row">
            <span className="fcc-reg-label">음력/양력</span>
            <div className="fcc-saju-radio-group">
              <label className="fcc-saju-radio">
                <input type="radio" name="calendarType" value="양력"
                  checked={calendarType === '양력'}
                  onChange={() => setCalendarType('양력')} />
                <span>양력</span>
              </label>
              <label className="fcc-saju-radio">
                <input type="radio" name="calendarType" value="음력"
                  checked={calendarType === '음력'}
                  onChange={() => setCalendarType('음력')} />
                <span>음력</span>
              </label>
            </div>
          </div>
          <div className="fcc-saju-time-row">
            <div className="fcst-picker-field">
              <label className="fcc-reg-label">태어난 시</label>
              <FcSelect value={birthHourStr} onChange={setBirthHourStr}
                options={[{ value: '', label: '선택' }, ...Array.from({ length: 24 }, (_, i) => ({
                  value: String(i).padStart(2, '0'),
                  label: `${String(i).padStart(2, '0')}시`,
                }))]} />
            </div>
            <div className="fcst-picker-field">
              <label className="fcc-reg-label">태어난 분</label>
              <FcSelect value={birthMinuteStr} onChange={setBirthMinuteStr}
                options={[{ value: '', label: '선택' }, ...Array.from({ length: 60 }, (_, i) => ({
                  value: String(i).padStart(2, '0'),
                  label: `${String(i).padStart(2, '0')}분`,
                }))]} />
            </div>
          </div>
        </div>

        <div className="fcst-picker-actions">
          <button type="button" className="fcst-btn-cancel" onClick={() => setBirthPickerOpen(false)}>취소</button>
          <button type="button" className="fcst-btn-save"
            onClick={() => {
              const ymd = `${bdYear}-${bdMonth}-${bdDay}`;
              // 한쪽만 입력 시 다른 쪽 '00' 으로 자동 채움
              let hh = birthHourStr;
              let mm = birthMinuteStr;
              if (hh && !mm) { mm = '00'; setBirthMinuteStr('00'); }
              if (mm && !hh) { hh = '00'; setBirthHourStr('00'); }
              setBirthRawDate(ymd);
              setBirthDateValue(composeBirthDisplay(ymd, calendarType, hh, mm));
              setBirthPickerOpen(false);
            }}>확인</button>
        </div>
      </FcModal>

      <FcModal
        open={consultPickerOpen}
        onClose={() => setConsultPickerOpen(false)}
        title="상담 예정일 선택"
        size="md"
        className="fcst-picker-modal fcc-consult-picker"
      >
        <div className="fcst-picker-grid">
          <div className="fcst-picker-field">
            <label className="fcc-reg-label">년</label>
            <FcSelect value={cdYear} options={CONSULT_YEARS} onChange={onCdYearChange} />
          </div>
          <div className="fcst-picker-field">
            <label className="fcc-reg-label">월</label>
            <FcSelect value={cdMonth} options={CONSULT_MONTHS} onChange={onCdMonthChange} />
          </div>
          <div className="fcst-picker-field">
            <label className="fcc-reg-label">일</label>
            <FcSelect value={cdDay} options={cdDayOptions} onChange={setCdDay} />
          </div>
        </div>
        <div className="fcst-picker-grid fcst-picker-grid--2 fcst-picker-field--mt12">
          <div className="fcst-picker-field">
            <label className="fcc-reg-label">시</label>
            <FcSelect value={cdHour} options={CONSULT_HOURS} onChange={setCdHour} />
          </div>
          <div className="fcst-picker-field">
            <label className="fcc-reg-label">분</label>
            <FcSelect value={cdMinute} options={CONSULT_MINUTES} onChange={setCdMinute} />
          </div>
        </div>
        <div className="fcst-picker-actions">
          <button type="button" className="fcst-btn-cancel" onClick={() => setConsultPickerOpen(false)}>취소</button>
          <button type="button" className="fcst-btn-save"
            onClick={() => {
              setConsultDateValue(`${cdYear}-${cdMonth}-${cdDay} ${cdHour.slice(0, 2)}:${cdMinute.slice(0, 2)}`);
              setConsultPickerOpen(false);
            }}>확인</button>
        </div>
      </FcModal>
    </>
  );
}
