# Insaorg\FPBosuEducationRenewal.xfdl

## API Calls (3)

**1. line 108** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 180** — callback: `fn_afterSave`
- args: `구분=IU`
- inDatasets: ds_input=ds_list:U

**3. line 390** — callback: ``

## DTOs (Datasets)

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 255 |
| 조회시작일 | STRING | 256 |
| 조회종료일 | STRING | 256 |
| 협회고유번호 | STRING | 256 |

### `ds_list` (20 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |
| 협회고유번호 | STRING | 256 |
| CI번호 | STRING | 256 |
| 이수기간 | STRING | 256 |
| 생보_보수교육수료일 | STRING | 256 |
| 손보_보수교육수료일 | STRING | 256 |
| 제3보_보수교육수료일 | STRING | 256 |
| 생보_수료여부 | STRING | 256 |
| 손보_수료여부 | STRING | 256 |
| 제3보_수료여부 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 공통외부_보수교육수료일 | STRING | 256 |
| 공통외부_수료여부 | STRING | 256 |
| 공통내부_보수교육수료일 | STRING | 256 |
| 공통내부_수료여부 | STRING | 256 |

### `ds_list_excel` (9 cols)

| Column | Type | Size |
|---|---|---|
| 사원명 | STRING | 256 |
| 협회고유번호 | STRING | 256 |
| 이수시작일 | STRING | 256 |
| 이수종료일 | STRING | 256 |
| 생보_보수교육수료일 | STRING | 256 |
| 손보_보수교육수료일 | STRING | 256 |
| 제3보험_보수교육수료일 | STRING | 256 |
| 공통외부_보수교육수료일 | STRING | 256 |
| 공통내부_보수교육수료일 | STRING | 256 |

### `ds_list_excelUp` (8 cols)

| Column | Type | Size |
|---|---|---|
| 사원명 | STRING | 256 |
| 협회고유번호 | STRING | 256 |
| 이수기간 | STRING | 256 |
| 생보_보수교육수료일 | STRING | 256 |
| 손보_보수교육수료일 | STRING | 256 |
| 제3보_보수교육수료일 | STRING | 256 |
| 공통외부_보수교육수료일 | STRING | 256 |
| 공통내부_보수교육수료일 | STRING | 256 |

### `ds_sawonList` (6 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 재직여부 | STRING | 256 |

## UI Components

### Labels (19)
- `stc_40`: 15
- `st_STitle`: 보수교육 현황
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_FP01`: 이수시작일
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `sta_FP`: 대상년월
- `stc_01`: 10
- `stc_03`: 15
- `stc_04`: 15
- `stc_05`: 15
- `stc_23`: 5
- `stc_08`: 15
- `stc_06`: 20
- `sta_FP00`: 협회고유번호
- `stc_02`: 15

### Input Controls (1)
- **Edit** (1): edt_hNum

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 협회
 고유번호 | 협회고유번호 |  |
| 6 | 이수기간 | 이수기간 |  |
| 7 | 생명보험 | 생보_보수교육수료일 |  |
| 7 | 수료일 | 생보_보수교육수료일 |  |
| 8 | 수료여부 | 생보_수료여부 |  |
| 9 | 손해보험 | 손보_보수교육수료일 |  |
| 9 | 수료일 | 손보_보수교육수료일 |  |
| 10 | 수료여부 | 손보_수료여부 |  |
| 11 | 제3보험 | 제3보_보수교육수료일 |  |
| 11 | 수료일 | 제3보_보수교육수료일 |  |
| 12 | 수료여부 | 제3보_수료여부 |  |
| 13 | 공통(외부) | 공통외부_보수교육수료일 |  |
| 13 | 수료일 | 공통외부_보수교육수료일 |  |
| 14 | 수료여부 | 공통외부_수료여부 |  |
| 15 | 공통(내부) | 공통내부_보수교육수료일 |  |
| 15 | 수료일 | 공통내부_보수교육수료일 |  |
| 16 | 수료여부 | 공통내부_수료여부 |  |
|  | 사업단 | 사업단명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 협회고유번호 | 협회고유번호 |  |
| 2 | 이수기간 | 이수기간 |  |
| 3 | 생보_보수교육수료일 | 생보_보수교육수료일 |  |
| 4 | 손보_보수교육수료일 | 손보_보수교육수료일 |  |
| 5 | 제3보_보수교육수료일 | 제3보_보수교육수료일 |  |
| 6 | 공통외부_보수교육수료일 | 공통외부_보수교육수료일 |  |
| 7 | 공통내부_보수교육수료일 | 공통내부_보수교육수료일 |  |
|  | 사원명 | 사원명 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_03`: **비매칭 로그 보기** → `div_search_Button00_onclick`
- `btn_01`: ** 엑셀 양식받기** → `btn_exSample_onclick`
- `btn_02`: ** 엑셀 업로드** → `btn_loadFile_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
