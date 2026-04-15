import { useState, useEffect, useCallback } from 'react';
import FilterArea from './FilterArea';
import FilterRow from './FilterRow';
import { SelectFilter, TextFilter } from './FilterField';
import DataTable from './DataTable';
import { boardApi } from '../../api/1_board';

interface BoardPageProps {
  title: string;
  boardId: string;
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

function formatDate(dateStr?: string | null): string {
  if (!dateStr) return '';
  return dateStr.substring(0, 10);
}

export default function BoardPage({ title, boardId }: BoardPageProps) {
  const [searchField, setSearchField] = useState('title');
  const [searchKeyword, setSearchKeyword] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);

  const fetchPosts = useCallback(async (keyword?: string) => {
    try {
      const res = await boardApi.getPosts(boardId, {
        page,
        size: 20,
        searchKeyword: keyword || undefined,
      });
      const result = res.data as any;
      const content = result?.content ?? result ?? [];
      const total = result?.totalElements ?? content.length ?? 0;
      const rows = (Array.isArray(content) ? content : []).map((post: any) => ({
        no: post.idx,
        category: post.category || '',
        title: post.title || '',
        views: post.readcount ?? 0,
        author: post.editNoEmp || '',
        modifiedDate: formatDate(post.editdate),
        registrant: post.noEmp || '',
        registeredDate: formatDate(post.regdate),
      }));
      setData(rows);
      setTotalCount(total);
    } catch {
      setData([]);
      setTotalCount(0);
    }
  }, [boardId, page]);

  useEffect(() => {
    fetchPosts();
  }, [fetchPosts]);

  const handleSearch = () => {
    setPage(0);
    fetchPosts(searchKeyword);
  };

  return (
    <div className="page-content">
      <div className="page-actions" style={{ marginBottom: 8 }}>
        <button type="button" className="btn btn-primary" onClick={handleSearch}>조회</button>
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
        data={data}
        title={title}
        totalCount={totalCount}
      />
    </div>
  );
}
