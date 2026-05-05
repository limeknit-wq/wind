# Insaorg\InsureComputerSystemReq.xfdl

## API Calls (4)

**1. line 94** — callback: `fn_afterSearch`
- args: `MOD=S`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 171** — callback: `fn_afterSave`
- args: `작업구분=U`
- inDatasets: ds_input=ds_list:U

**3. line 519** — callback: `fn_afterSave`
- inDatasets: ds_in_file=ds_in_file:U

**4. line 574** — callback: `fn_afterSave`
- args: `작업구분=승인`
- inDatasets: ds_input=ds_in_ok

## DTOs (Datasets)

### `ds_in_file` (3 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 20 |
| 첨부파일명 | STRING | 256 |
| 첨부파일경로 | STRING | 256 |

### `ds_in_ok` (27 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CHK | INT | 255 |
| 일련번호 | STRING | 255 |
| 사업단신청_일련번호 | STRING | 255 |
| 사용사업단명 | STRING | 255 |
| 사용본부명 | STRING | 255 |
| 사용지점명 | STRING | 255 |
| 요청형태 | STRING | 255 |
| 요청담당자 | STRING | 255 |
| 보험사코드 | STRING | 255 |
| 신청일자 | STRING | 255 |
| 요청담당자전화번호 | STRING | 255 |
| 요청주소_우편번호 | STRING | 255 |
| 요청주소_기본 | STRING | 255 |
| 요청주소_상세 | STRING | 255 |
| 변경주소_우편번호 | STRING | 255 |
| 변경주소_기본 | STRING | 255 |
| 변경주소_상세 | STRING | 255 |
| 항목 | STRING | 255 |
| 자산번호 | STRING | 255 |
| 첨부파일명 | STRING | 255 |
| 첨부파일경로 | STRING | 255 |
| 보험사수신인 | STRING | 255 |
| 보험사연락처 | STRING | 255 |
| 보험사FAX | STRING | 255 |
| 비고 | STRING | 255 |
| 승인상태 | STRING | 255 |
| 승인일자 | STRING | 255 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 20 |
| 요청형태 | STRING | 2 |
| 시작일자 | STRING | 16 |
| 종료일자 | STRING | 16 |

### `ds_list` (27 cols)

| Column | Type | Size |
|---|---|---|
| CHK | INT | 255 |
| 일련번호 | STRING | 255 |
| 사업단신청_일련번호 | STRING | 255 |
| 사용사업단명 | STRING | 255 |
| 사용본부명 | STRING | 255 |
| 사용지점명 | STRING | 255 |
| 요청형태 | STRING | 255 |
| 요청담당자 | STRING | 255 |
| 보험사코드 | STRING | 255 |
| 신청일자 | STRING | 255 |
| 요청담당자전화번호 | STRING | 255 |
| 요청주소_우편번호 | STRING | 255 |
| 요청주소_기본 | STRING | 255 |
| 요청주소_상세 | STRING | 255 |
| 변경주소_우편번호 | STRING | 255 |
| 변경주소_기본 | STRING | 255 |
| 변경주소_상세 | STRING | 255 |
| 항목 | STRING | 255 |
| 자산번호 | STRING | 255 |
| 첨부파일명 | STRING | 255 |
| 첨부파일경로 | STRING | 255 |
| 보험사수신인 | STRING | 255 |
| 보험사연락처 | STRING | 255 |
| 보험사FAX | STRING | 255 |
| 비고 | STRING | 255 |
| 승인상태 | STRING | 255 |
| 승인일자 | STRING | 255 |

### `ds_yn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

## UI Components

### Labels (16)
- `stc_40`: 15
- `st_STitle`: 신청현황
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_04`: 10
- `stc_23`: 5
- `sta_FP`: 요청형태
- `stc_05`: 15
- `stc_01`: 15
- `sta_dept00`: 신청일
- `stc_02`: 15
- `stc_16`: 15

### Input Controls (1)
- **Combo** (1): cbo_state

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | 사용사업단명 |  |
| 2 | 본부 | 사용본부명 |  |
| 3 | 지점 | 사용지점명 |  |
| 4 | 요청형태 | 요청형태 |  |
| 5 | 요청담당자 | 요청담당자 |  |
| 6 | 보험사 | 보험사코드 |  |
| 7 | 신청일 | 신청일자 |  |
| 8 | 요청담당자전화번호 | 요청담당자전화번호 |  |
| 9 | 기본주소 | 요청주소_우편번호 |  |
| 9 | 우편번호 | 요청주소_우편번호 |  |
| 10 | 주소 | 요청주소_기본 |  |
| 11 | 주소상세 | 요청주소_상세 |  |
| 12 |  |  |  |
| 13 | 변경주소 | 변경주소_우편번호 |  |
| 13 | 우편번호 | 변경주소_우편번호 |  |
| 14 | 주소 | 변경주소_기본 |  |
| 15 | 상세주소 | 변경주소_상세 |  |
| 16 |  |  |  |
| 17 | 전산장비 | 항목 |  |
| 18 | 자산번호 | 자산번호 |  |
| 19 | 공문첨부 | 첨부파일명 |  |
| 23 | 보험사수신인 | 보험사수신인 |  |
| 24 | 보험사연락처 | 보험사연락처 |  |
| 25 | 보험사FAX | 보험사FAX |  |
| 26 | 비고 | 비고 |  |
| 27 | 승인여부 | 승인상태 |  |
| 28 | 승인일자 | 승인일자 |  |
|  |  | CHK |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 사용본부명 |  |
| 2 | 지점 | 사용지점명 |  |
| 3 | 요청형태 | 요청형태 |  |
| 4 | 요청담당자 | 요청담당자 |  |
| 5 | 보험사 | 보험사 |  |
| 6 | 신청일 | 신청일자 |  |
| 7 | 요청담당자전화번호 | 요청담당자전화번호 |  |
| 8 | 기본주소 | 요청주소_우편번호 |  |
| 8 | 우편번호 | 요청주소_우편번호 |  |
| 9 | 주소 | 요청주소_기본 |  |
| 10 | 주소상세 | 요청주소_상세 |  |
| 11 | 변경주소 | 변경주소_우편번호 |  |
| 11 | 우편번호 | 변경주소_우편번호 |  |
| 12 | 주소 | 변경주소_기본 |  |
| 13 | 상세주소 | 변경주소_상세 |  |
| 14 | 전산장비 | 전산장비 |  |
| 15 | 자산번호 | 자산번호 |  |
| 16 | 공문첨부 | 첨부파일명 |  |
| 17 | 보험사수신인 | 보험사수신인 |  |
| 18 | 보험사연락처 | 보험사연락처 |  |
| 19 | 보험사FAX | 보험사FAX |  |
| 20 | 비고 | 비고 |  |
| 21 | 승인여부 | 승인여부 |  |
|  | 사업단 | 사용사업단명 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `fn_delete`
- `btn_03`: **승인 저장** → `Button00_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (6)

- **[business]** `ds_list.rowcount == 0) return; var nRow = ds_list.rowposition; var SendYN = ds_l` → 승인완료된 건은 삭제할 수 없습니다.
- **[required]** `!Base.isEmpty(fileNm)` → 기존 첨부파일 삭제 후 진행하세요.
- **[business]** `okYn == '승인완료' && tooltipStr <> '다운' && (tooltipStr == "업로드" \|\| tooltipStr == "삭` → 승인완료건은 수정이 불가합니다.
- **[business]** `rowType == Dataset.ROWTYPE_INSERT && (tooltipStr == "업로드" \|\| tooltipStr == "삭제" ` → 신규 건은 저장 후 가능합니다.
- **[required]** `!Base.isEmpty(fileNm)` → 기존 첨부파일 삭제 후 등록하세요.
- **[required]** `!Base.isEmpty(fileNm)` → 파일 첨부시 바로 등록 됩니다.
