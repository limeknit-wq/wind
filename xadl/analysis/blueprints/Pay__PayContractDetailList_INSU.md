# Pay\PayContractDetailList_INSU.xfdl

## API Calls (1)

**1. line 80** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 255 |
| 보험사코드 | STRING | 255 |
| 점포코드 | STRING | 256 |
| 증권번호 | STRING | 30 |

### `ds_list` (36 cols)

| Column | Type | Size |
|---|---|---|
| 수령사원코드 | STRING | 256 |
| 수령사원명 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 상품구분 | STRING | 256 |
| 상품명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 제휴사명 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 최종납입일 | STRING | 256 |
| 구분 | STRING | 256 |
| 상세구분 | STRING | 256 |
| 상태 | STRING | 256 |
| 보험료 | FLOAT | 10 |
| 환산보험료 | FLOAT | 10 |
| OA환산 | FLOAT | 10 |
| 초회수수료 | FLOAT | 15 |
| 유지수수료 | FLOAT | 10 |
| 환수수수료 | FLOAT | 10 |
| OA수수료 | FLOAT | 10 |
| 기타수수료 | FLOAT | 10 |
| 수수료총액 | FLOAT | 10 |
| 총액OA제외 | FLOAT | 10 |
| 지급수수료 | FLOAT | 10 |
| 차량번호 | STRING | 256 |
| 자동차비례수수료 | FLOAT | 10 |
| 자동차성과수수료 | FLOAT | 10 |
| 수금수수료 | FLOAT | 10 |
| 제휴사구분 | STRING | 10 |
| 보종 | STRING | 50 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (20)
- `stc_40`: 15
- `stc_02`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_09`: 20
- `stc_35`: 10
- `stc_01`: 10
- `stc_02`: 3
- `sta_cdParentSearch`: 업적년월
- `sta_cdParentSearch00`: 조직
- `stc_03`: 15
- `stc_04`: 15
- `sta_ynRetire`: 보험사
- `stc_07`: 15
- `stc_10`: 15
- `stc_00`: 15
- `sta_ynRetire00`: 증권번호
- `stc_06`: 15
- `stc_08`: 15
- `stc_13`: 20
- `stc_14`: 15

### Input Controls (3)
- **Edit** (1): edt_cntrNo
- **Combo** (1): cbo_insure
- **Radio** (1): rdo_insGbn

### Combo/Radio Options
- **rdo_insGbn** (Radio): 전체 | L=생보 | N=손보

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_dwnExcel00`: **csv 내려받기** → `btn_dwnExcel00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
