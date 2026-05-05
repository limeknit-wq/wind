# Risk\ConstantMonitoringF.xfdl

## API Calls (3)

**1. line 53** — callback: `fn_afterSearch`
- args: `"적용년월="		+ nDate
		  + " 점포코드="		+ nDeptCD`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 113** — callback: `fn_afterSearchCode`
- inDatasets: ds_input=
- outDatasets: ds_gubun=ds_output

**3. line 173** — callback: `fn_afterCal`
- args: `"적용년월="		+ nData
			  + " 등록사원코드="	+ gv_userId`
- inDatasets: ds_input=

## DTOs (Datasets)

### `ds_gubun` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 평가등급 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_list` (26 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 불완전판매비율 | STRING | 256 |
| 해피콜완전판매처리율 | STRING | 256 |
| 청약철회율 | STRING | 256 |
| 모집관련민원발생율 | STRING | 256 |
| 고액계약건수비중 | STRING | 256 |
| 고액계약보험료비중 | STRING | 256 |
| 월초월말계약집중율 | STRING | 256 |
| 원거리청약율 | STRING | 256 |
| 단중기계약유지율 | STRING | 256 |
| 1314회차계약유지율차 | STRING | 256 |
| 단중기고액계약유지율 | STRING | 256 |
| 1314회차고액계약유지율차 | STRING | 256 |
| 약관대출중도인출률 | STRING | 256 |
| 모집수금설계사상이율 | STRING | 256 |
| 보험설계사수변동성 | STRING | 256 |
| 월납보험료변동성 | STRING | 256 |
| 신계약건수변동성 | STRING | 256 |
| 선지급수수료율 | STRING | 256 |
| 수수료환수율 | STRING | 256 |

## UI Components

### Labels (20)
- `sta_dept`: 평가월
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_01`: 20
- `stc_02`: 10
- `stc_03`: 15
- `sta_dept01`: 평가항목
- `stc_04`: 15
- `stc_05`: 15
- `stc_06`: 15
- `stc_07`: 15
- `stc_00`: 15
- `sta_dept00`: 조직
- `sta_recruitFP`: 사원
- `stc_11`: 15
- `stc_00`: 10
- `Static02`: 상시감시지표
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Input Controls (3)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm
- **Combo** (1): cbo_gubun

### UI ↔ Dataset Bindings (1)
- `div_search.cbo_gubun.value` ↔ `ds_input.평가등급`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점 | 지점명 |  |
| 2 | 지점코드 | 지점코드 |  |
| 3 | 계약모집 | 불완전판매비율 |  |
| 3 | 불완전판매비율 | 불완전판매비율 |  |
| 3 | 핵심 | 불완전판매비율 |  |
| 4 | 해피콜 완전판매 처리율 | 해피콜완전판매처리율 |  |
| 4 | 보조 | 해피콜완전판매처리율 |  |
| 5 | 청약철회율 | 청약철회율 |  |
| 5 | 보조 | 청약철회율 |  |
| 6 | 모집관련 민원발생율 | 모집관련민원발생율 |  |
| 6 | 핵심 | 모집관련민원발생율 |  |
| 7 | 고액계약 건수 비중 | 고액계약건수비중 |  |
| 7 | 보조 | 고액계약건수비중 |  |
| 8 | 고액계약 보험료 비중 | 고액계약보험료비중 |  |
| 8 | 보조 | 고액계약보험료비중 |  |
| 9 | 월초/월말계약 집중율 | 월초월말계약집중율 |  |
| 9 | 핵심 | 월초월말계약집중율 |  |
| 10 | 원거리 청약율 | 원거리청약율 |  |
| 10 | 핵심 | 원거리청약율 |  |
| 11 | 계약관리 | 단중기계약유지율 |  |
| 11 | 단/중기 계약 유지율 | 단중기계약유지율 |  |
| 11 | 핵심 | 단중기계약유지율 |  |
| 12 | 13-14회차 계약 유지율 차 | 1314회차계약유지율차 |  |
| 12 | 핵심 | 1314회차계약유지율차 |  |
| 13 | 단/중기 고액계약 유지율 | 단중기고액계약유지율 |  |
| 13 | 보조 | 단중기고액계약유지율 |  |
| 14 | 13-14회차 고액계약 유지율 차 | 1314회차고액계약유지율차 |  |
| 14 | 보조 | 1314회차고액계약유지율차 |  |
| 15 | 약관대출률, 중도인출률 | 약관대출중도인출률 |  |
| 15 | 보조 | 약관대출중도인출률 |  |
| 16 | 모집설계사/수금설계사 상이율 | 모집수금설계사상이율 |  |
| 16 | 핵심 | 모집수금설계사상이율 |  |
| 17 | 대리점 운영 | 보험설계사수변동성 |  |
| 17 | 보험설계사 수 변동성 | 보험설계사수변동성 |  |
| 17 | 핵심 | 보험설계사수변동성 |  |
| 18 | 월납보험료 변동성 | 월납보험료변동성 |  |
| 18 | 핵심 | 월납보험료변동성 |  |
| 19 | 신규 신계약 건수 변동성 | 신계약건수변동성 |  |
| 19 | 핵심 | 신계약건수변동성 |  |
| 20 | 선지급 수수료율 | 선지급수수료율 |  |
| 20 | 보조 | 선지급수수료율 |  |
| 21 | 수수료 환수율 | 수수료환수율 |  |
| 21 | 핵심 | 수수료환수율 |  |
|  | 본부 | 본부명 |  |

### Buttons (7)
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
