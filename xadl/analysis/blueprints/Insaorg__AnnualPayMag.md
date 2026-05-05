# Insaorg\AnnualPayMag.xfdl

## API Calls (3)

**1. line 129** — callback: `fn_afterGenerating`
- inDatasets: ds_input=ds_input2
- outDatasets: ds_list=ds_output

**2. line 169** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**3. line 209** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 대상연차연도 | STRING | 256 |
| 직군 | STRING | 256 |
| 재직상태 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 형태 | STRING | 256 |

### `ds_input2` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 대상연차년도 | STRING | 256 |

### `ds_list` (27 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 연차 | BIGDECIMAL | 22 |
| 입사일자 | STRING | 8 |
| 재직구분 | STRING | 10 |
| 재직구분명 | STRING | 100 |
| 형태 | STRING | 2 |
| 직군코드 | STRING | 2 |
| 직책코드 | STRING | 10 |
| 사용인코드 | STRING | 30 |
| 주민번호 | STRING | 30 |
| 정규직전환일 | STRING | 8 |
| 승진예정일 | STRING | 6 |
| 년도1 | STRING | 4 |
| 년도1_미사용일수 | INT | 11 |
| 년도1_지급액 | BIGDECIMAL | 40 |
| 년도2 | STRING | 4 |
| 년도2_미사용일수 | INT | 11 |
| 년도2_지급액 | BIGDECIMAL | 40 |
| 년도3 | STRING | 4 |
| 년도3_미사용일수 | INT | 11 |
| 년도3_지급액 | BIGDECIMAL | 40 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (29)
- `stc_40`: 15
- `stc_15`: 10
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_23`: 5
- `stc_01`: 20
- `stc_00`: 15
- `sta_dept01`: 직군
- `stc_02`: 15
- `stc_06`: 15
- `sta_dept02`: 재직구분
- `stc_10`: 15
- `sta_recruitFP`: 사원
- `stc_03`: 15
- `stc_19`: 15
- `sta_cdAuthority03`: 형태
- `stc_20`: 15
- `stc_04`: 5
- `stc_05`: 20
- `sta_dept00`: 대상연차년도
- `stc_08`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_05`: 20
- `sta_cdAuthority03`: 미사용일수 생성년도
- `stc_20`: 15
- `stc_03`: 15
- `Static00`: ※ 미사용일수 생성기준은 입력한 "년도"에 "내년"에 생성해야함.
- `stc_00`: 15

### Input Controls (5)
- **Edit** (2): edt_FPcd, edt_FPnm
- **Combo** (3): Combo00, Combo01, Combo04

### UI ↔ Dataset Bindings (2)
- `div_search.edt_FPcd.value` ↔ `ds_input.사원코드`
- `div_search.edt_FPnm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 센터 | 센터명 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 연차 | 연차 |  |
| 7 | 입사일자 | 입사일자 |  |
| 8 | 재직구분명 | 재직구분명 |  |
| 9 | 형태 | 형태 |  |
| 10 | 직군 | 직군코드 |  |
| 11 | 직급 | 직책코드 |  |
| 12 | 주민번호 | 주민번호 |  |
| 13 | 정규직
 전환일 | 정규직전환일 |  |
| 14 | 승진
 예정월 | 승진예정일 | yyyy-MM |
| 15 |  | 년도1_미사용일수 |  |
| 15 | 미사용
 일수 | 년도1_미사용일수 |  |
| 16 | 지급액 | 년도1_지급액 |  |
| 17 |  | 년도2_미사용일수 |  |
| 17 | 미사용
 일수 | 년도2_미사용일수 |  |
| 18 | 지급액 | 년도2_지급액 |  |
| 19 |  | 년도3_미사용일수 |  |
| 19 | 미사용
 일수 | 년도3_미사용일수 |  |
| 20 | 지급액 | 년도3_지급액 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (8)
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **생성** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
