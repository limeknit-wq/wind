# Company\CustomerSMS_Search.xfdl

## API Calls (1)

**1. line 94** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 발송일자시작 | STRING | 8 |
| 발송일자종료 | STRING | 8 |
| 발송인내용구분 | STRING | 6 |
| 발송인내용 | STRING | 2000 |

### `ds_list` (13 cols)

| Column | Type | Size |
|---|---|---|
| 발신사원코드 | STRING | 10 |
| 발신사원명 | STRING | 40 |
| 고객사발송요청코드 | STRING | 100 |
| 문자종류 | STRING | 1 |
| 문자종류명 | STRING | 256 |
| 전송일자 | STRING | 8 |
| 전송시간 | STRING | 256 |
| 메시지 | STRING | 2000 |
| 미전송건수 | INT | 256 |
| 전송건수 | INT | 256 |
| 성공건수 | INT | 256 |
| 실패건수 | INT | 256 |
| 정산금액 | BIGDECIMAL | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (12)
- `stc_15`: 10
- `stc_35`: 10
- `stc_01`: 20
- `stc_08`: 15
- `sta_FP`: 발송일자
- `stc_02`: 15
- `stc_17`: 15
- `stc_40`: 15
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `Static02`: 문자발송 내역
- `Static00`: ※ 수신이 완료된 후 전송건수에 반영됩니다. (1~2분 후 재조회 하세요.)

### Input Controls (2)
- **Edit** (1): edt_pNamePhone
- **Combo** (1): Combo01

### Combo/Radio Options
- **Combo01** (Combo): 전체 | 발송인=발송인 | 내용=내용

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 발송시간 | 전송시간 | yyyy-MM-dd HH:mm |
| 2 | 사원코드 | 발신사원코드 |  |
| 3 | 이름 | 발신사원명 |  |
| 4 | 내용 | (expr) |  |
| 5 | 전체 | 전송건수 |  |
| 6 | 대기 | 미전송건수 |  |
| 7 | 성공 | 성공건수 |  |
| 8 | 실패 | 실패건수 |  |
|  | No | (expr) |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
