import { useState } from 'react';
import FilterArea from './FilterArea';
import FilterRow from './FilterRow';
import { SelectFilter, TextFilter } from './FilterField';
import DataTable from './DataTable';

interface BoardPageProps {
  title: string;
}

const columns = [
  { key: 'no', label: '번호', width: 60 },
  { key: 'category', label: '구분', width: 80 },
  { key: 'title', label: '제목', width: 400, align: 'left' as const },
  { key: 'views', label: '조회수', width: 70 },
  { key: 'author', label: '수정자', width: 80 },
  { key: 'modifiedDate', label: '수정일', width: 100 },
  { key: 'registrant', label: '등록자', width: 80 },
  { key: 'registeredDate', label: '등록일', width: 100 },
];

export default function BoardPage({ title }: BoardPageProps) {
  const [searchField, setSearchField] = useState('title');
  const [searchKeyword, setSearchKeyword] = useState('');

  const handleSearch = () => {
    // Search logic
  };

  return (
    <div className="page-content">
      <div className="page-actions" style={{ marginBottom: 8 }}>
        <button type="button" className="btn btn-primary">조회</button>
        <button type="button" className="btn">신규</button>
      </div>

      <FilterArea onSearch={handleSearch} showSearch={false}>
        <FilterRow>
          <SelectFilter
            label="검색필드"
            value={searchField}
            onChange={setSearchField}
            options={[
              { label: '제목', value: 'title' },
              { label: '내용', value: 'content' },
              { label: '등록자', value: 'registrant' },
            ]}
          />
          <TextFilter
            label="검색어"
            value={searchKeyword}
            onChange={setSearchKeyword}
            placeholder=""
          />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={[]}
        title={title}
        totalCount={0}
      />
    </div>
  );
}
