# 일반 사용자(user) 영역 가이드

사원/팀장 등 **내부 업무 사용자용 화면**. 관리자(admin) 영역과 동일한 **MainLayout 기반의 업무 그리드 UI**를 사용합니다.

> 루트 [`/CLAUDE.md`](../../../CLAUDE.md)의 공통 규칙(기술 스택, 빌드, API, 다크모드 색상 등)을 먼저 따르고, **이 문서의 UI 규칙을 추가로 적용**하세요.

---

## 1. UI 규칙은 admin과 동일

이 영역은 **관리자 영역과 같은 디자인 시스템**(MainLayout, FilterArea/DataTable/FormTable, 같은 버튼·간격·width 클래스)을 사용합니다. 따라서 UI 컴포넌트 사용법·버튼 규칙·레이아웃·인라인 스타일 기준 등은 [`src/pages/admin/CLAUDE.md`](../admin/CLAUDE.md)의 규칙을 그대로 적용하세요.

작업 시작 전, 그 문서의 다음 섹션을 반드시 함께 읽어보세요:

- §1 공통 컴포넌트(FilterArea / DataTable / FormTable / FormField / FilterField / Tree / icons)
- §2 버튼 규칙
- §3 레이아웃 / 간격 / Width 유틸리티
- §4 인라인 스타일 사용 기준

핵심 요약:

- raw `<input>` / `<select>` / `<textarea>`를 FilterArea·FormTable 안에 직접 넣지 말 것 → `FilterField` / `FormField` 사용
- 단독 `className="btn"` 금지 → 변형(`btn-primary`, `btn-sm` 등) 필수
- 정적 width/margin은 `w-*`, `mt-*` 같은 유틸 클래스 사용
- 페이지에 자체 SVG 함수 정의 금지 → `src/components/shared/icons.tsx`에 추가

---

## 2. 사용자 영역 디렉터리 구조

```
src/pages/user/
├── 0_my-root/         # 마이페이지, 내근사원, 테스트
├── 1_community/       # 사업단장, 수수료, 전사공지 등 커뮤니티
├── 2_hr/              # 인사관리
├── 3_contract/        # 계약관리
├── 4_stats/           # 통계
├── 5_commission/      # 수수료
├── 6_accounting/      # 회계
├── 7_compliance/      # 컴플라이언스
├── 8_auto/            # 자동차보험
├── 9_hq-work/         # 본사업무
├── 10_rag/            # RAG (AI)
├── LoginPage.tsx       # ← 인증 페이지 (MainLayout 외부)
├── FindAccountPage.tsx # ← 인증 페이지 (MainLayout 외부)
├── SignUpPage.tsx      # ← 인증 페이지 (MainLayout 외부)
└── RoleSelectPage.tsx  # ← 역할 선택 (MainLayout 외부)
```

각 도메인 모듈(`0_*` ~ `10_*`)은 모두 MainLayout으로 감싸진 화면이며, admin과 동일한 컴포넌트·패턴을 사용합니다.

---

## 3. 인증/역할선택 페이지 (예외)

다음 4개 페이지는 **MainLayout/Sidebar/TabBar 바깥**에서 렌더링되는 **독립 페이지**입니다:

- `LoginPage.tsx` — 로그인
- `FindAccountPage.tsx` — 계정 찾기
- `SignUpPage.tsx` — 회원가입
- `RoleSelectPage.tsx` — 로그인 후 역할(관리자/FC) 선택. '일반' 카드는 제거됨(준비중 상태 노출 안 함)

이 페이지들은 업무 그리드가 아니므로 `FilterArea`/`DataTable`/`FormTable` 같은 컴포넌트가 적합하지 않습니다. 대신:

- 색상은 여전히 **`var(--*)` CSS 변수만 사용** (다크모드 대응)
- 버튼은 `btn btn-primary` 등 공통 버튼 클래스 사용
- 자체 인라인 SVG 대신 `icons.tsx` 활용
- 레이아웃은 페이지별 독립 CSS 클래스로 작성 (예: `login-page`, `signup-page`)

새로운 인증/공용 페이지가 필요한 경우 이 4개 페이지의 패턴을 참고하세요.

---

## 4. 사용자 영역 작업 전 체크리스트

루트 `CLAUDE.md`의 공통 체크리스트에 더해:

- [ ] (도메인 모듈 0~10) admin/CLAUDE.md의 UI 규칙을 모두 따랐는가?
- [ ] (인증 페이지) 색상이 모두 `var(--*)`이고 자체 SVG가 없는가?
- [ ] 작업한 페이지가 라우트(App.tsx)와 메뉴(`store/menuData.ts`)에 정상 연결되었는가?
