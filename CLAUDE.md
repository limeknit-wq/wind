# megalife-front 프로젝트 가이드

ROOT 보험 종합 업무 관리 시스템 프론트엔드. 작업 시 아래 규칙을 반드시 따르세요.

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

# UI 작업 규칙 (반드시 준수)

## 1. 색상은 CSS 변수만 사용 (다크모드 대응)

프로젝트는 라이트/다크 모드를 지원합니다. 모든 색상은 `index.css`의 CSS 변수를 사용해야 합니다.

```tsx
// ✅ 올바름
<div style={{ color: 'var(--text-primary)', background: 'var(--bg-secondary)' }} />

// ❌ 금지 — 다크모드 깨짐
<div style={{ color: '#333', background: '#f5f5f5' }} />
```

### 주요 CSS 변수

**배경**: `--bg-primary`, `--bg-secondary`, `--bg-tertiary`, `--bg-header`, `--bg-sidebar`, `--bg-hover`, `--bg-input`, `--bg-table-head`, `--bg-selected`

**텍스트**: `--text-primary`, `--text-secondary`, `--text-muted`, `--text-header`, `--text-active`, `--text-on-accent`

**테두리**: `--border-primary`, `--border-secondary`, `--border-input`, `--border-table`

**액센트**: `--accent`, `--accent-hover`, `--accent-light`, `--accent-subtle`

**상태**: `--color-success`, `--color-danger`, `--color-warning`, `--color-info`

## 2. 공통 컴포넌트를 우선 사용

raw HTML 대신 `src/components/shared/`의 컴포넌트를 사용하세요.

### 필터 영역

```tsx
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import {
  OrgFilter, SelectFilter, TextFilter, DateFilter, MonthFilter,
  DateRangeFilter, RadioFilter, SearchInput, CheckboxFilter
} from '../../../components/shared/FilterField';

<FilterArea onSearch={handleSearch} showExcel>
  <FilterRow>
    <OrgFilter values={orgValues} onChange={setOrgValues} />
    <DateRangeFilter label="기간" startDate={start} endDate={end} ... />
    <SelectFilter label="구분" value={type} onChange={setType} options={...} />
    <TextFilter label="이름" value={name} onChange={setName} />
  </FilterRow>
</FilterArea>
```

**금지**: `<input>` / `<select>`를 FilterArea 안에 직접 넣지 말 것. 반드시 FilterField 컴포넌트 사용.

### 데이터 테이블

```tsx
import DataTable from '../../../components/shared/DataTable';

<DataTable
  columns={columns}      // { key, label, width?, align? }[]
  data={data}
  totalCount={count}
  title="조회 결과"
  footerData={footer}    // 합계 행 (선택)
/>
```

- 컬럼 width는 가능하면 모두 정의 (전부 정의 or 전부 생략 — 일관성 유지)
- 여러 DataTable이 연속될 때 자동 16px 간격 (CSS의 `data-table-section` 셀렉터)

### 폼 테이블

```tsx
import FormTable from '../../../components/shared/FormTable';
import {
  FormInput, FormSelect, FormDate, FormMonth, FormTextarea,
  FormCheckbox, FormRadio, FormSearchField,
} from '../../../components/shared/FormField';

<FormTable
  title="기본정보"
  fields={[
    [
      { label: '이름', value: <FormInput value={name} onChange={setName} width={140} />, required: true },
      { label: '구분', value: <FormSelect value={type} onChange={setType} options={['전체','A','B']} width={120} /> },
    ],
    [
      { label: '입사일', value: <FormDate value={hireDate} onChange={setHireDate} /> },
      { label: '코드', value: <FormSearchField codeValue={code} onCodeChange={setCode} nameValue={name} onSearch={openPopup} codeWidth={80} nameWidth={140} /> },
    ],
    [
      { label: '주소', value: <FormInput value={addr} onChange={setAddr} width={300} />, span: 3 },
    ],
  ]}
/>
```

**금지**: `<input>` / `<select>` / `<textarea>`를 FormTable의 `value` prop에 직접 넣지 말 것.
반드시 `FormField`의 컴포넌트(`FormInput`, `FormSelect`, `FormDate`, `FormMonth`, `FormTextarea`, `FormCheckbox`, `FormRadio`, `FormSearchField`)를 사용.

**제공 컴포넌트**:

| 컴포넌트 | 용도 |
|---------|------|
| `FormInput` | 텍스트/숫자/이메일/전화번호/비밀번호 (`type` prop) |
| `FormSelect` | 드롭다운. `options`는 `string[]` 또는 `{label, value}[]` |
| `FormDate` | 날짜 입력 (`<input type="date">`) |
| `FormMonth` | 월 입력 (`<input type="month">`) |
| `FormTextarea` | 여러 줄 텍스트 (`rows` prop) |
| `FormCheckbox` | 단일 체크박스 (`text` prop으로 라벨) |
| `FormRadio` | 라디오 그룹 (`name`, `options` 필수) |
| `FormSearchField` | 코드입력 + 🔍버튼 + 결과명 표시 (사원/조직/상품 검색 팝업 패턴) |

**`width` prop의 동작**:
표준 폭(60/80/100/120/140/160/180/200/240/300/400)이면 자동으로 `w-*` 유틸 클래스가 적용되고,
비표준 값이면 inline `style`로 fallback 됩니다. 따라서 사용자는 `width={120}`만 쓰면 됩니다.

## 3. 버튼 규칙

| 클래스 | 용도 | 예시 |
|--------|------|------|
| `btn btn-primary` | 페이지 레벨 주요 액션 | 저장, 신규 |
| `btn btn-danger` | 페이지 레벨 위험 액션 | 삭제 |
| `btn btn-excel` | 엑셀 다운로드 | 엑셀 |
| `btn btn-outline-primary` | 보조 액션 | 사유서 업로드 |
| `btn btn-outline-secondary` | 취소/초기화 | 초기화 |
| `btn btn-sm` | **인라인/로우 레벨** 액션 | 행추가, 행삭제, 검색 팝업, 탭 토글 |
| `btn btn-sm btn-primary` | 인라인 강조 액션 | (탭 활성 등) |

**핵심 기준**:
- 페이지 전체에 영향: `btn` (기본 사이즈)
- 테이블/폼 내부 작은 액션: `btn btn-sm`

## 4. 레이아웃 / 간격 클래스

### 페이지 구조

```tsx
<div className="page-content">
  <FilterArea ...>...</FilterArea>          {/* 자동 10px 하단 간격 */}
  <DataTable ... />                          {/* 자동 16px 상단 간격 (연속 시) */}
</div>
```

### 자주 쓰는 레이아웃 클래스

| 클래스 | 용도 |
|--------|------|
| `page-content` | 페이지 최상위 래퍼 |
| `page-actions` | 우측 정렬 액션 버튼 그룹 |
| `page-actions-center` | 중앙 정렬 액션 버튼 그룹 (저장/삭제 등) |
| `page-top-bar` | 좌(타이틀) ↔ 우(버튼) 배치 |
| `split-layout` / `split-left` / `split-right` | 좌우 분할 레이아웃 |
| `form-stack` | 세로 16px 간격 그룹 (FormTable 여러 개) |
| `card` / `card-header` / `card-body` | 카드 컴포넌트 |
| `sub-tabs` / `sub-tab` | 페이지 내 서브 탭 |
| `toggle-tabs` | 버튼형 토글 탭 (`btn btn-sm` 사용) |
| `info-box` / `info-box.warning` / `info-box.danger` | 안내 박스 |
| `info-text` | `※`로 시작하는 회색 안내문 |
| `warning-text` | `※`로 시작하는 빨간 경고문 |
| `stat-bar` / `stat-label` / `stat-value` | 상단 통계 바 |

### 간격 유틸리티

| 클래스 | 값 |
|--------|-----|
| `mt-1`, `mb-1`, `ml-1` | 8px |
| `mt-2` | 16px |
| `mt-3`, `mb-3` | 10px |
| `mb-0` | 0 |
| `gap-4`, `gap-8`, `gap-12`, `gap-16` | 4/8/12/16px |
| `flex-row` | `display:flex; gap:4; align-items:center` |
| `flex-col` | `display:flex; flex-direction:column; gap:4` |
| `flex-center` | 중앙 정렬 flex |
| `flex-between` | 양쪽 정렬 flex |

### Width 유틸리티

폼 입력 / 버튼 등의 정적 너비는 inline `style={{ width: 120 }}` 대신 클래스를 사용합니다.

| 클래스 | 값 | 클래스 | 값 |
|--------|-----|--------|-----|
| `w-60` | 60px | `w-180` | 180px |
| `w-80` | 80px | `w-200` | 200px |
| `w-100` | 100px | `w-240` | 240px |
| `w-120` | 120px | `w-300` | 300px |
| `w-140` | 140px | `w-400` | 400px |
| `w-160` | 160px | `w-full` | 100% |

`FormInput` / `FormSelect` 등의 `width` prop이 표준 값이면 이 클래스가 자동 적용됩니다.

## 5. 인라인 스타일 사용 기준

```tsx
// ✅ 허용 — 진짜 동적 값 (계산식, 조건부)
<div style={{ paddingLeft: level * 16 + 8 }} />

// ✅ 허용 — 컴포넌트 고유의 동적 색상 (요일별 색)
<div style={{ color: dow === 0 ? 'var(--color-danger)' : 'var(--text-primary)' }} />

// ❌ 금지 — 반복되는 레이아웃 패턴
<div style={{ display: 'flex', gap: 4, alignItems: 'center' }} />
// → 대신 className="flex-row" 사용

// ❌ 금지 — 색상 하드코딩
<div style={{ color: '#888' }} />
// → 대신 'var(--text-muted)' 사용

// ❌ 금지 — 정적 margin/padding
<div style={{ marginTop: 16 }} />
// → 대신 className="mt-2" 사용

// ❌ 금지 — 표준 width 픽셀 값
<input className="filter-input" style={{ width: 120 }} />
// → 대신 FormInput의 width prop 또는 className="w-120" 사용
```

## 6. 폴더 구조

```
src/
├── api/                  # 도메인별 API 모듈 (0_mypage, 2_hr, 3_contract...)
├── components/
│   ├── layout/           # MainLayout, Header, Sidebar, TabBar, Breadcrumb
│   └── shared/           # DataTable, FormTable, FilterArea, FilterField...
├── contexts/             # AuthContext, ThemeContext
├── store/                # menuData, orgStore, tabStore (외부 스토어)
├── pages/                # 모듈별 페이지 (0_my-root ~ 10_rag)
├── types/                # 도메인별 타입 정의
├── constants/options.ts  # 드롭다운 옵션 상수
└── index.css             # 모든 글로벌 CSS + 변수
```

## 7. API 패턴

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

## 8. 작업 전 체크리스트

새 페이지/컴포넌트 작성 시:

- [ ] 모든 색상이 CSS 변수(`var(--*)`)인가?
- [ ] FilterArea/DataTable/FormTable 같은 공통 컴포넌트를 사용했는가?
- [ ] FilterArea 내부에 raw `<input>`/`<select>`가 없는가? (→ FilterField 사용)
- [ ] FormTable의 `value`에 raw `<input>`/`<select>`가 없는가? (→ FormField 사용)
- [ ] 버튼 클래스 규칙(`btn` vs `btn btn-sm`)을 따랐는가?
- [ ] 인라인 스타일이 동적 값에만 사용되고 있는가? (정적 width는 `w-*` 클래스)
- [ ] 다크모드에서도 정상 표시되는가? (헤더 우측 🌙/☀️ 토글로 확인)
- [ ] `tsc -b`, `vite build` 모두 통과하는가?

## 9. 환경 변수

```
# .env.development
VITE_API_BASE_URL=http://localhost:8080/api
VITE_RAG_BASE_URL=http://localhost:8000

# .env.production
VITE_API_BASE_URL=https://api.megalife.kr/api
VITE_RAG_BASE_URL=https://rag.megalife.kr
```
