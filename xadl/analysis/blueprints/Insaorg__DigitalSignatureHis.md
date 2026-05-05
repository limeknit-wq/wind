# Insaorg\DigitalSignatureHis.xfdl

## API Calls (2)

**1. line 88** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 226** — callback: `fn_afterSaveSendSMS`
- inDatasets: ds_input=ds_input_sms:U

## DTOs (Datasets)

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 서명일자F | STRING | 256 |
| 서명일자T | STRING | 256 |
| 사원코드 | STRING | 256 |
| 서명완료여부 | STRING | 256 |

### `ds_input_sms` (2 cols)

| Column | Type | Size |
|---|---|---|
| TX_SEQ_NO | STRING | 256 |
| 발송구분 | STRING | 256 |

### `ds_list` (21 cols)

| Column | Type | Size |
|---|---|---|
| TX_SEQ_NO | STRING | 25 |
| 사원코드 | STRING | 15 |
| 사업단코드 | STRING | 256 |
| 처리일자 | STRING | 8 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 사원명 | STRING | 40 |
| 직급 | STRING | 100 |
| 대상자구분 | STRING | 20 |
| 본인인증구분 | STRING | 10 |
| 카드번호 | STRING | 30 |
| 카드사구분 | STRING | 10 |
| 전자서명_등록일시 | DATETIME | 23 |
| 전자서명_완료여부 | STRING | 1 |
| 진행상태 | STRING | 20 |
| 지점장사원코드 | STRING | 15 |
| 지점장명 | STRING | 40 |
| 등록일자 | DATETIME | 256 |

## UI Components

### Labels (18)
- `stc_40`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_11`: 20
- `stc_01`: 15
- `sta_recruitFP`: 사원
- `stc_04`: 5
- `stc_05`: 20
- `stc_06`: 15
- `sta_FP01`: 조직
- `sta_state`: 전자서명일자
- `stc_02`: 15
- `stc_07`: ※ 문자발송은 통신사 서버상태에 따라 최대 3시간까지 소요될 수 있습니다.
- `st_STitle`: 전자서명 이력관리
- `stc_00`: 10

### Input Controls (3)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm
- **CheckBox** (1): CheckBox00

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단명 | 사업단명 |  |
| 2 | 본부명 | 본부명 |  |
| 3 | 지점명 | 지점명 |  |
| 4 | 센터명 | 센터명 |  |
| 5 | 팀명 | 팀명 |  |
| 6 | 사원코드 | 사원코드 |  |
| 7 | 사원명 | 사원명 |  |
| 8 | 직급 | 직급 |  |
| 9 | 본인인증
 구분 | 본인인증구분 |  |
| 10 | 진행상태 | 진행상태 |  |
| 11 | 지점장명 | 지점장명 |  |
| 12 | 전자서명
 완료여부 | 전자서명_완료여부 |  |
| 13 | 전자서명등록일시 | 전자서명_등록일시 |  |
| 14 | 전자서명
 문자발송 | (expr) |  |
| 15 | 필수첨부파일
 문자발송 | 문자발송 |  |
| 16 | 계약서
 발행여부 | 계약서_발행여부 |  |
| 17 | 계약서발행일시 | 계약서_발행일시 |  |
| 18 | 위촉계약서
 PDF생성 | (expr) |  |
| 19 | 위촉계약서
 출력 | (expr) |  |
| 20 | 작업일시 | 등록일자 |  |
|  | 처리일자 | 처리일자 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `Button03`: **CSV** → `div_search_Button03_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
