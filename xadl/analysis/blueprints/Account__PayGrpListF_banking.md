# Account\PayGrpListF_banking.xfdl

## API Calls (1)

**1. line 84** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 보류여부 | STRING | 256 |
| 퇴직자제외 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_list` (19 cols)

| Column | Type | Size |
|---|---|---|
| 업적일자 | STRING | 10 |
| 지급일자 | STRING | 10 |
| 주민번호 | STRING | 20 |
| 은행코드 | STRING | 10 |
| 은행명 | STRING | 50 |
| 계좌번호 | STRING | 50 |
| 예금주 | STRING | 256 |
| 세전지급액 | STRING | 50 |
| 소득세 | STRING | 50 |
| 주민세 | STRING | 50 |
| 금액 | STRING | 50 |
| 사원명 | STRING | 50 |
| 사원코드 | STRING | 50 |
| 재직구분 | STRING | 10 |
| 사업단명 | STRING | 50 |
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 센터명 | STRING | 50 |
| 보류여부 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (19)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 지급년월
- `sta_sw`: 사원
- `stc_04`: 15
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_02`: 15
- `sta_sw00`: 보류여부
- `stc_03`: 15
- `stc_05`: 15
- `stc_40`: 10
- `st_STitle`: 최종 인별 지급 파일
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `st_STitle00`: 해당 그리드 (엑셀 다운용임)-삭제불가

### Input Controls (4)
- **Edit** (2): edt_SawonCd, edt_SawonNm
- **Combo** (1): cbo_YN06
- **CheckBox** (1): CheckBox01

### Combo/Radio Options
- **cbo_YN06** (Combo): - 전체 - | 1=보류 | 0=정상

### UI ↔ Dataset Bindings (2)
- `div_search.edt_SawonCd.value` ↔ `ds_input.사원코드`
- `div_search.edt_SawonNm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지급일자 | 지급일자 |  |
| 2 | 주민번호 | 주민번호 | ######-####### |
| 3 | 은행코드 | 은행코드 |  |
| 4 | 은행명 | 은행명 |  |
| 5 | 계좌번호 | 계좌번호 |  |
| 6 | 예금주 | 예금주 |  |
| 7 | 세전지급액 | 세전지급액 |  |
| 8 | 소득세 | 소득세 |  |
| 9 | 주민세 | 주민세 |  |
| 10 | 금액 | 금액 |  |
| 11 | 사원명 | 사원명 |  |
| 12 | 사원코드 | 사원코드 |  |
| 13 | 재직구분 | 재직구분 |  |
| 14 | 사업단 | 사업단명 |  |
| 15 | 본부 | 본부명 |  |
| 16 | 지점 | 지점명 |  |
| 17 | 센터(팀) | 센터명 |  |
| 18 | 보류대상 | 보류여부 |  |
|  | 업적일자 | 업적일자 | ####-## |

**`exGrid01_Excel` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 본부명 |  |
| 2 | 지점명 | 지점명 |  |
| 3 | 팀명 | 팀명 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 직책 | 직책명 |  |
| 7 | 금월
 수입금액 | 당월수입금액 |  |
| 8 | 소득금액 | 소득금액 |  |
| 9 | 과세표준 | 세전지급액 |  |
| 10 | 소득세 | 소득세 |  |
| 11 | 주민세 | 주민세 |  |
| 12 | 지원보증보험
 공제금액 | 지원보증보험료공제액 |  |
| 13 | 공제금액
 합계 | 기타공제합계 |  |
| 14 | 공제총액 | 공제합계 |  |
| 15 | 전월미환수 | 전월미환수합계 |  |
| 16 | 당월미환수 | 당월환수금액 |  |
| 17 | 실지급액 | 실지급액 |  |
| 18 | 실이체금액 | 실이체금액 |  |
| 19 | 은행명 | 은행명 |  |
| 20 | 계좌번호 | 계좌번호 |  |
| 21 | 예금주 | 예금주 |  |
| 22 | 주민번호 | 주민번호 |  |
|  | 지급년월 | 지급년월 |  |

### Buttons (7)
- `btn_reset00`: **...** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
