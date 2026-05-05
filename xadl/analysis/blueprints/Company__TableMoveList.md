# Company\TableMoveList.xfdl

## API Calls (9)

**1. line 76** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 139** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 363** — callback: `fn_afterDetail`
- args: `"iSEQNO="+iSEQNO`
- outDatasets: ds_old=ds_output1

**4. line 382** — callback: `fn_afterDetailCnt`
- args: `"iSEQNO="+iSEQNO`
- outDatasets: ds_new=ds_output2

**5. line 439** — callback: `fn_afterGetBoIdx`
- args: `"CD_PROGRAM="+sCD_PROGRAM`
- outDatasets: ds_bo_idx=ds_output

**6. line 498** — callback: `fn_afterSaveDtl`
- inDatasets: ds_input=ds_new:U

**7. line 531** — callback: `fn_afterCalc`
- inDatasets: =ds_input

**8. line 569** — callback: `fn_afterCalcSum`
- args: `"이관테이블일련번호="+iSEQNO`

**9. line 608** — callback: `fn_afterCalcSum`
- args: `이관테이블일련번호=0`

## DTOs (Datasets)

### `ds_bo_idx` (1 cols)

| Column | Type | Size |
|---|---|---|
| MENU_BO_IDX | STRING | 256 |

### `ds_cdParent` (4 cols)

| Column | Type | Size |
|---|---|---|
| CD_PROGRAM | STRING | 15 |
| NM_PROGRAM | STRING | 100 |
| MNU | STRING | 117 |
| NO_LEVEL | BIGDECIMAL | 20 |

### `ds_cdParentSearch` (4 cols)

| Column | Type | Size |
|---|---|---|
| CD_PROGRAM | STRING | 15 |
| NM_PROGRAM | STRING | 100 |
| MNU | STRING | 117 |
| NO_LEVEL | BIGDECIMAL | 20 |

### `ds_gbn` (1 cols)

| Column | Type | Size |
|---|---|---|
| 업무구분 | STRING | 256 |

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 신테이블아이디 | string | 100 |
| 구테이블아이디 | string | 100 |
| 대상여부 | STRING | 256 |
| 처리완료 | STRING | 256 |
| 기존_변경 | STRING | 256 |
| 디비명 | STRING | 256 |
| 건수미매칭 | STRING | 256 |

### `ds_list` (23 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | INT | 11 |
| 구테이블명 | STRING | 50 |
| 구테이블아이디 | STRING | 50 |
| 작업구분 | STRING | 50 |
| 이관일자 | STRING | 50 |
| 대상여부 | STRING | 50 |
| 신테이블명 | STRING | 50 |
| 신테이블아이디 | STRING | 50 |
| 디비명 | STRING | 20 |
| 자동계산 | STRING | 1 |
| 스크립트작성 | STRING | 50 |
| 클리어 | STRING | 50 |
| 테이블없음 | STRING | 10 |
| 필드오류 | STRING | 10 |
| 처리완료 | STRING | 1 |
| 건수미매칭 | STRING | 256 |
| 기존_변경 | STRING | 256 |
| 원본건수 | STRING | 20 |
| 이관건수 | STRING | 20 |
| 비고 | STRING | 150 |
| 필드자동추출 | STRING | 1 |
| 최종수정일자 | STRING | 23 |
| 업무구분 | STRING | 256 |

### `ds_new` (12 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 이관테이블일련번호 | STRING | 256 |
| 신테이블아이디 | STRING | 256 |
| 구테이블아이디 | STRING | 256 |
| 컬럼명 | STRING | 256 |
| 컬럼타입 | STRING | 256 |
| 컬럼설명 | STRING | 256 |
| 검증방법 | STRING | 256 |
| 합계 | STRING | 256 |
| 비고 | STRING | 256 |
| 구_매칭컬럼 | STRING | 256 |
| 구_합계 | STRING | 256 |

### `ds_old` (10 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 이관테이블일련번호 | STRING | 256 |
| 신테이블아이디 | STRING | 256 |
| 구테이블아이디 | STRING | 256 |
| 컬럼명 | STRING | 256 |
| 컬럼타입 | STRING | 256 |
| 컬럼설명 | STRING | 256 |
| 검증방법 | STRING | 256 |
| 합계 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_oldnew` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_yn` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `innerdataset` (8 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (29)
- `sta_cdParentSearch`: 신테이블ID
- `sta_nmProgram`: 구테이블ID
- `sta_ynUse`: 대상여부
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_01`: 15
- `stc_04`: 15
- `stc_05`: 15
- `sta_ynUse00`: 처리완료
- `stc_06`: 15
- `sta_ynUse01`: 기존/변경
- `stc_02`: 15
- `stc_03`: 15
- `sta_ynUse02`: 디비
- `stc_07`: 15
- `stc_08`: 10
- `sta_ynUse03`: 건수미매칭
- `stc_11`: 15
- `Static02`: 이관대상 테이블 목록
- `stc_40`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_01`: 15
- `Static00`: (구)테이블 필드
- `Static01`: (신)테이블 필드
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]

### Input Controls (7)
- **Edit** (2): edt_nmProgram, edt_nmProgram00
- **Combo** (5): cbo_ynUse, cbo_ynUse00, cbo_ynUse01, cbo_ynUse02, cbo_ynUse03

### Combo/Radio Options
- **cbo_ynUse00** (Combo): - 전체 - | Y=완료 | N=미완
- **cbo_ynUse01** (Combo): - 전체 - | 변경=변경(신규) | 기존=기존동일
- **cbo_ynUse02** (Combo): - 전체 - | KGA_MAIN=KGA_MAIN | KGA_ONL=KGA_ONL
- **cbo_ynUse03** (Combo): -전체- | N=미매칭 | Y=매칭

### UI ↔ Dataset Bindings (7)
- `div_search.cbo_ynUse.value` ↔ `ds_input.대상여부`
- `div_search.cbo_ynUse00.value` ↔ `ds_input.처리완료`
- `div_search.cbo_ynUse01.value` ↔ `ds_input.기존_변경`
- `div_search.edt_nmProgram00.value` ↔ `ds_input.신테이블아이디`
- `div_search.edt_nmProgram.value` ↔ `ds_input.구테이블아이디`
- `div_search.cbo_ynUse02.value` ↔ `ds_input.디비명`
- `div_search.cbo_ynUse03.value` ↔ `ds_input.건수미매칭`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 원본 자료(탐스) | 구테이블명 |  |
| 1 | 구테이블명 | 구테이블명 |  |
| 2 | 구테이블아이디 | 구테이블아이디 |  |
| 3 | 대상여부 | 대상여부 |  |
| 4 | 이관 자료(신전산) | 신테이블명 |  |
| 4 | 신테이블명 | 신테이블명 |  |
| 5 | 신테이블아이디 | 신테이블아이디 |  |
| 6 | 디비명 | 디비명 |  |
| 7 | 업무처리 | 자동계산 |  |
| 7 | 자동계산 | 자동계산 |  |
| 8 | 업무구분 | 업무구분 |  |
| 9 | 건수미매칭 | 건수미매칭 |  |
| 10 | 이관건수 | 원본건수 |  |
| 10 | 원본건수 | 원본건수 |  |
| 11 | 이관건수 | 이관건수 |  |
| 12 |  | 기존_변경 |  |
| 12 | 기존/변경 | 기존_변경 |  |
| 13 | 최종완료 | 처리완료 |  |
| 14 | 비고 | 비고 |  |
| 15 | 최종수정일 | 최종수정일자 |  |
|  |  | 일련번호 |  |
|  | 일련번호 | 일련번호 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 컬럼타입 | 컬럼타입 |  |
| 2 | 컬럼설명 | 컬럼설명 |  |
| 3 | 비고 | 비고 |  |
|  | 컬럼명 | 컬럼명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 컬럼타입 | 컬럼타입 |  |
| 2 | 컬럼설명 | 컬럼설명 |  |
| 3 | 합계(sum) | 합계 |  |
| 4 | (구)필드매칭 | 구_매칭컬럼 |  |
| 5 | (구)합계(sum) | 구_합계 |  |
| 6 | 검증방법 | 검증방법 |  |
| 7 | 비고 | 비고 |  |
|  | 컬럼명 | 컬럼명 |  |

### Buttons (14)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_edit`: **수정** → `fn_edit`
- `btn_save`: **저장** → `fn_save`
- `button_03`: **행삭제** → `btn_03_onclick`
- `button_02`: **행추가** → `btn_02_onclick`
- `button_01`: **행삽입** → `btn_01_onclick`
- `button_04`: **행복사** → `btn_04_onclick`
- `Button00`: **건수자동집계** → `Button00_onclick`
- `Button00`: **필드자료저장** → `div_detail_Button00_onclick`
- `Button01`: **필드(sum)집계(테이블단위)** → `div_detail_Button01_onclick`
- `Button01`: **필드(sum)집계(전체)** → `Button01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (4)

- **[business]** `` → 수정
- **[business]** `` → 삭제
- **[business]** `!comValid.isValid(div_detail)) return; //저장하시겠습니까 질의 if(comSys.showMsg("C0001","` → 출력
- **[business]** `ds_list.rowcount == 0` → 복사할 행이 없습니다.
