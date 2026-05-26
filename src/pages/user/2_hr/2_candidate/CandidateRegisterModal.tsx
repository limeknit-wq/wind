import { useState, useEffect } from 'react';

interface Props {
  open: boolean;
  onClose: () => void;
  data?: any; // row data for edit mode, null for new registration
}

const RANK_OPTIONS = ['FC', 'OM', 'SM', 'FM', 'TM', 'BM'];
const INCOME_OPTIONS = ['사업소득자', '근로소득자'];
const RELATIONSHIP_OPTIONS = ['본인', '배우자', '부', '모', '자녀', '기타'];

export default function CandidateRegisterModal({ open, onClose, data }: Props) {
  // 인사기본정보
  const [name, setName] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [businessUnit, setBusinessUnit] = useState('');
  const [employmentType, setEmploymentType] = useState('영업사원');
  const [rankCode, setRankCode] = useState('FC');
  const [residentNumber1, setResidentNumber1] = useState('');
  const [residentNumber2, setResidentNumber2] = useState('');
  const [authorityOrg, setAuthorityOrg] = useState('FC');

  // 주소/연락처
  const [zipCode, setZipCode] = useState('');
  const [address, setAddress] = useState('');
  const [addressDetail, setAddressDetail] = useState('');
  const [mobile1, setMobile1] = useState('');
  const [mobile2, setMobile2] = useState('');
  const [mobile3, setMobile3] = useState('');
  const [email, setEmail] = useState('');

  // 소득/교육
  const [incomeType, setIncomeType] = useState('사업소득자');
  const [recruiter, setRecruiter] = useState('');
  const [actualBirthday, setActualBirthday] = useState('');
  const [birthdayType, setBirthdayType] = useState('양력');

  // 협회등록예정
  const [lifeInsuranceApply, setLifeInsuranceApply] = useState('');
  const [lifeInsuranceQual, setLifeInsuranceQual] = useState('');
  const [lifeInsuranceCareer, setLifeInsuranceCareer] = useState('');
  const [lifeInsuranceCompany, setLifeInsuranceCompany] = useState('');
  const [nonLifeInsuranceApply, setNonLifeInsuranceApply] = useState('');
  const [nonLifeInsuranceQual, setNonLifeInsuranceQual] = useState('');
  const [nonLifeInsuranceCareer, setNonLifeInsuranceCareer] = useState('');
  const [nonLifeInsuranceCompany, setNonLifeInsuranceCompany] = useState('');

  // 자격정보
  const [translationQual, setTranslationQual] = useState('무');
  const [associationBranch, setAssociationBranch] = useState('');
  const [variableQualDate, setVariableQualDate] = useState('');
  const [variableQualNumber, setVariableQualNumber] = useState('');
  const [variableQualType, setVariableQualType] = useState('');

  // 개인정보
  const [foreignType, setForeignType] = useState('내국인');
  const [nationality, setNationality] = useState('');
  const [residencyInfo, setResidencyInfo] = useState('');
  const [nameChanged, setNameChanged] = useState(false);
  const [previousName, setPreviousName] = useState('');

  // 상벌사항
  const [rewardPenalty, setRewardPenalty] = useState('무');

  // 계좌정보
  const [accountRelation, setAccountRelation] = useState('본인');
  const [bankCode, setBankCode] = useState('');
  const [accountHolder, setAccountHolder] = useState('');
  const [accountNumber, setAccountNumber] = useState('');
  const [accountRemarks, setAccountRemarks] = useState('');

  // 위촉제한 체크
  const [restrictionYn, setRestrictionYn] = useState('N');
  const [restrictionTransfer, setRestrictionTransfer] = useState('N');
  const [restrictionSanction, setRestrictionSanction] = useState('N');
  const [restrictionFraud, setRestrictionFraud] = useState('N');
  const [restrictionMisselling, setRestrictionMisselling] = useState('N');
  const [restrictionClawback, setRestrictionClawback] = useState('N');
  const [restrictionGuarantee, setRestrictionGuarantee] = useState('N');
  const [restrictionEclean, setRestrictionEclean] = useState('N');

  // 사업단 승인
  const [buStatus, setBuStatus] = useState('');
  const [buDate, setBuDate] = useState('');
  const [buReason, setBuReason] = useState('');
  const [buApproverName, setBuApproverName] = useState('');
  const [buDocCheck, setBuDocCheck] = useState('미확인');
  const [buApproverOrg, setBuApproverOrg] = useState('');

  useEffect(() => {
    if (open && data) {
      setName(data.name || '');
      setEmployeeCode(data.employeeCode || '');
      setBusinessUnit(data.businessUnitName || '');
      setRankCode(data.positionGradeCode || 'FC');
      setEmploymentType(data.employmentType === '후보자' ? '후보자' : '영업사원');
      // Populate other fields from data as needed
      setRestrictionYn(data.restrictionYn || 'N');
      setRestrictionTransfer(data.restrictionTransfer || 'N');
      setRestrictionSanction(data.restrictionSanction || 'N');
      setRestrictionFraud(data.restrictionFraud || 'N');
      setRestrictionMisselling(data.restrictionMisselling || 'N');
      setRestrictionClawback(data.restrictionClawback || 'N');
      setRestrictionGuarantee(data.restrictionGuarantee || 'N');
      setRestrictionEclean(data.restrictionEclean || 'N');
      setBuStatus(data.buProgressStatus || '');
      setBuDate(data.buApprovalDate || '');
    } else if (open && !data) {
      handleReset();
    }
  }, [open, data]);

  const handleReset = () => {
    setName(''); setEmployeeCode(''); setBusinessUnit('');
    setEmploymentType('영업사원'); setRankCode('FC');
    setResidentNumber1(''); setResidentNumber2('');
    setAuthorityOrg('FC'); setZipCode(''); setAddress('');
    setAddressDetail(''); setMobile1(''); setMobile2('');
    setMobile3(''); setEmail(''); setIncomeType('사업소득자');
    setRecruiter(''); setActualBirthday(''); setBirthdayType('양력');
    setLifeInsuranceApply(''); setLifeInsuranceQual('');
    setLifeInsuranceCareer(''); setLifeInsuranceCompany('');
    setNonLifeInsuranceApply(''); setNonLifeInsuranceQual('');
    setNonLifeInsuranceCareer(''); setNonLifeInsuranceCompany('');
    setTranslationQual('무'); setAssociationBranch('');
    setVariableQualDate(''); setVariableQualNumber('');
    setVariableQualType(''); setForeignType('내국인');
    setNationality(''); setResidencyInfo('');
    setNameChanged(false); setPreviousName('');
    setRewardPenalty('무'); setAccountRelation('본인');
    setBankCode(''); setAccountHolder(''); setAccountNumber('');
    setAccountRemarks(''); setRestrictionYn('N');
    setRestrictionTransfer('N'); setRestrictionSanction('N');
    setRestrictionFraud('N'); setRestrictionMisselling('N');
    setRestrictionClawback('N'); setRestrictionGuarantee('N');
    setRestrictionEclean('N'); setBuStatus(''); setBuDate('');
    setBuReason(''); setBuApproverName(''); setBuDocCheck('미확인');
    setBuApproverOrg('');
  };

  const handleSave = () => {
    alert('저장 기능은 준비 중입니다.');
  };

  const handleDelete = () => {
    alert('삭제 기능은 준비 중입니다.');
  };

  if (!open) return null;

  const fieldRow = (label: string, children: React.ReactNode, required = false) => (
    <div className="modal-form-row">
      <label className="modal-form-label">{required && <span style={{ color: '#e53935' }}>*</span>}{label}</label>
      <div className="modal-form-value">{children}</div>
    </div>
  );

  const radioGroup = (value: string, onChange: (v: string) => void, options: string[]) => (
    <span className="filter-radio" style={{ display: 'inline-flex', gap: 8 }}>
      {options.map((opt) => (
        <label key={opt} style={{ cursor: 'pointer', display: 'inline-flex', alignItems: 'center', gap: 2 }}>
          <input type="radio" checked={value === opt} onChange={() => onChange(opt)} />
          {opt}
        </label>
      ))}
    </span>
  );

  return (
    <div className="modal-overlay" onClick={onClose}>
      <div className="modal-dialog modal-xl" onClick={(e) => e.stopPropagation()}>
        <div className="modal-header">
          <h3 className="modal-title">후보자 인사기본정보 [영업사원]</h3>
          <button type="button" className="modal-close" onClick={onClose}>&times;</button>
        </div>
        <div className="modal-body" style={{ padding: '12px 20px' }}>
          {/* 인사기본정보 */}
          <div className="modal-section">
            <div className="modal-section-title">소속조직</div>
            <div className="modal-form-grid">
              {fieldRow('성명(후보자)', <input type="text" className="filter-input" value={name} onChange={(e) => setName(e.target.value)} style={{ width: 120 }} />, true)}
              {fieldRow('사원관리', <input type="text" className="filter-input" value={employeeCode} onChange={(e) => setEmployeeCode(e.target.value)} style={{ width: 120 }} readOnly />)}
              {fieldRow('사업단', <input type="text" className="filter-input" value={businessUnit} readOnly style={{ width: 150 }} />)}
              {fieldRow('재직구분', radioGroup(employmentType, setEmploymentType, ['영업사원', '후보자']))}
              {fieldRow('직급', (
                <select className="filter-select" value={rankCode} onChange={(e) => setRankCode(e.target.value)} style={{ width: 80 }}>
                  {RANK_OPTIONS.map((r) => <option key={r} value={r}>{r}</option>)}
                </select>
              ), true)}
              {fieldRow('주민번호', (
                <span style={{ display: 'inline-flex', gap: 2, alignItems: 'center' }}>
                  <input type="text" className="filter-input" value={residentNumber1} onChange={(e) => setResidentNumber1(e.target.value)} style={{ width: 80 }} maxLength={6} />
                  -
                  <input type="password" className="filter-input" value={residentNumber2} onChange={(e) => setResidentNumber2(e.target.value)} style={{ width: 90 }} maxLength={7} />
                </span>
              ), true)}
              {fieldRow('권한(조직)', (
                <select className="filter-select" value={authorityOrg} onChange={(e) => setAuthorityOrg(e.target.value)} style={{ width: 80 }}>
                  {RANK_OPTIONS.map((r) => <option key={r} value={r}>{r}</option>)}
                </select>
              ))}
            </div>
          </div>

          {/* 주소/연락처 */}
          <div className="modal-section">
            <div className="modal-form-grid">
              {fieldRow('자택주소', (
                <span style={{ display: 'inline-flex', gap: 4, alignItems: 'center', flexWrap: 'wrap' }}>
                  <input type="text" className="filter-input" value={zipCode} readOnly style={{ width: 60 }} placeholder="우편번호" />
                  <button type="button" className="btn btn-sm" onClick={() => alert('주소검색 준비 중')}>주소검색</button>
                  <input type="text" className="filter-input" value={address} onChange={(e) => setAddress(e.target.value)} style={{ width: 250 }} />
                  <input type="text" className="filter-input" value={addressDetail} onChange={(e) => setAddressDetail(e.target.value)} style={{ width: 200 }} placeholder="상세주소" />
                </span>
              ), true)}
              {fieldRow('휴대폰', (
                <span style={{ display: 'inline-flex', gap: 2, alignItems: 'center' }}>
                  <input type="text" className="filter-input" value={mobile1} onChange={(e) => setMobile1(e.target.value)} style={{ width: 40 }} maxLength={3} />-
                  <input type="text" className="filter-input" value={mobile2} onChange={(e) => setMobile2(e.target.value)} style={{ width: 50 }} maxLength={4} />-
                  <input type="text" className="filter-input" value={mobile3} onChange={(e) => setMobile3(e.target.value)} style={{ width: 50 }} maxLength={4} />
                </span>
              ), true)}
              {fieldRow('이메일', <input type="email" className="filter-input" value={email} onChange={(e) => setEmail(e.target.value)} style={{ width: 250 }} />, true)}
            </div>
          </div>

          {/* 소득/교육 */}
          <div className="modal-section">
            <div className="modal-form-grid">
              {fieldRow('소득구분', (
                <select className="filter-select" value={incomeType} onChange={(e) => setIncomeType(e.target.value)} style={{ width: 120 }}>
                  {INCOME_OPTIONS.map((o) => <option key={o} value={o}>{o}</option>)}
                </select>
              ))}
              {fieldRow('유치원', <input type="text" className="filter-input" value={recruiter} onChange={(e) => setRecruiter(e.target.value)} style={{ width: 120 }} />)}
              {fieldRow('실제생일', (
                <span style={{ display: 'inline-flex', gap: 4, alignItems: 'center' }}>
                  <input type="text" className="filter-input" value={actualBirthday} onChange={(e) => setActualBirthday(e.target.value)} style={{ width: 100 }} placeholder="YYYYMMDD" />
                  {radioGroup(birthdayType, setBirthdayType, ['양력', '음력'])}
                </span>
              ))}
            </div>
          </div>

          {/* 협회등록예정 */}
          <div className="modal-section">
            <div className="modal-section-title">협회등록예정</div>
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 4 }}>
              <div>
                <strong style={{ fontSize: 12 }}>생보</strong>
                <div className="modal-form-grid" style={{ marginTop: 2 }}>
                  {fieldRow('신청여부', <input type="text" className="filter-input" value={lifeInsuranceApply} onChange={(e) => setLifeInsuranceApply(e.target.value)} style={{ width: 60 }} />)}
                  {fieldRow('자격', <input type="text" className="filter-input" value={lifeInsuranceQual} onChange={(e) => setLifeInsuranceQual(e.target.value)} style={{ width: 80 }} />)}
                  {fieldRow('경력여부', <input type="text" className="filter-input" value={lifeInsuranceCareer} onChange={(e) => setLifeInsuranceCareer(e.target.value)} style={{ width: 60 }} />)}
                  {fieldRow('보험사', <input type="text" className="filter-input" value={lifeInsuranceCompany} onChange={(e) => setLifeInsuranceCompany(e.target.value)} style={{ width: 80 }} />)}
                </div>
              </div>
              <div>
                <strong style={{ fontSize: 12 }}>손보</strong>
                <div className="modal-form-grid" style={{ marginTop: 2 }}>
                  {fieldRow('신청여부', <input type="text" className="filter-input" value={nonLifeInsuranceApply} onChange={(e) => setNonLifeInsuranceApply(e.target.value)} style={{ width: 60 }} />)}
                  {fieldRow('자격', <input type="text" className="filter-input" value={nonLifeInsuranceQual} onChange={(e) => setNonLifeInsuranceQual(e.target.value)} style={{ width: 80 }} />)}
                  {fieldRow('경력여부', <input type="text" className="filter-input" value={nonLifeInsuranceCareer} onChange={(e) => setNonLifeInsuranceCareer(e.target.value)} style={{ width: 60 }} />)}
                  {fieldRow('보험사', <input type="text" className="filter-input" value={nonLifeInsuranceCompany} onChange={(e) => setNonLifeInsuranceCompany(e.target.value)} style={{ width: 80 }} />)}
                </div>
              </div>
            </div>
          </div>

          {/* 자격정보 */}
          <div className="modal-section">
            <div className="modal-form-grid">
              {fieldRow('번역자격', radioGroup(translationQual, setTranslationQual, ['유', '무']), true)}
              {fieldRow('협회소속지점', <input type="text" className="filter-input" value={associationBranch} onChange={(e) => setAssociationBranch(e.target.value)} style={{ width: 150 }} />)}
              {fieldRow('변액자격 취득일', <input type="text" className="filter-input" value={variableQualDate} onChange={(e) => setVariableQualDate(e.target.value)} style={{ width: 100 }} placeholder="YYYYMMDD" />)}
              {fieldRow('변액자격번호', <input type="text" className="filter-input" value={variableQualNumber} onChange={(e) => setVariableQualNumber(e.target.value)} style={{ width: 150 }} />)}
              {fieldRow('자격증종류', <input type="text" className="filter-input" value={variableQualType} onChange={(e) => setVariableQualType(e.target.value)} style={{ width: 120 }} />)}
            </div>
          </div>

          {/* 개인정보 */}
          <div className="modal-section">
            <div className="modal-form-grid">
              {fieldRow('내외국인', radioGroup(foreignType, setForeignType, ['내국인', '외국인']))}
              {fieldRow('국적', <input type="text" className="filter-input" value={nationality} onChange={(e) => setNationality(e.target.value)} style={{ width: 120 }} />)}
              {fieldRow('체류정보', <input type="text" className="filter-input" value={residencyInfo} onChange={(e) => setResidencyInfo(e.target.value)} style={{ width: 200 }} />)}
              {fieldRow('개명사실확인', (
                <span style={{ display: 'inline-flex', gap: 8, alignItems: 'center' }}>
                  <label style={{ cursor: 'pointer', display: 'inline-flex', alignItems: 'center', gap: 2 }}>
                    <input type="checkbox" checked={nameChanged} onChange={(e) => setNameChanged(e.target.checked)} />
                    과거 개명여부
                  </label>
                  {nameChanged && (
                    <>
                      <span style={{ fontSize: 12 }}>변경전이름</span>
                      <input type="text" className="filter-input" value={previousName} onChange={(e) => setPreviousName(e.target.value)} style={{ width: 80 }} />
                    </>
                  )}
                </span>
              ))}
              {fieldRow('상벌사항유무', radioGroup(rewardPenalty, setRewardPenalty, ['유', '무']), true)}
            </div>
          </div>

          {/* 계좌정보 */}
          <div className="modal-section">
            <div className="modal-section-title">계좌정보</div>
            <div className="modal-form-grid">
              {fieldRow('관계', (
                <select className="filter-select" value={accountRelation} onChange={(e) => setAccountRelation(e.target.value)} style={{ width: 80 }}>
                  {RELATIONSHIP_OPTIONS.map((r) => <option key={r} value={r}>{r}</option>)}
                </select>
              ))}
              {fieldRow('은행', (
                <select className="filter-select" value={bankCode} onChange={(e) => setBankCode(e.target.value)} style={{ width: 120 }}>
                  <option value="">-선택-</option>
                </select>
              ), true)}
              {fieldRow('예금주', <input type="text" className="filter-input" value={accountHolder} onChange={(e) => setAccountHolder(e.target.value)} style={{ width: 120 }} />)}
              {fieldRow('계좌번호', <input type="text" className="filter-input" value={accountNumber} onChange={(e) => setAccountNumber(e.target.value)} style={{ width: 200 }} />)}
              {fieldRow('비고', <input type="text" className="filter-input" value={accountRemarks} onChange={(e) => setAccountRemarks(e.target.value)} style={{ width: 250 }} />)}
            </div>
          </div>

          {/* 위촉제한 체크 */}
          <div className="modal-section">
            <div className="modal-section-title">위촉 제한 체크(사업단 승인용)</div>
            <div style={{ display: 'flex', gap: 12, flexWrap: 'wrap', padding: '4px 0' }}>
              {[
                { label: '위촉제한', value: restrictionYn, set: setRestrictionYn },
                { label: '이적횟수초과', value: restrictionTransfer, set: setRestrictionTransfer },
                { label: '제재이력', value: restrictionSanction, set: setRestrictionSanction },
                { label: '보험사기', value: restrictionFraud, set: setRestrictionFraud },
                { label: '불완전판매', value: restrictionMisselling, set: setRestrictionMisselling },
                { label: '수당환수', value: restrictionClawback, set: setRestrictionClawback },
                { label: '보증보험사고', value: restrictionGuarantee, set: setRestrictionGuarantee },
                { label: '이클린미제공', value: restrictionEclean, set: setRestrictionEclean },
              ].map(({ label, value, set }) => (
                <div key={label} style={{ display: 'inline-flex', alignItems: 'center', gap: 4, fontSize: 12 }}>
                  <span style={{ color: '#e53935' }}>*</span>
                  <span>{label}</span>
                  {radioGroup(value, set, ['N', 'Y'])}
                </div>
              ))}
            </div>
          </div>

          {/* 사업단 승인 */}
          <div className="modal-section">
            <div className="modal-section-title">사업단 승인</div>
            <div className="modal-form-grid">
              {fieldRow('처리상태', <input type="text" className="filter-input" value={buStatus} readOnly style={{ width: 100 }} />)}
              {fieldRow('처리일자', <input type="text" className="filter-input" value={buDate} readOnly style={{ width: 100 }} />)}
              {fieldRow('사유', <input type="text" className="filter-input" value={buReason} onChange={(e) => setBuReason(e.target.value)} style={{ width: 250 }} />)}
              {fieldRow('승인자명', <input type="text" className="filter-input" value={buApproverName} readOnly style={{ width: 100 }} />)}
              {fieldRow('필수서류체크', radioGroup(buDocCheck, setBuDocCheck, ['확인', '미확인']))}
              {fieldRow('승인자소속', <input type="text" className="filter-input" value={buApproverOrg} readOnly style={{ width: 150 }} />)}
            </div>
          </div>
        </div>
        <div className="modal-footer" style={{ display: 'flex', gap: 4, justifyContent: 'flex-end' }}>
          <button type="button" className="btn btn-sm" onClick={handleReset}>Reset</button>
          <button type="button" className="btn btn-primary btn-sm" onClick={handleSave}>저장</button>
          <button type="button" className="btn btn-danger btn-sm" onClick={handleDelete}>삭제</button>
          <button type="button" className="btn btn-secondary btn-sm" onClick={onClose}>닫기</button>
        </div>
      </div>
    </div>
  );
}
