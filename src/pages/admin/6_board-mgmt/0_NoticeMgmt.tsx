import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import BasicTable from '../../../components/shared/BasicTable';
import FormTable from '../../../components/shared/FormTable';
import { FormInput, FormSelect, FormTextarea, FormCheckbox } from '../../../components/shared/FormField';
import { SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { BOARD_CATEGORY_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'no', label: '번호', width: 60 },
  { key: 'title', label: '제목', width: 240 },
  { key: 'category', label: '카테고리', width: 80 },
  { key: 'author', label: '작성자', width: 80 },
  { key: 'createdDate', label: '작성일', width: 100 },
  { key: 'viewCount', label: '조회수', width: 70 },
  { key: 'pinned', label: '상단고정', width: 70 },
  { key: 'status', label: '상태', width: 70 },
];

const dummyData = [
  { no: 5, title: '2026년 4월 시스템 점검 안내', category: '시스템', author: '관리자', createdDate: '2026-04-10', viewCount: 128, pinned: 'Y', status: '게시' },
  { no: 4, title: '신규 상품 출시 이벤트', category: '이벤트', author: '운영팀', createdDate: '2026-04-08', viewCount: 95, pinned: 'N', status: '게시' },
  { no: 3, title: '개인정보처리방침 변경 안내', category: '중요', author: '관리자', createdDate: '2026-04-05', viewCount: 210, pinned: 'Y', status: '게시' },
  { no: 2, title: '설계사 교육 일정 안내', category: '일반', author: '교육팀', createdDate: '2026-04-01', viewCount: 67, pinned: 'N', status: '게시' },
  { no: 1, title: '3월 실적 우수 설계사 발표', category: '일반', author: '운영팀', createdDate: '2026-03-28', viewCount: 180, pinned: 'N', status: '비게시' },
];

export default function NoticeMgmt() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [category, setCategory] = useState('');
  const [searchTitle, setSearchTitle] = useState('');
  const [showModal, setShowModal] = useState(false);

  // Modal form state
  const [formTitle, setFormTitle] = useState('');
  const [formCategory, setFormCategory] = useState('');
  const [formPinned, setFormPinned] = useState(false);
  const [formContent, setFormContent] = useState('');

  const handleSearch = () => { /* noop */ };

  const handleOpenModal = () => {
    setFormTitle('');
    setFormCategory('');
    setFormPinned(false);
    setFormContent('');
    setShowModal(true);
  };

  const handleSave = () => {
    alert('저장되었습니다.');
    setShowModal(false);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <SelectFilter label="카테고리" options={BOARD_CATEGORY_OPTIONS} value={category} onChange={setCategory} />
          <SearchInput placeholder="제목" value={searchTitle} onChange={setSearchTitle} />
        </FilterRow>
      </FilterArea>
      <div className="page-actions">
        <button className="btn btn-primary" onClick={handleOpenModal}>등록</button>
      </div>
      <BasicTable
        columns={columns}
        data={data}
        title="공지사항 관리"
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
              <h3 style={{ margin: 0, color: 'var(--text-primary)' }}>공지사항 등록</h3>
              <button className="btn btn-sm" onClick={() => setShowModal(false)}>X</button>
            </div>
            <FormTable
              fields={[
                [
                  { label: '제목', value: <FormInput value={formTitle} onChange={setFormTitle} width={300} />, span: 3 },
                ],
                [
                  { label: '카테고리', value: <FormSelect value={formCategory} onChange={setFormCategory} options={BOARD_CATEGORY_OPTIONS} width={120} /> },
                  { label: '상단고정', value: <FormCheckbox checked={formPinned} onChange={setFormPinned} text="고정" /> },
                ],
                [
                  { label: '내용', value: <FormTextarea value={formContent} onChange={setFormContent} rows={8} width={400} />, span: 3 },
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
