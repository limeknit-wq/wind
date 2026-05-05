# Pay\PayEmpRateF_FF.xfdl

## API Calls (5)

**1. line 99** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_in_tree
- outDatasets: ds_tree=ds_output

**2. line 186** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**3. line 246** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**4. line 498** — callback: `fn_afterAllDelete`
- inDatasets: ds_input=ds_inputDel:A

**5. line 541** — callback: `fn_afterDelete`
- args: `"SEQ="+seq
					+" 업적년월"+strStartDate`
- inDatasets: ds_input=

## DTOs (Datasets)

### `ds_in_tree` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 256 |
| sGbn | STRING | 256 |

### `ds_input` (9 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 구분 | STRING | 256 |
| 사업단코드 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 센터코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 직급명 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_inputDel` (5 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 사업단코드 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 센터코드 | STRING | 256 |

### `ds_list` (30 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 256 |
| 업적년월 | STRING | 256 |
| 사업단코드 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터코드 | STRING | 256 |
| 센터명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직급코드 | STRING | 256 |
| 직책명 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 생보지급율 | STRING | 256 |
| 손보지급율 | STRING | 256 |
| 일반지급율 | STRING | 256 |
| 자동차지급율 | STRING | 256 |
| 해촉지급율 | STRING | 256 |
| 구분 | STRING | 256 |
| 위촉일자 | STRING | 10 |
| 해촉일자 | STRING | 10 |
| 유지가감율 | STRING | 256 |
| 해촉시지급관리자코드 | STRING | 10 |
| 해촉시지급관리자명 | STRING | 50 |
| 해촉시관리자반영여부 | STRING | 1 |
| 해촉자산출여부 | STRING | 256 |

### `ds_tree` (7 cols)

| Column | Type | Size |
|---|---|---|
| lvl | INT | 11 |
| 점포코드 | STRING | 50 |
| 점포명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| NM_CODE | STRING | 40 |
| 퇴직색상 | STRING | 30 |

## UI Components

### Labels (18)
- `stc_40`: 10
- `st_STitle`: 지급규정등록
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_09`: 20
- `stc_35`: 10
- `stc_04`: 10
- `stc_00`: 15
- `stc_13`: 15
- `stc_02`: 20
- `sta_gbnDt01`: 사원
- `stc_16`: 10
- `Static00`: 업적년월
- `stc_01`: 15
- `st_STitle00`: 조직
- `stc_01`: 3
- `Static05`: 권한 전체의 경우 입력가능 포맷,  그 외 권한은 입력 불가 포맷임.  항목 수정시 그리드 포맷 확인할것.
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]

### Input Controls (3)
- **Edit** (2): edt_empNo, edt_empNm
- **CheckBox** (1): chk_closeYn

### UI ↔ Dataset Bindings (2)
- `div_search.edt_empNo.value` ↔ `ds_input.사원코드`
- `div_search.edt_empNm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`입력`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 센터 | 센터명 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 위촉일자 | 위촉일자 |  |
| 8 | 해촉일자 | 해촉일자 |  |
| 9 | 직급 | 직책명 |  |
| 10 | 재직구분 | 재직구분 |  |
| 11 | 업적년월 | 종료일자 | yyyy-MM |
| 12 | 생보
 지급율 | 생보지급율 | ##0.00 |
| 13 | 손보
 지급율 | 손보지급율 | ##0.00 |
| 14 | 일반
 지급율 | 일반지급율 | ##0.00 |
| 15 | 자동차
 지급율 | 자동차지급율 | ##0.00 |
| 16 | 해촉
 지급율 | 해촉지급율 | ##0.00 |
| 17 | 유지
 가감율 | 유지가감율 | ##0.00 |
| 18 | 이관
 대상자코드 | 해촉시지급관리자코드 |  |
| 19 | 이관대상자명 | 해촉시지급관리자명 |  |
| 22 | 18개월미만
 근무자산출여부 | 해촉자산출여부 |  |
|  |  | 규정삭제 |  |

**`exGrid00` (format=`조회`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 센터 | 센터명 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 위촉일자 | 위촉일자 |  |
| 7 | 해촉일자 | 해촉일자 |  |
| 8 | 직급 | 직책명 |  |
| 9 | 재직구분 | 재직구분 |  |
| 10 | 업적년월 | 종료일자 | yyyy-MM |
| 11 | 생보
 지급율 | 생보지급율 | ##0.00 |
| 12 | 손보
 지급율 | 손보지급율 | ##0.00 |
| 13 | 일반
 지급율 | 일반지급율 | ##0.00 |
| 14 | 자동차
 지급율 | 자동차지급율 | ##0.00 |
| 15 | 해촉
 지급율 | 해촉지급율 | ##0.00 |
| 16 | 유지
 가감율 | 유지가감율 | ##0.00 |
| 17 | 이관
 대상자코드 | 해촉시지급관리자코드 |  |
| 18 | 이관대상자명 | 해촉시지급관리자명 |  |
| 19 | 18개월미만
 근무자산출여부 | 해촉자산출여부 |  |
|  | 사업단 |  |  |

**`exGrid01` (format=`입력`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 센터 | 센터명 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 위촉일자 | 위촉일자 |  |
| 8 | 해촉일자 | 해촉일자 |  |
| 9 | 직급 | 직책명 |  |
| 10 | 재직구분 | 재직구분 |  |
| 11 | 업적년월 | 종료일자 | yyyy-MM |
| 12 | 생보
 지급율 | 생보지급율 | ##0.00 |
| 13 | 손보
 지급율 | 손보지급율 | ##0.00 |
| 14 | 일반
 지급율 | 일반지급율 | ##0.00 |
| 15 | 자동차
 지급율 | 자동차지급율 | ##0.00 |
| 16 | 해촉
 지급율 | 해촉지급율 | ##0.00 |
| 17 | 유지
 가감율 | 유지가감율 | ##0.00 |
| 18 | 이관
 대상자코드 | 해촉시지급관리자코드 |  |
| 19 | 이관대상자명 | 해촉시지급관리자명 |  |
| 22 | 18개월미만
 근무자산출여부 | 해촉자산출여부 |  |
|  |  | 규정삭제 |  |

### Buttons (11)
- `btn_basicSet`: **기초설정** → `btn_basicSet_onclick`
- `btn_ruleCopy`: **복사** → `btn_ruleCopy_onclick`
- `btn_initCollectSw`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_allDel`: **규정전체삭제** → `btn_allDel_onclick`
- `btn_ruleCopy00`: **전월복사** → `btn_ruleCopy00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
