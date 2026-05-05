# Insaorg\OrgRecuritRul.xfdl

## API Calls (3)

**1. line 87** — callback: `fn_afterSearch`
- args: `기준년월="+sDate+  
							" 점포등급="+sLvl+
							" GBN=s`
- outDatasets: ds_list=ds_output

**2. line 144** — callback: `fn_afterSave`
- args: `"기준년월="+sDate`
- inDatasets: ds_input=ds_list:U

**3. line 277** — callback: `fn_afterdtlSearch`
- args: `기준년월="+sDate+  
							" 점포등급="+sLvl+
							" 경과차년도코드="+sPeriod+
							" GBN=a`
- outDatasets: ds_detail=ds_output

## DTOs (Datasets)

### `ds_detail` (10 cols)

| Column | Type | Size |
|---|---|---|
| 점포등급코드 | STRING | 5 |
| 경과차년도코드 | STRING | 10 |
| 시작년월 | STRING | 256 |
| 종료년월 | STRING | 256 |
| 리쿠르팅비율 | STRING | 20 |
| 캠페인비율 | STRING | 6 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | STRING | 23 |
| 수정사원코드 | STRING | 256 |
| 수정일자 | STRING | 256 |

### `ds_list` (9 cols)

| Column | Type | Size |
|---|---|---|
| 점포등급코드 | STRING | 5 |
| 경과차년도코드 | STRING | 10 |
| 시작년월 | STRING | 256 |
| 종료년월 | STRING | 256 |
| 리쿠르팅비율 | STRING | 20 |
| 캠페인비율 | STRING | 10 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | STRING | 23 |
| 일련번호 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (16)
- `stc_40`: 15
- `sta_cdParentSearch`: 기준년월
- `sta_url`: 등급
- `stc_09`: 20
- `stc_15`: 10
- `stc_10`: 15
- `stc_00`: 15
- `stc_03`: 15
- `stc_35`: 10
- `Static02`:  경과차수별 리쿠르팅 비율
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3
- `stc_03`: 3
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `stc_00`: 15
- `Static00`: 변경이력

### Input Controls (1)
- **Combo** (1): cbo_sysGbn00

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 경과차년도코드 | 경과차년도코드 |  |
| 2 | 시작년월 | 시작년월 |  |
| 3 | 종료년월 | 종료년월 |  |
| 4 | 리쿠르팅비율 | 리쿠르팅비율 |  |
| 5 | 캠페인비율 | 캠페인비율 |  |
|  | 점포등급코드 | 점포등급코드 |  |

**`grd_detail` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 경과차년도코드 | 경과차년도코드 |  |
| 2 | 시작년월 | 시작년월 |  |
| 3 | 종료년월 | 종료년월 |  |
| 4 | 리쿠르팅비율 | 리쿠르팅비율 |  |
| 5 | 캠페인비율 | 캠페인비율 |  |
| 6 | 등록사원코드 | 등록사원코드 |  |
| 7 | 등록일자 | 등록일자 |  |
| 8 | 수정일자 | 수정일자 |  |
|  | 점포등급코드 | 점포등급코드 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_edit`: **수정** → `fn_edit`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[required]** `Base.isEmpty(gbnCDName)&&comSys.isDsUpdateChk(ds_detail)==true` → 수정중 상세로 이동 불가
