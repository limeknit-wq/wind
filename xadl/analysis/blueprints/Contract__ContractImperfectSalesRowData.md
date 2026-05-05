# Contract\ContractImperfectSalesRowData.xfdl

## API Calls (5)

**1. line 112** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_list"

**2. line 149** — callback: `fn_afterUploadSave`
- args: `fv_commArg`
- inDatasets: ds_input="

**3. line 327** — callback: `fn_afterTempUploadDelete`
- args: `fv_commArg`
- inDatasets: ds_input=

**4. line 358** — callback: `fn_afterTempUploadSave`
- args: `fv_commArg`
- inDatasets: ds_input=ds_listTmp:U

**5. line 374** — callback: `fn_afterTempSearch`
- args: `fv_commArg`
- inDatasets: ds_input=
- outDatasets: "=ds_list"

## DTOs (Datasets)

### `ds_input` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 조회시작일자 | STRING | 256 |
| 조회종료일자 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |

### `ds_list` (32 cols)

| Column | Type | Size |
|---|---|---|
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 최종월도 | STRING | 256 |
| 납입회차 | INT | 256 |
| 소멸해지일자 | STRING | 256 |
| 해지사유 | STRING | 256 |
| 해지상세사유 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 모집사용인코드 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 수금사용인코드 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 보험료 | BIGDECIMAL | 256 |
| 상품명 | STRING | 256 |
| 체크 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 본부 | STRING | 256 |
| 지사 | STRING | 256 |
| 월납P | STRING | 256 |
| 환산성적 | STRING | 256 |
| 보험종목 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 지급_성과 | STRING | 256 |
| 지급_모집유지 | STRING | 256 |
| 지급_수수료합계 | STRING | 256 |
| 판정사유 | STRING | 256 |
| 특이사항 | STRING | 256 |

### `ds_listTmp` (7 cols)

| Column | Type | Size |
|---|---|---|
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 최종월도 | STRING | 256 |
| 납입회차 | INT | 256 |
| 소멸해지일자 | STRING | 256 |
| 해지사유 | STRING | 256 |
| 해지상세사유 | STRING | 256 |

### `ds_sample` (7 cols)

| Column | Type | Size |
|---|---|---|
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 최종월도 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 소멸해지일자 | STRING | 256 |
| 해지사유 | STRING | 256 |
| 해지상세사유 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (32)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `sta_insure`: 보험사
- `stc_05`: 15
- `stc_06`: 15
- `sta_dept`: 조직
- `stc_23`: 5
- `stc_16`: 15
- `stc_00`: 5
- `sta_insureNum`: 증권번호
- `stc_04`: 15
- `sta_collectFP`: 수금인(FP)
- `stc_01`: 15
- `stc_02`: 15
- `stc_03`: 15
- `sta_contactorNM`: 계약자
- `stc_07`: 15
- `sta_collectFP00`: 모집인(FP)
- `stc_08`: 15
- `stc_10`: 15
- `stc_11`: 15
- `sta_contactorNM00`: 소멸일자
- `stc_12`: 15
- `stc_00`: 5
- `stc_09`: 20
- `stc_01`: 5
- `stc_05`: 15
- `stc_01`: 10
- `sta_upGridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 업로드건수
- `stc_15`: 10

### Input Controls (8)
- **Edit** (6): edt_insureNum, edt_collectFP_cd, edt_collectFP_nm, edt_contactorNM, edt_collectFP_cd00, edt_collectFP_nm00
- **Combo** (2): cbo_insure, exSheet

### Combo/Radio Options
- **exSheet** (Combo): 0=1번째시트 | 1=2번째시트 | 2=3번째시트 | 3=4번째시트 | 4=5번째시트 | 5=6번째시트 | 6=7번째시트 | 7=8번째시트 | 8=9번째시트 | 9=10번째시트

### UI ↔ Dataset Bindings (7)
- `div_search.cbo_insure.value` ↔ `ds_input.보험사코드`
- `div_search.edt_insureNum.value` ↔ `ds_input.증권번호`
- `div_search.edt_collectFP_cd.value` ↔ `ds_input.수금사원코드`
- `div_search.edt_collectFP_nm.value` ↔ `ds_input.수금사원명`
- `div_search.edt_contactorNM.value` ↔ `ds_input.계약자명`
- `div_search.edt_collectFP_cd00.value` ↔ `ds_input.모집사원코드`
- `div_search.edt_collectFP_nm00.value` ↔ `ds_input.모집사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부 |  |
| 2 | 지사 | 지사 |  |
| 3 | 지점 | 점포명 |  |
| 4 | 보험사명 | 보험사명 |  |
| 5 | 증권번호 | 증권번호 |  |
| 6 | 상품명 | 상품명 |  |
| 7 | 계약자명 | 계약자명 |  |
| 8 | 보험료 | 보험료 |  |
| 9 | 월납P | 월납P |  |
| 10 | 환산성적 | 환산성적 |  |
| 11 | 보험
 종목 | 보험종목 |  |
| 12 | 납입
 방법 | 납입방법 |  |
| 13 | 수금인 | 점포명 |  |
| 13 | 소속 | 점포명 |  |
| 14 | FP코드 | 수금사용인코드 |  |
| 15 | 사원코드 | 수금사원코드 |  |
| 16 | 사원명 | 수금사원명 |  |
| 17 | 모집인 | 모집사용인코드 |  |
| 17 | FP코드 | 모집사용인코드 |  |
| 18 | 사원코드 | 모집사원코드 |  |
| 19 | 사원명 | 모집사원명 |  |
| 20 | 계약일자 | 계약일자 |  |
| 21 | 최종월도 | 최종월도 | yyyy-MM |
| 22 | 납입
 회차 | 납입회차 |  |
| 23 | 소멸해지일자 | 소멸해지일자 |  |
| 24 | 해지사유 | 해지사유 |  |
| 25 | 해지상세사유 | 해지상세사유 |  |
| 26 | 기준수수료(지급수수료) | 지급_성과 |  |
| 26 | 성과 | 지급_성과 |  |
| 27 | 모집유지 | 지급_모집유지 |  |
| 28 | 수수료합계 | 지급_수수료합계 |  |
| 29 | 판정사유 | 판정사유 |  |
| 30 | 특이사항 | 특이사항 |  |
|  |  | 체크 |  |

**`exGrid_sample` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 보험사명 | 보험사명 |  |
| 1 | 증권번호 | 증권번호 |  |
| 2 | 최종월도 | 최종월도 |  |
| 3 | 납입회차 | 납입회차 |  |
| 4 | 소멸해지일자 | 소멸해지일자 |  |
| 5 | 해지사유 | 해지사유 |  |
| 6 | 해지상세사유 | 해지상세사유 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
| 2 | 증권번호 | 증권번호 |  |
| 3 | 상품명 | 상품명 |  |
| 4 | 계약자명 | 계약자명 |  |
| 5 | 보험료 | 보험료 |  |
| 6 | 수금인 | 점포명 |  |
| 6 | 소속 | 점포명 |  |
| 7 | FP코드 | 수금사용인코드 |  |
| 8 | 사원코드 | 수금사원코드 |  |
| 9 | 사원명 | 수금사원명 |  |
| 10 | 모집인 | 모집사용인코드 |  |
| 10 | FP코드 | 모집사용인코드 |  |
| 11 | 사원코드 | 모집사원코드 |  |
| 12 | 사원명 | 모집사원명 |  |
| 13 | 계약일자 | 계약일자 |  |
| 14 | 최종월도 | 최종월도 |  |
| 15 | 납입회차 | 납입회차 |  |
| 16 | 소멸해지일자 | 소멸해지일자 |  |
| 17 | 해지사유 | 해지사유 |  |
| 18 | 해지상세사유 | 해지상세사유 |  |
|  |  | 체크 |  |

### Buttons (11)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initCollectFP`: **..** → `div_search_btn_initCollectFP_onclick`
- `btn_initCollectFP00`: **..** → `div_search_btn_initCollectFP00_onclick`
- `btn_loadFile`: ** 파일 불러오기** → `Div00_btn_loadFile_onclick`
- `btn_exSample`: ** 엑셀 양식받기** → `Div00_btn_exSample_onclick`
- `btn_del`: **체크삭제** → `btn_del_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
