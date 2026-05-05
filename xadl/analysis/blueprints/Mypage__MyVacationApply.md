# Mypage\MyVacationApply.xfdl

## API Calls (3)

**1. line 90** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 118** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input
- outDatasets: ds_vacation=ds_output

**3. line 177** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_gubun` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 256 |
| 조회년월 | STRING | 256 |
| 사원코드 | STRING | 256 |

### `ds_list` (24 cols)

| Column | Type | Size |
|---|---|---|
| 휴가일련번호 | INT | 11 |
| 신청일자 | STRING | 8 |
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 직급명 | STRING | 100 |
| 재직구분 | STRING | 100 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 휴가구분 | STRING | 1 |
| 휴가시작일자 | STRING | 8 |
| 휴가종료일자 | STRING | 8 |
| 휴가기간 | BIGDECIMAL | 11 |
| 승인상태 | STRING | 3 |
| 승인일자 | STRING | 10 |
| 승인자 | STRING | 10 |
| 승인자명 | STRING | 256 |
| 연차 | INT | 11 |
| 복리 | INT | 11 |
| 사용연차 | INT | 11 |
| 남은연차 | INT | 11 |
| 사용복리 | INT | 11 |
| 남은복리 | INT | 11 |
| 비고 | STRING | 256 |

### `ds_vacation` (6 cols)

| Column | Type | Size |
|---|---|---|
| 연차 | INT | 11 |
| 사용연차 | INT | 11 |
| 남은연차 | INT | 11 |
| 복리 | INT | 11 |
| 사용복리 | INT | 11 |
| 남은복리 | INT | 11 |

## UI Components

### Labels (24)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority01`: 휴가년월
- `stc_03`: 15
- `stc_00`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_16`: 15
- `stc_01`: 15
- `sta_cdAuthority01`: 연차일수
- `stc_02`: 20
- `stc_03`: 15
- `stc_04`: 15
- `sta_cdAuthority00`: 정기일수
- `stc_05`: 15
- `stc_06`: 15
- `sta_cdAuthority02`: 사용가능 연차
- `stc_07`: 15
- `stc_08`: 15
- `sta_cdAuthority03`: 사용가능 정기일수
- `stc_09`: 15
- `stc_40`: 15
- `Static00`: ※ 현재년 기준으로 과거데이터는 삭제불가능.

### Input Controls (4)
- **MaskEdit** (4): MaskEdit00, MaskEdit01, MaskEdit02, MaskEdit03

### UI ↔ Dataset Bindings (4)
- `MaskEdit00.value` ↔ `ds_vacation.연차`
- `MaskEdit02.value` ↔ `ds_vacation.남은연차`
- `MaskEdit01.value` ↔ `ds_vacation.복리`
- `MaskEdit03.value` ↔ `ds_vacation.남은복리`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 휴가구분 | 휴가구분 |  |
| 2 | 휴가기간 | 휴가시작일자 |  |
| 6 | 휴가기간수 | 휴가기간 | ##0.## |
| 7 | 승인상태 | 승인상태 |  |
| 8 | 승인일자 | 승인일자 |  |
| 9 | 승인자 | 승인자명 |  |
| 10 | 비고 | 비고 |  |
|  | 신청일자 | 신청일자 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[range]** `retVal > 0` → The date format is not.
