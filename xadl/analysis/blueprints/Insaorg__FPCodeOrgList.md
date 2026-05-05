# Insaorg\FPCodeOrgList.xfdl

## API Calls (1)

**1. line 105** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_gbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 구분 | STRING | 256 |

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 사원코드 | STRING | 15 |
| 사원명 | STRING | 15 |
| 신구구분 | STRING | 15 |
| 사용인코드 | STRING | 30 |
| 보험사코드 | STRING | 10 |
| 재직구분명 | STRING | 10 |

### `ds_list` (15 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 지점명 | STRING | 10 |
| 팀명 | STRING | 256 |
| 사원명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 사용인코드 | STRING | 20 |
| 정산점포코드 | STRING | 10 |
| 점포명 | STRING | 50 |
| 위촉일자 | STRING | 8 |
| 해촉일자 | STRING | 8 |
| 비고 | STRING | 256 |
| 재직구분명 | STRING | 256 |
| 신구구분 | STRING | 256 |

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

### Labels (27)
- `st_STitle`: 사용인코드 리스트
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_40`: 15
- `sta_state`: 사용인코드
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_04`: 10
- `stc_02`: 15
- `sta_recruitFP`: 사원코드
- `stc_01`: 15
- `stc_05`: 15
- `sta_recruitFP00`: 사원명
- `stc_06`: 15
- `sta_recruitFP01`: 재직구분
- `sta_recruitFP02`: 보험사
- `stc_07`: 15
- `sta_recruitFP03`: 코드구분
- `stc_08`: 5
- `stc_10`: 15
- `stc_11`: 15
- `stc_12`: 15
- `stc_14`: 15
- `stc_15`: 15

### Input Controls (6)
- **Edit** (3): edt_FPcd, edt_SawonCd, edt_SawonNm
- **Combo** (2): Combo00, cbo_insure
- **Radio** (1): rdo_codeGbn

### Combo/Radio Options
- **Combo00** (Combo): - 전체 - | 01=재직(위촉자) | 02=퇴직(해촉자)
- **cbo_insure** (Combo): -전체-
- **rdo_codeGbn** (Radio): 전체 | B=신코드(위촉코드) | A=구코드(해촉코드)

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 성명 | 사원명 |  |
| 2 | 재직 | 재직구분명 |  |
| 3 | 보험사 | 보험사명 |  |
| 4 | 사용인코드 | 사용인코드 |  |
| 5 | 위촉일자 | 위촉일자 |  |
| 6 | 해촉일자 | 해촉일자 |  |
| 7 | 사업단 | 사업단명 |  |
| 8 | 본부 | 본부명 |  |
| 9 | 지점 | 지점명 |  |
| 10 | 센터 | 센터명 |  |
| 11 | 팀 | 팀명 |  |
| 12 | 신구구분 | 신구구분 |  |
|  | 사번 | 사원코드 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `Button03`: **CSV** → `div_search_Button03_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
