# Pay\JisaDivDetail.xfdl

## API Calls (6)

**1. line 56** — callback: `fn_afterSearch`
- args: `"점포코드="+sDeptCd+" 업적년월="+sYYMM+" 분담금대상여부="+sGbn+" 분담금반영유형s="+sType`
- outDatasets: ds_list=ds_output_div

**2. line 78** — callback: `fn_afterSearch_excel`
- args: `"점포코드="+sDeptCd+" 업적년월="+sYYMM+" 분담금대상여부="+sGbn+" 분담금반영유형s="+sType`
- outDatasets: ds_list_excel=ds_output_div

**3. line 122** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**4. line 249** — callback: `fn_afterSave`
- args: `"업적년월="+sYYMM`

**5. line 413** — callback: `fn_afterSave_upload`
- inDatasets: ds_input=ds_list_upload:A

**6. line 437** — callback: `fn_afterSave_close`
- args: `업적년월="+sYYMM+" 항목구분=지사분담금 마감구분=T`

## DTOs (Datasets)

### `ds_divType` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_divyn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 20 |
| 값 | STRING | 20 |

### `ds_list` (29 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 점포코드 | STRING | 256 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 256 |
| 분담금대상여부 | STRING | 1 |
| 수수료총액 | FLOAT | 256 |
| 정산월초 | FLOAT | 256 |
| 분담금총액 | FLOAT | 20 |
| 생보분담율 | STRING | 10 |
| 생보분담금 | FLOAT | 20 |
| 손보분담율 | STRING | 10 |
| 손보분담금 | FLOAT | 20 |
| 자동차분담율 | STRING | 10 |
| 자동차분담금 | FLOAT | 20 |
| 일반분담율 | STRING | 10 |
| 일반분담금 | FLOAT | 20 |
| 구지사분담율 | STRING | 10 |
| 구지사분담금 | FLOAT | 20 |
| 비고 | STRING | 100 |
| 업로드 | STRING | 1 |
| 분담금반영유형 | STRING | 3 |
| 생보수수료총액 | FLOAT | 20 |
| 손보수수료총액 | FLOAT | 20 |
| 자동차수수료총액 | FLOAT | 20 |
| 일반수수료총액 | FLOAT | 20 |
| 구지사수수료총액 | FLOAT | 20 |

### `ds_list_excel` (8 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 점포코드 | STRING | 256 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 256 |
| 분담금총액 | FLOAT | 20 |

### `ds_list_upload` (8 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 점포코드 | STRING | 256 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 256 |
| 분담금총액 | FLOAT | 20 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (16)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority01`: 업적년월
- `stc_02`: 15
- `stc_03`: 15
- `sta_cdAuthority02`: 분담금대상여부
- `stc_01`: 15
- `sta_cdAuthority00`: 반영유형
- `stc_40`: 15
- `stc_02`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `Static00`: * 현재,  일반 / 구지사 수수료 총액은 구할수 없음

### Input Controls (2)
- **Combo** (2): cbo_cdType, Combo00

### Combo/Radio Options
- **cbo_cdType** (Combo): - 전체 - | T=예 | F=아니오
- **Combo00** (Combo): -전체- | A=고정등록 | B=자동계산 | C=혼합사용

### UI ↔ Dataset Bindings (1)
- `div_search.cbo_cdType.value` ↔ `ds_input.직할여부`

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 점포코드 | 점포코드 |  |
| 2 | 본부명 | 본부명 |  |
| 3 | 지사명 | 지사명 |  |
| 4 | 지점명 | 지점명 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 분담금총액 | 분담금총액 |  |
|  | 업적년월 | 업적년월 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 조직정보 | 본부명 |  |
| 1 | 본부명 | 본부명 |  |
| 2 | 지사명 | 지사명 |  |
| 3 | 지사(지점)장 | 사원코드 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 6 |  분담금 대상 | 분담금대상여부 |  |
| 7 | 수수료총액 | 수수료총액 |  |
| 8 | 정산월초 | 정산월초 |  |
| 9 | 분담금총액 | 분담금총액 |  |
| 10 | 반영유형 | 분담금반영유형 |  |
| 11 | 생보분담금 | 생보수수료총액 |  |
| 11 | 수수료 | 생보수수료총액 |  |
| 12 | 율(%) | 생보분담율 |  |
| 13 | 분담금 | 생보분담금 |  |
| 14 | 손보분담금 | 손보수수료총액 |  |
| 14 | 수수료 | 손보수수료총액 |  |
| 15 | 율(%) | 손보분담율 |  |
| 16 | 분담금 | 손보분담금 |  |
| 17 | 자동차분담금 | 자동차수수료총액 |  |
| 17 | 수수료 | 자동차수수료총액 |  |
| 18 | 율(%) | 자동차분담율 |  |
| 19 | 분담금 | 자동차분담금 |  |
| 20 | (구)지사분담금 | 구지사수수료총액 |  |
| 20 | 수수료 | 구지사수수료총액 |  |
| 21 | 율(%) | 구지사분담율 |  |
| 22 | 분담금 | 구지사분담금 |  |
| 23 | 비고 | 비고 |  |
|  | 업적년월 | 업적년월 |  |

### Buttons (13)
- `btn_01`: **분담금자료생성** → `div_search_btn_01_onclick`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_00`: **생성마감처리** → `div_search_btn_00_onclick`
- `Button01`: ** + 전월복사**
- `btn_02`: **분담금마감** → `div_search_btn_02_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_uploadExcel`: **분담금 일괄업로드** → `btn_uploadExcel_onclick`
- `btn_downExcel`: **분담금 양식 다운로드** → `btn_downExcel_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[range]** `ds_list.rowcount > 0) fn_search_excel(` → 먼저 분담금 리스트를 조회하세요!
- **[range]** `ds_list.rowcount > 0` → 먼저 분담금 리스트를 조회하세요!
