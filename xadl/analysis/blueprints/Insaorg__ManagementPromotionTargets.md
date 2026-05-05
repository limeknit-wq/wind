# Insaorg\ManagementPromotionTargets.xfdl

## API Calls (3)

**1. line 136** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 176** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 274** — callback: ``
- args: `구분=s1 구분2=s2`
- outDatasets: ds_syAuth=ds_output", ds_orgAuth=ds_output2

## DTOs (Datasets)

### `ds_input` (9 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 기간구분 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 직군 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 승진구분 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 형태 | STRING | 256 |

### `ds_list` (33 cols)

| Column | Type | Size |
|---|---|---|
| 사원명 | STRING | 40 |
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 입사일자 | STRING | 8 |
| 재직구분명 | STRING | 100 |
| 연차 | INT | 11 |
| 직군코드 | STRING | 10 |
| 직책코드 | STRING | 10 |
| 직책명 | STRING | 50 |
| 형태 | STRING | 2 |
| 사원코드 | STRING | 10 |
| 사용인코드 | STRING | 20 |
| 주민번호 | STRING | 20 |
| 정규직전환일 | STRING | 1 |
| 승진예정일 | STRING | 6 |
| 최초승진일자 | STRING | 8 |
| 최초직책코드 | STRING | 10 |
| 최초승진구분 | STRING | 10 |
| 승진일자1 | STRING | 8 |
| 승진일자2 | STRING | 8 |
| 승진일자3 | STRING | 8 |
| 승진일자4 | STRING | 8 |
| 승진일자5 | STRING | 8 |
| 승진구분1 | STRING | 10 |
| 승진구분2 | STRING | 10 |
| 승진구분3 | STRING | 10 |
| 승진구분4 | STRING | 10 |
| 승진구분5 | STRING | 10 |
| 직책코드1 | STRING | 10 |
| 직책코드2 | STRING | 10 |
| 직책코드3 | STRING | 10 |
| 직책코드4 | STRING | 10 |
| 직책코드5 | STRING | 10 |

### `ds_orgAuth` (3 cols)

| Column | Type | Size |
|---|---|---|
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

### `ds_syAuth` (5 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (23)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_23`: 5
- `stc_01`: 20
- `stc_08`: 15
- `stc_00`: 15
- `stc_06`: 15
- `sta_dept02`: 재직구분
- `stc_07`: 15
- `sta_dept03`: 승진직급
- `stc_10`: 15
- `sta_FP00`: 사번
- `stc_03`: 15
- `sta_cdAuthority03`: 형태
- `stc_20`: 15
- `stc_04`: 20
- `stc_05`: 5
- `stc_02`: 15
- `sta_dept01`: 직군
- `stc_40`: 15
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (7)
- **Edit** (2): edt_FPnm, edt_FPcd
- **Combo** (5): Combo02, Combo03, Combo01, Combo04, Combo00

### Combo/Radio Options
- **Combo02** (Combo): 전체 | 정규=정규 | 2회=2회 | 3회=3회 | 4회=4회 | 특진=특진 | 직책=직책
- **Combo03** (Combo): 입사기간=입사일자 | 승진예정기간=승진예정월

### UI ↔ Dataset Bindings (2)
- `div_search.edt_FPnm.value` ↔ `ds_input.사원명`
- `div_search.edt_FPcd.value` ↔ `ds_input.사원코드`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점명 | 지점명 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 직급 | 직책코드 |  |
| 5 | 입사일자 | 입사일자 |  |
| 6 | 재직구분 | 재직구분명 |  |
| 7 | 형태 | 형태 |  |
| 8 | 직군 | 직군코드 |  |
| 9 | 승진
 예정월 | 승진예정일 | yyyy-MM |
| 10 | 주민번호 | 주민번호 |  |
| 11 | 연차 | 연차 |  |
| 12 | 최초
 승진일자 | 최초승진일자 |  |
| 13 | 최초
 직급 | 최초직책코드 |  |
| 14 | 최초
 승진구분 | 최초승진구분 |  |
| 15 | 승진일자1 | 승진일자1 |  |
| 16 | 직급 | 직책코드1 |  |
| 17 | 승진구분 | 승진구분1 |  |
| 18 | 승진일자2 | 승진일자2 |  |
| 19 | 직급 | 직책코드2 |  |
| 20 | 승진구분 | 승진구분2 |  |
| 21 | 승진일자3 | 승진일자3 |  |
| 22 | 직급 | 직책코드3 |  |
| 23 | 승진구분 | 승진구분3 |  |
| 24 | 승진일자4 | 승진일자4 |  |
| 25 | 직급 | 직책코드4 |  |
| 26 | 승진구분 | 승진구분4 |  |
| 27 | 승진일자5 | 승진일자5 |  |
| 28 | 직급 | 직책코드5 |  |
| 29 | 승진구분 | 승진구분5 |  |
|  | 본부명 | 본부명 |  |

### Buttons (7)
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
