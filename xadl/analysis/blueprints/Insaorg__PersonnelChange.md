# Insaorg\PersonnelChange.xfdl

## API Calls (6)

**1. line 199** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds+"=ds_output"

**2. line 259** — callback: `fn_afterSave`
- args: `"저장구분="+dGbn`
- inDatasets: ds_input="+dsName+":U

**3. line 318** — callback: ``
- outDatasets: ds_jobPosition=ds_output

**4. line 337** — callback: `fn_afterGetComboData`
- args: `구분=s1 구분2=s2`
- outDatasets: ds_syAuth=ds_output", ds_orgAuth=ds_output2

**5. line 412** — callback: ``
- args: `저장구분=FileDel`
- inDatasets: ds_input=ds_list:U

**6. line 782** — callback: `fn_afterSave`
- args: `"직상점포코드="+sNewOrgCd`
- inDatasets: ds_input2="+ds+":U

## DTOs (Datasets)

### `ds_YN` (2 cols)

| Column | Type | Size |
|---|---|---|
| 명칭 | STRING | 256 |
| 코드 | STRING | 256 |

### `ds_input` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 조회시작일 | STRING | 256 |
| 조회종료일 | STRING | 256 |
| 변경구분 | STRING | 256 |
| 진행상태 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 적용일자 | STRING | 256 |
| 구분 | STRING | 256 |
| 소속기준 | STRING | 256 |

### `ds_list` (50 cols)

| Column | Type | Size |
|---|---|---|
| 신청일자 | STRING | 8 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 신청자사번 | STRING | 10 |
| 신청자사번명 | STRING | 40 |
| 변경전_채널 | STRING | 256 |
| 변경전_채널명 | STRING | 256 |
| 변경전_본부 | STRING | 10 |
| 변경전_본부명 | STRING | 50 |
| 변경전_지사 | STRING | 10 |
| 변경전_지사명 | STRING | 50 |
| 변경전_팀 | STRING | 10 |
| 변경전_팀명 | STRING | 50 |
| 위촉일자 | STRING | 8 |
| 변경전_직책 | STRING | 10 |
| 첨부파일명 | STRING | 100 |
| 첨부파일경로 | STRING | 150 |
| 적용일자 | STRING | 8 |
| 변경구분 | STRING | 2 |
| 변경후_직책 | STRING | 10 |
| 변경후_직책명 | STRING | 50 |
| 변경후_채널 | STRING | 256 |
| 변경후_채널명 | STRING | 256 |
| 변경후_본부 | STRING | 10 |
| 변경후_본부명 | STRING | 50 |
| 변경후_지점 | STRING | 256 |
| 변경후_지점명 | STRING | 256 |
| 변경후_센터 | STRING | 10 |
| 변경후_센터명 | STRING | 50 |
| 변경후_팀 | STRING | 10 |
| 변경후_팀명 | STRING | 50 |
| 위임월 | STRING | 6 |
| 진행상태 | STRING | 2 |
| 승인일자 | STRING | 8 |
| 승인자사번 | STRING | 10 |
| 비고 | STRING | 300 |
| 점포및직책변경일자 | STRING | 8 |
| 직상점포코드_이동 | STRING | 256 |
| 직상점포코드_현재 | STRING | 256 |
| 수금이관여부 | STRING | 256 |
| 보유계약건 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 이동구분 | STRING | 256 |
| 신청구분 | STRING | 256 |
| 변경사유 | STRING | 256 |
| CHK | STRING | 256 |
| 직급 | STRING | 256 |
| 퇴직일자 | STRING | 256 |
| 사업단승인일자 | STRING | 256 |
| 계약유무 | STRING | 256 |

### `ds_list2` (45 cols)

| Column | Type | Size |
|---|---|---|
| 신청일자 | STRING | 8 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 신청자사번 | STRING | 10 |
| 신청자사번명 | STRING | 40 |
| 변경전_채널 | STRING | 256 |
| 변경전_채널명 | STRING | 256 |
| 변경전_본부 | STRING | 10 |
| 변경전_본부명 | STRING | 50 |
| 변경전_지사 | STRING | 10 |
| 변경전_지사명 | STRING | 50 |
| 변경전_팀 | STRING | 10 |
| 변경전_팀명 | STRING | 50 |
| 위촉일자 | STRING | 8 |
| 변경전_직책 | STRING | 10 |
| 첨부파일명 | STRING | 100 |
| 첨부파일경로 | STRING | 150 |
| 적용일자 | STRING | 8 |
| 변경구분 | STRING | 2 |
| 변경후_직책 | STRING | 10 |
| 변경후_직책명 | STRING | 50 |
| 변경후_사업단 | STRING | 256 |
| 변경후_사업단명 | STRING | 256 |
| 변경후_본부 | STRING | 10 |
| 변경후_본부명 | STRING | 50 |
| 변경후_지점 | STRING | 10 |
| 변경후_지점명 | STRING | 50 |
| 변경후_센터 | STRING | 256 |
| 변경후_센터명 | STRING | 256 |
| 변경후_팀 | STRING | 10 |
| 변경후_팀명 | STRING | 50 |
| 위임월 | STRING | 6 |
| 진행상태 | STRING | 2 |
| 사업단승인일자 | STRING | 256 |
| 사업단승인사원명 | STRING | 256 |
| 사업단승인사원코드 | STRING | 256 |
| 점포및직책변경일자 | STRING | 8 |
| 직상점포코드_현재 | STRING | 256 |
| 직상점포코드_이동 | STRING | 256 |
| 신청구분 | STRING | 256 |
| 변경사유 | STRING | 256 |
| 재직구분 | STRING | 256 |
| CHK | STRING | 256 |
| 계약유무 | STRING | 256 |
| 퇴직일자 | STRING | 256 |

### `ds_list3` (53 cols)

| Column | Type | Size |
|---|---|---|
| 신청일자 | STRING | 8 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 신청자사번 | STRING | 10 |
| 신청자사번명 | STRING | 40 |
| 변경전_채널 | STRING | 256 |
| 변경전_채널명 | STRING | 256 |
| 변경전_본부 | STRING | 10 |
| 변경전_본부명 | STRING | 50 |
| 변경전_지사 | STRING | 10 |
| 변경전_지사명 | STRING | 50 |
| 변경전_팀 | STRING | 10 |
| 변경전_팀명 | STRING | 50 |
| 위촉일자 | STRING | 8 |
| 변경전_직책 | STRING | 10 |
| 변경전_MP사번 | STRING | 10 |
| 변경전_MP사번명 | STRING | 40 |
| 변경전_MT사번 | STRING | 10 |
| 변경전_MT사번명 | STRING | 40 |
| 첨부파일명 | STRING | 100 |
| 첨부파일경로 | STRING | 150 |
| 적용일자 | STRING | 8 |
| 변경구분 | STRING | 2 |
| 변경후_직책 | STRING | 10 |
| 변경후_직책명 | STRING | 50 |
| 변경후_사업단 | STRING | 256 |
| 변경후_사업단명 | STRING | 256 |
| 변경후_본부 | STRING | 10 |
| 변경후_본부명 | STRING | 50 |
| 변경후_지점 | STRING | 10 |
| 변경후_지점명 | STRING | 50 |
| 변경후_센터 | STRING | 256 |
| 변경후_센터명 | STRING | 256 |
| 변경후_팀 | STRING | 10 |
| 변경후_팀명 | STRING | 50 |
| 변경후_MT사번 | STRING | 10 |
| 변경후_MT사번명 | STRING | 40 |
| 위임월 | STRING | 6 |
| 진행상태 | STRING | 2 |
| 본사승인일자 | STRING | 8 |
| 본사승인사원명 | STRING | 256 |
| 본사승인사원코드 | STRING | 10 |
| 사업단승인일자 | STRING | 256 |
| 사업단승인사원명 | STRING | 256 |
| 사업단승인사원코드 | STRING | 256 |
| 점포및직책변경일자 | STRING | 8 |
| 직상점포코드_현재 | STRING | 256 |
| 직상점포코드_이동 | STRING | 256 |
| CHK | STRING | 256 |
| 변경사유 | STRING | 256 |
| 신청구분 | STRING | 256 |
| 계약유무 | STRING | 256 |
| 퇴직일자 | STRING | 256 |

### `ds_orgAuth` (3 cols)

| Column | Type | Size |
|---|---|---|
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

### `ds_sGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_syAuth` (5 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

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

### Labels (23)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 재입사(전출입)신청관리
- `sta_cdJobres02`: 이동구분
- `stc_10`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_23`: 5
- `stc_01`: 20
- `stc_00`: 15
- `stc_03`: 15
- `stc_11`: 20
- `stc_12`: 10
- `stc_13`: 5
- `stc_14`: 15
- `sta_cdJobres03`: 진행상태
- `stc_15`: 15
- `sta_FP00`: 사원
- `stc_02`: 15
- `stc_04`: 15
- `sta_cdJobres00`: 신청일자
- `Static00`: * 전입소속 선택 후 신청인 정보 검색이 가능합니다.

### Input Controls (6)
- **Edit** (2): edt_FPnm, edt_FPcd
- **Combo** (2): Combo02, Combo01
- **Radio** (1): rdo_org
- **Calendar** (1): Calendar00

### Combo/Radio Options
- **Combo02** (Combo): 지점이동=지점이동 | 지점폐쇄=지점폐쇄 | 팀이동=팀이동 | 직책변경=직책변경
- **Combo01** (Combo): 지점이동=지점이동 | 지점폐쇄=지점폐쇄 | 팀이동=팀이동 | 직책변경=직책변경
- **rdo_org** (Radio): A=전입기준 | B=전출기준

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | NO | (expr) |  |
| 1 | NO | (expr) |  |
| 1 | NO | (expr) |  |
| 2 | 신청일자 | 신청일자 |  |
| 2 | 신청일자 | 신청일자 |  |
| 2 | 신청일자 | 신청일자 |  |
| 3 | 사원구분 | 신청구분 |  |
| 3 | 신청구분 | 신청구분 |  |
| 3 | 신청구분 | 신청구분 |  |
| 4 | 이동구분 | 수금이관여부 |  |
| 4 | 수금사업단 | 수금이관여부 |  |
| 4 | 수금사업단 | 수금이관여부 |  |
| 5 | 수금사업단 | 사원코드 |  |
| 5 | 신청대상 | 사원코드 |  |
| 5 | 사원코드 | 사원코드 |  |
| 5 | 신청대상 | 사원코드 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 처리상태 | 사원명 |  |
| 6 | 사원명 | 사원명 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 승인일자 | 퇴직일자 |  |
| 7 | 퇴사일 | 퇴직일자 |  |
| 7 | 퇴사일 | 퇴직일자 |  |
| 8 | 신청인정보(기존메가넷입력정보) | 계약유무 |  |
| 8 | 사원코드 | 계약유무 |  |
| 8 | 계약
 유무 | 계약유무 |  |
| 8 | 계약
 유무 | 계약유무 |  |
| 9 | 사원명 | 변경전_채널명 |  |
| 9 | 전출소속 | 변경전_채널명 |  |
| 9 | 사업단명 | 변경전_채널명 |  |
| 9 | 전출소속 | 변경전_채널명 |  |
| 9 | 사업단명 | 변경전_채널명 |  |
| 10 | 본부명 | 변경전_본부명 |  |
| 10 | 본부명 | 변경전_본부명 |  |
| 11 | 계약
 유무 | 변경전_지사명 |  |
| 11 | 지점명 | 변경전_지사명 |  |
| 11 | 지점명 | 변경전_지사명 |  |
| 12 | 퇴사일 | 변경후_채널명 |  |
| 12 | 전입소속 | 변경후_채널명 |  |
| 12 | 사업단명 | 변경후_채널명 |  |
| 12 | 전입소속 | 변경후_채널명 |  |
| 12 | 사업단명 | 변경후_채널명 |  |
| 13 | 전출소속 | 변경후_본부명 |  |
| 13 | 사업단명 | 변경후_본부명 |  |
| 13 | 본부명 | 변경후_본부명 |  |
| 13 | 본부명 | 변경후_본부명 |  |
| 14 | 본부명 | 변경후_지점명 |  |
| 14 | 지점명 | 변경후_지점명 |  |
| 14 | 지점명 | 변경후_지점명 |  |
| 15 | 지점명 | 변경후_센터명 |  |
| 15 | 센터명 | 변경후_센터명 |  |
| 15 | 센터명 | 변경후_센터명 |  |
| 16 | 전입소속 | 변경후_팀명 |  |
| 16 | 사업단명 | 변경후_팀명 |  |
| 16 | 팀명 | 변경후_팀명 |  |
| 16 | 팀명 | 변경후_팀명 |  |
| 17 | 본부명 | 첨부파일명 |  |
| 17 | 요청서류확인 | 첨부파일명 |  |
| 17 | 요청서류확인 | 첨부파일명 |  |
| 17 | 지점명 | 첨부파일명 |  |
| 18 | 지점명 | 진행상태 |  |
| 18 | 사업단 승인 | 진행상태 |  |
| 18 | 처리상태 | 진행상태 |  |
| 18 | 본사승인 | 진행상태 |  |
| 18 | 처리상태 | 진행상태 |  |
| 19 | 센터명 | 본사승인일자 |  |
| 19 | 승인일자 | 본사승인일자 |  |
| 19 | 승인일자 | 본사승인일자 |  |
| 20 | 팀명 | 본사승인사원명 |  |
| 20 | 승인사원 | 본사승인사원명 |  |
| 20 | 승인사원 | 본사승인사원명 |  |
| 22 | 첨부파일명 | 첨부파일명 |  |
|  |  | CHK |  |
|  |  | CHK |  |
|  |  | CHK |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 신청일자 | 신청일자 |  |
| 1 | 신청일자 | 신청일자 |  |
| 1 | 신청일자 | 신청일자 |  |
| 2 | 사원구분 | 신청구분 |  |
| 2 | 신청구분 | 신청구분 |  |
| 2 | 신청구분 | 신청구분 |  |
| 3 | 이동구분 | 수금이관여부 |  |
| 3 | 수금사업단 | 수금이관여부 |  |
| 3 | 수금사업단 | 수금이관여부 |  |
| 4 | 수금사업단 | 사원코드 |  |
| 4 | 신청대상 | 사원코드 |  |
| 4 | 사원코드 | 사원코드 |  |
| 4 | 신청대상 | 사원코드 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 처리상태 | 사원명 |  |
| 5 | 사원명 | 사원명 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 승인일자 | 퇴직일자 |  |
| 6 | 퇴사일 | 퇴직일자 |  |
| 6 | 퇴사일 | 퇴직일자 |  |
| 7 | 신청인정보(기존메가넷입력정보) | 계약유무 |  |
| 7 | 사원코드 | 계약유무 |  |
| 7 | 계약
 유무 | 계약유무 |  |
| 7 | 계약
 유무 | 계약유무 |  |
| 8 | 사원명 | 변경전_채널명 |  |
| 8 | 전출소속 | 변경전_채널명 |  |
| 8 | 사업단명 | 변경전_채널명 |  |
| 8 | 전출소속 | 변경전_채널명 |  |
| 8 | 사업단명 | 변경전_채널명 |  |
| 9 | 본부명 | 변경전_본부명 |  |
| 9 | 본부명 | 변경전_본부명 |  |
| 10 | 계약
 유무 | 변경전_지사명 |  |
| 10 | 지점명 | 변경전_지사명 |  |
| 10 | 지점명 | 변경전_지사명 |  |
| 11 | 퇴사일 | 변경후_채널명 |  |
| 11 | 전입소속 | 변경후_채널명 |  |
| 11 | 사업단명 | 변경후_채널명 |  |
| 11 | 전입소속 | 변경후_채널명 |  |
| 11 | 사업단명 | 변경후_채널명 |  |
| 12 | 전출소속 | 변경후_본부명 |  |
| 12 | 사업단명 | 변경후_본부명 |  |
| 12 | 본부명 | 변경후_본부명 |  |
| 12 | 본부명 | 변경후_본부명 |  |
| 13 | 본부명 | 변경후_지점명 |  |
| 13 | 지점명 | 변경후_지점명 |  |
| 13 | 지점명 | 변경후_지점명 |  |
| 14 | 지점명 | 변경후_센터명 |  |
| 14 | 센터명 | 변경후_센터명 |  |
| 14 | 센터명 | 변경후_센터명 |  |
| 15 | 전입소속 | 변경후_팀명 |  |
| 15 | 사업단명 | 변경후_팀명 |  |
| 15 | 팀명 | 변경후_팀명 |  |
| 15 | 팀명 | 변경후_팀명 |  |
| 16 | 본부명 | 첨부파일명 |  |
| 16 | 요청서류확인 | 첨부파일명 |  |
| 16 | 요청서류확인 | 첨부파일명 |  |
| 17 | 지점명 | 진행상태 |  |
| 17 | 사업단 승인 | 진행상태 |  |
| 17 | 처리상태 | 진행상태 |  |
| 17 | 본사승인 | 진행상태 |  |
| 17 | 처리상태 | 진행상태 |  |
| 18 | 센터명 | 본사승인일자 |  |
| 18 | 승인일자 | 본사승인일자 |  |
| 18 | 승인일자 | 본사승인일자 |  |
| 19 | 팀명 | 본사승인사원명 |  |
| 19 | 승인사원 | 본사승인사원명 |  |
| 19 | 승인사원 | 본사승인사원명 |  |
| 21 | 첨부파일명 | 첨부파일명 |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |
|  | NO | (expr) |  |

### Buttons (10)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_reset00`: **...** → `div_search_btn_reset00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[business]** `comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "사원코드")) != ''` → 사원추가후 전입소속 변경이 불가합니다. 행삭제 후 재등록해주세요.
- **[business]** `rtn[0] == '0000000000'` → 선택된 조직이 없습니다.
- **[business]** `comSys.transNullToEmpty(ds_list.getColumn(ds_list.rowposition, "직상점포코드_이동")) == ` → 전입할 소속을 먼저 선택하세요.
