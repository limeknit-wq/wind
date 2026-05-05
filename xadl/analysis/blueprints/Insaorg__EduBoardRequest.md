# Insaorg\EduBoardRequest.xfdl

## API Calls (4)

**1. line 133** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 207** — callback: `fn_afterSave`
- args: ` `
- inDatasets: ds_input=ds_list:U

**3. line 234** — callback: `fn_afterSaveUser`
- args: `"NO_REGIST="+fv_NO_EMP`
- inDatasets: ds_input=ds_detail:U

**4. line 452** — callback: `fn_afterSearchUser`
- inDatasets: ds_input=ds_input
- outDatasets: ds_detail=ds_output

## DTOs (Datasets)

### `_ds_TF` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `_ds_TFZ` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `_ds_dept` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_YN` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_detail` (11 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 교육과정일련번호 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |
| 이수확인파일명 | STRING | 256 |
| 이수확인파일경로 | STRING | 256 |
| 교육이수여부 | STRING | 256 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 255 |
| 조회시작일 | STRING | 256 |
| 조회종료일 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 교육과정일련번호 | STRING | 256 |

### `ds_list` (11 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | INT | 256 |
| 교육과정명 | STRING | 256 |
| 교육유형 | STRING | 256 |
| 교육대상 | STRING | 256 |
| 교육시작일 | STRING | 256 |
| 교육종료일 | STRING | 256 |
| 시작시간 | STRING | 256 |
| 종료시간 | STRING | 256 |
| 교육시간 | STRING | 256 |
| 교육강사 | STRING | 256 |
| 비고 | STRING | 256 |

## UI Components

### Labels (19)
- `stc_40`: 15
- `st_STitle`: 교육일정 리스트
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_01`: 10
- `sta_dept00`: 교육일자
- `stc_03`: 15
- `stc_04`: 20
- `stc_11`: 15
- `sta_recruitFP`: 사원
- `stc_02`: 15
- `stc_23`: 5
- `st_STitle00`: 이수자 정보
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_01`: 3

### Input Controls (2)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 교육유형 | 교육유형 |  |
| 2 | 교육대상 | 교육대상 |  |
| 3 | 교육일정 | 교육시작일 |  |
| 3 | 교육시작일 | 교육시작일 |  |
| 4 | 교육종료일 | 교육종료일 |  |
| 5 | 시작시간 | 시작시간 | ##:## |
| 6 | 종료시간 | 종료시간 | ##:## |
| 7 | 교육시간 | 교육시간 |  |
| 8 | 교육강사 | 교육강사 |  |
| 9 | 비고 | 비고 |  |
|  | 교육과정명 | 교육과정명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점명 | 지점명 |  |
| 2 | 모집인코드 | 사원코드 |  |
| 3 | 위촉일자 | 위촉일자 |  |
| 4 | 성명 | 사원명 |  |
| 6 | 직책 | 직책 |  |
| 7 | 이수여부 | 교육이수여부 |  |
| 8 | 교육이수 확인서 | 이수확인파일명 |  |
| 8 | 파일명 | 이수확인파일명 |  |
| 9 | 등록 | 첨부 |  |
|  | 이수자 | 본부명 |  |
|  | 본부명 | 본부명 |  |

### Buttons (12)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_01`: **행추가** → `fn_new_detail`
- `btn_02`: **행삭제** → `fn_new_detail`
- `btn_03`: **행추가** → `fn_new_detail`
- `btn_04`: **행삭제** → `fn_new_detail`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[range]** `ds_detail.rowcount > 0` → 교육 신청건이 있으면, 삭제 할수 없습니다 !
- **[business]** `ds_list.rowcount == 0` → 대상교육이 하나도 없습니다.
