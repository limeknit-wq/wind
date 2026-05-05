# Insaorg\BranchGradeManage.xfdl

## API Calls (5)

**1. line 97** — callback: `fn_afterSearch`
- args: `"점포코드="+sDeptCd+	
		 " 직할여부="+sBonjumYN+  
		 " 사용여부="+sDispYN+ 
		 " 업적년월="+sDate`
- outDatasets: ds_list=ds_output

**2. line 183** — callback: `fn_afterSave`
- args: `"등록자사원코드="+fv_NO_EMP`
- inDatasets: ds_input=ds_list:U

**3. line 344** — callback: `fn_afterCheck`
- inDatasets: ds_input=ds_input
- outDatasets: ds_close=ds_output

**4. line 410** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_close:U

**5. line 427** — callback: ``
- args: `구분=A`
- outDatasets: ds_OutList=ds_output

## DTOs (Datasets)

### `ds_OutList` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 80 |

### `ds_close` (2 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 256 |
| YN_CLOSE | STRING | 256 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 공제구분 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 집계여부 | STRING | 256 |

### `ds_list` (27 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 지사등급 | STRING | 256 |
| 점포규정등급 | STRING | 256 |
| 평가공제율 | STRING | 256 |
| 점포구분 | STRING | 256 |
| 점포구분명 | STRING | 256 |
| 심사대상유무 | STRING | 256 |
| 도입점포코드 | STRING | 256 |
| 도입점포명 | STRING | 256 |
| ov개시년월 | STRING | 256 |
| 사용여부 | STRING | 256 |
| 직할점포코드 | STRING | 256 |
| 직할점포명 | STRING | 256 |
| 수수료대상유무 | STRING | 10 |
| 소득정산대상유무 | STRING | 10 |
| 화면표시여부 | STRING | 10 |
| 직할여부 | STRING | 10 |
| 순서1 | STRING | 256 |
| 차월수 | STRING | 256 |
| 차월적용등급 | STRING | 256 |
| 지점합산여부 | STRING | 256 |
| 승감격여부 | STRING | 10 |
| 승감격일자 | STRING | 8 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (13)
- `stc_40`: 15
- `st_STitle`: 점포등급관리
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority04`: 사용여부
- `stc_11`: 15
- `sta_cdAuthority00`: 업적년월
- `stc_01`: 15

### Input Controls (2)
- **Combo** (1): Combo00
- **CheckBox** (1): CheckBox00

### Combo/Radio Options
- **Combo00** (Combo): A=--전체-- | T=유 | F=무

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사명 | 지사명 |  |
| 2 | 지점명 | 지점명 |  |
| 3 |  지사 등급 | 지사등급 |  |
| 4 |  규정 등급 | 점포규정등급 |  |
| 5 | 승감격 | 승감격여부 |  |
| 6 | 승감격 일자 | 승감격일자 |  |
| 7 | 평가공제율 | 평가공제율 |  |
| 8 | 점포구분 | 점포구분 |  |
| 9 | 도입점포명 | 도입점포코드 |  |
| 10 | ov개시 | ov개시년월 | ####-## |
| 11 | 차월수 | 차월수 |  |
| 12 | 차월적용등급 | 차월적용등급 |  |
| 13 | 사용여부 | 사용여부 |  |
| 14 | 직할점포명 | 직할점포명 |  |
| 15 |  수수료 대상유무 | 수수료대상유무 |  |
| 16 |  소득정산 대상 | 소득정산대상유무 |  |
| 17 |  본점 합산 | 지점합산여부 |  |
| 18 |  본점 여부 | 직할여부 |  |
|  | 본부명 | 본부명 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
