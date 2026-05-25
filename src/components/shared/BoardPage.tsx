import { useState, useEffect, useCallback } from 'react';
import FilterArea from './FilterArea';
import FilterRow from './FilterRow';
import { SelectFilter, TextFilter } from './FilterField';
import BasicTable from './BasicTable';
import FormTable from './FormTable';
import { boardApi } from '../../api/1_board';

interface BoardPageProps {
  title: string;
  boardId: string;
}

const listColumns = [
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
  // List state
  const [searchField, setSearchField] = useState('title');
  const [searchKeyword, setSearchKeyword] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [totalPages, setTotalPages] = useState(1);
  const [page, setPage] = useState(0);

  // View mode
  const [viewMode, setViewMode] = useState<'list' | 'detail'>('list');
  const [detailData, setDetailData] = useState<any>(null);
  const [files, setFiles] = useState<any[]>([]);

  const fetchPosts = useCallback(async (p?: number, keyword?: string, field?: string) => {
    try {
      const res = await boardApi.getPosts(boardId, {
        page: p ?? page,
        size: 20,
        searchField: field ?? searchField,
        searchKeyword: keyword !== undefined ? keyword : searchKeyword || undefined,
      });
      const result = res.data as any;
      const content = result?.content ?? result ?? [];
      const total = result?.totalElements ?? content.length ?? 0;
      const pages = result?.totalPages ?? 1;
      const rows = (Array.isArray(content) ? content : []).map((post: any) => ({
        id: post.idx,
        no: post.idx,
        category: post.category || '',
        title: post.title || '',
        views: post.readcount ?? 0,
        author: post.editName || post.editNoEmp || '',
        modifiedDate: formatDate(post.editdate),
        registrant: post.regName || post.noEmp || '',
        registeredDate: formatDate(post.regdate),
      }));
      setData(rows);
      setTotalCount(total);
      setTotalPages(pages);
    } catch {
      setData([]);
      setTotalCount(0);
      setTotalPages(1);
    }
  }, [boardId, page, searchField, searchKeyword]);

  useEffect(() => {
    if (viewMode === 'list') {
      fetchPosts();
    }
  }, [fetchPosts, viewMode]);

  const handleSearch = () => {
    setPage(0);
    fetchPosts(0, searchKeyword, searchField);
  };

  const handlePageChange = (newPage: number) => {
    setPage(newPage);
    fetchPosts(newPage);
  };

  const handleRowClick = async (row: any) => {
    const postId = row.id;
    try {
      const [postRes, filesRes] = await Promise.all([
        boardApi.getPost(boardId, postId),
        boardApi.getFiles(boardId, postId).catch(() => ({ data: [] })),
      ]);
      const postData = postRes.data;
      // Native query: IDX, CATEGORY, TITLE, CONTENTS, READCOUNT, NO_EMP, REGDATE, EDITDATE, EDIT_NO_EMP, FILECOUNT, REPLYCOUNT, MOVIEURL, REG_NAME, REG_STORE_NAME, EDIT_NAME
      if (Array.isArray(postData) && postData.length > 0) {
        setDetailData({
          idx: postData[0],
          category: postData[1] || '',
          title: postData[2] || '',
          contents: postData[3] || '',
          readcount: postData[4] || 0,
          noEmp: postData[5] || '',
          regdate: postData[6] || '',
          editdate: postData[7] || '',
          editNoEmp: postData[8] || '',
          filecount: postData[9] || 0,
          replycount: postData[10] || 0,
          movieurl: postData[11] || '',
          regName: postData[12] || '',
          regStoreName: postData[13] || '',
          editName: postData[14] || '',
        });
      } else if (postData && typeof postData === 'object') {
        setDetailData(postData);
      }
      const filesData = filesRes.data;
      setFiles(Array.isArray(filesData) ? filesData : []);
      setViewMode('detail');
    } catch {
      alert('게시글 조회에 실패했습니다.');
    }
  };

  const handleBackToList = () => {
    setViewMode('list');
    setDetailData(null);
  };

  // === LIST VIEW ===
  if (viewMode === 'list') {
    return (
      <div className="page-content">
        <div className="page-actions" style={{ marginBottom: 8 }}>
          <button type="button" className="btn btn-primary" onClick={handleSearch}>조회</button>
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

        <BasicTable
          columns={listColumns}
          data={data}
          title={title}
          totalCount={totalCount}
          onRowClick={handleRowClick}
          currentPage={page}
          totalPages={totalPages}
          onPageChange={handlePageChange}
        />
      </div>
    );
  }

  // === DETAIL VIEW ===
  return (
    <div className="page-content">
      <div className="page-actions" style={{ marginBottom: 8 }}>
        <button type="button" className="btn btn-outline-secondary" onClick={handleBackToList}>목록</button>
      </div>

      <FormTable
        title={title}
        fields={[
          [
            { label: '제목', value: detailData?.title || '', span: 3 },
          ],
          [
            { label: '작성자', value: detailData?.regName || detailData?.noEmp || '' },
            { label: '작성일', value: formatDate(detailData?.regdate) },
          ],
          [
            { label: '소속', value: detailData?.regStoreName || '' },
            { label: '조회수', value: String(detailData?.readcount ?? 0) },
          ],
        ]}
      />

      <div className="card mt-2">
        <div className="card-header">내용</div>
        <div
          className="card-body"
          style={{ minHeight: 200, whiteSpace: 'pre-wrap', color: 'var(--text-primary)' }}
          dangerouslySetInnerHTML={{ __html: detailData?.contents || '' }}
        />
      </div>

      {files.length > 0 && (
        <div className="card mt-2">
          <div className="card-header">첨부파일</div>
          <div className="card-body">
            {files.map((file: any, i: number) => (
              <div key={i} style={{ padding: '4px 0' }}>
                <a
                  href={file.fileUrl}
                  target="_blank"
                  rel="noopener noreferrer"
                  style={{ color: 'var(--accent)' }}
                >
                  {file.fileName || `파일 ${i + 1}`}
                </a>
                {file.fileSize && (
                  <span style={{ color: 'var(--text-muted)', marginLeft: 8 }}>
                    ({Math.round(file.fileSize / 1024)}KB)
                  </span>
                )}
              </div>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}
