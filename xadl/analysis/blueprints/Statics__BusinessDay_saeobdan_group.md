# Statics\BusinessDay_saeobdan_group.xfdl

## API Calls (2)

**1. line 136** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 312** — callback: `fn_afterSearch_DT`
- inDatasets: ds_input=ds_input2
- outDatasets: ds_detail=ds_output

## DTOs (Datasets)

### `ds_detail` (13 cols)

| Column | Type | Size |
|---|---|---|
| 증권번호 | STRING | 30 |
| 수금사원명 | STRING | 30 |
| 보험사명 | STRING | 30 |
| 상품명 | STRING | 500 |
| 상품종류 | STRING | 30 |
| 납입보험료 | BIGDECIMAL | 20 |
| 환산보험료 | BIGDECIMAL | 20 |
| 조정환산액 | BIGDECIMAL | 20 |
| 납입방법 | STRING | 30 |
| 계약일자 | STRING | 10 |
| 만기일자 | STRING | 10 |
| 계약상태 | STRING | 30 |
| 계약자 | STRING | 100 |

### `ds_input` (13 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작일 | STRING | 256 |
| 종료일 | STRING | 256 |
| 사업단코드 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 센터코드 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 구분 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 납방 | STRING | 256 |
| 레벨 | STRING | 256 |

### `ds_input2` (12 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작일 | STRING | 256 |
| 종료일 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 구분 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 납방 | STRING | 256 |
| 사업단코드 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 센터코드 | STRING | 256 |
| 팀코드 | STRING | 256 |

### `ds_list` (46 cols)

| Column | Type | Size |
|---|---|---|
| 사업단코드 | STRING | 20 |
| 본부코드 | STRING | 20 |
| 지점코드 | STRING | 20 |
| 센터코드 | STRING | 20 |
| 사원코드 | STRING | 10 |
| 사업단명 | STRING | 50 |
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 센터명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 사원명 | STRING | 50 |
| 명칭 | STRING | 50 |
| 직급명 | STRING | 25 |
| 소속직급명 | STRING | 25 |
| 전체_건수 | INT | 11 |
| 전체_보험료 | BIGDECIMAL | 12 |
| 전체_환산 | BIGDECIMAL | 12 |
| 전체_조정환산 | BIGDECIMAL | 12 |
| 보장_건수 | INT | 11 |
| 보장_보험료 | BIGDECIMAL | 12 |
| 보장_환산 | BIGDECIMAL | 12 |
| 보장_조정환산 | BIGDECIMAL | 12 |
| 저축_건수 | INT | 11 |
| 저축_보험료 | BIGDECIMAL | 12 |
| 저축_환산 | BIGDECIMAL | 12 |
| 저축_조정환산 | BIGDECIMAL | 12 |
| 장기_건수 | INT | 11 |
| 장기_보험료 | BIGDECIMAL | 12 |
| 장기_환산 | BIGDECIMAL | 12 |
| 장기_조정환산 | BIGDECIMAL | 12 |
| 일반_건수 | INT | 11 |
| 일반_보험료 | BIGDECIMAL | 12 |
| 일반_환산 | BIGDECIMAL | 12 |
| 일반_조정환산 | BIGDECIMAL | 12 |
| 자동차_건수 | INT | 11 |
| 자동차_보험료 | BIGDECIMAL | 12 |
| 자동차_환산 | BIGDECIMAL | 12 |
| 자동차_조정환산 | BIGDECIMAL | 12 |
| 기타_건수 | INT | 11 |
| 기타_보험료 | BIGDECIMAL | 12 |
| 기타_환산 | BIGDECIMAL | 12 |
| 기타_조정환산 | BIGDECIMAL | 12 |
| sup_사업단 | STRING | 1 |
| sup_본부 | STRING | 1 |
| sup_지점 | STRING | 1 |
| sup_센터 | STRING | 1 |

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

### Labels (32)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_08`: 5
- `stc_00`: 15
- `sta_dept`: 조직
- `sta_monthCal`: 계약일자
- `stc_02`: 15
- `stc_03`: 15
- `sta_monthCal00`: 보험사
- `sta_recruitFP`: 사원
- `stc_06`: 15
- `stc_04`: 20
- `stc_07`: 5
- `stc_10`: 20
- `stc_11`: 5
- `stc_05`: 15
- `sta_monthCal01`: 계약구분
- `stc_01`: 15
- `sta_monthCal02`: 납입방법
- `stc_12`: 15
- `stc_13`: 20
- `stc_14`: 15
- `stc_16`: 15
- `sta_recruitFP00`: 집계레벨
- `stc_17`: 15
- `stc_00`: 10
- `stc_01`: 10
- `stc_02`: 10
- `stc_03`: 10
- `sta_gridListCnt2`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]

### Input Controls (8)
- **Edit** (2): edt_recruitFP_cd, edt_recruitFP_nm
- **Combo** (1): cbo_insure
- **Radio** (3): Radio02, Radio00, Radio01
- **CheckBox** (2): CheckBox00, CheckBox01

### Combo/Radio Options
- **Radio02** (Radio): 전체 | L=생보 | N=손보
- **Radio00** (Radio): 전체=전체 | 장기=장기 | 일반=일반
- **Radio01** (Radio): 사업단=사업단 | 본부=본부 | 지점=지점

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 전체 | 전체_건수 |  |
| 3 | 건수 | 전체_건수 |  |
| 4 | 보험료 | 전체_보험료 |  |
| 5 | 환산 | 전체_환산 |  |
| 6 | 조정환산 | 전체_조정환산 |  |
| 7 | 보장 | 보장_건수 |  |
| 7 | 건수 | 보장_건수 |  |
| 8 | 보험료 | 보장_보험료 |  |
| 9 | 저축 | 저축_건수 |  |
| 9 | 건수 | 저축_건수 |  |
| 10 | 보험료 | 저축_보험료 |  |
| 11 | 장기 | 장기_건수 |  |
| 11 | 건수 | 장기_건수 |  |
| 12 | 보험료 | 장기_보험료 |  |
| 13 | 일반 | 일반_건수 |  |
| 13 | 건수 | 일반_건수 |  |
| 14 | 보험료 | 일반_보험료 |  |
|  | 사업단 | 사업단명 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 수금사원명 | 수금사원명 |  |
| 2 | 보험사명 | 보험사명 |  |
| 3 | 상품명 | 상품명 |  |
| 4 | 상품종류 | 상품종류 |  |
| 5 | 납입보험료 | 납입보험료 |  |
| 6 | 환산보험료 | 환산보험료 |  |
| 7 | 조정환산액 | 조정환산액 |  |
| 8 | 납입방법 | 납입방법 |  |
| 9 | 계약일자 | 계약일자 |  |
| 10 | 만기일자 | 만기일자 |  |
| 11 | 계약상태 | 계약상태 |  |
| 12 | 계약자 | 계약자 |  |
|  | 증권번호 | 증권번호 |  |

### Buttons (8)
- `btn_initRecruitFP`: **..** → `div_search_btn_initRecruitFP_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_excel`: **Excel 내려받기** → `btn_03_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[business]** `` → 출력
