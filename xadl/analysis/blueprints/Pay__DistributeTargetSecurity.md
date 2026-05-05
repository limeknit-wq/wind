# Pay\DistributeTargetSecurity.xfdl

## API Calls (9)

**1. line 128** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_output"

**2. line 164** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input="

**3. line 191** — callback: `fn_afterHisSave`
- args: `"등록사원코드="	+ gv_userId`
- inDatasets: ds_input=ds_payTarget_his:U

**4. line 345** — callback: ``
- args: `"점포코드=" + sDeptCd`
- inDatasets: ds_input=
- outDatasets: ds_orgLv=ds_list

**5. line 376** — callback: `fn_afterHisSearch`
- args: `"보험사코드=" + insureCode
		  + " 증권번호=" +	contractCode`
- outDatasets: ds_payTarget_his=ds_output2

**6. line 451** — callback: `fn_afterBatchProc`
- args: `"업적년월="			+ createDate
			  + " 점포코드="		+ sDeptCd
			  + " 등록사원코드="	+ gv_userId`

**7. line 466** — callback: `fn_afterBatchProc`
- args: `"업적년월="			+ createDate
			  + " 점포코드="		+ sDeptCd
			  + " 등록사원코드="	+ gv_userId`

**8. line 602** — callback: `fn_afterHisDelete`
- args: `"보험사코드="	+ insureCode
			  + " 증권번호="	+ contractCode`
- inDatasets: ds_input=ds_payTarget_his

**9. line 631** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input2
- outDatasets: "=ds_output3"

## DTOs (Datasets)

### `ds_doneYN` (2 cols)

| Column | Type | Size |
|---|---|---|
| CODE | STRING | 256 |
| NM | STRING | 256 |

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

### `ds_input2` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 조회구분 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 업적년월 | STRING | 6 |
| 보험사코드 | STRING | 256 |
| 계약시작일자 | STRING | 256 |
| 계약종료일자 | STRING | 256 |
| 점포코드01 | STRING | 10 |
| 점포코드02 | STRING | 10 |
| 점포코드03 | STRING | 10 |
| 점포코드04 | STRING | 10 |

### `ds_newContract` (31 cols)

| Column | Type | Size |
|---|---|---|
| 분급대상 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 순번 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 모집인사원코드 | STRING | 256 |
| 모집인사원명 | STRING | 256 |
| FP코드 | STRING | 256 |
| FP명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 상품명 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 합계보험료 | STRING | 256 |
| 월납기준보험료 | STRING | 256 |
| 환산성적 | STRING | 256 |
| 모집수당 | STRING | 256 |
| 비월납수당 | STRING | 256 |
| 선지급수당 | STRING | 256 |
| 성과수수료 | STRING | 256 |
| 미임차수수료 | STRING | 256 |
| 기타수수료 | STRING | 256 |
| 수수료합계 | STRING | 256 |
| 비고 | STRING | 256 |
| 지급대상등록여부 | STRING | 256 |

### `ds_orgLv` (1 cols)

| Column | Type | Size |
|---|---|---|
| 점포레벨 | STRING | 256 |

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

### `ds_payTarget_his` (18 cols) ★ used in transaction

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

### `ds_returnResul` (30 cols)

| Column | Type | Size |
|---|---|---|
| 분급대상 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 순번 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 모집인사원코드 | STRING | 256 |
| 모집인사원명 | STRING | 256 |
| FP코드 | STRING | 256 |
| FP명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 상품명 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 최종월도 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 보험료 | STRING | 256 |
| 환산성적 | STRING | 256 |
| 환수부활환산 | STRING | 256 |
| 환수사유 | STRING | 256 |
| 수당환수 | STRING | 256 |
| 성적수당환수 | STRING | 256 |
| 환수합계 | STRING | 256 |
| 비고 | STRING | 256 |
| 지급대상등록여부 | STRING | 256 |
| 환수대상등록여부 | STRING | 256 |

### `ds_returnTarget` (14 cols)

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

### `ds_targetYN` (2 cols)

| Column | Type | Size |
|---|---|---|
| CODE | STRING | 256 |
| NM | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (57)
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
- `stc_43`: 15
- `stc_00`: 10
- `stc_01`: 15
- `sta_sawon00`: 분급시작년월
- `Static02`: 조회건수
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `stc_43`: 15
- `stc_00`: 10
- `stc_15`: 10
- `Static02`: 분할지급 이력
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_43`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_insure`: 원수사
- `stc_10`: 15
- `stc_18`: 20
- `stc_02`: 15
- `sta_conDate`: 계약일자
- `stc_01`: 15
- _... and 17 more_

### Input Controls (3)
- **Edit** (2): edt_sawonCode, edt_sawonName
- **Combo** (1): cbo_insure

### Combo/Radio Options
- **cbo_insure** (Combo): - 전체 - | T=사용 | F=미사용

### UI ↔ Dataset Bindings (3)
- `div_search2.cbo_insure.value` ↔ `ds_input2.보험사코드`
- `div_search.edt_sawonCode.value` ↔ `ds_input.사원코드`
- `div_search.edt_sawonName.value` ↔ `ds_input.사원명`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | FP |  |  |
| 1 | 성명 |  |  |
| 1 | FP |  |  |
| 1 | 성명 |  |  |
| 1 | 증권번호 |  |  |
| 1 | No |  |  |
| 1 | No |  |  |
| 2 | 사번 | 업적년월 | yyyy-MM |
| 2 | 사번 | 업적년월 | yyyy-MM |
| 2 | 분급
 지급월 | 업적년월 | yyyy-MM |
| 2 | 업적년월 | 업적년월 | yyyy-MM |
| 2 | 업적년월 | 업적년월 | yyyy-MM |
| 3 | 지점 | 보험사명 |  |
| 3 | 지점 | 보험사명 |  |
| 3 | 분급
 수수료
 총액 | 보험사명 |  |
| 3 | 원수사 | 보험사명 |  |
| 3 | 원수사 | 보험사명 |  |
| 4 | 업적년월 | 증권번호 |  |
| 4 | 환수처리
 분급월 | 증권번호 |  |
| 4 | 분급액 | 증권번호 |  |
| 4 | 증권번호 | 증권번호 |  |
| 4 | 증권번호 | 증권번호 |  |
| 5 | 원수사 | 본부명 |  |
| 5 | 원수사 | 본부명 |  |
| 5 | 지급
 보류액 | 본부명 |  |
| 5 | 본부명 | 본부명 |  |
| 5 | 본부명 | 본부명 |  |
| 6 | 증권번호 | 지사명 |  |
| 6 | 증권번호 | 지사명 |  |
| 6 | 분할지급
 차감액 | 지사명 |  |
| 6 | 지사명 | 지사명 |  |
| 6 | 지사명 | 지사명 |  |
| 7 | 분급총수수료 | 지점명 |  |
| 7 | 분할지급액 | 지점명 |  |
| 7 | 지점명 | 지점명 |  |
| 7 | 지점명 | 지점명 |  |
| 8 | 분할
 지급
 회차 | 모집인사원코드 |  |
| 8 | 모집인 | 모집인사원코드 |  |
| 8 | 사번 | 모집인사원코드 |  |
| 8 | 모집인 | 모집인사원코드 |  |
| 8 | 사번 | 모집인사원코드 |  |
| 9 | 분할지급
 대상여부 | 모집인사원명 |  |
| 9 | 성명 | 모집인사원명 |  |
| 9 | 성명 | 모집인사원명 |  |
| 10 | 차감/지급
 완료여부 | FP코드 |  |
| 10 | FP코드 | FP코드 |  |
| 10 | 코드 | FP코드 |  |
| 10 | FP코드 | FP코드 |  |
| 10 | 코드 | FP코드 |  |
| 11 | 제외
 처리월 | FP명 |  |
| 11 | 성명 | FP명 |  |
| 11 | 성명 | FP명 |  |
| 12 | 제외대상
 처리일자 | 계약일자 |  |
| 12 | 계약일자 | 계약일자 |  |
| 12 | 계약일자 | 계약일자 |  |
| 13 | 제외처리사유 | 계약자명 |  |
| 13 | 계약자명 | 계약자명 |  |
| 13 | 계약자명 | 계약자명 |  |
| 14 | 피보험자 | 상품명 |  |
| 14 | 상품명 | 상품명 |  |
| 15 | 상품명 | 납입방법 |  |
| 15 | 납입방법 | 납입방법 |  |
| 16 | 납입방법 | 최종월도 | yyyy-MM |
| 16 | 최종월도 | 최종월도 | yyyy-MM |
| 17 | 합계보험료 | 납입회차 |  |
| 17 | 납입회차 | 납입회차 |  |
| 18 | 월납
 기준보험료 | 보험료 |  |
| 18 | 보험료 | 보험료 |  |
| 19 | 환산성적 | 환산성적 |  |
| 19 | 환산성적 | 환산성적 |  |
| 20 | 모집수당 | 환수부활환산 |  |
| 20 | 환수부활환산 | 환수부활환산 |  |
| 21 | 비월납수당 | 환수사유 |  |
| 21 | 환수사유 | 환수사유 |  |
| 22 | 선지급수당 | 수당환수 |  |
| 22 | 수당환수 | 수당환수 |  |
| 23 | 성과수수료 | 성적수당환수 |  |
| 23 | 성적수당환수 | 성적수당환수 |  |
| 24 | 미임차수수료 | 환수합계 |  |
| 24 | 환수합계 | 환수합계 |  |
| 25 | 기타수수료 | 비고 |  |
| 25 | 비고 | 비고 |  |
| 26 | 수수료합계 | 수수료합계 |  |
| 27 | 비고 | 비고 |  |
|  | No | 분급대상 |  |
|  | No | 분급대상 |  |
|  | No | 분급대상 |  |
|  | 분급
 대상 | 분급대상 |  |
|  | 분급
 대상 | 분급대상 |  |

### Buttons (15)
- `btn_02`: **행삭제** → `Tab00_tabpage1_btn_02_onclick`
- `btn_exceptHis`: **제외처리** → `Tab00_tabpage1_btn_exceptHis_onclick`
- `btn_batchCreate`: **일괄생성** → `Tab00_tabpage1_btn_batchCreate_onclick`
- `btn_02`: **행삭제** → `Tab00_tabpage1_btn_02_onclick`
- `btn_returnHis`: **환수처리** → `Tab00_tabpage2_btn_returnHis_onclick`
- `btn_02`: **전체삭제** → `btn_02_onclick`
- `btn_select`: **조회** → `div_search2_btn_select_onclick`
- `btn_add`: **대상등록** → `div_search2_btn_add_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **전체추가** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[business]** `` → 환수대상에, [환수처리분급월]을 업적년월 + 1개월로 수정해주세요 !
