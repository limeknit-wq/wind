# Insaorg\EquipmentSaupdanPgm.xfdl

## API Calls (4)

**1. line 124** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 193** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 343** — callback: `fn_afterSearch_gbnDt`
- outDatasets: ds_gbnDt=ds_out_gbnDt

**4. line 452** — callback: `fn_afterSave2`
- inDatasets: ds_input=ds_in_list

## DTOs (Datasets)

### `ds_SY68_G2` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_YN` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| name | STRING | 256 |

### `ds_gbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_gbnDt` (3 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 10 |
| 명칭 | STRING | 100 |
| 구분 | STRING | 256 |

### `ds_gbnDt2` (3 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 10 |
| 명칭 | STRING | 100 |
| 구분 | STRING | 256 |

### `ds_in_list` (36 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 일련번호 | BIGDECIMAL | 20 |
| 구분 | STRING | 10 |
| 구분상세 | STRING | 10 |
| 구분상세2 | STRING | 256 |
| 항목 | STRING | 10 |
| 자산번호 | STRING | 20 |
| 구입년월 | STRING | 10 |
| 사용부서 | STRING | 20 |
| 사용사원코드 | STRING | 10 |
| 사용사원명 | STRING | 40 |
| 사용본부명 | STRING | 256 |
| 사용지점명 | STRING | 256 |
| 사용사업단 | STRING | 256 |
| 상태 | STRING | 10 |
| 담당사원코드 | STRING | 10 |
| 담당사원명 | STRING | 40 |
| 담당본부명 | STRING | 256 |
| 담당지점명 | STRING | 256 |
| 담당사업단 | STRING | 256 |
| 비고 | STRING | 200 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 23 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 23 |
| 보험사전산신청여부 | STRING | 256 |
| 보험사전산신청일자 | STRING | 256 |
| CHK | STRING | 256 |
| 요청주소_우편번호 | STRING | 256 |
| 요청주소_기본 | STRING | 256 |
| 요청주소_상세 | STRING | 256 |
| 변경주소_우편번호 | STRING | 256 |
| 변경주소_기본 | STRING | 256 |
| 변경주소_상세 | STRING | 256 |
| 요청담당자사원코드 | STRING | 256 |
| 요청담당자 | STRING | 256 |
| 요청담당자전화번호 | STRING | 256 |

### `ds_input` (9 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 10 |
| 구분상세 | STRING | 10 |
| 구분상세2 | STRING | 256 |
| 항목 | STRING | 10 |
| 점포코드 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 자산번호 | STRING | 256 |
| 상태 | STRING | 256 |

### `ds_list` (37 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | BIGDECIMAL | 20 |
| 구분 | STRING | 10 |
| 구분상세 | STRING | 10 |
| 구분상세2 | STRING | 10 |
| 항목 | STRING | 10 |
| 자산번호 | STRING | 20 |
| 구입년월 | STRING | 10 |
| 상태 | STRING | 10 |
| 사용부서 | STRING | 20 |
| 사용사업단 | STRING | 10 |
| 사용사원코드 | STRING | 10 |
| 사용본부명 | STRING | 80 |
| 사용지점명 | STRING | 80 |
| 사용사원명 | STRING | 40 |
| 비고 | STRING | 200 |
| 담당사원코드 | STRING | 10 |
| 담당본부명 | STRING | 80 |
| 담당지점명 | STRING | 80 |
| 담당사원명 | STRING | 40 |
| 담당사업단 | STRING | 10 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | STRING | 10 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | STRING | 10 |
| 요청담당자사원코드 | STRING | 10 |
| 요청담당자 | STRING | 50 |
| 요청담당자전화번호 | STRING | 50 |
| 요청주소_우편번호 | STRING | 6 |
| 요청주소_기본 | STRING | 150 |
| 요청주소_상세 | STRING | 150 |
| 변경주소_우편번호 | STRING | 6 |
| 변경주소_기본 | STRING | 150 |
| 변경주소_상세 | STRING | 150 |
| 보험사전산신청일자 | STRING | 8 |
| CHK | INT | 11 |
| 본사승인여부 | STRING | 1 |
| 본사승인일자 | STRING | 8 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (29)
- `sta_gbnDt00`: 구분상세2
- `stc_09`: 20
- `stc_35`: 10
- `stc_23`: 5
- `stc_04`: 10
- `sta_gbn`: 구분
- `stc_05`: 15
- `stc_10`: 15
- `sta_gbnDt`: 구분상세
- `stc_00`: 15
- `stc_13`: 15
- `stc_14`: 15
- `sta_item`: 항목
- `stc_15`: 15
- `sta_dept`: 조직
- `stc_07`: 20
- `stc_01`: 5
- `stc_02`: 20
- `stc_03`: 15
- `stc_06`: 5
- `Static00`: ※구분상세 항목은 사업단, 보험사 구분을 선택해야 활성화 됩니다.
- `sta_item00`: 자산번호
- `stc_08`: 15
- `sta_gbnDt01`: 상태
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `stc_01`: 15
- `stc_16`: 15
- `st_STitle`: 사업단(전산,비품) 관리

### Input Controls (6)
- **Edit** (1): edt_num
- **Combo** (4): cbo_gbnDt, cbo_item, cbo_gbnDt2, cbo_state
- **Radio** (1): rdo_gbn

### Combo/Radio Options
- **rdo_gbn** (Radio): 전체 | 사업단=사업단 | 보험사=보험사

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 구분 | 구분 |  |
| 2 | 구분상세 | 구분상세 |  |
| 3 | 구분상세2 | 구분상세2 |  |
| 4 | 항목 | 항목 |  |
| 5 | 자산번호 | 자산번호 |  |
| 6 | 구입년월 | 구입년월 | ####-## |
| 7 | 상태 | 상태 |  |
| 8 | 자산소속(사용자) | 사용본부명 |  |
| 8 | 본부 | 사용본부명 |  |
| 9 | 지점 | 사용지점명 |  |
| 10 | 사원코드 | 사용사원코드 |  |
| 11 | 사원명 | 사용사원명 |  |
| 13 | 비고 | 비고 |  |
| 14 | 비품담당자 | 담당사원코드 |  |
| 14 | 사원코드 | 담당사원코드 |  |
| 15 | 사원명 | 담당사원명 |  |
| 17 | 등록일자 | 등록일자 |  |
| 18 | 수정일자 | 수정일자 |  |
| 19 | 보험사 전산신청 | 요청담당자 |  |
| 19 | 요청담당자 | 요청담당자 |  |
| 20 | 요청담당자 전화번호 | 요청담당자전화번호 |  |
| 21 | 기본주소 | 요청주소_우편번호 |  |
| 21 | 우편번호 | 요청주소_우편번호 |  |
| 22 | 주소 | 요청주소_기본 |  |
| 23 | 상세주소 | 요청주소_상세 |  |
| 25 | 변경주소 | 변경주소_우편번호 |  |
| 25 | 우편번호 | 변경주소_우편번호 |  |
| 26 | 주소 | 변경주소_기본 |  |
| 27 | 상세주소 | 변경주소_상세 |  |
| 29 | 본사 | 본사승인상태 |  |
| 29 | 승인여부 | 본사승인상태 |  |
| 30 | 승인일자 | 본사승인일자 |  |
|  | NO | CHK |  |

**`exGrid00` (format=`underOrg`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 구분상세 | 구분상세 |  |
| 2 | 구분상세2 | 구분상세2 |  |
| 3 | 항목 | 항목 |  |
| 4 | 자산번호 | 자산번호 |  |
| 5 | 구입년월 | 구입년월 | ####-## |
| 6 | 상태 | 상태 |  |
| 7 | 자산소속(사용자) | 사용본부명 |  |
| 7 | 본부 | 사용본부명 |  |
| 8 | 지점 | 사용지점명 |  |
| 9 | 사원코드 | 사용사원코드 |  |
| 10 | 사원명 | 사용사원명 |  |
| 12 | 비고 | 비고 |  |
| 13 | 비품담당자 | 담당사원코드 |  |
| 13 | 사원코드 | 담당사원코드 |  |
| 14 | 사원명 | 담당사원명 |  |
| 16 | 등록일자 | 등록일자 |  |
| 17 | 수정일자 | 수정일자 |  |
| 18 | 보험사 전산신청 | 요청담당자 |  |
| 18 | 요청담당자 | 요청담당자 |  |
| 19 | 요청담당자 전화번호 | 요청담당자전화번호 |  |
| 20 | 기본주소 | 요청주소_우편번호 |  |
| 20 | 우편번호 | 요청주소_우편번호 |  |
| 21 | 주소 | 요청주소_기본 |  |
| 22 | 상세주소 | 요청주소_상세 |  |
| 24 | 변경주소 | 변경주소_우편번호 |  |
| 24 | 우편번호 | 변경주소_우편번호 |  |
| 25 | 주소 | 변경주소_기본 |  |
| 26 | 상세주소 | 변경주소_상세 |  |
| 28 | 본사 | 본사승인상태 |  |
| 28 | 승인여부 | 본사승인상태 |  |
| 29 | 승인일자 | 본사승인일자 |  |
|  | 구분 | 구분 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 구분상세 | 구분상세 |  |
| 2 | 구분상세2 | 구분상세2 |  |
| 3 | 항목 | 항목 |  |
| 4 | 자산번호 | 자산번호 |  |
| 5 | 구입년월 | 구입년월 | ####-## |
| 6 | 상태 | 상태 |  |
| 7 | 자산소속(사용자) | 사용본부명 |  |
| 7 | 본부 | 사용본부명 |  |
| 8 | 지점 | 사용지점명 |  |
| 9 | 사원코드 | 사용사원코드 |  |
| 10 | 사원명 | 사용사원명 |  |
| 11 | 비고 | 비고 |  |
| 12 | 비품담당자 | 담당사원코드 |  |
| 12 | 사원코드 | 담당사원코드 |  |
| 13 | 사원명 | 담당사원명 |  |
| 14 | 등록일자 | 등록일자 |  |
| 15 | 수정일자 | 수정일자 |  |
| 16 | 보험사 전산신청 | 요청담당자 |  |
| 16 | 요청담당자 | 요청담당자 |  |
| 17 | 요청담당자 전화번호 | 요청담당자전화번호 |  |
| 18 | 기본주소 | 요청주소_우편번호 |  |
| 18 | 우편번호 | 요청주소_우편번호 |  |
| 19 | 주소 | 요청주소_기본 |  |
| 20 | 상세주소 | 요청주소_상세 |  |
| 21 | 변경주소 | 변경주소_우편번호 |  |
| 21 | 우편번호 | 변경주소_우편번호 |  |
| 22 | 주소 | 변경주소_기본 |  |
| 23 | 상세주소 | 변경주소_상세 |  |
| 24 | 보험사
 신청여부 | 보험사전산신청여부 |  |
|  | 구분 | 구분 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_03`: **보험사 전산신청** → `Button00_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[business]** `ds_list.rowcount == 0) return; var nRow = ds_list.rowposition; var SendYN = ds_l` → 승인완료된 건은 삭제할 수 없습니다.
