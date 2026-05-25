import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import BasicTable from '../../../components/shared/BasicTable';
import FormTable from '../../../components/shared/FormTable';
import { FormInput, FormSelect } from '../../../components/shared/FormField';
import { SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { ADMIN_ROLE_OPTIONS, USE_YN_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'adminId', label: '관리자ID', width: 100 },
  { key: 'name', label: '이름', width: 80 },
  { key: 'email', label: '이메일', width: 160 },
  { key: 'phone', label: '전화번호', width: 120 },
  { key: 'role', label: '역할', width: 90 },
  { key: 'department', label: '부서', width: 90 },
  { key: 'status', label: '상태', width: 70 },
  { key: 'lastLogin', label: '최종로그인', width: 130 },
  { key: 'registerDate', label: '등록일', width: 100 },
];

const dummyData = [
  { adminId: 'admin001', name: '홍길동', email: 'hong@sbt-root.com', phone: '010-1111-2222', role: '슈퍼관리자', department: '시스템팀', status: '사용', lastLogin: '2026-04-14 09:30', registerDate: '2023-01-01' },
  { adminId: 'admin002', name: '김관리', email: 'kimadm@sbt-root.com', phone: '010-2222-3333', role: '일반관리자', department: '운영팀', status: '사용', lastLogin: '2026-04-13 17:45', registerDate: '2024-03-15' },
  { adminId: 'admin003', name: '박운영', email: 'parkop@sbt-root.com', phone: '010-3333-4444', role: '운영자', department: '영업지원팀', status: '사용', lastLogin: '2026-04-14 08:10', registerDate: '2024-06-01' },
  { adminId: 'admin004', name: '이뷰어', email: 'leeview@sbt-root.com', phone: '010-4444-5555', role: '뷰어', department: '감사팀', status: '미사용', lastLogin: '2026-03-20 14:00', registerDate: '2025-01-10' },
  { adminId: 'admin005', name: '최관리', email: 'choiadm@sbt-root.com', phone: '010-5555-6666', role: '일반관리자', department: '인사팀', status: '사용', lastLogin: '2026-04-12 11:20', registerDate: '2025-07-01' },
];

export default function AdminAccount() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [role, setRole] = useState('');
  const [status, setStatus] = useState('');
  const [searchName, setSearchName] = useState('');
  const [showModal, setShowModal] = useState(false);

  // Modal form state
  const [formAdminId, setFormAdminId] = useState('');
  const [formName, setFormName] = useState('');
  const [formEmail, setFormEmail] = useState('');
  const [formPhone, setFormPhone] = useState('');
  const [formRole, setFormRole] = useState('');
  const [formDepartment, setFormDepartment] = useState('');
  const [formStatus, setFormStatus] = useState('Y');

  const handleSearch = () => { /* noop */ };

  const handleOpenModal = () => {
    setFormAdminId('');
    setFormName('');
    setFormEmail('');
    setFormPhone('');
    setFormRole('');
    setFormDepartment('');
    setFormStatus('Y');
    setShowModal(true);
  };

  const handleSave = () => {
    alert('저장되었습니다.');
    setShowModal(false);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <SelectFilter label="역할" options={ADMIN_ROLE_OPTIONS} value={role} onChange={setRole} />
          <SelectFilter label="상태" options={USE_YN_OPTIONS} value={status} onChange={setStatus} />
          <SearchInput placeholder="이름" value={searchName} onChange={setSearchName} />
        </FilterRow>
      </FilterArea>
      <div className="page-actions">
        <button className="btn btn-primary" onClick={handleOpenModal}>등록</button>
      </div>
      <BasicTable
        columns={columns}
        data={data}
        title="관리자 계정 관리"
        totalCount={totalCount}
      />

      {showModal && (
        <div
          style={{
            position: 'fixed', top: 0, left: 0, right: 0, bottom: 0,
            background: 'rgba(0,0,0,0.5)',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            zIndex: 1000,
          }}
          onClick={() => setShowModal(false)}
        >
          <div
            style={{
              background: 'var(--bg-primary)', borderRadius: 8, padding: 24,
              width: 600, maxHeight: '80vh', overflowY: 'auto',
            }}
            onClick={(e) => e.stopPropagation()}
          >
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16 }}>
              <h3 style={{ margin: 0, color: 'var(--text-primary)' }}>관리자 계정 등록</h3>
              <button className="btn btn-sm" onClick={() => setShowModal(false)}>X</button>
            </div>
            <FormTable
              fields={[
                [
                  { label: '관리자ID', value: <FormInput value={formAdminId} onChange={setFormAdminId} width={140} /> },
                  { label: '이름', value: <FormInput value={formName} onChange={setFormName} width={120} /> },
                ],
                [
                  { label: '이메일', value: <FormInput value={formEmail} onChange={setFormEmail} width={200} /> },
                  { label: '전화번호', value: <FormInput value={formPhone} onChange={setFormPhone} width={140} /> },
                ],
                [
                  { label: '역할', value: <FormSelect value={formRole} onChange={setFormRole} options={ADMIN_ROLE_OPTIONS} width={120} /> },
                  { label: '부서', value: <FormInput value={formDepartment} onChange={setFormDepartment} width={140} /> },
                ],
                [
                  { label: '상태', value: <FormSelect value={formStatus} onChange={setFormStatus} options={USE_YN_OPTIONS} width={100} /> },
                ],
              ]}
            />
            <div className="page-actions-center mt-2">
              <button className="btn btn-primary" onClick={handleSave}>저장</button>
              <button className="btn btn-outline-secondary" onClick={() => setShowModal(false)}>취소</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
