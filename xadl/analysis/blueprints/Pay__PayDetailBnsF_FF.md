# Pay\PayDetailBnsF_FF.xfdl

## API Calls (1)

**1. line 87** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (12 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작년월 | STRING | 255 |
| 종료년월 | STRING | 255 |
| 사업단코드 | STRING | 255 |
| 본부코드 | STRING | 255 |
| 지점코드 | STRING | 255 |
| 센터코드 | STRING | 255 |
| 팀코드 | STRING | 255 |
| 사원코드 | STRING | 10 |
| 퇴직자여부 | STRING | 1 |
| 증권번호 | STRING | 50 |
| 보험사코드 | STRING | 255 |
| 보험사구분 | STRING | 255 |

### `ds_list` (60 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 255 |
| 제휴사명 | STRING | 255 |
| 증권번호 | STRING | 255 |
| 공유율 | BIGDECIMAL | 255 |
| 사원코드 | STRING | 255 |
| 사원명 | STRING | 255 |
| 재직구분 | STRING | 255 |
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
| 계약일자 | STRING | 255 |
| 상품명 | STRING | 255 |
| 상품종류 | STRING | 255 |
| 회차 | INT | 255 |
| 분급구분 | STRING | 255 |
| 분급회차 | INT | 255 |
| 수수료명 | STRING | 255 |
| 수수료구분 | STRING | 255 |
| 지급구분 | STRING | 255 |
| 납입보험료 | BIGDECIMAL | 255 |
| 환산보험료 | BIGDECIMAL | 255 |
| 지급율 | BIGDECIMAL | 255 |
| FC지급액 | BIGDECIMAL | 255 |
| 소장코드 | STRING | 255 |
| 소장명 | STRING | 255 |
| 소장OV지급액 | INT | 255 |
| 소장OV지급율 | BIGDECIMAL | 255 |
| 지점장코드 | STRING | 255 |
| 지점장명 | STRING | 255 |
| 지점장OV지급액 | INT | 255 |
| 지점장OV지급율 | BIGDECIMAL | 255 |
| 지사장코드 | STRING | 255 |
| 지사장명 | STRING | 255 |
| 지사장OV지급액 | INT | 255 |
| 지사장OV지급율 | BIGDECIMAL | 255 |
| H지사장코드 | STRING | 255 |
| H지사장명 | STRING | 255 |
| H지사장OV지급액 | INT | 255 |
| H지사장OV지급율 | BIGDECIMAL | 255 |
| 본부장코드 | STRING | 255 |
| 본부장명 | STRING | 255 |
| 본부장OV지급액 | INT | 255 |
| 본부장OV지급율 | BIGDECIMAL | 255 |
| S본부장코드 | STRING | 255 |
| S본부장명 | STRING | 255 |
| S본부장OV지급액 | INT | 255 |
| S본부장OV지급율 | BIGDECIMAL | 255 |
| 사업단장코드 | STRING | 255 |
| 사업단장명 | STRING | 255 |
| 사업단장OV지급액 | INT | 255 |
| 사업단장OV지급율 | BIGDECIMAL | 255 |
| 수수료직급 | STRING | 255 |
| 지급타입 | STRING | 255 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (24)
- `stc_40`: 15
- `stc_02`: 3
- `stc_09`: 20
- `stc_35`: 10
- `stc_01`: 10
- `stc_02`: 3
- `sta_cdParentSearch`: 업적년월
- `sta_cdParentSearch00`: 조직
- `stc_03`: 15
- `sta_cdParentSearch01`: 사원
- `stc_04`: 15
- `stc_05`: 15
- `sta_ynRetire`: 보험사
- `stc_07`: 15
- `stc_10`: 15
- `stc_00`: 15
- `sta_ynRetire00`: 증권번호
- `stc_06`: 15
- `stc_08`: 15
- `stc_13`: 20
- `stc_14`: 15
- `stc_15`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `Static08`: CSV다운로드 중 프로그램이 정지된것처럼 보일 수 있습니다.

### Input Controls (5)
- **Edit** (3): edt_sawon_cd, edt_sawon_nm, Edit00
- **Combo** (1): cbo_insure
- **Radio** (1): rdo_insGbn

### Combo/Radio Options
- **rdo_insGbn** (Radio): 전체 | L=생보 | N=손보

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
| 2 | 증권번호 | 증권번호 |  |
| 3 | 공유율 | 공유율 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 재직구분 | 재직구분 |  |
| 7 | 사업단 | 본부명 |  |
| 8 | 본부 | 지사명 |  |
| 9 | 지점 | 지점명 |  |
| 10 | 센터(팀) | 센터명 |  |
| 11 | 팀 | 팀명 |  |
| 12 | 계약일자 | 계약일자 |  |
| 13 | 상품명 | 상품명 |  |
| 14 | 상품종류 | 상품종류 |  |
| 15 | 회차 | 회차 |  |
| 16 | 분급구분 | 분급구분 |  |
| 17 | 분급
 회차 | 분급회차 |  |
| 18 | 수수료명 | 수수료명 |  |
| 19 | 수수료구분 | 수수료구분 |  |
| 20 | 지급구분 | 지급구분 |  |
| 21 | 납입보험료 | 납입보험료 |  |
| 22 | 환산보험료 | 환산보험료 |  |
| 23 | 지급율 | 지급율 |  |
| 24 | FC지급액 | FC지급액 |  |
| 25 | 팀장코드 | 팀장코드 |  |
| 26 | 팀장명 | 팀장명 |  |
| 27 | 팀장OV지급액 | 팀장OV지급액 |  |
| 28 | 팀장OV
 지급율 | 팀장OV지급율 |  |
| 29 | 지점장코드 | 지점장코드 |  |
| 30 | 지점장명 | 지점장명 |  |
| 31 | 지점장OV지급액 | 지점장OV지급액 |  |
| 32 | 지점장OV
 지급율 | 지점장OV지급율 |  |
| 33 | 지사장코드 | 지사장코드 |  |
| 34 | 지사장명 | 지사장명 |  |
| 35 | 지사장
 OV지급액 | 지사장OV지급액 |  |
| 36 | 지사장OV
 지급율 | 지사장OV지급율 |  |
| 37 | H지사장코드 | H지사장코드 |  |
| 38 | H지사장명 | H지사장명 |  |
| 39 | H지사장OV
 지급액 | H지사장OV지급액 |  |
| 40 | H지사장OV
 지급율 | H지사장OV지급율 |  |
| 41 | 본부장코드 | 본부장코드 |  |
| 42 | 본부장명 | 본부장명 |  |
| 43 | 본부장OV
 지급액 | 본부장OV지급액 |  |
| 44 | 본부장OV
 지급율 | 본부장OV지급율 |  |
| 45 | S본부장코드 | S본부장코드 |  |
| 46 | S본부장명 | S본부장명 |  |
| 47 | S본부장OV
 지급액 | S본부장OV지급액 |  |
| 48 | S본부장OV
 지급율 | S본부장OV지급율 |  |
| 49 | 사업단장코드 | 사업단장코드 |  |
| 50 | 사업단장명 | 사업단장명 |  |
| 51 | 사업단장OV
 지급액 | 사업단장OV지급액 |  |
| 52 | 사업단장OV
 지급율 | 사업단장OV지급율 |  |
| 53 | 수수료직급 | 수수료직급 |  |
| 54 | 지급타입 | 지급타입 |  |
|  | 업적년월 | 업적년월 | ####-## |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_csvDw`: **csv 내려받기** → `btn_dwnExcel00_onclick`
- `btn_excelDwHTML`: **HTML형식 엑셀 내려받기** → `div_search_btn_excelDwHTML_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
