# Insaorg\NormalManagement.xfdl

## API Calls (2)

**1. line 109** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 149** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (9 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 기간구분 | STRING | 256 |
| 시작년월 | STRING | 256 |
| 종료년월 | STRING | 256 |
| 직군 | STRING | 256 |
| 재직상태 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 형태 | STRING | 256 |

### `ds_list` (14 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 입사일자 | STRING | 8 |
| 연차 | BIGDECIMAL | 22 |
| 직군코드 | STRING | 10 |
| 직책코드 | STRING | 10 |
| 직책명 | STRING | 100 |
| 기준년월 | STRING | 6 |
| 기준급여 | BIGDECIMAL | 20 |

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

### Labels (29)
- `stc_40`: 15
- `stc_15`: 10
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_23`: 5
- `stc_01`: 20
- `sta_dept01`: 직군
- `stc_02`: 15
- `stc_06`: 15
- `sta_dept02`: 재직구분
- `stc_10`: 15
- `stc_19`: 15
- `sta_cdAuthority03`: 형태
- `stc_20`: 15
- `stc_04`: 5
- `stc_05`: 20
- `stc_00`: 15
- `stc_08`: 15
- `sta_cdAuthority`: 사원명
- `stc_11`: 15
- `stc_12`: 15
- `sta_cdJobres`: 사원코드
- `stc_13`: 15
- `stc_03`: 15
- `sta_dept`: 조직
- `stc_07`: 5
- `stc_14`: 20
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (6)
- **Edit** (2): edt_sawonNM, edt_sawonCD
- **Combo** (4): Combo00, Combo01, Combo04, Combo03

### Combo/Radio Options
- **Combo03** (Combo): 입사기간=입사일자 | 기준년월=기준년월

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 센터(팀) | 센터명 |  |
| 4 | 팀 | 팀명 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 입사일자 | 입사일자 |  |
| 8 | 연차 | 연차 |  |
| 9 | 직군 | 직군코드 |  |
| 10 | 직책명 | 직책명 |  |
| 11 | 기준년월 | 기준년월 | yyyy-MM |
| 12 | 기준급여 | 기준급여 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
