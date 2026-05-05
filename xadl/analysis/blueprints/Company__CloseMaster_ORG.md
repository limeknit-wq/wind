# Company\CloseMaster_ORG.xfdl

## API Calls (2)

**1. line 65** — callback: ``
- args: `MOD=B`
- outDatasets: ds_insureCD=ds_output

**2. line 95** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_LastEdit` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종수정일 | STRING | 256 |

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 20 |
| 점포코드 | STRING | 10 |
| 업적년월 | STRING | 6 |

### `ds_insureCD` (4 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| ISRCORPNM | STRING | 256 |
| NO_SORT | STRING | 256 |
| YN_USE | STRING | 256 |

### `ds_list` (35 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 10 |
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 256 |
| 직상점포코드 | STRING | 10 |
| 점포레벨 | STRING | 10 |
| 사업단명 | STRING | 256 |
| 사업단 | STRING | 10 |
| 본부명 | STRING | 256 |
| 본부 | STRING | 10 |
| 지점명 | STRING | 256 |
| 지점 | STRING | 10 |
| 센터명 | STRING | 256 |
| 센터 | STRING | 10 |
| 팀명 | STRING | 256 |
| 팀 | STRING | 10 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 전화번호 | STRING | 256 |
| 팩스번호 | STRING | 256 |
| 시작년월 | STRING | 20 |
| 종료년월 | STRING | 20 |
| 개설일자 | STRING | 20 |
| 폐쇄일자 | STRING | 20 |
| 비고 | STRING | 256 |
| 사용여부 | STRING | 256 |
| 협회등록지점장코드 | STRING | 256 |
| 협회등록지점장명 | STRING | 256 |
| 협회신고구분 | STRING | 256 |
| 협회신고일 | STRING | 256 |
| 협회지점번호 | STRING | 256 |
| 협회폐쇄일 | STRING | 256 |
| 지역코드 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 등록일자 | STRING | 256 |
| 점포레벨_new | STRING | 2 |

### `ds_list_csv` (34 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 보험사코드 | STRING | 50 |
| 증권번호 | STRING | 20 |
| 납입회차 | INT | 11 |
| 도래회차 | INT | 11 |
| 수금반영일자 | STRING | 8 |
| 관리_점포명 | STRING | 50 |
| 관리인사번 | STRING | 10 |
| 관리인사원명 | STRING | 30 |
| 모집_점포명 | STRING | 50 |
| 모집인사용인 | STRING | 20 |
| 모집인사번 | STRING | 10 |
| 모집인사원명 | STRING | 30 |
| 수금_점포명 | STRING | 50 |
| 수금인사용인 | STRING | 20 |
| 수금인사원코드 | STRING | 10 |
| 수금인사원명 | STRING | 30 |
| 계약자명 | STRING | 50 |
| 보험료 | BIGDECIMAL | 20 |
| 입금보험료 | BIGDECIMAL | 20 |
| 최종월도 | STRING | 6 |
| 수금상태 | STRING | 50 |
| 계약상태 | STRING | 50 |
| 원수사계약상태 | STRING | 50 |
| 최종입금일 | STRING | 8 |
| 수금방법 | STRING | 10 |
| 계약일자 | STRING | 8 |
| 이체일자 | STRING | 8 |
| 계약자연락처 | STRING | 13 |
| 총환산P | BIGDECIMAL | 20 |
| 수정일자 | STRING | 8 |
| 최종반영처리내용 | STRING | 256 |
| 상품명 | STRING | 256 |
| 주피보험자명 | STRING | 80 |

## UI Components

### Labels (17)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_03`: 5
- `stc_01`: 15
- `stc_02`: 15
- `sta_ynRetire01`: 마감년월
- `stc_05`: 15
- `stc_16`: 15
- `stc_27`: 15
- `stc_04`: 20
- `stc_21`: 15

### Grid Columns

**`grd_payList` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 점포코드 | 점포코드 |  |
| 2 | 조직명 | 점포명 |  |
| 3 | 점포레벨 | 점포레벨_new |  |
| 4 | 사업단명 | 사업단명 |  |
| 5 | 사업단코드 | 사업단 |  |
| 6 | 본부명 | 본부명 |  |
| 7 | 본부코드 | 본부 |  |
| 8 | 지점명 | 지점명 |  |
| 9 | 지점코드 | 지점 |  |
| 10 | 센터명 | 센터명 |  |
| 11 | 센터코드 | 센터 |  |
| 12 | 팀명 | 팀명 |  |
| 13 | 팀코드 | 팀 |  |
| 14 | 우편번호 | 우편번호 |  |
| 15 | 주소 | 주소 |  |
| 16 | 전화번호 | 전화번호 |  |
| 17 | 팩스번호 | 팩스번호 |  |
| 18 | 개설일자 | 개설일자 |  |
| 19 | 폐쇄일자 | 폐쇄일자 |  |
| 20 | 비고 | 비고 |  |
| 21 | 사용여부 | 사용여부 |  |
| 22 | 협회등록지점장코드 | 협회등록지점장코드 |  |
| 23 | 협회등록지점장명 | 협회등록지점장명 |  |
| 24 | 협회신고구분 | 협회신고구분 |  |
| 25 | 협회신고일 | 협회신고일 |  |
| 26 | 협회지점번호 | 협회지점번호 |  |
| 27 | 협회폐쇄일 | 협회폐쇄일 |  |
| 28 | 등록사원코드 | 등록사원코드 |  |
| 29 | 마감데이터등록일 | 등록일자 |  |
|  | 마감년월 | 업적년월 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `Button03`: **CSV** → `div_search_Button03_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
