# Pay\PayDistributeS.xfdl

## API Calls (1)

**1. line 90** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_code` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 10 |
| 코드명 | STRING | 50 |

### `ds_input` (9 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작지급년월 | STRING | 6 |
| 종료지급년월 | STRING | 6 |
| 조회구분 | STRING | 50 |
| 점포코드 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 구분 | STRING | 10 |
| 상이자료조회 | STRING | 1 |
| 작업자 | STRING | 10 |

### `ds_list` (31 cols)

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 6 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 분급대상자사원코드 | STRING | 10 |
| 분급대상자사원명 | STRING | 50 |
| 직책코드 | STRING | 10 |
| 직책명 | STRING | 50 |
| 직급코드 | STRING | 10 |
| 직급명 | STRING | 50 |
| 직책변경일자 | STRING | 10 |
| 위촉일자 | STRING | 10 |
| 해촉일자 | STRING | 10 |
| 위촉차월수 | INT | 10 |
| 해촉차월수 | INT | 10 |
| 구분 | STRING | 50 |
| PBI | BIGDECIMAL | 256 |
| TA | BIGDECIMAL | 256 |
| MB | BIGDECIMAL | 256 |
| MP오버라이드 | BIGDECIMAL | 256 |
| 타생보TA | BIGDECIMAL | 256 |
| 타생보MB | BIGDECIMAL | 256 |
| 타생보MP오버라이드 | BIGDECIMAL | 256 |
| 본부코드 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사코드 | STRING | 10 |
| 지사명 | STRING | 50 |
| 지점코드 | STRING | 10 |
| 지점명 | STRING | 50 |
| 팀코드 | STRING | 10 |
| 팀명 | STRING | 50 |
| 구분 | STRING | 50 |

## UI Components

### Labels (17)
- `stc_40`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_05`: 15
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 지급년월
- `sta_sw`: 분급사원
- `stc_04`: 15
- `stc_05`: 15
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_02`: 15
- `st_STitle`: 조직 및 직책 기준년월 : 지급년월(종료년월) 기준

### Input Controls (3)
- **Edit** (2): edt_sw_cd, edt_sw_nm
- **CheckBox** (1): chk_jeGbn

### UI ↔ Dataset Bindings (3)
- `div_search.edt_sw_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_sw_nm.value` ↔ `ds_input.사원명`
- `chk_jeGbn.value` ↔ `ds_input.재직여부`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 본부명 |  |
| 2 | 지점명 | 지점명 |  |
| 3 | 팀명 | 팀명 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 직책 | 직책명 |  |
| 7 | 분급대상
 사원코드 | 분급대상자사원코드 |  |
| 8 | 분급대상
 사원명 | 분급대상자사원명 |  |
| 9 | 구분 | 구분 |  |
| 10 | PB I | PBI |  |
| 11 | TA | TA |  |
| 12 | MB | MB |  |
| 13 | MP
 Override | MP오버라이드 |  |
| 14 | 타생보
 TA | 타생보TA |  |
| 15 | 타생보
 MB | 타생보MB |  |
| 16 | 타생보MP
 Override | 타생보MP오버라이드 |  |
|  | 지급년월 | 지급년월 |  |

### Buttons (10)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initSw`: **..** → `div_search_btn_initSw_onclick`
- `btn_prev2M`: **전전월** → `div_search_btn_prev2M_onclick`
- `btn_prevM`: **전월** → `div_search_btn_prevM_onclick`
- `btn_thisM`: **당월** → `div_search_btn_thisM_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
