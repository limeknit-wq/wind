import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import BasicTable from '../../../components/shared/BasicTable';
import FormTable from '../../../components/shared/FormTable';
import { FormInput, FormSelect, FormDate, FormTextarea } from '../../../components/shared/FormField';
import { SearchInput, SelectFilter } from '../../../components/shared/FilterField';
import { USE_YN_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'no', label: '번호', width: 60 },
  { key: 'title', label: '제목', width: 200 },
  { key: 'category', label: '카테고리', width: 130 },
  { key: 'version', label: '버전', width: 60 },
  { key: 'effectiveDate', label: '시행일', width: 100 },
  { key: 'status', label: '상태', width: 70 },
  { key: 'author', label: '작성자', width: 80 },
  { key: 'createdDate', label: '작성일', width: 100 },
];

const dummyData = [
  { no: 5, title: '이용약관 (2026년 4월 개정)', category: '이용약관', version: '3.2', effectiveDate: '2026-04-01', status: '사용', author: '관리자', createdDate: '2026-03-25' },
  { no: 4, title: '개인정보처리방침 v2.5', category: '개인정보처리방침', version: '2.5', effectiveDate: '2026-03-01', status: '사용', author: '관리자', createdDate: '2026-02-20' },
  { no: 3, title: '제3자 제공 동의서', category: '제3자제공동의', version: '1.3', effectiveDate: '2026-01-01', status: '사용', author: '법무팀', createdDate: '2025-12-15' },
  { no: 2, title: '마케팅 수신 동의서', category: '마케팅수신동의', version: '1.1', effectiveDate: '2025-07-01', status: '미사용', author: '법무팀', createdDate: '2025-06-20' },
  { no: 1, title: '이용약관 (2025년 개정)', category: '이용약관', version: '3.1', effectiveDate: '2025-01-01', status: '미사용', author: '관리자', createdDate: '2024-12-20' },
];

const termsCategoryOptions = ['이용약관', '개인정보처리방침', '제3자제공동의', '마케팅수신동의'];

export default function TermsPolicy() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [searchTitle, setSearchTitle] = useState('');
  const [status, setStatus] = useState('');
  const [showModal, setShowModal] = useState(false);

  // Modal form state
  const [formTitle, setFormTitle] = useState('');
  const [formCategory, setFormCategory] = useState('');
  const [formVersion, setFormVersion] = useState('');
  const [formEffectiveDate, setFormEffectiveDate] = useState('');
  const [formContent, setFormContent] = useState('');

  const handleSearch = () => { /* noop */ };

  const handleOpenModal = () => {
    setFormTitle('');
    setFormCategory('');
    setFormVersion('');
    setFormEffectiveDate('');
    setFormContent('');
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
          <SearchInput placeholder="제목" value={searchTitle} onChange={setSearchTitle} />
          <SelectFilter label="상태" options={USE_YN_OPTIONS} value={status} onChange={setStatus} />
        </FilterRow>
      </FilterArea>
      <div className="page-actions">
        <button className="btn btn-primary" onClick={handleOpenModal}>등록</button>
      </div>
      <BasicTable
        columns={columns}
        data={data}
        title="약관/정책 관리"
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
              <h3 style={{ margin: 0, color: 'var(--text-primary)' }}>약관/정책 등록</h3>
              <button className="btn btn-sm" onClick={() => setShowModal(false)}>X</button>
            </div>
            <FormTable
              fields={[
                [
                  { label: '제목', value: <FormInput value={formTitle} onChange={setFormTitle} width={300} />, span: 3 },
                ],
                [
                  { label: '카테고리', value: <FormSelect value={formCategory} onChange={setFormCategory} options={termsCategoryOptions} width={160} /> },
                  { label: '버전', value: <FormInput value={formVersion} onChange={setFormVersion} width={80} /> },
                ],
                [
                  { label: '시행일', value: <FormDate value={formEffectiveDate} onChange={setFormEffectiveDate} /> },
                ],
                [
                  { label: '내용', value: <FormTextarea value={formContent} onChange={setFormContent} rows={10} width={400} />, span: 3 },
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
