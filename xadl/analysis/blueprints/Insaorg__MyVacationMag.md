# Insaorg\MyVacationMag.xfdl

## API Calls (2)

**1. line 103** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 171** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_gubun` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_gubun2` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 조회년월 | STRING | 256 |
| 승인상태 | STRING | 256 |

### `ds_list` (27 cols)

| Column | Type | Size |
|---|---|---|
| 휴가일련번호 | INT | 11 |
| 신청일자 | STRING | 8 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 직급명 | STRING | 100 |
| 재직구분 | STRING | 100 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 휴가구분 | STRING | 1 |
| 휴가시작일자 | STRING | 8 |
| 휴가종료일자 | STRING | 8 |
| 휴가기간 | BIGDECIMAL | 4 |
| 승인상태 | STRING | 3 |
| 승인일자 | STRING | 10 |
| 승인자 | STRING | 10 |
| 승인자명 | STRING | 40 |
| 연차 | BIGDECIMAL | 6 |
| 사용연차 | BIGDECIMAL | 7 |
| 남은연차 | BIGDECIMAL | 8 |
| 복리 | BIGDECIMAL | 6 |
| 사용복리 | BIGDECIMAL | 7 |
| 남은복리 | BIGDECIMAL | 8 |
| 비고 | STRING | 100 |
| 입사일자 | STRING | 8 |

## UI Components

### Labels (25)
- `stc_40`: 10
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority01`: 휴가년월
- `stc_02`: 20
- `stc_23`: 5
- `stc_01`: 15
- `sta_dept`: 조직
- `sta_FP00`: 사번
- `stc_04`: 15
- `stc_05`: 15
- `sta_cdAuthority00`: 승인상태
- `stc_06`: 15
- `stc_07`: 15
- `sta_cdAuthority`: 사원명
- `stc_11`: 15
- `stc_12`: 15
- `sta_cdJobres`: 사원코드
- `stc_13`: 15
- `stc_00`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_16`: 15
- `Static00`: ※ 현재년 기준으로 과거데이터는 삭제불가능.

### Input Controls (5)
- **Edit** (4): edt_FPnm, edt_FPcd, edt_sawonNM, edt_sawonCD
- **Combo** (1): cbo_status

### UI ↔ Dataset Bindings (2)
- `div_search.edt_FPnm.value` ↔ `ds_input.사원명`
- `div_search.edt_FPcd.value` ↔ `ds_input.사원코드`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부명 | 본부명 |  |
| 3 | 지점명 | 지점명 |  |
| 4 | 센터(팀) | 센터명 |  |
| 5 | 팀 | 팀명 |  |
| 6 | 직급 | 직급명 |  |
| 7 | 재직구분 | 재직구분 |  |
| 8 | 입사일자 | 입사일자 |  |
| 9 | 사원코드 | 사원코드 |  |
| 10 | 사원명 | 사원명 |  |
| 12 | 휴가
 구분 | 휴가구분 |  |
| 13 | 휴가기간 | 휴가시작일자 |  |
| 17 | 휴가
 기간수 | 휴가기간 |  |
| 18 | 연차 | 연차 |  |
| 18 | 총
 연차 | 연차 |  |
| 19 | 사용
 일수 | 사용연차 |  |
| 20 | 남은
 일수 | 남은연차 |  |
| 21 | 정기 | 복리 |  |
| 21 | 총
 정기 | 복리 |  |
| 22 | 사용
 일수 | 사용복리 |  |
| 23 | 남은
 일수 | 남은복리 |  |
| 24 | 승인상태 | 승인상태 |  |
| 25 | 승인일자 | 승인일자 |  |
| 26 | 승인자 | 승인자명 |  |
| 27 | 비고 | 비고 |  |
|  | 신청일자 | 신청일자 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[range]** `retVal > 0` → The date format is not.
- **[range]** `retVal > 0` → The date format is not.
