# Insaorg\CorporateDocuments.xfdl

## API Calls (2)

**1. line 179** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 238** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 신청시작일자 | STRING | 256 |
| 신청종료일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 신청상태구분 | STRING | 256 |
| 신청상태 | STRING | 256 |

### `ds_list` (26 cols)

| Column | Type | Size |
|---|---|---|
| 선택 | STRING | 1 |
| 일련번호 | INT | 11 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 신청자사원코드 | STRING | 10 |
| 신청자명 | STRING | 40 |
| 신청일자 | STRING | 8 |
| 등기부등본서류 | INT | 11 |
| 법인인감1부서류 | INT | 11 |
| 법인인감2부서류 | INT | 11 |
| 발급용도 | STRING | 200 |
| 제출처 | STRING | 200 |
| 서류금액 | BIGDECIMAL | 20 |
| 비고 | STRING | 300 |
| 사업단_처리상태 | STRING | 3 |
| 사업단_승인사원코드 | STRING | 10 |
| 사업단_처리상세 | STRING | 300 |
| 본사_처리상태 | STRING | 3 |
| 본사_승인사원코드 | STRING | 10 |
| 본사_등본 | INT | 11 |
| 본사_대표1 | INT | 11 |
| 본사_대표2 | INT | 11 |
| 본사_처리상세 | STRING | 300 |

## UI Components

### Labels (19)
- `stc_40`: 15
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_23`: 5
- `stc_01`: 20
- `sta_dept`: 조직
- `stc_00`: 15
- `stc_08`: 15
- `sta_dept00`: 신청일자
- `stc_11`: 15
- `sta_FP`: 사번
- `stc_12`: 15
- `stc_16`: 15
- `st_STitle01`: 법인서류신청 리스트
- `stc_06`: 15
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]

### Input Controls (5)
- **Edit** (2): edt_SawonCd, edt_SawonNm
- **Combo** (3): Combo00, Combo01, cbo_procState2

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | No | (expr) |  |
| 2 | 신청일자 | 신청일자 |  |
| 3 | 사원정보 | 사업단명 |  |
| 3 | 사업단명 | 사업단명 |  |
| 4 | 본부명 | 본부명 |  |
| 5 | 지점명 | 지점명 |  |
| 6 | 사원코드 | 신청자사원코드 |  |
| 7 | 사원명 | 신청자명 |  |
| 9 | 신청구분 | 등기부등본서류 |  |
| 9 | 등기
 부등본 | 등기부등본서류 |  |
| 10 | 법인인감
 1부 | 법인인감1부서류 |  |
| 11 | 법인인감
 2부(1세트) | 법인인감2부서류 |  |
| 12 | 계산 | 계산 |  |
| 13 | 용도 | 발급용도 |  |
| 14 | 제출처 | 제출처 |  |
| 15 | 금액 | 서류금액 |  |
| 16 | 비고 | 비고 |  |
| 17 | 사업단승인 | 사업단_처리상태 |  |
| 17 | 처리상태 | 사업단_처리상태 |  |
| 18 | 처리상세 | 사업단_처리상세 |  |
| 19 | 본사승인 | 본사_처리상태 |  |
| 19 | 처리상태 | 본사_처리상태 |  |
| 20 | 등본 | 본사_등본 |  |
| 21 | 대표1 | 본사_대표1 |  |
| 22 | 대표2 | 본사_대표2 |  |
| 23 | 처리상세 | 본사_처리상세 |  |
|  |  | 선택 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 신청일자 | 신청일자 |  |
| 2 | 사원정보 | 사업단명 |  |
| 2 | 사업단명 | 사업단명 |  |
| 3 | 본부명 | 본부명 |  |
| 4 | 지점명 | 지점명 |  |
| 5 | 사원코드 | 신청자사원코드 |  |
| 6 | 사원명 | 신청자명 |  |
| 7 | 신청구분 | 등기부등본서류 |  |
| 7 | 등기
 부등본 | 등기부등본서류 |  |
| 8 | 법인인감
 1부 | 법인인감1부서류 |  |
| 9 | 법인인감
 2부(1세트) | 법인인감2부서류 |  |
| 10 | 용도 | 발급용도 |  |
| 11 | 제출처 | 제출처 |  |
| 12 | 금액 | 서류금액 |  |
| 13 | 비고 | 비고 |  |
| 14 | 사업단승인 | 사업단_처리상태 |  |
| 14 | 처리상태 | 사업단_처리상태 |  |
| 15 | 처리상세 | 사업단_처리상세 |  |
| 16 | 본사승인 | 본사_처리상태 |  |
| 16 | 처리상태 | 본사_처리상태 |  |
| 17 | 등본 | 본사_등본 |  |
| 18 | 대표1 | 본사_대표1 |  |
| 19 | 대표2 | 본사_대표2 |  |
| 20 | 처리상세 | 본사_처리상세 |  |
|  | No | (expr) |  |

### Buttons (12)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_02`: **행삭제** → `btn_delete_onclick`
- `btn_01`: **행추가** → `btn_add_onclick`
- `btn_11`: **사업단 처리상태변경** → `btn_state_onclick`
- `btn_12`: **본사 처리상태변경** → `btn_state_onclick`
- `btn_07`: **조회** → `fn_search`

### Popups (1)
- `pdp_commonBtn`: url=``
