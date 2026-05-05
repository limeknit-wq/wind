# Mypage\JointWorkMag.xfdl

## API Calls (5)

**1. line 126** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 204** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input00
- outDatasets: ds_list=ds_output

**3. line 280** — callback: `fn_afterSearch`
- args: `"GBN=S 신청일련번호="+sSEQ +" 점포코드="+sCd_Dept`
- outDatasets: ds_list=ds_output

**4. line 328** — callback: `fn_afterSave`
- args: `GBN=J`
- inDatasets: ds_input=ds_master:U

**5. line 489** — callback: `fn_newRegOpenPop`
- args: `"사원코드="+gds_userInfo.getColumn(0,"사원코드")`
- outDatasets: ds_newReg=ds_output

## DTOs (Datasets)

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 조회구분 | STRING | 256 |
| 신청시작일자 | STRING | 8 |
| 신청종료일자 | STRING | 8 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 권한코드 | STRING | 5 |

### `ds_list` (10 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 권한명 | STRING | 256 |
| 권한코드 | STRING | 256 |
| 신청일자 | STRING | 256 |
| jw일자 | STRING | 256 |
| 멘토명 | STRING | 256 |
| 멘티사원명 | STRING | 256 |
| jw구분 | STRING | 256 |
| 멘토상태 | STRING | 256 |
| mp상태 | STRING | 256 |

### `ds_newReg` (6 cols)

| Column | Type | Size |
|---|---|---|
| 권한명 | STRING | 256 |
| 권한코드 | STRING | 256 |
| 멘티사원코드 | STRING | 256 |
| 멘티사원명 | STRING | 256 |
| 멘토사원코드 | STRING | 256 |
| 멘토사원명 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (19)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_01`: 20
- `stc_03`: 15
- `sta_cdJobres00`: 신청일자
- `stc_05`: 15
- `stc_06`: 15
- `sta_cdJobres01`: 조회구분
- `sta_recruitFP`: 사원
- `stc_02`: 15
- `stc_40`: 15
- `stc_01`: 15
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10

### Input Controls (3)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm
- **Radio** (1): Radio00

### Combo/Radio Options
- **Radio00** (Radio): 전체 | 신청자=신청자

### UI ↔ Dataset Bindings (2)
- `div_search.edt_sawon_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_sawon_nm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 신청일자 | 신청일자 |  |
| 2 | JointWork 일자 | jw일자 |  |
| 3 | Mentor FP | 멘토명 |  |
| 4 | Mentee FP | 멘티사원명 |  |
| 5 | Joint Work 구분 | jw구분 |  |
| 6 | Mentor 상태 | 멘토상태 |  |
| 7 | MP 상태 | mp상태 |  |
|  | No | (expr) |  |

### Buttons (8)
- `btn_initSawon`: **..** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `newRegBtn`: **신규신청** → `newRegBtn_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
