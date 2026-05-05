# Contract\ContractDel.xfdl

## API Calls (6)

**1. line 91** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 113** — callback: `fn_afterSearchTab2`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list_tab2=ds_output

**3. line 139** — callback: `fn_afterSearchDetail`
- args: `"작업일자="+sDate
		 +" 보험사코드="+isCode`
- outDatasets: ds_detail=ds_output

**4. line 185** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**5. line 410** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**6. line 468** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_detail` (4 cols)

| Column | Type | Size |
|---|---|---|
| 작업일자 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약삭제여부 | STRING | 256 |

### `ds_excel` (2 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |

### `ds_excel_cause` (2 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |
| CD_CODE | STRING | 256 |

### `ds_excel_up` (2 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 작업일자 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 삭제여부 | STRING | 256 |

### `ds_list` (21 cols)

| Column | Type | Size |
|---|---|---|
| 작업일자 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약삭제여부 | STRING | 256 |
| 계약존재여부 | STRING | 256 |
| 매칭계약_수금사원코드 | STRING | 256 |
| 수금사원 | STRING | 256 |
| 매칭계약_모집사원코드 | STRING | 256 |
| 모집사원 | STRING | 256 |
| 매칭계약_계약자 | STRING | 256 |
| 매칭계약_계약일자 | STRING | 256 |
| 매칭계약_납입보험료 | STRING | 256 |
| 매칭계약_상품명 | STRING | 256 |
| 매칭계약_계약상태 | STRING | 256 |
| 매칭계약_납입회차 | STRING | 256 |
| 매칭계약_최종납입월도 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 등록일자 | STRING | 256 |
| CHK | STRING | 1 |
| 일련번호 | STRING | 256 |

### `ds_list_tab2` (4 cols)

| Column | Type | Size |
|---|---|---|
| 작업일자 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 업로드건수 | STRING | 256 |
| 삭제건수 | STRING | 256 |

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

### Labels (32)
- `stc_40`: 15
- `stc_15`: 10
- `stc_23`: 5
- `st_STitle`: 업로드건수
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `stc_40`: 15
- `stc_00`: 15
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `stc_40`: 15
- `st_STitle`: 작업이력
- `stc_15`: 10
- `stc_00`: 15
- `st_STitle00`: 이력상세
- `stc_01`: 10
- `sta_gridListCnt01`: [총 <b v='true'>0</b> 건]
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_23`: 5
- `stc_01`: 20
- `stc_00`: 15
- `stc_08`: 15
- `sta_date`: 작업일자
- `sta_date00`: 조회일자
- `stc_02`: 15
- `sta_date01`: 삭제옵션
- `stc_03`: 15
- `stc_04`: 15
- `sta_date02`: 삭제여부
- `sta_date`: 보험사
- `stc_02`: 15

### Input Controls (3)
- **Combo** (1): cbo_YN00
- **Radio** (2): Radio00, Radio01

### Combo/Radio Options
- **Radio00** (Radio): 0=전체 | 1=신계약 | 2=보유계약
- **Radio01** (Radio): 전체 | N=미삭제 | Y=삭제완료

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 작업일자 | 보험사코드 |  |
| 1 | 보험사 | 보험사코드 |  |
| 2 | 보험사 | 업로드건수 |  |
| 2 | 업로드건수 | 업로드건수 |  |
| 3 | 증권번호 | 삭제건수 |  |
| 3 | 삭제건수 | 삭제건수 |  |
| 4 | 삭제여부 | 계약삭제여부 |  |
| 5 | 기존계약존재여부 | 계약존재여부 |  |
| 6 | 수금사원코드 | 매칭계약_수금사원코드 |  |
| 7 | 수금사원 | 수금사원 |  |
| 8 | 모집사원코드 | 매칭계약_모집사원코드 |  |
| 9 | 모집사원 | 모집사원 |  |
| 10 | 계약자 | 매칭계약_계약자 |  |
| 11 | 계약일자 | 매칭계약_계약일자 |  |
| 12 | 납입보험료 | 매칭계약_납입보험료 |  |
| 13 | 삼품명 | 매칭계약_상품명 |  |
| 14 | 계약상태 | 매칭계약_계약상태 |  |
| 15 | 최종납입월도 | 매칭계약_최종납입월도 |  |
|  |  | 작업일자 |  |
|  | 작업일자 | 작업일자 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 증권번호 | 증권번호 |  |
|  | 보험사 | 보험사코드 |  |

**`exGrid03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 보험사명 | NM_CODE |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사 | 보험사코드 |  |
| 1 | 보험사 | 보험사코드 |  |
| 2 | 증권번호 | 증권번호 |  |
| 2 | 증권번호 | 증권번호 |  |
| 3 | 삭제여부 | 계약삭제여부 |  |
| 3 | 기존삭제여부 | 계약삭제여부 |  |
| 4 | 기존계약존재여부 | 계약존재여부 |  |
| 5 | 수금사원코드 | 매칭계약_수금사원코드 |  |
| 6 | 수금사원 | 수금사원 |  |
| 7 | 모집사원코드 | 매칭계약_모집사원코드 |  |
| 8 | 모집사원 | 모집사원 |  |
| 9 | 계약자 | 계약자 |  |
| 10 | 계약일자 | 매칭계약_계약일자 |  |
| 11 | 납입보험료 | 매칭계약_납입보험료 |  |
| 12 | 삼품명 | 매칭계약_상품명 |  |
| 13 | 계약상태 | 매칭계약_계약상태 |  |
| 14 | 최종납입월도 | 매칭계약_최종납입월도 |  |
|  | 작업일자 | 작업일자 |  |
|  | 작업일자 | 작업일자 |  |

### Buttons (12)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_03`: **1.엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_04`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_d`: **3.체크자료삭제** → `div_search_Button00_onclick`
- `btn_s`: **2.업로드 저장** → `Tab00_tabpage1_btn_00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
