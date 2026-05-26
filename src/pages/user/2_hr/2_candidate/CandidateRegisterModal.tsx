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
  const [englishName, setEnglishName] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employmentType, setEmploymentType] = useState('영업사원');
  const [rankCode, setRankCode] = useState('FC');
  const [residentNumber1, setResidentNumber1] = useState('');
  const [residentNumber2, setResidentNumber2] = useState('');
  const [authorityOrg, setAuthorityOrg] = useState('FC');

  // 소속조직 (7단계)
  const [org1, setOrg1] = useState('');
  const [org2, setOrg2] = useState('');
  const [org3, setOrg3] = useState('');
  const [org4, setOrg4] = useState('');
  const [org5, setOrg5] = useState('');
  const [org6, setOrg6] = useState('');
  const [org7, setOrg7] = useState('');

  // 주소/연락처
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
  const [lifeInsuranceDate, setLifeInsuranceDate] = useState('');
  const [nonLifeInsuranceApply, setNonLifeInsuranceApply] = useState('');
  const [nonLifeInsuranceQual, setNonLifeInsuranceQual] = useState('');
  const [nonLifeInsuranceCareer, setNonLifeInsuranceCareer] = useState('');
  const [nonLifeInsuranceCompany, setNonLifeInsuranceCompany] = useState('');
  const [nonLifeInsuranceDate, setNonLifeInsuranceDate] = useState('');
  const [associationBranch, setAssociationBranch] = useState('');
  const [associationBranch2, setAssociationBranch2] = useState('');
  const [associationBranch3, setAssociationBranch3] = useState('');

  // 자격정보
  const [variableQual, setVariableQual] = useState('무');
  const [variableQualDate, setVariableQualDate] = useState('');
  const [variableQualNumber, setVariableQualNumber] = useState('');
  const [variableQualType, setVariableQualType] = useState('');

  // 개인정보
  const [foreignType, setForeignType] = useState('내국인');
  const [nationality, setNationality] = useState('');
  const [residencyInfo, setResidencyInfo] = useState('');
  const [nameChanged, setNameChanged] = useState(false);
  const [previousName, setPreviousName] = useState('');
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
      setEnglishName(data.englishName || '');
      setEmployeeCode(data.employeeCode || '');
      setRankCode(data.positionGradeCode || 'FC');
      setEmploymentType(data.employmentType === '후보자' ? '후보자' : '영업사원');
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
    setName(''); setEnglishName(''); setEmployeeCode('');
    setEmploymentType('영업사원'); setRankCode('FC');
    setResidentNumber1(''); setResidentNumber2('');
    setAuthorityOrg('FC'); setAddress('');
    setAddressDetail(''); setMobile1(''); setMobile2('');
    setMobile3(''); setEmail(''); setIncomeType('사업소득자');
    setRecruiter(''); setActualBirthday(''); setBirthdayType('양력');
    setLifeInsuranceApply(''); setLifeInsuranceQual('');
    setLifeInsuranceCareer(''); setLifeInsuranceCompany('');
    setLifeInsuranceDate('');
    setNonLifeInsuranceApply(''); setNonLifeInsuranceQual('');
    setNonLifeInsuranceCareer(''); setNonLifeInsuranceCompany('');
    setNonLifeInsuranceDate('');
    setAssociationBranch(''); setAssociationBranch2(''); setAssociationBranch3('');
    setVariableQual('무'); setVariableQualDate('');
    setVariableQualNumber(''); setVariableQualType('');
    setForeignType('내국인'); setNationality(''); setResidencyInfo('');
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
    setOrg1(''); setOrg2(''); setOrg3(''); setOrg4('');
    setOrg5(''); setOrg6(''); setOrg7('');
  };

  const handleSave = () => { alert('저장 기능은 준비 중입니다.'); };
  const handleDelete = () => { alert('삭제 기능은 준비 중입니다.'); };

  if (!open) return null;

  const req = <span style={{ color: '#e53935', marginRight: 2 }}>*</span>;
  const lb: React.CSSProperties = { fontSize: 12, whiteSpace: 'nowrap', textAlign: 'right', padding: '3px 6px', backgroundColor: '#f0f4f8', fontWeight: 500, borderRight: '1px solid #d5dce5' };
  const vl: React.CSSProperties = { fontSize: 12, padding: '3px 4px' };
  const inp = (w: number, props: Record<string, any> = {}) => (
    <input type="text" className="filter-input" style={{ width: w, height: 22, fontSize: 12 }} {...props} />
  );
  const sel = (w: number, value: string, onChange: (v: string) => void, options: { v: string; l: string }[]) => (
    <select className="filter-select" style={{ width: w, height: 22, fontSize: 12 }} value={value} onChange={(e) => onChange(e.target.value)}>
      {options.map((o) => <option key={o.v} value={o.v}>{o.l}</option>)}
    </select>
  );
  const radio = (value: string, onChange: (v: string) => void, options: string[]) => (
    <span style={{ display: 'inline-flex', gap: 6, fontSize: 12 }}>
      {options.map((opt) => (
        <label key={opt} style={{ cursor: 'pointer', display: 'inline-flex', alignItems: 'center', gap: 2 }}>
          <input type="radio" checked={value === opt} onChange={() => onChange(opt)} style={{ margin: 0 }} />{opt}
        </label>
      ))}
    </span>
  );
  const nsel = (w: number, value: string, onChange: (v: string) => void, options: string[]) =>
    sel(w, value, onChange, options.map((o) => ({ v: o, l: o })));

  const tblStyle: React.CSSProperties = { width: '100%', borderCollapse: 'collapse', marginBottom: 6 };
  const cellBorder = '1px solid #d5dce5';

  return (
    <div className="modal-overlay" onClick={onClose}>
      <div className="modal-dialog" style={{ minWidth: 1100, maxWidth: 1150 }} onClick={(e) => e.stopPropagation()}>
        <div className="modal-header" style={{ padding: '6px 12px', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <h3 className="modal-title" style={{ fontSize: 13 }}>후보자등록</h3>
          <div style={{ display: 'flex', gap: 4 }}>
            <button type="button" className="btn btn-sm" onClick={handleReset}>Reset</button>
            <button type="button" className="btn btn-primary btn-sm" onClick={handleSave}>저장</button>
            <button type="button" className="btn btn-danger btn-sm" onClick={handleDelete}>삭제</button>
            <button type="button" className="btn btn-secondary btn-sm" onClick={onClose}>닫기</button>
          </div>
        </div>
        <div className="modal-body" style={{ padding: '6px 10px', maxHeight: '80vh', overflowY: 'auto' }}>

          {/* 후보자 인사기본정보 [영업사원] */}
          <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 4, color: '#333' }}>
            ◎ 후보자 인사기본정보 [영업사원]
          </div>

          <table style={tblStyle}>
            <tbody>
              {/* 소속조직 */}
              <tr>
                <td style={{ ...lb, border: cellBorder, width: 80 }}>{req}소속조직</td>
                <td colSpan={7} style={{ ...vl, border: cellBorder }}>
                  <div style={{ display: 'flex', gap: 4, flexWrap: 'wrap' }}>
                    {[
                      [org1, setOrg1], [org2, setOrg2], [org3, setOrg3], [org4, setOrg4],
                      [org5, setOrg5], [org6, setOrg6], [org7, setOrg7],
                    ].map(([val, setVal], i) => (
                      <select key={i} className="filter-select" style={{ width: 110, height: 22, fontSize: 12 }}
                        value={val as string} onChange={(e) => (setVal as (v: string) => void)(e.target.value)}>
                        <option value="">- 전체 -</option>
                      </select>
                    ))}
                  </div>
                </td>
              </tr>
              {/* 성명, 영문명, 주민번호 + 사진 */}
              <tr>
                <td style={{ ...lb, border: cellBorder }}>{req}성명(후보자)</td>
                <td style={{ ...vl, border: cellBorder, width: 140 }}>
                  {inp(120, { value: name, onChange: (e: any) => setName(e.target.value) })}
                </td>
                <td style={{ ...lb, border: cellBorder, width: 60 }}>영문명</td>
                <td style={{ ...vl, border: cellBorder, width: 160 }}>
                  {inp(140, { value: englishName, onChange: (e: any) => setEnglishName(e.target.value) })}
                </td>
                <td style={{ ...lb, border: cellBorder, width: 70 }}>{req}주민번호</td>
                <td style={{ ...vl, border: cellBorder }} colSpan={2}>
                  <span style={{ display: 'inline-flex', gap: 2, alignItems: 'center' }}>
                    {inp(70, { value: residentNumber1, onChange: (e: any) => setResidentNumber1(e.target.value), maxLength: 6 })}
                    -{inp(80, { type: 'password', value: residentNumber2, onChange: (e: any) => setResidentNumber2(e.target.value), maxLength: 7 })}
                  </span>
                </td>
                <td rowSpan={3} style={{ ...vl, border: cellBorder, width: 120, textAlign: 'center', verticalAlign: 'middle' }}>
                  <div style={{ width: 100, height: 120, border: '1px solid #ccc', display: 'flex', alignItems: 'center', justifyContent: 'center', margin: '0 auto', color: '#999', fontSize: 11 }}>
                    NO IMAGE<br />120px * 140px
                  </div>
                </td>
              </tr>
              {/* 재직구분, 직급, 권한 */}
              <tr>
                <td style={{ ...lb, border: cellBorder }}>재직구분</td>
                <td colSpan={2} style={{ ...vl, border: cellBorder }}>
                  {radio(employmentType, setEmploymentType, ['영업사원', '후보자'])}
                </td>
                <td style={{ ...lb, border: cellBorder }}>직급</td>
                <td style={{ ...vl, border: cellBorder }}>
                  {nsel(80, rankCode, setRankCode, RANK_OPTIONS)}
                </td>
                <td style={{ ...lb, border: cellBorder, width: 70 }}>권한(조직)</td>
                <td style={{ ...vl, border: cellBorder }}>
                  {nsel(80, authorityOrg, setAuthorityOrg, RANK_OPTIONS)}
                </td>
              </tr>
              {/* 자택주소 */}
              <tr>
                <td style={{ ...lb, border: cellBorder }}>{req}자택주소</td>
                <td colSpan={6} style={{ ...vl, border: cellBorder }}>
                  <span style={{ display: 'inline-flex', gap: 4, alignItems: 'center' }}>
                    {inp(60, { value: '', readOnly: true, placeholder: '우편' })}
                    <button type="button" className="btn btn-sm" style={{ height: 22, fontSize: 11, padding: '0 6px' }}
                      onClick={() => alert('주소검색 준비 중')}>주소검색</button>
                    {inp(260, { value: address, onChange: (e: any) => setAddress(e.target.value) })}
                    {inp(200, { value: addressDetail, onChange: (e: any) => setAddressDetail(e.target.value), placeholder: '상세주소' })}
                  </span>
                </td>
              </tr>
              {/* 휴대폰, 소득구분, 이메일 */}
              <tr>
                <td style={{ ...lb, border: cellBorder }}>{req}휴대폰</td>
                <td style={{ ...vl, border: cellBorder }}>
                  <span style={{ display: 'inline-flex', gap: 1, alignItems: 'center' }}>
                    {inp(35, { value: mobile1, onChange: (e: any) => setMobile1(e.target.value), maxLength: 3 })}-
                    {inp(42, { value: mobile2, onChange: (e: any) => setMobile2(e.target.value), maxLength: 4 })}-
                    {inp(42, { value: mobile3, onChange: (e: any) => setMobile3(e.target.value), maxLength: 4 })}
                  </span>
                </td>
                <td style={{ ...lb, border: cellBorder }}>소득구분</td>
                <td style={{ ...vl, border: cellBorder }}>
                  {nsel(100, incomeType, setIncomeType, INCOME_OPTIONS)}
                </td>
                <td style={{ ...lb, border: cellBorder }}>{req}이메일</td>
                <td colSpan={2} style={{ ...vl, border: cellBorder }}>
                  {inp(200, { value: email, onChange: (e: any) => setEmail(e.target.value) })}
                </td>
                <td style={{ ...vl, border: cellBorder, textAlign: 'center' }}>
                  <button type="button" className="btn btn-sm" style={{ height: 22, fontSize: 11 }}
                    onClick={() => alert('사건삭제 준비 중')}>사진삭제</button>
                </td>
              </tr>
              {/* 유치사원, 실제생일 */}
              <tr>
                <td style={{ ...lb, border: cellBorder }}>유치사원</td>
                <td colSpan={3} style={{ ...vl, border: cellBorder }}>
                  <span style={{ display: 'inline-flex', gap: 4, alignItems: 'center' }}>
                    {inp(100, { value: recruiter, onChange: (e: any) => setRecruiter(e.target.value) })}
                    <button type="button" className="btn btn-sm" style={{ height: 22, fontSize: 11, padding: '0 4px' }}>Q</button>
                    <button type="button" className="btn btn-sm" style={{ height: 22, fontSize: 11, padding: '0 4px' }}>...</button>
                  </span>
                </td>
                <td style={{ ...lb, border: cellBorder }}>실제생일</td>
                <td colSpan={3} style={{ ...vl, border: cellBorder }}>
                  <span style={{ display: 'inline-flex', gap: 6, alignItems: 'center' }}>
                    {inp(90, { value: actualBirthday, onChange: (e: any) => setActualBirthday(e.target.value), placeholder: 'YYYYMMDD' })}
                    {radio(birthdayType, setBirthdayType, ['양력', '음력'])}
                  </span>
                </td>
              </tr>
            </tbody>
          </table>

          {/* 협회등록예정 */}
          <table style={tblStyle}>
            <tbody>
              <tr>
                <td rowSpan={2} style={{ ...lb, border: cellBorder, width: 80, verticalAlign: 'middle' }}>{req}협회등록예정</td>
                <td style={{ ...lb, border: cellBorder, width: 35 }}>생보</td>
                <td style={{ ...vl, border: cellBorder }}>
                  <span style={{ display: 'inline-flex', gap: 6, alignItems: 'center', flexWrap: 'wrap' }}>
                    <span>{req}신청여부 {nsel(80, lifeInsuranceApply, setLifeInsuranceApply, ['', '신청', '미신청'])}</span>
                    <span>{req}자격 {nsel(80, lifeInsuranceQual, setLifeInsuranceQual, ['', '정규', '임시'])}</span>
                    <span>{req}경력여부 {nsel(80, lifeInsuranceCareer, setLifeInsuranceCareer, ['', '경력', '신인'])}</span>
                    <span>{req}보험사- {nsel(80, lifeInsuranceCompany, setLifeInsuranceCompany, ['', '메가'])}</span>
                    <span>{inp(80, { value: lifeInsuranceDate, onChange: (e: any) => setLifeInsuranceDate(e.target.value), placeholder: 'YYYYMMDD' })}</span>
                  </span>
                </td>
              </tr>
              <tr>
                <td style={{ ...lb, border: cellBorder }}>손보</td>
                <td style={{ ...vl, border: cellBorder }}>
                  <span style={{ display: 'inline-flex', gap: 6, alignItems: 'center', flexWrap: 'wrap' }}>
                    <span>{req}신청여부 {nsel(80, nonLifeInsuranceApply, setNonLifeInsuranceApply, ['', '신청', '미신청'])}</span>
                    <span>{req}자격 {nsel(80, nonLifeInsuranceQual, setNonLifeInsuranceQual, ['', '정규', '임시'])}</span>
                    <span>{req}경력여부 {nsel(80, nonLifeInsuranceCareer, setNonLifeInsuranceCareer, ['', '경력', '신인'])}</span>
                    <span>{req}보험사- {nsel(80, nonLifeInsuranceCompany, setNonLifeInsuranceCompany, ['', '메가'])}</span>
                    <span>{inp(80, { value: nonLifeInsuranceDate, onChange: (e: any) => setNonLifeInsuranceDate(e.target.value), placeholder: 'YYYYMMDD' })}</span>
                  </span>
                </td>
              </tr>
              <tr>
                <td style={{ ...lb, border: cellBorder }}>협회소속지점</td>
                <td colSpan={2} style={{ ...vl, border: cellBorder }}>
                  <span style={{ display: 'inline-flex', gap: 4, alignItems: 'center' }}>
                    <button type="button" className="btn btn-sm" style={{ height: 22, fontSize: 11, padding: '0 6px' }}>선택</button>
                    {inp(120, { value: associationBranch, onChange: (e: any) => setAssociationBranch(e.target.value) })}
                    {inp(120, { value: associationBranch2, onChange: (e: any) => setAssociationBranch2(e.target.value) })}
                  </span>
                </td>
              </tr>
            </tbody>
          </table>

          {/* 변액자격 + 내외국인 + 개명 */}
          <table style={tblStyle}>
            <tbody>
              <tr>
                <td style={{ ...lb, border: cellBorder, width: 80 }}>{req}변액자격</td>
                <td style={{ ...vl, border: cellBorder, width: 100 }}>
                  {radio(variableQual, setVariableQual, ['유', '무'])}
                </td>
                <td style={{ ...lb, border: cellBorder, width: 90 }}>변액자격 취득일</td>
                <td style={{ ...vl, border: cellBorder, width: 110 }}>
                  {inp(90, { value: variableQualDate, onChange: (e: any) => setVariableQualDate(e.target.value), placeholder: 'YYYYMMDD' })}
                </td>
                <td style={{ ...lb, border: cellBorder, width: 80 }}>변액자격번호</td>
                <td style={{ ...vl, border: cellBorder, width: 150 }}>
                  {inp(130, { value: variableQualNumber, onChange: (e: any) => setVariableQualNumber(e.target.value) })}
                </td>
                <td style={{ ...lb, border: cellBorder, width: 70 }}>자격증종류</td>
                <td style={{ ...vl, border: cellBorder }}>
                  {nsel(120, variableQualType, setVariableQualType, ['', '투자권유대행인', '변액보험판매관리사'])}
                </td>
              </tr>
              <tr>
                <td style={{ ...lb, border: cellBorder }}>내외국인</td>
                <td colSpan={2} style={{ ...vl, border: cellBorder }}>
                  {radio(foreignType, setForeignType, ['내국인', '외국인'])}
                </td>
                <td style={{ ...lb, border: cellBorder }}>국적</td>
                <td style={{ ...vl, border: cellBorder }}>
                  {inp(120, { value: nationality, onChange: (e: any) => setNationality(e.target.value) })}
                </td>
                <td style={{ ...lb, border: cellBorder }}>체류정보</td>
                <td colSpan={2} style={{ ...vl, border: cellBorder }}>
                  {inp(180, { value: residencyInfo, onChange: (e: any) => setResidencyInfo(e.target.value) })}
                </td>
              </tr>
              <tr>
                <td style={{ ...lb, border: cellBorder }}>개명사실확인</td>
                <td colSpan={4} style={{ ...vl, border: cellBorder }}>
                  <span style={{ display: 'inline-flex', gap: 8, alignItems: 'center' }}>
                    <label style={{ cursor: 'pointer', display: 'inline-flex', alignItems: 'center', gap: 2, fontSize: 12 }}>
                      <input type="checkbox" checked={nameChanged} onChange={(e) => setNameChanged(e.target.checked)} style={{ margin: 0 }} />
                      과거 개명여부
                    </label>
                    {nameChanged && (
                      <span style={{ display: 'inline-flex', gap: 4, alignItems: 'center' }}>
                        <span style={{ fontSize: 12 }}>변경전이름</span>
                        {inp(80, { value: previousName, onChange: (e: any) => setPreviousName(e.target.value) })}
                      </span>
                    )}
                  </span>
                </td>
                <td style={{ ...lb, border: cellBorder }}>{req}상벌사항유무</td>
                <td colSpan={2} style={{ ...vl, border: cellBorder }}>
                  {nsel(60, rewardPenalty, setRewardPenalty, ['무', '유'])}
                </td>
              </tr>
            </tbody>
          </table>

          {/* 계좌정보 */}
          <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 3, color: '#333' }}>
            ◎ 계좌정보
          </div>
          <table style={tblStyle}>
            <tbody>
              <tr>
                <td style={{ ...lb, border: cellBorder, width: 80 }}>관계</td>
                <td style={{ ...vl, border: cellBorder, width: 100 }}>
                  {nsel(80, accountRelation, setAccountRelation, RELATIONSHIP_OPTIONS)}
                </td>
                <td style={{ ...lb, border: cellBorder, width: 50 }}>{req}은행</td>
                <td style={{ ...vl, border: cellBorder, width: 160 }}>
                  <select className="filter-select" style={{ width: 140, height: 22, fontSize: 12 }} value={bankCode} onChange={(e) => setBankCode(e.target.value)}>
                    <option value="">- 선택 -</option>
                  </select>
                </td>
                <td style={{ ...lb, border: cellBorder, width: 50 }}>예금주</td>
                <td style={{ ...vl, border: cellBorder }}>
                  {inp(120, { value: accountHolder, onChange: (e: any) => setAccountHolder(e.target.value) })}
                </td>
              </tr>
              <tr>
                <td style={{ ...lb, border: cellBorder }}>{req}계좌번호</td>
                <td colSpan={3} style={{ ...vl, border: cellBorder }}>
                  {inp(250, { value: accountNumber, onChange: (e: any) => setAccountNumber(e.target.value) })}
                </td>
                <td style={{ ...lb, border: cellBorder }}>비고</td>
                <td style={{ ...vl, border: cellBorder }}>
                  {inp(250, { value: accountRemarks, onChange: (e: any) => setAccountRemarks(e.target.value) })}
                </td>
              </tr>
            </tbody>
          </table>

          {/* 위촉 제한 체크(사업단 승인용) */}
          <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 3, color: '#333' }}>
            ◎ 위촉 제한 체크(사업단 승인용)
          </div>
          <table style={tblStyle}>
            <tbody>
              <tr>
                <td style={{ ...lb, border: cellBorder, width: 90 }}>{req}위촉제한</td>
                <td style={{ ...vl, border: cellBorder, width: 80 }}>{nsel(60, restrictionYn, setRestrictionYn, ['N', 'Y'])}</td>
                <td style={{ width: 40, border: cellBorder }} />
                <td style={{ width: 40, border: cellBorder }} />
                <td style={{ width: 40, border: cellBorder }} />
                <td style={{ width: 40, border: cellBorder }} />
                <td style={{ width: 40, border: cellBorder }} />
                <td style={{ border: cellBorder }} />
              </tr>
              <tr>
                <td style={{ ...lb, border: cellBorder }}>{req}이적횟수초과</td>
                <td style={{ ...vl, border: cellBorder }}>{nsel(60, restrictionTransfer, setRestrictionTransfer, ['N', 'Y'])}</td>
                <td style={{ ...lb, border: cellBorder, width: 70 }}>{req}제재이력</td>
                <td style={{ ...vl, border: cellBorder, width: 80 }}>{nsel(60, restrictionSanction, setRestrictionSanction, ['N', 'Y'])}</td>
                <td style={{ ...lb, border: cellBorder, width: 70 }}>{req}보험사기</td>
                <td style={{ ...vl, border: cellBorder, width: 80 }}>{nsel(60, restrictionFraud, setRestrictionFraud, ['N', 'Y'])}</td>
                <td style={{ border: cellBorder }} colSpan={2} />
              </tr>
              <tr>
                <td style={{ ...lb, border: cellBorder }}>{req}불완전판매</td>
                <td style={{ ...vl, border: cellBorder }}>{nsel(60, restrictionMisselling, setRestrictionMisselling, ['N', 'Y'])}</td>
                <td style={{ ...lb, border: cellBorder }}>{req}수당환수</td>
                <td style={{ ...vl, border: cellBorder }}>{nsel(60, restrictionClawback, setRestrictionClawback, ['N', 'Y'])}</td>
                <td style={{ ...lb, border: cellBorder }}>{req}보증보험사고</td>
                <td style={{ ...vl, border: cellBorder }}>{nsel(60, restrictionGuarantee, setRestrictionGuarantee, ['N', 'Y'])}</td>
                <td style={{ ...lb, border: cellBorder, width: 80 }}>{req}이클린미제공</td>
                <td style={{ ...vl, border: cellBorder }}>{nsel(60, restrictionEclean, setRestrictionEclean, ['N', 'Y'])}</td>
              </tr>
            </tbody>
          </table>

          {/* 사업단 승인 */}
          <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 3, color: '#333' }}>
            ◎ 사업단 승인
          </div>
          <table style={tblStyle}>
            <tbody>
              <tr>
                <td style={{ ...lb, border: cellBorder, width: 70 }}>처리상태</td>
                <td style={{ ...vl, border: cellBorder, width: 100 }}>
                  <select className="filter-select" style={{ width: 90, height: 22, fontSize: 12 }} value={buStatus} onChange={(e) => setBuStatus(e.target.value)}>
                    <option value=""></option>
                    <option value="승인">승인</option>
                    <option value="미승인">미승인</option>
                  </select>
                </td>
                <td style={{ ...lb, border: cellBorder, width: 60 }}>처리일자</td>
                <td style={{ ...vl, border: cellBorder, width: 120 }}>
                  {inp(90, { value: buDate, readOnly: true })}
                </td>
                <td style={{ ...lb, border: cellBorder, width: 60 }}>승인자명</td>
                <td style={{ ...vl, border: cellBorder, width: 120 }}>
                  {inp(100, { value: buApproverName, readOnly: true })}
                </td>
                <td style={{ ...lb, border: cellBorder, width: 80 }}>필수서류체크</td>
                <td style={{ ...vl, border: cellBorder }}>
                  {radio(buDocCheck, setBuDocCheck, ['확인', '미확인'])}
                </td>
              </tr>
              <tr>
                <td style={{ ...lb, border: cellBorder }}>사유</td>
                <td colSpan={3} style={{ ...vl, border: cellBorder }}>
                  {inp(280, { value: buReason, onChange: (e: any) => setBuReason(e.target.value) })}
                </td>
                <td style={{ ...lb, border: cellBorder }}>승인자소속</td>
                <td colSpan={3} style={{ ...vl, border: cellBorder }}>
                  {inp(250, { value: buApproverOrg, readOnly: true })}
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
