# Insaorg\ContSawonMag.xfdl

## API Calls (2)

**1. line 119** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 159** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 기간구분 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 직군 | STRING | 256 |
| 재직상태 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 형태 | STRING | 256 |

### `ds_list` (24 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 연차 | INT | 11 |
| 입사일자 | STRING | 8 |
| 재직구분명 | STRING | 100 |
| 형태 | STRING | 2 |
| 직군코드 | STRING | 2 |
| 직책코드 | STRING | 10 |
| 사용인코드 | STRING | 20 |
| 주민번호 | STRING | 20 |
| 정규직전환일 | STRING | 1 |
| 승진예정일 | STRING | 6 |
| 계약일자1 | STRING | 10 |
| 계약일자2 | STRING | 10 |
| 계약일자3 | STRING | 10 |
| 계약시작일1 | STRING | 10 |
| 계약시작일2 | STRING | 10 |
| 계약시작일3 | STRING | 10 |
| 계약종료일1 | STRING | 10 |
| 계약종료일2 | STRING | 10 |
| 계약종료일3 | STRING | 10 |

### `innerdataset` (6 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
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
- `stc_00`: 15
- `sta_dept01`: 직군
- `stc_02`: 15
- `stc_06`: 15
- `sta_dept02`: 재직구분
- `stc_10`: 15
- `sta_recruitFP`: 사원
- `stc_03`: 15
- `stc_07`: 15
- `stc_19`: 15
- `sta_cdAuthority03`: 형태
- `stc_20`: 15
- `stc_04`: 5
- `stc_05`: 20
- `stc_40`: 15
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_16`: 15

### Input Controls (6)
- **Edit** (2): edt_FPcd, edt_FPnm
- **Combo** (4): Combo00, Combo01, Combo02, Combo04

### Combo/Radio Options
- **Combo02** (Combo): 입사기간=입사일자 | 계약시작일=계약시작일 | 계약종료일=계약종료일

### UI ↔ Dataset Bindings (2)
- `div_search.edt_FPcd.value` ↔ `ds_input.사원코드`
- `div_search.edt_FPnm.value` ↔ `ds_input.사원명`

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
| 9 | 정규직
 전환일 | 정규직전환일 |  |
| 10 | 승진
 예정월 | 승진예정일 | yyyy-MM |
| 11 | 주민번호 | 주민번호 |  |
| 12 | 연차 | 연차 |  |
| 13 | 최초계약일 | 계약일자1 |  |
| 14 | 계약기간1 | 계약시작일1 |  |
| 17 | 계약기간2
 재계약일 | 계약일자2 |  |
| 18 | 계약기간2 | 계약시작일2 |  |
| 21 | 계약기간3
 재계약일 | 계약일자3 |  |
| 22 | 계약기간3 | 계약시작일3 |  |
|  | 본부명 | 본부명 |  |

### Buttons (9)
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
