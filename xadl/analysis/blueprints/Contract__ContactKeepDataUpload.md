# Contract\ContactKeepDataUpload.xfdl

## API Calls (7)

**1. line 98** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_list"

**2. line 135** — callback: `fn_afterUploadSave`
- args: `fv_commArg`
- inDatasets: ds_input="

**3. line 177** — callback: `fn_afterUploadDelete`
- inDatasets: ds_input=ds_input

**4. line 270** — callback: ``
- args: `구분=A`
- outDatasets: ds_orgList=ds_output

**5. line 331** — callback: `fn_afterTempUploadDelete`
- args: `fv_commArg`
- inDatasets: ds_input=ds_input

**6. line 358** — callback: `fn_afterTempUploadSave`
- args: `fv_commArg`
- inDatasets: ds_input=ds_listTmp:U

**7. line 376** — callback: `fn_afterTempSearch`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_list"

## DTOs (Datasets)

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 기준년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |

### `ds_list` (21 cols)

| Column | Type | Size |
|---|---|---|
| 보험사명 | STRING | 256 |
| 회차 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 수금방법 | STRING | 256 |
| 보험료 | BIGDECIMAL | 256 |
| 모집환산료 | BIGDECIMAL | 256 |
| 유지환산료 | BIGDECIMAL | 256 |
| 최종월도 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 사용인코드 | STRING | 256 |
| 기준년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 계약년월 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 사용인명 | STRING | 256 |
| 유지보험료 | BIGDECIMAL | 256 |
| 체크 | STRING | 256 |

### `ds_listTmp` (21 cols)

| Column | Type | Size |
|---|---|---|
| 보험사명 | STRING | 256 |
| 회차 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 수금방법 | STRING | 256 |
| 보험료 | STRING | 256 |
| 모집환산료 | STRING | 256 |
| 유지환산료 | STRING | 256 |
| 최종월도 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 사용인코드 | STRING | 256 |
| 기준년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 계약년월 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 사용인명 | STRING | 256 |
| 유지보험료 | BIGDECIMAL | 256 |
| 체크 | STRING | 256 |

### `ds_orgList` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 80 |

### `ds_result_txt` (1 cols)

| Column | Type | Size |
|---|---|---|
| 결과 | STRING | 256 |

### `ds_sample` (11 cols)

| Column | Type | Size |
|---|---|---|
| 보험사명 | STRING | 256 |
| 회차 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 수금방법 | STRING | 256 |
| 보험료 | BIGDECIMAL | 256 |
| 모집환산료 | BIGDECIMAL | 256 |
| 유지환산료 | BIGDECIMAL | 256 |
| 최종월도 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 사용인코드 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (19)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `sta_insure`: 보험사
- `stc_05`: 15
- `stc_06`: 15
- `stc_04`: 15
- `sta_dept`: 조직
- `stc_23`: 5
- `sta_ynRetire04`: 업적년월
- `stc_16`: 15
- `stc_00`: 5
- `stc_09`: 20
- `stc_01`: 5
- `stc_05`: 15
- `stc_01`: 10
- `sta_upGridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 업로드건수
- `stc_15`: 10

### Input Controls (3)
- **Combo** (3): cbo_insure, cbo_org, exSheet

### Combo/Radio Options
- **exSheet** (Combo): 0=1번째시트 | 1=2번째시트 | 2=3번째시트 | 3=4번째시트 | 4=5번째시트 | 5=6번째시트 | 6=7번째시트 | 7=8번째시트 | 8=9번째시트 | 9=10번째시트

### UI ↔ Dataset Bindings (2)
- `div_search.cbo_insure.value` ↔ `ds_input.보험사코드`
- `div_search.cbo_org.value` ↔ `ds_input.점포코드`

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 업로드 처리 결과 | 결과 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 점포명 | 점포명 |  |
| 2 | 보험사명 | 보험사명 |  |
| 3 | 회차 | 회차 |  |
| 4 | 증권번호 | 증권번호 |  |
| 5 | 상품명 | 상품명 |  |
| 6 | 계약년월 | 계약년월 | yyyy-MM |
| 7 | 계약자명 | 계약자명 |  |
| 8 | 수금방법 | 수금방법 |  |
| 9 | 보험료 | 보험료 |  |
| 10 | 유지보험료 | 유지보험료 |  |
| 11 | 모집환산료 | 모집환산료 |  |
| 12 | 유지환산료 | 유지환산료 |  |
| 13 | 최종월도 | 최종월도 | yyyy-MM |
| 14 | 계약상태 | 계약상태 |  |
| 15 | 이체일자 | 이체일자 |  |
| 16 | 사용인코드 | 사용인코드 |  |
| 17 | 사용인명 | 사용인명 |  |
|  | 기준년월 | 기준년월 | yyyy-MM |

**`exGrid_sample` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 회차 | 회차 |  |
| 2 | 증권번호 | 증권번호 |  |
| 3 | 수금방법 | 수금방법 |  |
| 4 | 보험료 | 보험료 |  |
| 5 | 모집환산료 | 모집환산료 |  |
| 6 | 유지환산료 | 유지환산료 |  |
| 7 | 최종월도 | 최종월도 |  |
| 8 | 계약상태 | 계약상태 |  |
| 9 | 이체일자 | 이체일자 |  |
| 10 | 사용인코드 | 사용인코드 |  |
|  | 원수사 | 보험사명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 점포명 | 점포명 |  |
| 2 | 보험사명 | 보험사명 |  |
| 3 | 회차 | 회차 |  |
| 4 | 증권번호 | 증권번호 |  |
| 5 | 상품명 | 상품명 |  |
| 6 | 계약년월 | 계약년월 | yyyy-MM |
| 7 | 계약자명 | 계약자명 |  |
| 8 | 수금방법 | 수금방법 |  |
| 9 | 보험료 | 보험료 |  |
| 10 | 유지보험료 | 유지보험료 |  |
| 11 | 모집환산료 | 모집환산료 |  |
| 12 | 유지환산료 | 유지환산료 |  |
| 13 | 최종월도 | 최종월도 | yyyy-MM |
| 14 | 계약상태 | 계약상태 |  |
| 15 | 이체일자 | 이체일자 |  |
| 16 | 사용인코드 | 사용인코드 |  |
| 17 | 사용인명 | 사용인명 |  |
|  | 기준년월 | 기준년월 | yyyy-MM |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_loadFile`: ** 파일 불러오기** → `Div00_btn_loadFile_onclick`
- `btn_exSample`: ** 엑셀 양식받기** → `Div00_btn_exSample_onclick`
- `btn_del`: **체크삭제** → `btn_del_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
