# Mypage\SY_MySchedule_Admin.xfdl

## API Calls (3)

**1. line 48** — callback: `fn_afterSearch`
- args: `"CD_DEPT="+sCd_Dept`
- outDatasets: ds_tree=ds_output

**2. line 168** — callback: `fn_afterSyBgntWeeklyReport_user`
- args: `"점포코드="+sCd_Dept`
- outDatasets: ds_orgEMP=ds_output_OE

**3. line 211** — callback: `fn_after_member_login_check`
- args: `"DateToday="+ds_input.getColumn(0,'YYYYMMDD')+" 점포코드="+sCd_Dept+" MOD="+sYN_EMP+" NO_EMP="+sNO_EMP`

## DTOs (Datasets)

### `ds_calendar` (14 cols)

| Column | Type | Size |
|---|---|---|
| day0 | STRING | 256 |
| day1 | STRING | 256 |
| day2 | STRING | 256 |
| day3 | STRING | 256 |
| day4 | STRING | 256 |
| day5 | STRING | 256 |
| day6 | STRING | 256 |
| str0 | STRING | 256 |
| str1 | STRING | 256 |
| str2 | STRING | 256 |
| str3 | STRING | 256 |
| str4 | STRING | 256 |
| str5 | STRING | 256 |
| str6 | STRING | 256 |

### `ds_input` (2 cols)

| Column | Type | Size |
|---|---|---|
| NO_EMP | STRING | 256 |
| YYYYMMDD | STRING | 256 |

### `ds_login` (3 cols)

| Column | Type | Size |
|---|---|---|
| 출석일수 | STRING | 256 |
| 최종일자 | STRING | 256 |
| 출석일자 | STRING | 256 |

### `ds_month` (6 cols)

| Column | Type | Size |
|---|---|---|
| year | INT | 256 |
| month | INT | 256 |
| day | INT | 256 |
| week | INT | 256 |
| row | INT | 256 |
| col | INT | 256 |

### `ds_orgEMP` (4 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책 | STRING | 256 |

### `ds_tree` (9 cols)

| Column | Type | Size |
|---|---|---|
| lvl | INT | 11 |
| 점포코드 | STRING | 50 |
| 직상점포코드 | STRING | 50 |
| 점포명 | STRING | 256 |
| 레벨 | STRING | 256 |
| 사용여부 | STRING | 256 |
| 시작일 | STRING | 256 |
| 종료일 | STRING | 256 |
| 직상점포명 | STRING | 256 |

### `update_login` (2 cols)

| Column | Type | Size |
|---|---|---|
| 출석일자 | STRING | 256 |
| 상태 | STRING | 256 |

## UI Components

### Labels (43)
- `Num`: 1
- `Num`: 2
- `Num`: 3
- `Num`: 4
- `Num`: 5
- `Num`: 6
- `Num`: 7
- `Num`: 8
- `Num`: 9
- `Num`: 10
- `Num`: 11
- `Num`: 12
- `Num`: 13
- `Num`: 14
- `Num`: 15
- `Num`: 16
- `Num`: 17
- `Num`: 18
- `Num`: 19
- `Num`: 20
- `Num`: 21
- `Num`: 22
- `Num`: 23
- `Num`: 24
- `Num`: 25
- `Num`: 26
- `Num`: 27
- `Num`: 28
- `Num`: 29
- `Num`: 30
- `Num`: 31
- `Static00`: 전체 직원 출석률
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_19`: 15
- `sta_dept00`: 출석년월
- `stc_40`: 15
- _... and 3 more_

### Grid Columns

**`calendar` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  |  |  |
| 1 | 월 |  |  |
| 2 | 화 |  |  |
| 3 | 수 |  |  |
| 4 | 목 |  |  |
| 5 | 금 |  |  |
| 6 | >> |  |  |
| 6 | 토 |  |  |
|  | << | day6 |  |
|  | 일 | day6 |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_expend`: **>** → `btn_expend_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
