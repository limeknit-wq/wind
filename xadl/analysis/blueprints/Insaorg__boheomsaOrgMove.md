# Insaorg\boheomsaOrgMove.xfdl

## API Calls (3)

**1. line 185** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 214** — callback: `fn_afterSearch2`
- args: `"신청일련번호="+cSeq+" 신청상태구분="+handlGbn+" 신청상태="+handlValue+" 점포코드="+sCd_Dept`
- outDatasets: ds_detail=ds_output

**3. line 393** — callback: `fn_afterSave`

## DTOs (Datasets)

### `ds_applyCut` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

### `ds_applyCut2` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

### `ds_detail` (27 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | INT | 11 |
| 신청일련번호 | INT | 11 |
| 선택 | STRING | 1 |
| 신청일자 | STRING | 8 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 주민번호 | STRING | 30 |
| 사용인코드 | STRING | 30 |
| 현소속지점코드 | STRING | 10 |
| 현소속지점명 | STRING | 80 |
| 변경후지점코드 | STRING | 10 |
| 변경후지점명 | STRING | 80 |
| 동일사업단여부 | STRING | 1 |
| 동일사업단사유 | STRING | 100 |
| 사업단_처리상태 | STRING | 10 |
| 사업단_처리상태일자 | STRING | 8 |
| 사업단_처리내용 | STRING | 100 |
| 본사_처리상태 | STRING | 10 |
| 본사_처리상태일자 | STRING | 8 |
| 본사_처리내용 | STRING | 100 |
| 보험사코드 | STRING | 10 |
| 차수 | INT | 11 |

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작년월 | STRING | 256 |
| 종료년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 접수명 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |

### `ds_list` (16 cols)

| Column | Type | Size |
|---|---|---|
| 일정년월 | STRING | 6 |
| 보험사코드 | STRING | 10 |
| 차수 | INT | 11 |
| 접수명 | STRING | 100 |
| 처리일자 | STRING | 8 |
| 신청시작일자 | STRING | 8 |
| 신청종료일자 | STRING | 8 |
| 비고 | STRING | 300 |
| 신청수 | INT | 11 |
| 사업단_승인수 | INT | 11 |
| 사업단_반려수 | INT | 11 |
| 총접수건 | INT | 11 |
| 일련번호 | INT | 11 |
| 보험사명 | STRING | 40 |
| 일정구분 | STRING | 10 |
| 보험사구분 | STRING | 4 |

### `ds_list2` (26 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | INT | 11 |
| 신청일련번호 | INT | 11 |
| 선택 | STRING | 1 |
| No | STRING | 1 |
| 신청일자 | STRING | 8 |
| 채널명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지사명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 주민번호 | STRING | 30 |
| 사용인코드 | STRING | 30 |
| 현소속지점코드 | STRING | 10 |
| 현소속지점명 | STRING | 80 |
| 변경후지점코드 | STRING | 10 |
| 변경후지점명 | STRING | 80 |
| 동일사업단여부 | STRING | 1 |
| 동일사업단사유 | STRING | 100 |
| 진행상태 | STRING | 10 |
| 진행처리일자 | STRING | 8 |
| 처리내용 | STRING | 100 |
| 보험사코드 | STRING | 10 |
| 신청차수 | INT | 11 |
| 마감여부 | STRING | 1 |

### `ds_magamYN` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (34)
- `stc_16`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_01`: 10
- `sta_gridListCnt2`: [총 <b v='true'>0</b> 건]
- `st_STitle00`: 보험사 소속이동신청 리스트
- `stc_03`: 15
- `stc_15`: 10
- `stc_40`: 15
- `stc_02`: 15
- `st_STitle01`: 보험사 신청 리스트
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_04`: 10
- `stc_02`: 15
- `stc_01`: 20
- `sta_cdJobres01`: 보험사
- `stc_06`: 15
- `sta_dept00`: 신청년월
- `stc_07`: 15
- `stc_08`: 5
- `stc_10`: 20
- `sta_FP`: 사원
- `stc_05`: 15
- `stc_03`: 15
- `sta_cdJobres00`: 신청접수명
- `stc_11`: 15
- `stc_06`: 15
- `stc_07`: 15
- `stc_04`: 15
- `stc_08`: 15

### Input Controls (7)
- **Edit** (3): edt_SawonCd, edt_SawonNm, Edit00
- **Combo** (4): Combo00, Combo00, Combo01, cbo_procState2

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사코드 | 보험사코드 |  |
| 2 | 차수 | 차수 |  |
| 3 | 접수명 | 접수명 |  |
| 4 | 처리일자 | 처리일자 |  |
| 5 | 신청기간 | 신청시작일자 |  |
| 5 | 시작일자 | 신청시작일자 |  |
| 6 | 종료일자 | 신청종료일자 |  |
| 7 | 비고 | 비고 |  |
| 8 | 신청 | 신청수 |  |
| 9 | 사업단
 승인 | 사업단_승인수 |  |
| 10 | 사업단
 반려 | 사업단_반려수 |  |
| 11 | 총
 접수건 | 총접수건 |  |
|  | 일정년월 | 일정년월 | yyyy-MM |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | No | (expr) |  |
| 2 | 신청일자 | 신청일자 |  |
| 3 | 신청사원정보 | 사업단명 |  |
| 3 | 사업단 | 사업단명 |  |
| 4 | 본부 | 본부명 |  |
| 5 | 지점 | 지점명 |  |
| 6 | 사원코드 | 사원코드 |  |
| 7 | 사원명 | 사원명 |  |
| 8 | 주민번호 | 주민번호 |  |
| 9 | 사용인코드 | 사용인코드 |  |
| 10 | 신청차수 | 보험사코드 |  |
| 10 | 보험사 | 보험사코드 |  |
| 11 | 신청
 차수 | 차수 |  |
| 12 | 변경후 | 변경후지점코드 |  |
| 12 | 지점코드 | 변경후지점코드 |  |
| 13 | 지점명 | 변경후지점명 |  |
| 14 | 사업단 | 사업단_처리상태 |  |
| 14 | 처리상태 | 사업단_처리상태 |  |
| 15 | 처리내용 | 사업단_처리내용 |  |
| 16 | 본사 | 본사_처리상태 |  |
| 16 | 처리상태 | 본사_처리상태 |  |
| 17 | 처리내용 | 본사_처리내용 |  |
|  |  | 선택 |  |

### Buttons (17)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_add_onclick`
- `btn_02`: **행삭제** → `btn_MST_delete_onclick`
- `btn_03`: **신청사원추가 팝업** → `btn_add_onclick`
- `btn_04`: **행삭제** → `btn_MST_delete_onclick`
- `btn_06`: **엑셀** → `fn_excel`
- `btn_05`: **저장** → `fn_save`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_11`: **사업단 처리상태변경** → `btn_state_onclick`
- `btn_12`: **본사 처리상태변경** → `btn_state_onclick`
- `btn_07`: **조회** → `btn_07_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
