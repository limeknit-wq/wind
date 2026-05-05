# Company\HeadOfficeSynthesizeAnalysis.xfdl

## API Calls (1)

**1. line 40** — callback: `fn_afterSearch`
- args: `"점포코드="+sDeptCd+" 업적년월="+sYYMM`
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_list` (17 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| NO | STRING | 10000 |
| 점포코드 | STRING | 10 |
| 본부 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사 | STRING | 10 |
| 지사명 | STRING | 50 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 50 |
| 순서 | BIGDECIMAL | 20 |
| 레벨 | INT | 11 |
| 월말등록설계사 | INT | 11 |
| 신규등록설계사 | INT | 11 |
| 기준설계사 | INT | 11 |
| 비가동설계사 | INT | 11 |
| 가동전환설계사 | INT | 11 |
| 설계사가동율 | BIGDECIMAL | 20 |

## UI Components

### Labels (11)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_23`: 5
- `stc_04`: 10
- `sta_state`: 업적년월
- `stc_00`: 15
- `stc_02`: 15
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | 업적년월 | yyyy-MM |
| 2 | 소속 | NO |  |
| 2 | NO | NO |  |
| 3 | 본부 | 본부명 |  |
| 4 | 지사 | 지사명 |  |
| 5 | 지점 | 지점명 |  |
| 6 | 월말등록
 설계사
 (A) | 월말등록설계사 |  |
| 7 | 신규등록
 설계사
 (B) | 신규등록설계사 |  |
| 8 | 기준설계사
 (C=A-B) | 기준설계사 |  |
| 9 | 비가동
 설계사
 (D) | 비가동설계사 |  |
| 10 | 가동전환
 설계사 | 가동전환설계사 |  |
| 11 | 설계사가동율
 (E=((C-D)/C)*100) | 설계사가동율 | 0.00 |
|  | NO | (expr) |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **자료생성** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
