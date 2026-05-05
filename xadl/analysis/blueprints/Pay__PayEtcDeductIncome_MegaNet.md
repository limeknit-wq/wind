# Pay\PayEtcDeductIncome_MegaNet.xfdl

## API Calls (7)

**1. line 139** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 182** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 286** — callback: `fn_afterSearch`
- args: `"업적년월="+sDate`
- outDatasets: ds_jigubPayType=ds_output

**4. line 308** — callback: `fn_afterSearch`
- args: `"업적년월="+sDate`
- outDatasets: ds_jigubPayType01=ds_output

**5. line 480** — callback: `fn_afterBatch`
- inDatasets: ds_input=ds_calculation

**6. line 584** — callback: `fn_afterAllDelete`
- inDatasets: ds_input=ds_inputAD

**7. line 716** — callback: ``
- inDatasets: ds_input=ds_input_section
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_IS01` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_calculation` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 등록사원코드 | STRING | 256 |

### `ds_deduct2` (1 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |

### `ds_expt` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| name | STRING | 256 |

### `ds_input` (13 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 처리사원코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 지급_공제항목 | STRING | 256 |
| 예외처리구분 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 시작월 | STRING | 256 |
| 종료월 | STRING | 256 |

### `ds_inputAD` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 예외처리구분 | STRING | 256 |

### `ds_input_section` (12 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사업단코드 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 센터코드 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 처리사원코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 지급_공제항목 | STRING | 256 |
| 예외처리구분 | STRING | 256 |
| 시작월 | STRING | 256 |
| 종료월 | STRING | 256 |

### `ds_insure2` (1 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |

### `ds_jigubPayType` (16 cols)

| Column | Type | Size |
|---|---|---|
| 항목코드 | INT | 11 |
| 업적년월 | STRING | 6 |
| 항목구분 | STRING | 5 |
| 수당항목명 | STRING | 80 |
| 지급일자 | STRING | 8 |
| 비고 | STRING | 300 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 23 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 23 |
| 항목코드 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 항목구분 | STRING | 256 |
| 수당항목명 | STRING | 256 |
| 지급일자 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_jigubPayType01` (16 cols)

| Column | Type | Size |
|---|---|---|
| 항목코드 | INT | 11 |
| 업적년월 | STRING | 6 |
| 항목구분 | STRING | 5 |
| 수당항목명 | STRING | 80 |
| 지급일자 | STRING | 8 |
| 비고 | STRING | 300 |
| 수정사원코드 | STRING | 10 |
| 수정일자 | DATETIME | 23 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | DATETIME | 23 |
| 항목코드 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 항목구분 | STRING | 256 |
| 수당항목명 | STRING | 256 |
| 지급일자 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_list` (35 cols)

| Column | Type | Size |
|---|---|---|
| 수금사원 | STRING | 255 |
| 수금사원명 | STRING | 255 |
| 지사장코드 | STRING | 255 |
| 지사장명 | STRING | 255 |
| 지급액 | STRING | 255 |
| 공제액 | STRING | 255 |
| 과표여부 | STRING | 255 |
| 기지급공제여부 | STRING | 255 |
| 원천세공제여부 | STRING | 255 |
| 지급_공제항목 | STRING | 255 |
| 비고 | STRING | 255 |
| 해당사원직접반영 | STRING | 255 |
| 분담금반영여부 | STRING | 255 |
| 시책여부 | STRING | 255 |
| 증권번호 | STRING | 255 |
| 보험사명 | STRING | 255 |
| 보험사코드 | STRING | 255 |
| 업적년월 | STRING | 255 |
| 일련번호 | STRING | 255 |
| 예외처리구분 | STRING | 255 |
| 보험사구분 | STRING | 255 |
| 수정일자 | STRING | 255 |
| 등록사원코드 | STRING | 255 |
| 엑셀등록여부 | STRING | 256 |
| 본부코드 | STRING | 255 |
| 본부명 | STRING | 255 |
| 지사코드 | STRING | 255 |
| 지사명 | STRING | 255 |
| 지점코드 | STRING | 255 |
| 지점명 | STRING | 255 |
| 센터코드 | STRING | 255 |
| 센터명 | STRING | 255 |
| 팀코드 | STRING | 255 |
| 팀명 | STRING | 255 |
| 선택여부 | STRING | 256 |

### `ds_sample` (16 cols)

| Column | Type | Size |
|---|---|---|
| 예외처리구분 | STRING | 10 |
| 지사장사원코드 | STRING | 10 |
| 수금사원명 | STRING | 50 |
| 수금사원코드 | STRING | 10 |
| 지급액 | BIGDECIMAL | 20 |
| 공제액 | BIGDECIMAL | 20 |
| 과표여부 | STRING | 2 |
| 기지급공제여부 | STRING | 2 |
| 원천세공제여부 | STRING | 2 |
| 지급_공제항목 | STRING | 100 |
| 비고 | STRING | 300 |
| 해당사원직접반영 | STRING | 2 |
| 분담금반영여부 | STRING | 2 |
| 시책여부 | STRING | 2 |
| 증권번호 | STRING | 50 |
| 보험사명 | STRING | 50 |

### `ds_yn` (2 cols)

| Column | Type | Size |
|---|---|---|
| YN_NM | STRING | 256 |
| YN_CD | STRING | 256 |

### `innerdataset` (6 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (36)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 업적년월
- `stc_02`: 15
- `sta_collectSw`: 수금사원
- `stc_03`: 15
- `sta_procSw`: 처리사원
- `stc_04`: 15
- `stc_05`: 15
- `sta_insure`: 보험사
- `stc_10`: 15
- `stc_06`: 5
- `stc_07`: 15
- `sta_deduct`: 공제항목
- `stc_08`: 15
- `stc_01`: 15
- `sta_dept`: 조직
- `sta_procSw00`: 예외구분
- `stc_11`: 15
- `stc_12`: 15
- `sta_cdJobres01`: 엑셀업로드 시 예외구분이 정확하게 설정되었는지 꼭 확인하시기 바랍니다. 
- `stc_13`: 5
- `stc_14`: 5
- `stc_16`: 5
- `sta_cdJobres02`: 공제금액도 (+)값으로 입력해주세요.
- `sta_section`: 구간조회년월
- `stc_17`: 15
- `stc_18`: 15
- `Static00`: ※ 구간조회가 필요한 경우 수금사원 또는 처리사원 선택 후 [(사원)구간조회] 버튼을 클릭 바랍니다.
- `stc_40`: 10
- `st_STitle`: 예외처리내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10

### Input Controls (9)
- **Edit** (4): edt_collectSw_cd, edt_collectSw_nm, edt_procSw_cd, edt_procSw_nm
- **Combo** (4): cbo_insure, cbo_deduct, Combo00, Combo01
- **Radio** (1): Radio00

### Combo/Radio Options
- **cbo_insure** (Combo): - 전체 - | T=사용 | F=미사용
- **cbo_deduct** (Combo): - 전체 - | T=사용 | F=미사용
- **Radio00** (Radio): 수입=수입 | 지급=지급

### UI ↔ Dataset Bindings (2)
- `div_search.cbo_deduct.value` ↔ `ds_input.`
- `div_search.Radio00.value` ↔ `ds_input.`

### Grid Columns

**`grd_list00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 수금사원명 | 수금사원명 |  |
| 2 | 사업단장코드 | 지사장코드 |  |
| 3 | 사업단장명 | 지사장명 |  |
| 4 | 지급액 | 지급액 |  |
| 5 | 공제액 | 공제액 |  |
| 6 | 과표 
여부 | 과표여부 |  |
| 7 | 기지급공제 
여부 | 기지급공제여부 |  |
| 8 | 원천세(기)공제 
여부 | 원천세공제여부 |  |
| 9 | 지급 
공제항목 | 지급_공제항목 |  |
| 10 | 비고 | 비고 |  |
| 11 | 해당사원 
직접반영 | 해당사원직접반영 |  |
| 12 | 분담금 
반영여부 | 분담금반영여부 |  |
| 13 | 시책 
여부 | 시책여부 |  |
| 14 | 증권번호 | 증권번호 |  |
| 15 | 보험사명 | 보험사명 |  |
|  | 수금사원코드 | 수금사원 |  |

**`grd_sampleJigubCode` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 수당항목명 | 수당항목명 |  |
| 2 | 비고 | 비고 |  |
|  | 항목구분 | 항목구분 |  |

**`grd_sampleJigub` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 수금사원명 | 사원명 |  |
| 2 | 수당항목명 | 수당항목명 |  |
| 3 | 금액 | 금액 |  |
| 4 | 보험사 | 보험사 |  |
| 5 | 증권번호 | 증권번호 |  |
| 6 | 비고 | 비고 |  |
|  | 수금사원코드 | 사원코드 |  |

**`grd_sampleJigubInsu` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 보험사명 | NM_CODE |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | 업적년월 | yyyy-MM |
| 2 | 예외 
구분 | 예외처리구분 |  |
| 3 | 수금사원코드 | 수금사원 |  |
| 4 | 수금사원명 | 수금사원명 |  |
| 6 | 사업단장코드 | 지사장코드 |  |
| 7 | 사업단장명 | 지사장명 |  |
| 9 | 지급액 | 지급액 |  |
| 10 | 공제액 | 공제액 |  |
| 11 | 과표 
여부 | 과표여부 |  |
| 12 | 기지급공제 
여부 | 기지급공제여부 |  |
| 13 | 원천세(기)공제 
여부 | 원천세공제여부 |  |
| 14 | 지급 
공제항목 | 지급_공제항목 |  |
| 15 | 비고 | 비고 |  |
| 16 | 해당사원 
직접반영 | 해당사원직접반영 |  |
| 17 | 분담금 
반영여부 | 분담금반영여부 |  |
| 18 | 시책 
여부 | 시책여부 |  |
| 19 | 증권번호 | 증권번호 |  |
| 20 | 보험사 | 보험사코드 |  |
| 21 | 사업단 | 본부명 |  |
| 22 | 본부 | 지사명 |  |
| 23 | 지점 | 지점명 |  |
| 24 | 센터(팀) | 센터명 |  |
| 25 | 팀 | 팀명 |  |
| 26 | 등록사원 | 등록사원코드 |  |
| 27 | 작업일 | 수정일자 |  |
|  |  | 선택여부 |  |

### Buttons (15)
- `btn_initCollectSw`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_initProcSw`: **..** → `div_search_btn_initProcSw_onclick`
- `btn_05`: **수수료집계** → `div_search_btn_05_onclick`
- `btn_Section_s`: **(사원)구간조회** → `fn_section_S`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_uploadExcel`: **예외처리 엑셀자료 업로드** → `btn_uploadExcel_onclick`
- `btn_downExcel`: **엑셀양식 다운로드** → `btn_downExcel_onclick`
- `btn_add`: **행추가** → `btn_add_onclick`
- `btn_del`: **행삭제** → `btn_del_onclick`
- `btn_01`: **일괄삭제** → `btn_allDel_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
