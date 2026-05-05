# Mypage\CustomerGroupPgm.xfdl

## API Calls (4)

**1. line 61** — callback: `fn_afterSearch`
- args: `"MOD=M NO_EMP="+sNo_emp`
- inDatasets: ds_input_m=ds_input", ds_input_dt=ds_input
- outDatasets: ds_list=ds_output_m", ds_detail=ds_output_dt

**2. line 126** — callback: `fn_afterSave`
- args: `"GBN="+sProcGbn`

**3. line 240** — callback: ``
- args: `"NO_EMP="+sNo_emp`
- outDatasets: ds_group=ds_output

**4. line 346** — callback: `fn_afterSave`
- args: `"SEQ_GROUP="+sSEQ_GROUP_v+" NO_CUSTOMER="+sNO_CUSTOMER+" DELEGATEMPNO="+sDELEGATEMPNO`

## DTOs (Datasets)

### `ds_detail` (7 cols)

| Column | Type | Size |
|---|---|---|
| YN_CHECK | STRING | 1 |
| SEQ_GROUP | INT | 11 |
| NO_CUSTOMER | STRING | 20 |
| NM_CUSTOMER | STRING | 30 |
| RES_CUSTOMER | STRING | 15 |
| DELEGATEMPNO | STRING | 10 |
| HPNO | STRING | 15 |

### `ds_group` (2 cols)

| Column | Type | Size |
|---|---|---|
| NM_GROUP | STRING | 256 |
| SEQ_GROUP | STRING | 256 |

### `ds_input` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| NM_CUSTOMER | STRING | 30 |

### `ds_list` (6 cols)

| Column | Type | Size |
|---|---|---|
| NO_EMP | STRING | 10 |
| SEQ_GROUP | INT | 11 |
| NM_GROUP | STRING | 50 |
| NO_SORT | INT | 11 |
| NO_SORT_MASTER | INT | 11 |
| CNT | INT | 11 |

## UI Components

### Labels (14)
- `sta_FPemp`: 취급자(FP)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_01`: 15
- `sta_nmCUSTOMER`: 고객명
- `stc_07`: 15
- `stc_06`: 15
- `stc_40`: 15
- `st_STitle`: 그룹리스트
- `stc_00`: 3
- `st_STitle00`: 고객리스트
- `stc_01`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (4)
- **Edit** (3): edt_FPnm, edt_FPcd, edt_pNM
- **Combo** (1): Combo00

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 인원 | CNT |  |
| 2 | 순서 | NO_SORT |  |
|  | 그룹 | NM_GROUP |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 고객번호 | NO_CUSTOMER |  |
| 2 | 고객명 | NM_CUSTOMER |  |
| 3 | 핸드폰번호 | HPNO | expr:HPNO =='' ? '':'###-####-####' |
|  | 선택 | YN_CHECK |  |

### Buttons (11)
- `btn_recruitFP00`: **...** → `div_search_btn_recruitFP00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `fn_addBtn`
- `btn_02`: **행삭제** → `fn_delBtn`
- `btn_03`: **그룹적용** → `btn_03_onclick`
- `btn_04`: **적용취소** → `fn_delBtn`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (6)

- **[required]** `Base.isEmpty(sNo_emp)` → FP를 선택하세요.
- **[required]** `Base.isEmpty(sNo_emp)` → 설계사를 선택하세요.
- **[business]** `ds_detail.rowcount != 0` → 상세에 데이터가 있습니다.
- **[business]** `comSys.isDsUpdateChk(ds_detail)==true` → 수정중 이동 불가
- **[business]** `ds_list.rowcount == 0` → 그룹리스트가 비어있습니다.
- **[business]** `sSEQ_GROUP_v == 0` → 그룹을 선택하세요.
