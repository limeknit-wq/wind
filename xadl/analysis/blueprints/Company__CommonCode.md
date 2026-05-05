# Company\CommonCode.xfdl

## API Calls (4)

**1. line 70** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_detail=ds_output

**2. line 90** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**3. line 168** — callback: `fn_afterSave`
- args: `"gbn="+sDsGbn`

**4. line 317** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_detail=ds_output

## DTOs (Datasets)

### `ds_detail` (21 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 10 |
| CD_CODE | STRING | 10 |
| NM_CODE | STRING | 40 |
| NM_REMARK | STRING | 200 |
| YN_USE | STRING | 1 |
| STR_RELATION1 | STRING | 60 |
| STR_RELATION2 | STRING | 60 |
| STR_RELATION3 | STRING | 60 |
| STR_RELATION4 | STRING | 60 |
| STR_RELATION5 | STRING | 60 |
| STR_RELATION6 | STRING | 60 |
| STR_RELATION7 | STRING | 60 |
| STR_RELATION8 | STRING | 60 |
| STR_RELATION9 | STRING | 60 |
| STR_RELATION10 | STRING | 60 |
| NUM_RELATION1 | BIGDECIMAL | 20 |
| NUM_RELATION2 | BIGDECIMAL | 20 |
| NUM_RELATION3 | BIGDECIMAL | 20 |
| NUM_RELATION4 | BIGDECIMAL | 20 |
| YN_SYSTEM | STRING | 1 |
| NO_SORT | INT | 11 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| MOD | STRING | 2 |
| CAT | STRING | 10 |
| CL_CODE | STRING | 10 |
| NM_CODE | STRING | 40 |

### `ds_list` (21 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 10 |
| CD_CODE | STRING | 10 |
| NM_CODE | STRING | 40 |
| NM_REMARK | STRING | 200 |
| YN_USE | STRING | 1 |
| STR_RELATION1 | STRING | 60 |
| STR_RELATION2 | STRING | 60 |
| STR_RELATION3 | STRING | 60 |
| STR_RELATION4 | STRING | 60 |
| STR_RELATION5 | STRING | 60 |
| STR_RELATION6 | STRING | 60 |
| STR_RELATION7 | STRING | 60 |
| STR_RELATION8 | STRING | 60 |
| STR_RELATION9 | STRING | 60 |
| STR_RELATION10 | STRING | 60 |
| NUM_RELATION1 | BIGDECIMAL | 20 |
| NUM_RELATION2 | BIGDECIMAL | 20 |
| NUM_RELATION3 | BIGDECIMAL | 20 |
| NUM_RELATION4 | BIGDECIMAL | 20 |
| YN_SYSTEM | STRING | 1 |
| NO_SORT | INT | 11 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (22)
- `stc_40`: 15
- `sta_cdParentSearch`: 시스템분류
- `sta_nmProgram`: 분류코드
- `sta_url`: 분류명
- `stc_09`: 20
- `stc_15`: 10
- `stc_10`: 15
- `stc_00`: 15
- `stc_01`: 15
- `stc_02`: 15
- `stc_03`: 15
- `stc_05`: 15
- `stc_04`: 15
- `sta_url00`: 코드명
- `stc_35`: 10
- `Static02`: 분류
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `Static00`: 상세정보
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `stc_00`: 15
- `stc_02`: 3
- `stc_03`: 3

### Input Controls (4)
- **Edit** (3): edt_gbnCode, edt_gbnName, edt_gbnCDName
- **Combo** (1): cbo_sysGbn

### Combo/Radio Options
- **cbo_sysGbn** (Combo): --전체-- | HU=인사행정 | IS=수수료정산 | SY=시스템관리 | CRM=RMS | RM=RMS관리 | BT=협력사업무 | SM=스마트폰 | BD=점포관리 | CA=자동차 | INF=인터페이스

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 분류명 | NM_CODE |  |
| 2 | 사용유무 | YN_USE |  |
| 3 | 문자관계1 | STR_RELATION1 |  |
| 4 | 문자관계2 | STR_RELATION2 |  |
| 5 | 문자관계3 | STR_RELATION3 |  |
| 6 | 문자관계4 | STR_RELATION4 |  |
| 7 | 문자관계5 | STR_RELATION5 |  |
| 8 | 문자관계6 | STR_RELATION6 |  |
| 9 | 문자관계7 | STR_RELATION7 |  |
| 10 | 문자관계8 | STR_RELATION8 |  |
| 11 | 문자관계9 | STR_RELATION9 |  |
| 12 | 문자관계10 | STR_RELATION10 |  |
| 13 | 숫자관계1 | NUM_RELATION1 |  |
| 14 | 숫자관계2 | NUM_RELATION2 |  |
| 15 | 숫자관계3 | NUM_RELATION3 |  |
| 16 | 숫자관계4 | NUM_RELATION4 |  |
| 17 | 비고 | NM_REMARK |  |
|  | 분류코드 | CL_CODE |  |

**`grd_detail` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 상세코드 | CD_CODE |  |
| 2 | 코드명 | NM_CODE |  |
| 3 | 사용유무 | YN_USE |  |
| 4 | 정렬순서 | NO_SORT |  |
| 5 | 문자관계1 | STR_RELATION1 |  |
| 6 | 문자관계2 | STR_RELATION2 |  |
| 7 | 문자관계3 | STR_RELATION3 |  |
| 8 | 문자관계4 | STR_RELATION4 |  |
| 9 | 문자관계5 | STR_RELATION5 |  |
| 10 | 문자관계6 | STR_RELATION6 |  |
| 11 | 문자관계7 | STR_RELATION7 |  |
| 12 | 문자관계8 | STR_RELATION8 |  |
| 13 | 문자관계9 | STR_RELATION9 |  |
| 14 | 문자관계10 | STR_RELATION10 |  |
| 15 | 숫자관계1 | NUM_RELATION1 |  |
| 16 | 숫자관계2 | NUM_RELATION2 |  |
| 17 | 숫자관계3 | NUM_RELATION3 |  |
| 18 | 숫자관계4 | NUM_RELATION4 |  |
| 19 | 비고 | NM_REMARK |  |
|  | 분류코드 | CL_CODE |  |

### Buttons (10)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_edit`: **수정** → `fn_edit`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_03`: **행추가** → `btn_03_onclick`
- `btn_04`: **행삭제** → `btn_04_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[required]** `Base.isEmpty(gbnCDName)&&comSys.isDsUpdateChk(ds_detail)==true` → 수정중 상세로 이동 불가
- **[required]** `Base.isEmpty(gbnCDName)&&comSys.isDsUpdateChk(ds_list)==true` → 수정중 분류로 이동 불가
