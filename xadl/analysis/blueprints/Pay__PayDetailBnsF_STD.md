# Pay\PayDetailBnsF_STD.xfdl

## API Calls (2)

**1. line 103** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 124** — callback: `fn_afterSearch2`
- args: `"보험사코드="+sInsureCD+ 
		 " 증권번호="+sNum+
		 " 사원코드="+sawonCD`
- outDatasets: ds_listDetail=ds_output

## DTOs (Datasets)

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_input` (14 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 본부코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 제휴사구분 | STRING | 256 |
| 제휴사 | STRING | 256 |
| 퇴직자여부 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 센터코드 | STRING | 256 |
| 팀코드 | STRING | 256 |

### `ds_list` (63 cols)

| Column | Type | Size |
|---|---|---|
| 업적일자 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 공유율 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직급코드 | STRING | 256 |
| 직급명 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터코드 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 팀명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 상품명 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 회차 | STRING | 256 |
| 분급구분 | STRING | 256 |
| 분급회차 | STRING | 256 |
| 수수료명 | STRING | 256 |
| 수수료구분 | STRING | 256 |
| 지급구분 | STRING | 256 |
| 납입보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 지급율 | STRING | 256 |
| FC규정지급율 | STRING | 256 |
| FC지급액 | STRING | 256 |
| 팀장코드 | STRING | 256 |
| 팀장명 | STRING | 256 |
| 팀장OV지급액 | STRING | 256 |
| 팀장OV지급율 | STRING | 256 |
| 팀장규정지급율 | STRING | 256 |
| 센터장코드 | STRING | 256 |
| 센터장명 | STRING | 256 |
| 센터장OV지급액 | STRING | 256 |
| 센터장규정지급율 | STRING | 256 |
| 지점장코드 | STRING | 256 |
| 지점장명 | STRING | 256 |
| 지점장OV지급액 | STRING | 256 |
| 지점장OV지급율 | STRING | 256 |
| 지점장규정지급율 | STRING | 256 |
| 지사장코드 | STRING | 256 |
| 지사장명 | STRING | 256 |
| 지사장OV지급액 | STRING | 256 |
| 지사장OV지급율 | STRING | 256 |
| 본부장코드 | STRING | 256 |
| 본부장명 | STRING | 256 |
| 본부장OV지급액 | STRING | 256 |
| 본부장OV지급율 | STRING | 256 |
| 본주장규정지급율 | STRING | 256 |
| 유치자코드 | STRING | 256 |
| 유치자명 | STRING | 256 |
| 유치자OV지급액 | STRING | 256 |
| 유치자OV지급율 | STRING | 256 |
| 수수료직급 | STRING | 256 |
| 등록자 | STRING | 256 |
| 보험사코드 | STRING | 256 |

### `ds_listDetail` (33 cols)

| Column | Type | Size |
|---|---|---|
| 업적일자 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 공유율 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직급코드 | STRING | 256 |
| 직급명 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지사명 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터코드 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 팀명 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 상품명 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 회차 | STRING | 256 |
| 분급구분 | STRING | 256 |
| 분급회차 | STRING | 256 |
| 수수료명 | STRING | 256 |
| 수수료구분 | STRING | 256 |
| 지급구분 | STRING | 256 |
| 납입보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 지급율 | STRING | 256 |
| 규정지급율 | STRING | 256 |
| 지급액 | STRING | 256 |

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
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 기간
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_05`: 15
- `sta_cdAuthority00`: 사원
- `sta_state02`: 증권번호
- `stc_02`: 15
- `stc_03`: 15
- `sta_caseGbn`: 보험사
- `stc_13`: 15
- `stc_10`: 15
- `stc_04`: 15
- `sta_caseGbn00`: 계약
- `stc_06`: 15
- `stc_07`: 15
- `stc_06`: 10
- `stc_11`: 5
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_01`: 10
- `st_STitle`: 조회
- `stc_00`: 10
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `stc_02`: 10
- `st_STitle00`: 증번별 지급내역
- `sta_caseGbn00`: 수수료구분
- `stc_03`: 15
- `stc_04`: 15

### Input Controls (8)
- **Edit** (3): edt_SawonCd, edt_SawonNm, Edit01
- **Combo** (1): cbo_insure
- **Radio** (3): Radio00, Radio01, rdo_caseGbn
- **CheckBox** (1): CheckBox00

### Combo/Radio Options
- **cbo_insure** (Combo): - 전체 - | T=사용 | F=미사용
- **Radio00** (Radio): 전체=전체 | 생보=생보 | 손보=손보
- **Radio01** (Radio): 전체=전체 | 신계약=신계약 | 비례=비례
- **rdo_caseGbn** (Radio): 전체=전체 | FC=FC | 관리자=관리자

### UI ↔ Dataset Bindings (3)
- `div_search.edt_SawonCd.value` ↔ `ds_input.사원코드`
- `div_search.edt_SawonNm.value` ↔ `ds_input.사원명`
- `div_search.CheckBox00.value` ↔ `ds_input.재직여부`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
| 2 | 증권번호 | 증권번호 |  |
| 3 | 공유율 | 공유율 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 직급 | 직급명 |  |
| 7 | 재직구분 | 재직구분 |  |
| 8 | 사업단 | 본부코드 |  |
| 9 | 사업단명 | 본부명 |  |
| 10 | 본부 | 지사코드 |  |
| 11 | 본부명 | 지사명 |  |
| 12 | 지점 | 지점코드 |  |
| 13 | 지점명 | 지점명 |  |
| 14 | 센터(팀) | 센터코드 |  |
| 15 | 센터(팀)명 | 센터명 |  |
| 16 | 팀 | 팀코드 |  |
| 17 | 팀명 | 팀명 |  |
| 18 | 계약일자 | 계약일자 |  |
| 19 | 상품명 | 상품명 |  |
| 20 | 상품종류 | 상품종류 |  |
| 21 | 회차 | 회차 |  |
| 22 | 분급구분 | 분급구분 |  |
| 23 | 분급회차 | 분급회차 |  |
| 24 | 수수료명 | 수수료명 |  |
| 25 | 수수료구분 | 수수료구분 |  |
| 26 | 지급구분 | 지급구분 |  |
| 27 | 납입보험료 | 납입보험료 |  |
| 28 | 환산보험료 | 환산보험료 |  |
| 29 | 지급율 | 지급율 |  |
| 30 | FC규정지급율 | FC규정지급율 |  |
| 31 | FC지급액 | FC지급액 |  |
| 32 | 팀장코드 | 팀장코드 |  |
| 33 | 팀장명 | 팀장명 |  |
| 34 | 팀장OV지급액 | 팀장OV지급액 |  |
| 35 | 팀장OV지급율 | 팀장OV지급율 |  |
| 36 | 팀장규정지급율 | 팀장규정지급율 |  |
| 37 | 센터장코드 | 센터장코드 |  |
| 38 | 센터장명 | 센터장명 |  |
| 39 | 센터장OV지급액 | 센터장OV지급액 |  |
| 40 | 센터장규정지급율 | 센터장규정지급율 |  |
| 41 | 지점장코드 | 지점장코드 |  |
| 42 | 지점장명 | 지점장명 |  |
| 43 | 지점장OV지급액 | 지점장OV지급액 |  |
| 44 | 지점장OV지급율 | 지점장OV지급율 |  |
| 45 | 지점장규정지급율 | 지점장규정지급율 |  |
| 46 | 지사장코드 | 지사장코드 |  |
| 47 | 지사장명 | 지사장명 |  |
| 48 | 지사장OV지급액 | 지사장OV지급액 |  |
| 49 | 지사장OV지급율 | 지사장OV지급율 |  |
| 50 | 본부장코드 | 본부장코드 |  |
| 51 | 본부장명 | 본부장명 |  |
| 52 | 본부장OV지급액 | 본부장OV지급액 |  |
| 53 | 본부장OV지급율 | 본부장OV지급율 |  |
| 54 | 본주장규정지급율 | 본주장규정지급율 |  |
| 55 | 유치자코드 | 유치자코드 |  |
| 56 | 유치자명 | 유치자명 |  |
| 57 | 유치자지급액 | 유치자OV지급액 |  |
| 58 | 유치자지급율 | 유치자OV지급율 |  |
| 59 | 수슈료직급 | 수슈료직급 |  |
| 60 | 등록자 | 등록자 |  |
|  | 업적일자 | 업적일자 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
| 2 | 증권번호 | 증권번호 |  |
| 3 | 공유율 | 공유율 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 직급 | 직급명 |  |
| 7 | 재직구분 | 재직구분 |  |
| 8 | 사업단 | 본부코드 |  |
| 9 | 사업단명 | 본부명 |  |
| 10 | 본부 | 지사코드 |  |
| 11 | 본부명 | 지사명 |  |
| 12 | 지점 | 지점코드 |  |
| 13 | 지점명 | 지점명 |  |
| 14 | 센터(팀) | 센터코드 |  |
| 15 | 센터(팀)명 | 센터명 |  |
| 16 | 팀 | 팀코드 |  |
| 17 | 팀명 | 팀명 |  |
| 18 | 계약일자 | 계약일자 |  |
| 19 | 상품명 | 상품명 |  |
| 20 | 상품종류 | 상품종류 |  |
| 21 | 회차 | 회차 |  |
| 22 | 분급구분 | 분급구분 |  |
| 23 | 분급회차 | 분급회차 |  |
| 24 | 수수료명 | 수수료명 |  |
| 25 | 수수료구분 | 수수료구분 |  |
| 26 | 지급구분 | 지급구분 |  |
| 27 | 납입보험료 | 납입보험료 |  |
| 28 | 환산보험료 | 환산보험료 |  |
| 29 | 지급율 | 지급율 |  |
| 30 | 규정지급율 | 규정지급율 |  |
| 31 | 지급액 | 지급액 |  |
|  | 업적일자 | 업적일자 |  |

### Buttons (8)
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_excelDt`: **상세내역 엑셀다운** → `btn_ExcelFormDown_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[required]** `Base.isEmpty(sDeptCd[0].code)` → 조직을 선택하세요.
