# Pay\DistributeTargetSecurity_jisa.xfdl

## API Calls (3)

**1. line 107** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_output"

**2. line 279** — callback: `fn_afterHisSearch`
- args: `"보험사코드=" + insureCode
		  + " 증권번호=" +	contractCode`
- outDatasets: ds_payTarget_his=ds_output2

**3. line 322** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input2
- outDatasets: ds_payTotal=ds_output

## DTOs (Datasets)

### `ds_input` (9 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 조회구분 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 점포코드01 | STRING | 256 |
| 점포코드02 | STRING | 256 |
| 점포코드03 | STRING | 256 |
| 업적시작년월 | STRING | 256 |
| 업적종료년월 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_input2` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포코드01 | STRING | 256 |
| 점포코드02 | STRING | 256 |
| 점포코드03 | STRING | 256 |
| 지급년월 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_payTarget` (16 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 월보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 분급총수수료 | STRING | 256 |
| 대상여부 | STRING | 256 |
| 이력수 | STRING | 256 |

### `ds_payTarget_his` (18 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 분급지급년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 분급수수료총액 | STRING | 256 |
| 분급액 | STRING | 256 |
| 지급보류액 | STRING | 256 |
| 분할지급차감액 | STRING | 256 |
| 분할지급액 | STRING | 256 |
| 분할지급회차 | STRING | 256 |
| 분할대상여부 | STRING | 256 |
| 차감지급완료여부 | STRING | 256 |
| 제외처리년월 | STRING | 256 |
| 제외처리사원코드 | STRING | 256 |
| 제외대상처리일자 | STRING | 256 |
| 제외처리사유 | STRING | 256 |

### `ds_payTotal` (14 cols)

| Column | Type | Size |
|---|---|---|
| 분급지급년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 분급수수료총액 | STRING | 256 |
| 누적분할지급총액 | STRING | 256 |
| 당월분할지급총액 | STRING | 256 |
| 미지급총액 | STRING | 256 |
| 차감분할지급액 | STRING | 256 |
| 환수발생잔액지급액 | STRING | 256 |
| 제외대상잔액지급액 | STRING | 256 |
| 분할지급총액 | STRING | 256 |

### `ds_returnTarget` (15 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 환수처리분급년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 월보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 환산총수수료 | STRING | 256 |
| 대상여부 | STRING | 256 |

## UI Components

### Labels (43)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_workYearMonth`: 업적년월
- `stc_10`: 15
- `stc_18`: 20
- `stc_02`: 15
- `sta_sawon`: 대상FP
- `stc_01`: 15
- `Static02`: 조회건수
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `Static02`: 조회건수
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `stc_00`: 10
- `stc_15`: 10
- `Static02`: 분할지급 이력
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_insure`: 지급년월
- `stc_10`: 15
- `stc_18`: 20
- `stc_02`: 15
- `stc_01`: 15
- `stc_05`: 20
- `sta_sawon`: 대상FP
- `stc_02`: 15
- `stc_00`: 10
- `stc_03`: 10
- `Static00`: 지급월별 분할지급 총액
- _... and 3 more_

### Input Controls (4)
- **Edit** (4): edt_sawonCode, edt_sawonName, edt_sawonCode, edt_sawonName

### UI ↔ Dataset Bindings (4)
- `div_search.edt_sawonCode.value` ↔ `ds_input.사원코드`
- `div_search.edt_sawonName.value` ↔ `ds_input.사원명`
- `div_search2.edt_sawonCode.value` ↔ `ds_input2.사원코드`
- `div_search2.edt_sawonName.value` ↔ `ds_input2.사원명`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | FP | 증권번호 |  |
| 1 | 성명 | 증권번호 |  |
| 1 | FP | 증권번호 |  |
| 1 | 성명 | 증권번호 |  |
| 1 | 증권번호 | 증권번호 |  |
| 2 | 사번 | 분급지급년월 | yyyy-MM |
| 2 | 사번 | 분급지급년월 | yyyy-MM |
| 2 | 분급
 지급월 | 분급지급년월 | yyyy-MM |
| 3 | 지점 | 분급수수료총액 |  |
| 3 | 지점 | 분급수수료총액 |  |
| 3 | 분급
 수수료
 총액 | 분급수수료총액 |  |
| 4 | 업적년월 | 분급액 |  |
| 4 | 환수처리
 분급월 | 분급액 |  |
| 4 | 분급액 | 분급액 |  |
| 5 | 원수사 | 지급보류액 |  |
| 5 | 원수사 | 지급보류액 |  |
| 5 | 지급
 보류액 | 지급보류액 |  |
| 6 | 증권번호 | 분할지급차감액 |  |
| 6 | 증권번호 | 분할지급차감액 |  |
| 6 | 분할지급
 차감액 | 분할지급차감액 |  |
| 7 | 보험료 | 분할지급액 |  |
| 7 | 보험료 | 분할지급액 |  |
| 7 | 분할지급액 | 분할지급액 |  |
| 8 | 분급총수수료 | 분할지급회차 |  |
| 8 | 분할
 지급
 회차 | 분할지급회차 |  |
| 9 | 분할지급
 대상여부 | 분할대상여부 |  |
| 10 | 차감/지급
 완료여부 | 차감지급완료여부 |  |
| 11 | 제외
 처리월 | 제외처리년월 | yyyy-MM |
| 12 | 제외대상
 처리일자 | 제외대상처리일자 |  |
| 13 | 제외처리사유 | 제외처리사유 |  |
|  | No |  |  |
|  | No |  |  |
|  | No |  |  |

**`grd_list00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 분급
 지급월 | 분급지급년월 | yyyy-MM |
| 2 | 소속 | 본부명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지사 | 지사명 |  |
| 4 | 지점 | 지점명 |  |
| 5 | FP | 사원코드 |  |
| 5 | 사번 | 사원코드 |  |
| 6 | 성명 | 사원명 |  |
| 7 | 분급할
 수수료총액 | 분급수수료총액 |  |
| 8 | 누적분할
 지급한총액 | 누적분할지급총액 |  |
| 9 | 당월분할
 지급한총액 | 당월분할지급총액 |  |
| 10 | 미지급한
 총액 | 미지급총액 |  |
| 11 | 차감/분할
 지급액 | 차감분할지급액 |  |
| 12 | 환수발생
 잔액지급액 | 환수발생잔액지급액 |  |
| 13 | 제외대상
 잔액지급액 | 제외대상잔액지급액 |  |
| 14 | 분할지급총액 | 분할지급총액 |  |
|  | No |  |  |

### Buttons (8)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_select`: **조회** → `div_search2_btn_select_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
