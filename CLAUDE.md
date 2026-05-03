# megalife-front 프로젝트 가이드

ROOT 보험 종합 시스템 프론트엔드. 이 문서는 **모든 영역에 공통으로 적용되는 규칙**만 다룹니다.
각 영역의 UI/기능 규칙은 해당 영역의 `CLAUDE.md`에서 별도로 관리합니다.

---

## 영역 구분

이 프로젝트는 세 영역으로 나뉘며 **각 영역의 UI 디자인과 기능이 다릅니다**. 작업하는 영역의 `CLAUDE.md`를 반드시 함께 참고하세요.

| 영역 | 경로 | 가이드 | 설명 |
|------|------|--------|------|
| **관리자** | `src/pages/admin/` | [`src/pages/admin/CLAUDE.md`](src/pages/admin/CLAUDE.md) | ROOT 보험 관리 시스템 — 본사 운영자용 |
| **일반 사용자** | `src/pages/user/` | [`src/pages/user/CLAUDE.md`](src/pages/user/CLAUDE.md) | 사원/팀장 등 내부 업무 사용자 (MainLayout) |
| **FC (플래너)** | `src/pages/fc/` | [`src/pages/fc/CLAUDE.md`](src/pages/fc/CLAUDE.md) | 플래너용 모바일 친화 UI (PlannerLayout) |

> 영역 간 UI 컴포넌트와 디자인 토큰이 다릅니다. **다른 영역의 패턴을 그대로 가져다 쓰면 안 됩니다.**

---

## 기술 스택

- **React 19** + **TypeScript 5.9** + **Vite 8**
- **React Router DOM 7** (라우팅)
- **Axios** (HTTP)
- **상태관리**: Context API + 커스텀 외부 스토어 (`useSyncExternalStore`)
- **스타일**: CSS Variables 기반 (Tailwind/CSS-in-JS 사용 안 함)

## 빌드 / 검증 명령어

```bash
./node_modules/.bin/tsc -b          # TypeScript 타입 체크
./node_modules/.bin/vite build      # 프로덕션 빌드
./node_modules/.bin/vite dev        # 개발 서버 (포트 5173)
./node_modules/.bin/eslint src/     # 린트
```

작업 후 반드시 `tsc -b`와 `vite build` 둘 다 통과해야 함.

## 배포

`main` 브랜치에 push하면 GitHub Actions가 자동으로 S3(`megalife-beta-front`) + CloudFront 배포.

---

## 폴더 구조

```
src/
├── api/                  # 도메인별 API 모듈 (0_mypage, 2_hr, 3_contract...)
├── components/
│   ├── layout/           # MainLayout, PlannerLayout, Header, Sidebar, TabBar 등
│   └── shared/           # DataTable, FormTable, FilterArea, FilterField, Tree, icons...
├── contexts/             # AuthContext, ThemeContext
├── store/                # menuData, orgStore, tabStore, loadingStore (외부 스토어)
├── pages/
│   ├── admin/            # 관리자 영역 — admin/CLAUDE.md 참조
│   ├── user/             # 일반 사용자 영역 — user/CLAUDE.md 참조
│   └── fc/               # FC(플래너) 영역 — fc/CLAUDE.md 참조
├── types/                # 도메인별 타입 정의
├── constants/options.ts  # 드롭다운 옵션 상수
├── hooks/                # 커스텀 훅
└── index.css             # 모든 글로벌 CSS + 변수
```

---

## API 패턴 (모든 영역 공통)

```ts
// api/3_contract.ts
export const contractApi = {
  getContracts: (params?) => apiClient.get<Contract[]>('/api/v1/contract/...', { params }),
  // ...
};

// 페이지에서 사용
const fetchData = () => {
  contractApi.getContracts({ ... }).then((res) => {
    setData(res.data);
    setTotalCount(res.data.length);
  });
};
```

응답 인터셉터가 자동으로 backend wrapper(`{ result, message, content, totalElements }`)를 언래핑하므로 페이지에서는 `res.data`만 사용.

---

## 환경 변수

```
# .env.development
VITE_API_BASE_URL=http://localhost:8080/api
VITE_RAG_BASE_URL=http://localhost:8000

# .env.production
VITE_API_BASE_URL=https://api.megalife.kr/api
VITE_RAG_BASE_URL=https://rag.megalife.kr
```

---

## 다크모드 / 색상 규칙 (모든 영역 공통)

프로젝트는 라이트/다크 모드를 지원합니다. **모든 색상은 `index.css`의 CSS 변수를 사용**해야 하며, 영역과 상관없이 하드코딩(`#xxx`, `rgb(...)`)은 금지입니다.

```tsx
// ✅ 올바름
<div style={{ color: 'var(--text-primary)', background: 'var(--bg-secondary)' }} />

// ❌ 금지 — 다크모드 깨짐
<div style={{ color: '#333', background: '#f5f5f5' }} />
```

### 주요 CSS 변수 인벤토리

**배경**: `--bg-primary`, `--bg-secondary`, `--bg-tertiary`, `--bg-header`, `--bg-sidebar`, `--bg-hover`, `--bg-input`, `--bg-table-head`, `--bg-selected`

**텍스트**: `--text-primary`, `--text-secondary`, `--text-muted`, `--text-header`, `--text-active`, `--text-on-accent`

**테두리**: `--border-primary`, `--border-secondary`, `--border-input`, `--border-table`

**액센트**: `--accent`, `--accent-hover`, `--accent-light`, `--accent-subtle`

**상태**: `--color-success`, `--color-danger`, `--color-warning`, `--color-info`

> 새 색상 토큰이 필요하면 먼저 `index.css`에 변수로 추가하고, 코드에서는 `var(--*)`로만 참조하세요.

---

## CSS 유틸리티 클래스 관리 규칙 (모든 영역 공통)

`index.css`의 utility 섹션은 **파일 최하단**에 위치합니다. 새 유틸 클래스(`mt-*`, `mb-*`, `gap-*`, `w-*`, `flex-*` 등)는 반드시 파일 끝의 `Utility classes` 섹션 안에 추가하세요.

**왜?** CSS는 같은 specificity일 때 **나중에 정의된 규칙이 이깁니다**. 유틸 클래스를 파일 중간에 두면 그 뒤에 정의된 semantic 클래스가 유틸을 덮어버립니다 (실제 사고 사례 있음).

```css
/* ❌ 잘못 — 파일 중간 */
.mb-0 { margin-bottom: 0; }
...
.page-actions { margin-bottom: 8px; }  /* mb-0을 덮어버림 */

/* ✅ 올바름 — 파일 맨 끝 */
.page-actions { margin-bottom: 8px; }
...
/* 파일 맨 끝 Utility classes 섹션 */
.mb-0 { margin-bottom: 0; }  /* 항상 이김 */
```

---

## 공통 작업 체크리스트

영역과 무관하게 모든 PR에 적용:

- [ ] 모든 색상이 CSS 변수(`var(--*)`)인가? (하드코딩 금지)
- [ ] `tsc -b`와 `vite build`가 모두 통과하는가?
- [ ] 다크모드에서도 정상 표시되는가? (헤더 우측 🌙/☀️ 토글로 확인)
- [ ] 작업 영역의 `CLAUDE.md` 규칙(컴포넌트/레이아웃/패턴)을 따랐는가?
- [ ] 새 유틸 CSS 클래스를 추가했다면 `index.css` 맨 끝의 Utility 섹션에 넣었는가?

---

## 영역별 추가 규칙

각 영역의 디자인 시스템과 컴포넌트 패턴은 다음 가이드에서 관리됩니다. **작업 시작 전 해당 파일을 반드시 확인**하세요.

- 관리자: [`src/pages/admin/CLAUDE.md`](src/pages/admin/CLAUDE.md)
- 일반 사용자: [`src/pages/user/CLAUDE.md`](src/pages/user/CLAUDE.md)
- FC(플래너): [`src/pages/fc/CLAUDE.md`](src/pages/fc/CLAUDE.md)
