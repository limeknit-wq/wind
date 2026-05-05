# Risk\FPInterestAgreement.xfdl

## API Calls (2)

**1. line 94** — callback: `fn_afterSearch`
- args: `"점포코드="		+ nDeptCD
		  + " 작업시작일자="	+ nSDate
		  + " 작업종료일자="	+ nEDate`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 140** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 20 |
| 사원명 | STRING | 50 |
| 주민번호 | STRING | 26 |
| 최종결과 | STRING | 256 |

### `ds_list` (26 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 256 |
| 등록사유 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 입사일자 | STRING | 256 |
| 퇴사일자 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보종 | STRING | 256 |
| 보험료 | STRING | 256 |
| 회차 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 주피보험자명 | STRING | 256 |
| 최종납입월 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 수금상태 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 소멸일자 | STRING | 256 |
| 납입주기 | STRING | 256 |
| 상품명 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 수금사원명 | STRING | 256 |

### `ds_list2` (15 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 입사일자 | STRING | 256 |
| 퇴사일자 | STRING | 256 |
| 전월신계약발생비율 | STRING | 256 |
| 전월신계약건수 | STRING | 256 |
| 전체관심계약건수 | STRING | 256 |
| 신규입사자 | STRING | 256 |
| 신규지점 | STRING | 256 |
| 고액미유지 | STRING | 256 |
| 인사유의자 | STRING | 256 |
| 지표하위자 | STRING | 256 |
| 개별등록 | STRING | 256 |

### `ds_listTmp` (1 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (22)
- `stc_09`: 20
- `stc_35`: 10
- `stc_04`: 10
- `sta_FP`: 사원
- `stc_05`: 15
- `sta_dept01`: 최종결과
- `stc_01`: 15
- `stc_06`: 15
- `stc_02`: 10
- `sta_dept00`: 조직
- `stc_00`: 20
- `stc_03`: 15
- `stc_07`: 15
- `sta_dept02`: 기준년월
- `stc_08`: 15
- `stc_10`: 15
- `stc_01`: 10
- `Static02`: 관심계약 유지관리
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `sta_dept01`: 주민번호
- `stc_06`: 15

### Input Controls (4)
- **Edit** (2): edt_FPnm, edt_FPcd
- **Combo** (1): cbo_gubun
- **Radio** (1): Radio00

### Combo/Radio Options
- **Radio00** (Radio): A=보기 | B=닫기

### UI ↔ Dataset Bindings (3)
- `div_search.edt_FPcd.value` ↔ `ds_input.사원코드`
- `div_search.edt_FPnm.value` ↔ `ds_input.사원명`
- `div_search.cbo_gubun.value` ↔ `ds_input.최종결과`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 등록사유 | 지점명 |  |
| 1 | 지점명 | 지점명 |  |
| 2 | 관련사원 | 사원코드 |  |
| 2 | 사업단명 | 사원코드 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 지점명 | 사원명 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 사원코드 | 입사일자 |  |
| 4 | 입사일자 | 입사일자 |  |
| 5 | 사원명 | 퇴사일자 |  |
| 5 | 퇴사일자 | 퇴사일자 |  |
| 6 | 입사일자 | 전월신계약발생비율 |  |
| 6 | 전월신계약
 발생비율 | 전월신계약발생비율 |  |
| 7 | 퇴사일자 | 전월신계약건수 |  |
| 7 | 전월신계약
 건수 | 전월신계약건수 |  |
| 8 | 계약정보 | 전체관심계약건수 |  |
| 8 | 보험사 | 전체관심계약건수 |  |
| 8 | 전체관심계약
 건수 | 전체관심계약건수 |  |
| 9 | 증권번호 | 신규입사자 |  |
| 9 | 신규입사자 | 신규입사자 |  |
| 10 | 보종 | 신규지점 |  |
| 10 | 신규지점 | 신규지점 |  |
| 11 | 보험료 | 고액미유지 |  |
| 11 | 고액미유지 | 고액미유지 |  |
| 12 | 회차 | 인사유의자 |  |
| 12 | 인사유의자 | 인사유의자 |  |
| 13 | 계약자 | 지표하위자 |  |
| 13 | 지표하위자 | 지표하위자 |  |
| 14 | 피보험자 | 개별등록 |  |
| 14 | 개별등록 | 개별등록 |  |
| 15 | 최종납입월 | 최종납입월 |  |
| 16 | 계약상태 | 계약상태 |  |
| 17 | 수금상태 | 수금상태 |  |
| 18 | 계약일자 | 계약일자 |  |
| 19 | 소멸일자 | 소멸일자 |  |
| 20 | 납입주기 | 납입주기 |  |
| 21 | 상품명 | 상품명 |  |
| 22 | 모집인코드 | 모집사원코드 |  |
| 23 | 모집인 | 모집사원명 |  |
| 24 | 수금인코드 | 수금사원코드 |  |
| 25 | 수금인 | 수금사원명 |  |
|  |  | 사업단명 |  |
|  | 관련사원 | 사업단명 |  |
|  | 사업단명 | 사업단명 |  |

### Buttons (10)
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `Button00`: **관심계약 집계** → `div_search_Button00_onclick`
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

## Validations (2)

- **[business]** `comSys.transNullToEmpty(vSNum) != ""` → 등록된 입사신청서가 없습니다.
- **[business]** `comSys.showMsg(sYear+"년 "+sMonth+"월 기준으로 관심계약 데이터를 생성하시겠습니까?", "Q")` → dd
