import { useState } from 'react';
import FormTable from '../../../components/shared/FormTable';
import { FormInput, FormSelect, FormRadio } from '../../../components/shared/FormField';

export default function SecuritySettings() {
  const [minPasswordLength, setMinPasswordLength] = useState('8');
  const [passwordChangeCycle, setPasswordChangeCycle] = useState('90일');
  const [loginAttemptLimit, setLoginAttemptLimit] = useState('5');
  const [accountLockTime, setAccountLockTime] = useState('30분');
  const [twoFactor, setTwoFactor] = useState('미사용');

  const [sessionTimeout, setSessionTimeout] = useState('30분');
  const [concurrentLogin, setConcurrentLogin] = useState('차단');
  const [ipRestriction, setIpRestriction] = useState('미사용');
  const [allowedIpRange, setAllowedIpRange] = useState('');

  const handleSave = () => { /* noop */ };
  const handleReset = () => {
    setMinPasswordLength('8');
    setPasswordChangeCycle('90일');
    setLoginAttemptLimit('5');
    setAccountLockTime('30분');
    setTwoFactor('미사용');
    setSessionTimeout('30분');
    setConcurrentLogin('차단');
    setIpRestriction('미사용');
    setAllowedIpRange('');
  };

  return (
    <div className="page-content">
      <div className="form-stack">
        <FormTable
          title="로그인 보안"
          fields={[
            [
              { label: '비밀번호 최소길이', value: <FormInput value={minPasswordLength} onChange={setMinPasswordLength} type="number" width={80} /> },
              { label: '비밀번호 변경주기', value: <FormSelect value={passwordChangeCycle} onChange={setPasswordChangeCycle} options={['30일', '60일', '90일']} width={120} /> },
            ],
            [
              { label: '로그인 시도제한', value: <FormInput value={loginAttemptLimit} onChange={setLoginAttemptLimit} type="number" width={80} /> },
              { label: '계정 잠금시간', value: <FormSelect value={accountLockTime} onChange={setAccountLockTime} options={['10분', '30분', '1시간']} width={120} /> },
            ],
            [
              { label: '2차인증 사용', value: <FormRadio name="twoFactor" value={twoFactor} onChange={setTwoFactor} options={['사용', '미사용']} /> },
            ],
          ]}
        />
        <FormTable
          title="세션 설정"
          fields={[
            [
              { label: '세션 타임아웃', value: <FormSelect value={sessionTimeout} onChange={setSessionTimeout} options={['15분', '30분', '1시간', '2시간']} width={120} /> },
              { label: '동시로그인 허용', value: <FormRadio name="concurrentLogin" value={concurrentLogin} onChange={setConcurrentLogin} options={['허용', '차단']} /> },
            ],
            [
              { label: 'IP접근 제한', value: <FormRadio name="ipRestriction" value={ipRestriction} onChange={setIpRestriction} options={['사용', '미사용']} /> },
              { label: '허용IP 대역', value: <FormInput value={allowedIpRange} onChange={setAllowedIpRange} width={300} placeholder="예: 192.168.1.0/24" /> },
            ],
          ]}
        />
      </div>
      <div className="page-actions-center">
        <button className="btn btn-outline-secondary" onClick={handleReset}>초기화</button>
        <button className="btn btn-primary" onClick={handleSave}>저장</button>
      </div>
    </div>
  );
}
