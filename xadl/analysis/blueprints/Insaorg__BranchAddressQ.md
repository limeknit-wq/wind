# Insaorg\BranchAddressQ.xfdl

## API Calls (3)

**1. line 104** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 193** — callback: `fn_afterSave`
- args: `MOD=i`
- inDatasets: ds_input=ds_Lease:U

**3. line 302** — callback: `fn_afterSearchLease`
- inDatasets: ds_input=ds_input
- outDatasets: ds_Lease=ds_output

## DTOs (Datasets)

### `_ds_YN` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_Lease` (22 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 20 |
| 점포코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 임차개시일 | STRING | 8 |
| 임차종료일 | STRING | 8 |
| 임차여부 | STRING | 1 |
| 임차상태 | STRING | 10 |
| 임차면적 | BIGDECIMAL | 20 |
| 전용면적 | BIGDECIMAL | 20 |
| 임차형태 | STRING | 10 |
| 보증금 | BIGDECIMAL | 20 |
| 월임차료 | BIGDECIMAL | 20 |
| 월관리비 | BIGDECIMAL | 20 |
| 집기 | BIGDECIMAL | 20 |
| 인테리어 | BIGDECIMAL | 20 |
| 환산월임차료 | BIGDECIMAL | 20 |
| 목표계 | BIGDECIMAL | 20 |
| 평당환산임차료 | BIGDECIMAL | 20 |
| 건물명 | STRING | 50 |
| 임대인 | STRING | 50 |
| 비고 | STRING | 200 |
| 수정사원코드 | STRING | 10 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 255 |
| 직할여부 | STRING | 256 |

### `ds_list` (30 cols)

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 256 |
| NM_REGION | STRING | 256 |
| NM_DIVISION | STRING | 256 |
| NM_BRANCH | STRING | 256 |
| J_MEMBER | STRING | 256 |
| NM_CHIEF | STRING | 256 |
| NO_HP | STRING | 256 |
| NO_TEL | STRING | 256 |
| NO_FAX | STRING | 256 |
| NO_POST | STRING | 256 |
| NM_ADDR | STRING | 256 |
| DT_BIRTH | STRING | 256 |
| OPENDT | STRING | 256 |
| CLOSEDT | STRING | 256 |
| YN_CONTRACT | STRING | 256 |
| NO_SOCIETY | STRING | 256 |
| 협회등록지점장코드 | STRING | 256 |
| SOCENT_CHIEF | STRING | 256 |
| NO_USESEAL | STRING | 256 |
| YN_LEASEDISPLAY | STRING | 256 |
| YN_INCOME | STRING | 256 |
| YN_LEASE | STRING | 256 |
| STS_LEASE | STRING | 256 |
| LEASE_ISRNAME | STRING | 256 |
| ACCAUTHORITY | STRING | 256 |
| DOC_DT_OPEN | STRING | 256 |
| DOC_NO | STRING | 256 |
| 본지사계약제출지점장 | STRING | 256 |
| 협회신고명 | STRING | 256 |
| 대표자명 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (16)
- `stc_40`: 15
- `st_STitle`: 점포현황
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_01`: 10
- `sta_cdAuthority00`: 본/지점
- `stc_04`: 15
- `stc_02`: 15
- `stc_02`: 15
- `st_STitle00`: 임차정보
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `stc_01`: 3

### Input Controls (1)
- **Combo** (1): cbo_cdType

### Combo/Radio Options
- **cbo_cdType** (Combo): - 전체 - | T=본점만 | F=지점만 | Z=팀만

### UI ↔ Dataset Bindings (1)
- `div_search.cbo_cdType.value` ↔ `ds_input.직할여부`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사 | NM_DIVISION |  |
| 2 | 지점 | NM_BRANCH |  |
| 3 | 재적
 인원 | J_MEMBER |  |
| 4 | 대표자명 | 대표자명 |  |
| 5 | 협회신고명 | 협회신고명 |  |
| 6 | 협회등록
 지점장
 코드 | 협회등록지점장코드 |  |
| 7 | 협회등록
 지점장 | SOCENT_CHIEF |  |
| 8 | 핸드폰 | NO_HP |  |
| 9 | 사무실 | NO_TEL |  |
| 10 | 팩스번호 | NO_FAX |  |
| 11 | 우편번호 | NO_POST |  |
| 12 | 주소 | NM_ADDR |  |
| 13 | 개설일자 | DT_BIRTH |  |
| 14 | 본지사
 계약서 | YN_CONTRACT |  |
| 15 | 본지사
 계약서
 차수 | DOC_NO |  |
| 16 | 본지사
 계약제출
 지점장 | 본지사계약제출지점장 |  |
| 17 | 협회
 신고일 | OPENDT |  |
| 18 | 협회
 지점번호 | NO_SOCIETY |  |
| 19 | 사용
 인감 | NO_USESEAL |  |
| 20 | 임차
 여부 | YN_LEASE |  |
| 21 | 임차
 상태 | STS_LEASE |  |
| 22 | 임차
 원수사 | LEASE_ISRNAME |  |
| 23 | 지점
 정산 | ACCAUTHORITY |  |
| 24 | 지점코드 | CD_DEPT |  |
|  | 소속 | NM_REGION |  |
|  | 본부 | NM_REGION |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 임차여부 | 임차여부 |  |
| 2 | 임차
 상태 | 임차상태 |  |
| 3 | 임차
 개시일 | 임차개시일 |  |
| 4 | 임차
 종료일 | 임차종료일 |  |
| 5 | 임차
 면적 | 임차면적 |  |
| 6 | 전용
 면적 | 전용면적 |  |
| 7 | 임차지원 | 보증금 |  |
| 7 | 보증금 | 보증금 |  |
| 8 | 월임차료 | 월임차료 |  |
| 9 | 관리비 | 월관리비 |  |
| 10 | 집기(인테리어)지원 | 집기 |  |
| 10 | 집기 | 집기 |  |
| 11 | 인테리어 | 인테리어 |  |
| 12 | 환산월
 임차료 | 환산월임차료 |  |
| 13 | 목표계 | 목표계 |  |
| 14 | 평당환산
 임차료 | 평당환산임차료 |  |
| 15 | 건물명 | 건물명 |  |
| 16 | 임대인 | 임대인 |  |
| 17 | 비고 | 비고 |  |
|  | 보험사 | 보험사코드 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_add`: **행추가** → `btn_add_onclick`
- `btn_del`: **행삭제** → `btn_del_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
