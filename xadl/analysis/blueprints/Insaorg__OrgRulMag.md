# Insaorg\OrgRulMag.xfdl

## API Calls (3)

**1. line 86** — callback: `fn_afterSearch`
- args: `기준년월="+sDate+  
							" 점포구분="+sOrgGbn+
							" 등급="+sLvl+
							" GBN=s`
- outDatasets: ds_list=ds_output

**2. line 144** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 327** — callback: `fn_afterSearch`
- args: `점포구분="+sOrgGbn+ 	
							" 등급="+sLvl+
							" GBN=h`
- outDatasets: ds_detail=ds_output

## DTOs (Datasets)

### `ds_detail` (20 cols)

| Column | Type | Size |
|---|---|---|
| 점포구분 | STRING | 5 |
| 등급 | STRING | 10 |
| 일련번호 | STRING | 20 |
| 시작년월 | STRING | 6 |
| 종료년월 | STRING | 6 |
| 기본경비 | STRING | 20 |
| 비례경비 | STRING | 20 |
| 위험충당금1 | STRING | 20 |
| 리쿠르팅1 | STRING | 20 |
| 위험충당금2 | STRING | 20 |
| 리쿠르팅2 | STRING | 20 |
| 익월지급율 | STRING | 20 |
| 최종지급율 | STRING | 20 |
| 최종공제비율 | STRING | 20 |
| 비고 | STRING | 200 |
| 정렬순서 | BIGDECIMAL | 11 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | STRING | 23 |
| 수정일자 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_list` (17 cols)

| Column | Type | Size |
|---|---|---|
| 점포구분 | STRING | 5 |
| 등급 | STRING | 10 |
| 일련번호 | STRING | 20 |
| 시작년월 | STRING | 6 |
| 종료년월 | STRING | 6 |
| 기본경비 | FLOAT | 20 |
| 비례경비 | FLOAT | 20 |
| 위험충당금1 | FLOAT | 20 |
| 리쿠르팅1 | FLOAT | 20 |
| 위험충당금2 | FLOAT | 20 |
| 익월지급율 | FLOAT | 20 |
| 최종지급율 | FLOAT | 20 |
| 최종공제비율 | FLOAT | 20 |
| 비고 | STRING | 200 |
| 정렬순서 | BIGDECIMAL | 11 |
| 등록사원코드 | STRING | 10 |
| 등록일자 | STRING | 23 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (19)
- `stc_40`: 15
- `sta_cdParentSearch`: 기준년월
- `sta_nmProgram`: 점포구분
- `sta_url`: 등급
- `stc_09`: 20
- `stc_15`: 10
- `stc_10`: 15
- `stc_00`: 15
- `stc_01`: 15
- `stc_02`: 15
- `stc_03`: 15
- `stc_35`: 10
- `Static02`: 점포운영규정
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `Static00`: 변경이력
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `stc_00`: 15
- `stc_02`: 3
- `stc_03`: 3

### Input Controls (2)
- **Combo** (2): cbo_sysGbn, cbo_sysGbn00

### Combo/Radio Options
- **cbo_sysGbn** (Combo): --전체-- | HU=인사행정 | IS=수수료정산 | SY=시스템관리 | BT=협력사업무 | SM=스마트폰 | BD=점포관리
- **cbo_sysGbn00** (Combo): --전체-- | HU=인사행정 | IS=수수료정산 | SY=시스템관리 | BT=협력사업무 | SM=스마트폰 | BD=점포관리

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 규정등급 | 등급 |  |
| 2 | 시작년월 | 시작년월 | ####-## |
| 3 | 종료년월 | 종료년월 | ####-## |
| 4 | 기본경비 | 기본경비 |  |
| 5 | 비례경비 | 비례경비 |  |
| 6 | 위험충당금1 | 위험충당금1 |  |
| 7 | 리쿠르팅 | 리쿠르팅1 |  |
| 8 | 위험충당금2 | 위험충당금2 |  |
| 9 | 익월지급율 | 익월지급율 |  |
| 10 | 최종지급율 | 최종지급율 |  |
| 11 | 최종공제비율 | 최종공제비율 |  |
| 12 | 비고 | 비고 |  |
| 13 | 순서 | 정렬순서 |  |
|  | 점포구분 | 점포구분 |  |

**`grd_detail` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 등급 | 등급 |  |
| 2 | 일련번호 | 일련번호 |  |
| 3 | 시작년월 | 시작년월 |  |
| 4 | 종료년월 | 종료년월 |  |
| 5 | 기본경비 | 기본경비 |  |
| 6 | 비례경비 | 비례경비 |  |
| 7 | 위험충당금1 | 위험충당금1 |  |
| 8 | 리쿠르팅 | 리쿠르팅1 |  |
| 9 | 위험충당금2 | 위험충당금2 |  |
| 10 | 익월지급율 | 익월지급율 |  |
| 11 | 최종지급율 | 최종지급율 |  |
| 12 | 최종공제비율 | 최종공제비율 |  |
| 13 | 비고 | 비고 |  |
| 14 | 정렬순서 | 정렬순서 |  |
| 15 | 등록사원코드 | 사원명 |  |
| 16 | 등록일자 | 등록일자 |  |
| 17 | 수정일자 | 수정일자 |  |
|  | 점포구분 | 점포구분 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_edit`: **수정** → `fn_edit`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_03`: **규정추가(복사)** → `btn_03_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[business]** `ds_list.rowcount == 0` → 복사할 행이 없습니다.
- **[required]** `Base.isEmpty(gbnCDName)&&comSys.isDsUpdateChk(ds_detail)==true` → 수정중 상세로 이동 불가
