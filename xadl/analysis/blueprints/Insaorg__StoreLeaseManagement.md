# Insaorg\StoreLeaseManagement.xfdl

## API Calls (4)

**1. line 94** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 109** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list_tab=ds_output

**3. line 160** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**4. line 197** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list_tab:U

## DTOs (Datasets)

### `ds_YN` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| name | STRING | 256 |

### `ds_genDate` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종집계년월 | STRING | 256 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 산출년월 | STRING | 256 |

### `ds_list` (26 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 지점장명 | STRING | 256 |
| 보증금 | STRING | 256 |
| 임차료 | BIGDECIMAL | 256 |
| 정액관리비 | STRING | 256 |
| 계약시작일 | STRING | 256 |
| 계약종료일 | STRING | 256 |
| 채권보전 | STRING | 256 |
| 계약면적 | STRING | 256 |
| 전용면적 | STRING | 256 |
| 소속설계사수 | STRING | 256 |
| 건물명 | STRING | 256 |
| 주소 | STRING | 256 |
| 임대인 | STRING | 256 |
| 첨부파일명 | STRING | 256 |
| 첨부파일경로 | STRING | 256 |
| 비고 | STRING | 256 |
| 대출유무 | STRING | 256 |
| 대출일 | STRING | 256 |
| 대출금 | STRING | 256 |
| 대출갱신일 | STRING | 256 |
| 대출상환일 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 일련번호 | STRING | 256 |

### `ds_list_tab` (10 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 사업단_점포코드 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 총임차보증금 | STRING | 256 |
| 총대출한도 | STRING | 256 |
| 총대출금 | STRING | 256 |
| 대출가능잔액 | STRING | 256 |
| 총임차건수 | STRING | 256 |
| 비고 | STRING | 256 |
| 산출년월 | STRING | 256 |

## UI Components

### Labels (22)
- `sta_cdJobres00`: 계약기간
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_03`: 15
- `stc_01`: 20
- `stc_10`: 15
- `stc_02`: 15
- `stc_01`: 10
- `stc_00`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_03`: 15
- `st_STitle`: 지점임차관리
- `stc_01`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_03`: 15
- `stc_00`: 10
- `st_STitle`: 임차보증통계
- `stc_01`: 15

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 총임차보증금 |  |
| 1 | 총임차보증금 | 총임차보증금 |  |
| 2 | 지점명 | 총대출한도 |  |
| 2 | 총대출한도 | 총대출한도 |  |
| 3 | 총대출금 | 총대출금 |  |
| 4 | 지점장명 | 대출가능잔액 |  |
| 4 | 대출가능잔액 | 대출가능잔액 |  |
| 5 | 보증금 | 총임차건수 |  |
| 5 | 총임차건수 | 총임차건수 |  |
| 6 | 임차료 | 비고 |  |
| 6 | 비고 | 비고 |  |
| 7 | 정액관리비 | 정액관리비 |  |
| 8 | 계약기간 | 계약시작일 |  |
| 8 | 계약시작일 | 계약시작일 |  |
| 9 | 계약종료일 | 계약종료일 |  |
| 10 | 채권보전 | 채권보전 |  |
| 11 | 계약면적(평) | 계약면적 |  |
| 12 | 전용면적 | 전용면적 |  |
| 13 | 소속
 설계사수 | 소속설계사수 |  |
| 14 | 건물명 | 건물명 |  |
| 15 | 주소 | 주소 |  |
| 16 | 임대인 | 임대인 |  |
| 17 | 임차서류첨부 | 첨부파일명 |  |
| 21 | 비고 | 비고 |  |
| 22 | 대출유무 | 대출유무 |  |
| 23 | 대출일 | 대출일 |  |
| 24 | 대출금 | 대출금 |  |
| 25 | 대출갱신일 | 대출갱신일 |  |
| 26 | 대출상환일 | 대출상환일 |  |
|  | 사업단명 | 사업단명 |  |
|  | 사업단명 | 사업단명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 본부명 |  |
| 2 | 지점명 | 지점명 |  |
| 3 | 지점장명 | 지점장명 |  |
| 4 | 보증금 | 보증금 |  |
| 5 | 임차료 | 임차료 |  |
| 6 | 정액관리비 | 정액관리비 |  |
| 7 | 계약기간 | 계약시작일 |  |
| 7 | 계약시작일 | 계약시작일 |  |
| 8 | 계약종료일 | 계약종료일 |  |
| 9 | 채권보전 | 채권보전 |  |
| 10 | 계약면적(평) | 계약면적 |  |
| 11 | 전용면적 | 전용면적 |  |
| 12 | 소속
 설계사수 | 소속설계사수 |  |
| 13 | 건물명 | 건물명 |  |
| 14 | 주소 | 주소 |  |
| 15 | 임대인 | 임대인 |  |
| 16 | 임차서류첨부 | 첨부파일명 |  |
| 17 | 비고 | 비고 |  |
| 18 | 대출유무 | 대출유무 |  |
| 19 | 대출일 | 대출일 |  |
| 20 | 대출금 | 대출금 |  |
| 21 | 대출갱신일 | 대출갱신일 |  |
| 22 | 대출상환일 | 대출상환일 |  |
|  | 사업단명 | 사업단명 |  |

### Buttons (8)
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
