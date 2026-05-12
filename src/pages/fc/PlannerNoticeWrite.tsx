import { useEffect, useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { useEditor, EditorContent } from '@tiptap/react';
import StarterKit from '@tiptap/starter-kit';
import Underline from '@tiptap/extension-underline';
import { ArrowLeftIcon, XIcon } from '../../components/shared/icons';
import { useAuth } from '../../contexts/AuthContext';
import { plannerApi } from '../../api/100_planner';
import type { PlannerNoticeWriteRequest } from '../../types';

const CATEGORY_PLACEHOLDER = '분류를 선택해 주세요.';
const CATEGORIES = [CATEGORY_PLACEHOLDER, '공지사항', '보도자료', '영업자료', '이벤트'] as const;

/**
 * 첨부파일 UI 상태:
 * - existing: 수정 모드에서 서버에서 받아온 기존 파일 (id 보존, 새 업로드 X)
 * - new: 사용자가 이번 작성/수정에서 새로 선택한 File (multipart 'files'로 전송)
 */
type FileRef =
  | { kind: 'existing'; id: number; name: string; size: number | null }
  | { kind: 'new'; file: File };

/* ── Icon Components ── */
function PdfFileIcon() {
  return (
    <svg width="28" height="28" viewBox="0 0 32 32" fill="none">
      <rect x="4" y="2" width="24" height="28" rx="3" fill="var(--color-danger)" />
      <text x="16" y="20" textAnchor="middle" fill="var(--text-on-accent)" fontSize="8" fontWeight="700" fontFamily="Pretendard, sans-serif">PDF</text>
    </svg>
  );
}

export default function PlannerNoticeWrite() {
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
  const editIdParam = searchParams.get('edit');
  const editId = editIdParam ? Number(editIdParam) : null;
  const isEditMode = editId !== null && Number.isFinite(editId);

  const { user } = useAuth();
  const isAdmin = user?.authority === 'FC_ADMIN';

  const [category, setCategory] = useState<string>(CATEGORY_PLACEHOLDER);
  const [isImportant, setIsImportant] = useState<boolean>(false);
  const [title, setTitle] = useState('');
  const [files, setFiles] = useState<FileRef[]>([]);
  const [submitting, setSubmitting] = useState(false);

  // TipTap editor 인스턴스
  const editor = useEditor({
    extensions: [StarterKit, Underline],
    content: '',
    editorProps: {
      attributes: {
        class: 'fcnw-editor-content',
      },
    },
  });

  // 관리자 권한 체크
  useEffect(() => {
    if (user !== null && !isAdmin) {
      alert('관리자만 접근할 수 있습니다.');
      navigate('/planner/notice');
    }
  }, [user, isAdmin, navigate]);

  // 수정 모드: 기존 데이터 로드
  useEffect(() => {
    if (!isEditMode || !isAdmin || !editor) return;
    let cancelled = false;
    plannerApi.notice.getDetail(editId!)
      .then((res) => {
        if (cancelled) return;
        const d = res.data;
        setCategory(d.category);
        setIsImportant(d.badge === 'urgent');
        setTitle(d.title);
        editor.commands.setContent(d.content, { emitUpdate: false });
        setFiles(d.files.map((f) => ({ kind: 'existing' as const, id: f.id, name: f.name, size: f.size })));
      })
      .catch((err) => {
        if (cancelled) return;
        console.error('공지 로드 실패', err);
        alert('공지를 불러올 수 없습니다.');
        navigate('/planner/notice');
      });
    return () => { cancelled = true; };
  }, [isEditMode, editId, isAdmin, editor, navigate]);

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files) {
      const newRefs: FileRef[] = Array.from(e.target.files).map((file) => ({ kind: 'new', file }));
      setFiles((prev) => [...prev, ...newRefs]);
      // 같은 파일 다시 선택 가능하도록 input 값 초기화
      e.target.value = '';
    }
  };

  const handleRemoveFile = (idx: number) => {
    setFiles((prev) => prev.filter((_, i) => i !== idx));
  };

  const handleSubmit = async () => {
    if (category === CATEGORY_PLACEHOLDER) {
      alert('분류를 선택해 주세요.');
      return;
    }
    if (!title.trim()) {
      alert('제목을 입력해 주세요.');
      return;
    }
    if (!editor || editor.isEmpty || !editor.getText().trim()) {
      alert('내용을 입력해 주세요.');
      return;
    }

    const existingFileIds = files
      .filter((f): f is Extract<FileRef, { kind: 'existing' }> => f.kind === 'existing')
      .map((f) => f.id);
    const newFiles = files
      .filter((f): f is Extract<FileRef, { kind: 'new' }> => f.kind === 'new')
      .map((f) => f.file);

    const metadata: PlannerNoticeWriteRequest = {
      category,
      importance: isImportant ? '중요' : null,
      title: title.trim(),
      content: editor.getHTML(),
      existingFileIds,
    };

    setSubmitting(true);
    try {
      if (isEditMode) {
        await plannerApi.notice.update(editId!, metadata, newFiles);
        alert('공지사항이 수정되었습니다.');
        navigate(`/planner/notice/${editId}`);
      } else {
        const res = await plannerApi.notice.create(metadata, newFiles);
        alert('공지사항이 등록되었습니다.');
        navigate(`/planner/notice/${res.data.id}`);
      }
    } catch (err: any) {
      const status = err?.response?.status;
      const msg = err?.message || '요청에 실패했습니다.';
      if (status === 403) {
        alert('권한이 없습니다.');
      } else {
        alert(msg);
      }
    } finally {
      setSubmitting(false);
    }
  };

  // 활성 상태 표시용 스타일
  const activeBtnStyle = (active: boolean): React.CSSProperties =>
    active ? { background: 'var(--accent)', color: 'var(--text-on-accent)' } : {};

  return (
    <div className="fcnw-page">
      {/* ── Top Bar ── */}
      <div className="fcnw-topbar">
        <div className="fcnw-topbar-left">
          <button className="fcnw-back-arrow" onClick={() => navigate('/planner/notice')} aria-label="뒤로가기">
            <ArrowLeftIcon />
          </button>
          <div className="fcn-breadcrumb">
            <span className="fcn-breadcrumb-home">공지사항 &amp; 1:1 문의</span>
            <span className="fcn-breadcrumb-sep">/</span>
            <span
              className="fcn-breadcrumb-home"
              style={{ cursor: 'pointer' }}
              onClick={() => navigate('/planner/notice')}
            >
              공지사항
            </span>
            <span className="fcn-breadcrumb-sep">/</span>
            <span className="fcn-breadcrumb-current">{isEditMode ? '공지사항 수정' : '공지사항 작성'}</span>
          </div>
        </div>
        <div className="fcnw-topbar-right">
          <button className="fcnw-save-btn" onClick={() => alert('임시 저장은 준비 중입니다.')}>
            임시 저장
          </button>
          <button className="fcnw-publish-btn" onClick={handleSubmit} disabled={submitting}>
            {submitting ? '저장 중...' : (isEditMode ? '수정 완료' : '글 등록')}
          </button>
        </div>
      </div>

      {/* ── Main Layout ── */}
      <div className="fcnw-layout">
        <div className="fcnw-editor-area">
          <input
            type="text"
            className="fcnw-title-input"
            placeholder="제목을 입력해 주세요."
            value={title}
            onChange={(e) => setTitle(e.target.value)}
          />

          {/* Toolbar — TipTap 명령 연결 */}
          <div className="fcnw-toolbar">
            <div className="fcnw-toolbar-group">
              <button
                type="button"
                className="fcnw-tool-btn"
                title="굵게"
                style={activeBtnStyle(!!editor?.isActive('bold'))}
                onClick={() => editor?.chain().focus().toggleBold().run()}
              ><strong>B</strong></button>
              <button
                type="button"
                className="fcnw-tool-btn"
                title="기울임"
                style={activeBtnStyle(!!editor?.isActive('italic'))}
                onClick={() => editor?.chain().focus().toggleItalic().run()}
              ><em>I</em></button>
              <button
                type="button"
                className="fcnw-tool-btn"
                title="밑줄"
                style={activeBtnStyle(!!editor?.isActive('underline'))}
                onClick={() => editor?.chain().focus().toggleUnderline().run()}
              ><u>U</u></button>
              <button
                type="button"
                className="fcnw-tool-btn"
                title="취소선"
                style={activeBtnStyle(!!editor?.isActive('strike'))}
                onClick={() => editor?.chain().focus().toggleStrike().run()}
              ><s>S</s></button>
            </div>
            <div className="fcnw-toolbar-sep" />
            <div className="fcnw-toolbar-group">
              <button
                type="button"
                className="fcnw-tool-btn"
                title="제목"
                style={activeBtnStyle(!!editor?.isActive('heading', { level: 2 }))}
                onClick={() => editor?.chain().focus().toggleHeading({ level: 2 }).run()}
              >H</button>
            </div>
            <div className="fcnw-toolbar-sep" />
            <div className="fcnw-toolbar-group">
              <button
                type="button"
                className="fcnw-tool-btn"
                title="글머리 목록"
                style={activeBtnStyle(!!editor?.isActive('bulletList'))}
                onClick={() => editor?.chain().focus().toggleBulletList().run()}
              >•</button>
              <button
                type="button"
                className="fcnw-tool-btn"
                title="번호 목록"
                style={activeBtnStyle(!!editor?.isActive('orderedList'))}
                onClick={() => editor?.chain().focus().toggleOrderedList().run()}
              >1.</button>
            </div>
            <div className="fcnw-toolbar-sep" />
            <div className="fcnw-toolbar-group">
              <button
                type="button"
                className="fcnw-tool-btn"
                title="인용"
                style={activeBtnStyle(!!editor?.isActive('blockquote'))}
                onClick={() => editor?.chain().focus().toggleBlockquote().run()}
              >❝</button>
              <button
                type="button"
                className="fcnw-tool-btn"
                title="실행 취소"
                onClick={() => editor?.chain().focus().undo().run()}
              >↶</button>
              <button
                type="button"
                className="fcnw-tool-btn"
                title="다시 실행"
                onClick={() => editor?.chain().focus().redo().run()}
              >↷</button>
            </div>
          </div>

          {/* TipTap Content */}
          <EditorContent editor={editor} />
        </div>

        <div className="fcnw-settings-panel">
          <div className="fcnw-settings-card">
            <h3 className="fcnw-settings-title">게시글 설정</h3>

            <div className="fcnw-settings-field">
              <label className="fcnw-settings-label">게시글 분류</label>
              <select
                className="fcnw-settings-select"
                data-placeholder={category === CATEGORY_PLACEHOLDER ? 'true' : 'false'}
                value={category}
                onChange={(e) => setCategory(e.target.value)}
              >
                {CATEGORIES.map((c) => (
                  <option key={c} value={c}>{c}</option>
                ))}
              </select>
            </div>

            <div className="fcnw-settings-field">
              <label className="fcnw-settings-label">중요공지 설정</label>
              <label style={{ display: 'flex', alignItems: 'center', gap: 8, cursor: 'pointer', userSelect: 'none' }}>
                <input
                  type="checkbox"
                  checked={isImportant}
                  onChange={(e) => setIsImportant(e.target.checked)}
                  style={{ width: 16, height: 16, accentColor: 'var(--accent)' }}
                />
                <span style={{ color: 'var(--text-primary)', fontSize: 14 }}>
                  중요공지 설정 여부(상단 고정)
                </span>
              </label>
            </div>
          </div>

          <div className="fcnw-settings-card">
            <div className="fcnw-files-header">
              <h3 className="fcnw-settings-title">첨부파일</h3>
            </div>

            <div className="fcnw-files-list">
              {files.map((f, i) => {
                const name = f.kind === 'existing' ? f.name : f.file.name;
                return (
                  <div key={i} className="fcnw-file-card">
                    <PdfFileIcon />
                    <span className="fcnw-file-card-name">{name}</span>
                    <button className="fcnw-file-card-remove" onClick={() => handleRemoveFile(i)} aria-label="삭제">
                      <XIcon />
                    </button>
                  </div>
                );
              })}
            </div>

            <label className="fcnw-add-file-btn">
              + 파일 첨부
              <input type="file" multiple hidden onChange={handleFileChange} />
            </label>
          </div>
        </div>
      </div>
    </div>
  );
}
