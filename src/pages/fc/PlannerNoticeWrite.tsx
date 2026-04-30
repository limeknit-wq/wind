import { useState } from 'react';
import { useNavigate } from 'react-router-dom';

const CATEGORIES = ['분류를 선택해 주세요.', '공지사항', '보도자료', '영업자료', '이벤트'] as const;
const IMPORTANCE = ['설정하지 않음', '중요', '점검'] as const;

/* ── Icon Components ── */
function BackArrowIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <line x1="19" y1="12" x2="5" y2="12" />
      <polyline points="12 19 5 12 12 5" />
    </svg>
  );
}

function PdfFileIcon() {
  return (
    <svg width="28" height="28" viewBox="0 0 32 32" fill="none">
      <rect x="4" y="2" width="24" height="28" rx="3" fill="#E53935" />
      <text x="16" y="20" textAnchor="middle" fill="#fff" fontSize="8" fontWeight="700" fontFamily="Pretendard, sans-serif">PDF</text>
    </svg>
  );
}

function HelpIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" style={{ color: '#b2b5bd' }}>
      <circle cx="12" cy="12" r="10" />
      <path d="M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3" />
      <line x1="12" y1="17" x2="12.01" y2="17" />
    </svg>
  );
}

function CloseIcon() {
  return (
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <line x1="18" y1="6" x2="6" y2="18" />
      <line x1="6" y1="6" x2="18" y2="18" />
    </svg>
  );
}

/* ── Toolbar Icons ── */
function ToolbarIcon({ label }: { label: string }) {
  const icons: Record<string, string> = {
    bold: 'B', italic: 'I', underline: 'U', strike: 'S',
    'align-left': '\u2261', 'align-center': '\u2261', 'align-right': '\u2261',
    'list-ol': '\u2630', 'list-ul': '\u2630',
    image: '\u25A1', link: '\u26D3', heading: 'T', tags: 'Tags',
  };
  return <span>{icons[label] || label}</span>;
}

export default function PlannerNoticeWrite() {
  const navigate = useNavigate();
  const [category, setCategory] = useState<string>(CATEGORIES[0]);
  const [importance, setImportance] = useState<string>(IMPORTANCE[0]);
  const [title, setTitle] = useState('');
  const [content, setContent] = useState(
    '안녕하세요, ROOT 운영팀입니다.\n\n오는 6월 1일부터 적용되는 자동차 보험 약관 개정 사항에 대해 안내드립니다.\n이번 개정안은 고객의 권익 보호와 보상 범위의 현실화를 목적으로 하고 있습니다.\n\n[주요 변경 항목]\n• 대물 배상 한도 증액 및 특약 사항 변경\n• 친환경 차량 전용 보장 문구 신설\n• 사고 처리 프로세스 간소화 적용\n\n영업 일선에 계신 설계사 분들께서는 해당 내용을 필히 숙지하시어 고객 응대에 차질 없으시길 바랍니다.\n자세한 내용은 첨부된 매뉴얼 PDF 파일을 참고해 주시기 바랍니다.'
  );
  const [files, setFiles] = useState<{ name: string; isPreset?: boolean }[]>([
    { name: '2024년_2분기_자동차보험약관_변경사항안내.pdf', isPreset: true },
    { name: '2024년_2분기_자동차보험약관_변경사항안내.pdf', isPreset: true },
  ]);
  const [fontSize, setFontSize] = useState(16);

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files) {
      const newFiles = Array.from(e.target.files).map((f) => ({ name: f.name }));
      setFiles((prev) => [...prev, ...newFiles]);
    }
  };

  const handleRemoveFile = (idx: number) => {
    setFiles((prev) => prev.filter((_, i) => i !== idx));
  };

  const handleSubmit = () => {
    if (!title.trim() || !content.trim()) {
      alert('제목과 내용을 입력해주세요.');
      return;
    }
    alert('공지사항이 등록되었습니다.');
    navigate('/planner/notice');
  };

  return (
    <div className="fcnw-page">
      {/* ── Top Bar ── */}
      <div className="fcnw-topbar">
        <div className="fcnw-topbar-left">
          <button className="fcnw-back-arrow" onClick={() => navigate('/planner/notice')} aria-label="뒤로가기">
            <BackArrowIcon />
          </button>
          <div className="fcn-breadcrumb">
            <span className="fcn-breadcrumb-home">홈</span>
            <span className="fcn-breadcrumb-sep">/</span>
            <span className="fcn-breadcrumb-home">주요 소식 &amp; 공지사항</span>
            <span className="fcn-breadcrumb-sep">/</span>
            <span className="fcn-breadcrumb-current">공지사항 작성</span>
          </div>
        </div>
        <div className="fcnw-topbar-right">
          <button className="fcnw-save-btn" onClick={() => alert('임시 저장되었습니다.')}>
            임시 저장
          </button>
          <button className="fcnw-publish-btn" onClick={handleSubmit}>
            글 등록
          </button>
        </div>
      </div>

      {/* ── Main Layout ── */}
      <div className="fcnw-layout">
        {/* Left: Editor area */}
        <div className="fcnw-editor-area">
          {/* Title input */}
          <input
            type="text"
            className="fcnw-title-input"
            placeholder="제목을 입력해 주세요."
            value={title}
            onChange={(e) => setTitle(e.target.value)}
          />

          {/* Toolbar */}
          <div className="fcnw-toolbar">
            <div className="fcnw-toolbar-group">
              <select
                className="fcnw-font-size"
                value={fontSize}
                onChange={(e) => setFontSize(Number(e.target.value))}
              >
                {[12, 14, 16, 18, 20, 24, 28, 32].map((s) => (
                  <option key={s} value={s}>{s}</option>
                ))}
              </select>
            </div>
            <div className="fcnw-toolbar-sep" />
            <div className="fcnw-toolbar-group">
              <button className="fcnw-tool-btn" title="글자 색상">A</button>
              <button className="fcnw-tool-btn" title="배경 색상">
                <span style={{ textDecoration: 'underline', textDecorationColor: '#fbbf24' }}>A</span>
              </button>
            </div>
            <div className="fcnw-toolbar-sep" />
            <div className="fcnw-toolbar-group">
              <button className="fcnw-tool-btn" title="굵게"><strong>B</strong></button>
              <button className="fcnw-tool-btn" title="기울임"><em>I</em></button>
              <button className="fcnw-tool-btn" title="밑줄"><u>U</u></button>
              <button className="fcnw-tool-btn" title="취소선"><s>S</s></button>
            </div>
            <div className="fcnw-toolbar-sep" />
            <div className="fcnw-toolbar-group">
              <button className="fcnw-tool-btn" title="왼쪽 정렬"><ToolbarIcon label="align-left" /></button>
              <button className="fcnw-tool-btn" title="가운데 정렬"><ToolbarIcon label="align-center" /></button>
              <button className="fcnw-tool-btn" title="오른쪽 정렬"><ToolbarIcon label="align-right" /></button>
            </div>
            <div className="fcnw-toolbar-sep" />
            <div className="fcnw-toolbar-group">
              <button className="fcnw-tool-btn" title="번호 목록"><ToolbarIcon label="list-ol" /></button>
              <button className="fcnw-tool-btn" title="글머리 목록"><ToolbarIcon label="list-ul" /></button>
            </div>
            <div className="fcnw-toolbar-sep" />
            <div className="fcnw-toolbar-group">
              <button className="fcnw-tool-btn" title="이미지"><ToolbarIcon label="image" /></button>
              <button className="fcnw-tool-btn" title="링크"><ToolbarIcon label="link" /></button>
            </div>
            <div className="fcnw-toolbar-sep" />
            <div className="fcnw-toolbar-group">
              <button className="fcnw-tool-btn" title="제목">T</button>
              <button className="fcnw-tool-btn" title="태그">Tags</button>
            </div>
          </div>

          {/* Content editor */}
          <textarea
            className="fcnw-editor-content"
            value={content}
            onChange={(e) => setContent(e.target.value)}
            placeholder="내용을 입력하세요..."
          />
        </div>

        {/* Right: Settings panel */}
        <div className="fcnw-settings-panel">
          {/* Post settings */}
          <div className="fcnw-settings-card">
            <h3 className="fcnw-settings-title">게시글 설정</h3>

            <div className="fcnw-settings-field">
              <label className="fcnw-settings-label">게시글 분류</label>
              <select
                className="fcnw-settings-select"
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
              <select
                className="fcnw-settings-select"
                value={importance}
                onChange={(e) => setImportance(e.target.value)}
              >
                {IMPORTANCE.map((v) => (
                  <option key={v} value={v}>{v}</option>
                ))}
              </select>
            </div>
          </div>

          {/* File attachments */}
          <div className="fcnw-settings-card">
            <div className="fcnw-files-header">
              <h3 className="fcnw-settings-title">첨부파일</h3>
              <HelpIcon />
            </div>

            <div className="fcnw-files-list">
              {files.map((file, i) => (
                <div key={i} className="fcnw-file-card">
                  <PdfFileIcon />
                  <span className="fcnw-file-card-name">{file.name}</span>
                  <button className="fcnw-file-card-remove" onClick={() => handleRemoveFile(i)} aria-label="삭제">
                    <CloseIcon />
                  </button>
                </div>
              ))}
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
