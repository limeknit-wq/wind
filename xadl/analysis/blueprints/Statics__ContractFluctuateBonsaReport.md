# Statics\ContractFluctuateBonsaReport.xfdl

## API Calls (2)

**1. line 48** — callback: `fn_afterSearch`
- inDatasets: ds_input_CFB=ds_input_CFB
- outDatasets: ds_list=ds_output_CFB

**2. line 152** — callback: `fn_afterSave`
- args: `"BASE_YEAR="+sYYYY+" gbn="+pv_menuId`

## DTOs (Datasets)

### `ds_input_CFB` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 20 |
| 업적년도 | STRING | 8 |
| gbn | STRING | 255 |

### `ds_list` (81 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 본부 | STRING | 10 |
| 본부명 | STRING | 100 |
| 지사 | STRING | 10 |
| 지사명 | STRING | 100 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 100 |
| 순서 | INT | 11 |
| 레벨 | INT | 11 |
| M01_재적 | INT | 11 |
| M01_위촉 | INT | 11 |
| M01_유실적 | INT | 11 |
| M01_월납P | BIGDECIMAL | 20 |
| M01_수수료 | BIGDECIMAL | 20 |
| M01_유지율 | BIGDECIMAL | 22 |
| M02_재적 | INT | 11 |
| M02_위촉 | INT | 11 |
| M02_유실적 | INT | 11 |
| M02_월납P | BIGDECIMAL | 20 |
| M02_수수료 | BIGDECIMAL | 20 |
| M02_유지율 | BIGDECIMAL | 22 |
| M03_재적 | INT | 11 |
| M03_위촉 | INT | 11 |
| M03_유실적 | INT | 11 |
| M03_월납P | BIGDECIMAL | 20 |
| M03_수수료 | BIGDECIMAL | 20 |
| M03_유지율 | BIGDECIMAL | 22 |
| M04_재적 | INT | 11 |
| M04_위촉 | INT | 11 |
| M04_유실적 | INT | 11 |
| M04_월납P | BIGDECIMAL | 20 |
| M04_수수료 | BIGDECIMAL | 20 |
| M04_유지율 | BIGDECIMAL | 22 |
| M05_재적 | INT | 11 |
| M05_위촉 | INT | 11 |
| M05_유실적 | INT | 11 |
| M05_월납P | BIGDECIMAL | 20 |
| M05_수수료 | BIGDECIMAL | 20 |
| M05_유지율 | BIGDECIMAL | 22 |
| M06_재적 | INT | 11 |
| M06_위촉 | INT | 11 |
| M06_유실적 | INT | 11 |
| M06_월납P | BIGDECIMAL | 20 |
| M06_수수료 | BIGDECIMAL | 20 |
| M06_유지율 | BIGDECIMAL | 22 |
| M07_재적 | INT | 11 |
| M07_위촉 | INT | 11 |
| M07_유실적 | INT | 11 |
| M07_월납P | BIGDECIMAL | 20 |
| M07_수수료 | BIGDECIMAL | 20 |
| M07_유지율 | BIGDECIMAL | 22 |
| M08_재적 | INT | 11 |
| M08_위촉 | INT | 11 |
| M08_유실적 | INT | 11 |
| M08_월납P | BIGDECIMAL | 20 |
| M08_수수료 | BIGDECIMAL | 20 |
| M08_유지율 | BIGDECIMAL | 22 |
| M09_재적 | INT | 11 |
| M09_위촉 | INT | 11 |
| M09_유실적 | INT | 11 |
| M09_월납P | BIGDECIMAL | 20 |
| M09_수수료 | BIGDECIMAL | 20 |
| M09_유지율 | BIGDECIMAL | 22 |
| M10_재적 | INT | 11 |
| M10_위촉 | INT | 11 |
| M10_유실적 | INT | 11 |
| M10_월납P | BIGDECIMAL | 20 |
| M10_수수료 | BIGDECIMAL | 20 |
| M10_유지율 | BIGDECIMAL | 22 |
| M11_재적 | INT | 11 |
| M11_위촉 | INT | 11 |
| M11_유실적 | INT | 11 |
| M11_월납P | BIGDECIMAL | 20 |
| M11_수수료 | BIGDECIMAL | 20 |
| M11_유지율 | BIGDECIMAL | 22 |
| M12_재적 | INT | 11 |
| M12_위촉 | INT | 11 |
| M12_유실적 | INT | 11 |
| M12_월납P | BIGDECIMAL | 20 |
| M12_수수료 | BIGDECIMAL | 20 |
| M12_유지율 | BIGDECIMAL | 22 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (16)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_ynRetire`: 업적년도
- `stc_10`: 15
- `stc_18`: 20
- `stc_06`: 15
- `sta_ynRetire03`: 조회기준
- `stc_14`: 15
- `stc_02`: 10
- `stc_00`: 10
- `st_STitle`: 조회건수
- `stc_01`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (1)
- **Radio** (1): Radio00

### Combo/Radio Options
- **Radio00** (Radio): 1=본부별 | 2=지사별 | 3=지점별

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 소속 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 2 | 지사 | 지사명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 1월 | M01_재적 |  |
| 4 | 재적 | M01_재적 |  |
| 5 | 위촉 | M01_위촉 |  |
| 6 | 유실적 | M01_유실적 |  |
| 7 | 월납P | M01_월납P |  |
| 8 | 수수료 | M01_수수료 |  |
| 9 | 13회차
 유지율 | M01_유지율 |  |
| 10 | 2월 | M02_재적 |  |
| 10 | 재적 | M02_재적 |  |
| 11 | 위촉 | M02_위촉 |  |
| 12 | 유실적 | M02_유실적 |  |
| 13 | 월납P | M02_월납P |  |
| 14 | 수수료 | M02_수수료 |  |
| 15 | 13회차
 유지율 | M02_유지율 |  |
| 16 | 3월 | M03_재적 |  |
| 16 | 재적 | M03_재적 |  |
| 17 | 위촉 | M03_위촉 |  |
| 18 | 유실적 | M03_유실적 |  |
| 19 | 월납P | M03_월납P |  |
| 20 | 수수료 | M03_수수료 |  |
| 21 | 13회차
 유지율 | M03_유지율 |  |
| 22 | 4월 | M04_재적 |  |
| 22 | 재적 | M04_재적 |  |
| 23 | 위촉 | M04_위촉 |  |
| 24 | 유실적 | M04_유실적 |  |
| 25 | 월납P | M04_월납P |  |
| 26 | 수수료 | M04_수수료 |  |
| 27 | 13회차
 유지율 | M04_유지율 |  |
| 28 | 5월 | M05_재적 |  |
| 28 | 재적 | M05_재적 |  |
| 29 | 위촉 | M05_위촉 |  |
| 30 | 유실적 | M05_유실적 |  |
| 31 | 월납P | M05_월납P |  |
| 32 | 수수료 | M05_수수료 |  |
| 33 | 13회차
 유지율 | M05_유지율 |  |
| 34 | 6월 | M06_재적 |  |
| 34 | 재적 | M06_재적 |  |
| 35 | 위촉 | M06_위촉 |  |
| 36 | 유실적 | M06_유실적 |  |
| 37 | 월납P | M06_월납P |  |
| 38 | 수수료 | M06_수수료 |  |
| 39 | 13회차
 유지율 | M06_유지율 |  |
| 40 | 7월 | M07_재적 |  |
| 40 | 재적 | M07_재적 |  |
| 41 | 위촉 | M07_위촉 |  |
| 42 | 유실적 | M07_유실적 |  |
| 43 | 월납P | M07_월납P |  |
| 44 | 수수료 | M07_수수료 |  |
| 45 | 13회차
 유지율 | M07_유지율 |  |
| 46 | 8월 | M08_재적 |  |
| 46 | 재적 | M08_재적 |  |
| 47 | 위촉 | M08_위촉 |  |
| 48 | 유실적 | M08_유실적 |  |
| 49 | 월납P | M08_월납P |  |
| 50 | 수수료 | M08_수수료 |  |
| 51 | 13회차
 유지율 | M08_유지율 |  |
| 52 | 9월 | M09_재적 |  |
| 52 | 재적 | M09_재적 |  |
| 53 | 위촉 | M09_위촉 |  |
| 54 | 유실적 | M09_유실적 |  |
| 55 | 월납P | M09_월납P |  |
| 56 | 수수료 | M09_수수료 |  |
| 57 | 13회차
 유지율 | M09_유지율 |  |
| 58 | 10월 | M10_재적 |  |
| 58 | 재적 | M10_재적 |  |
| 59 | 위촉 | M10_위촉 |  |
| 60 | 유실적 | M10_유실적 |  |
| 61 | 월납P | M10_월납P |  |
| 62 | 수수료 | M10_수수료 |  |
| 63 | 13회차
 유지율 | M10_유지율 |  |
| 64 | 11월 | M11_재적 |  |
| 64 | 재적 | M11_재적 |  |
| 65 | 위촉 | M11_위촉 |  |
| 66 | 유실적 | M11_유실적 |  |
| 67 | 월납P | M11_월납P |  |
| 68 | 수수료 | M11_수수료 |  |
| 69 | 13회차
 유지율 | M11_유지율 |  |
| 70 | 12월 | M12_재적 |  |
| 70 | 재적 | M12_재적 |  |
| 71 | 위촉 | M12_위촉 |  |
| 72 | 유실적 | M12_유실적 |  |
| 73 | 월납P | M12_월납P |  |
| 74 | 수수료 | M12_수수료 |  |
| 75 | 13회차
 유지율 | M12_유지율 |  |
|  | No |  |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **자료생성** → `fn_Batch`

### Popups (1)
- `pdp_commonBtn`: url=``
