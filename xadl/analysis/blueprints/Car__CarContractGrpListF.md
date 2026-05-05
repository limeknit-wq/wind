# Car\CarContractGrpListF.xfdl

## API Calls (2)

**1. line 108** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 168** — callback: `fn_afterSearchComCode`
- args: `대표코드=00022`
- outDatasets: ds_bohum=ds_output

## DTOs (Datasets)

### `ds_bohum` (6 cols)

| Column | Type | Size |
|---|---|---|
| 대표코드 | STRING | 256 |
| 대표명칭 | STRING | 256 |
| 상세코드 | STRING | 256 |
| 상세명칭 | STRING | 256 |
| 구분1 | STRING | 256 |
| 구분2 | STRING | 256 |

### `ds_input` (9 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 기준일자 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 사원구분 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 조회조건1 | STRING | 256 |
| 조회조건2 | STRING | 256 |

### `ds_list` (88 cols)

| Column | Type | Size |
|---|---|---|
| 차량번호 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보험종목 | STRING | 256 |
| 보험종목명 | STRING | 256 |
| 보험시작일자 | STRING | 256 |
| 보험종료일자 | STRING | 256 |
| 피보험자번호 | STRING | 256 |
| 피보험자명 | STRING | 256 |
| 수금사원코드 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 전계약사 | STRING | 256 |
| 콜센터 | STRING | 256 |
| 보험료 | STRING | 256 |
| 초회보험료 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 최종보험료 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 물건구분 | STRING | 256 |
| 보종 | STRING | 256 |
| 년도 | STRING | 256 |
| 차량분기 | STRING | 256 |
| 차량코드 | STRING | 256 |
| 등급 | STRING | 256 |
| CC | STRING | 256 |
| 연식 | STRING | 256 |
| 차량명 | STRING | 256 |
| 차종코드 | STRING | 256 |
| 톤_탑승자수 | STRING | 256 |
| 차량가액 | STRING | 256 |
| 부속품가액 | STRING | 256 |
| 차량합계 | STRING | 256 |
| 일부가액 | STRING | 256 |
| 연령한정 | STRING | 256 |
| 운전자한정 | STRING | 256 |
| 대인2 | STRING | 256 |
| 대물배상 | STRING | 256 |
| 자손자상 | STRING | 256 |
| 무보험차 | STRING | 256 |
| 자차손해 | STRING | 256 |
| 물적할증 | STRING | 256 |
| 자필서명일 | STRING | 256 |
| 마일리지적용 | STRING | 256 |
| 마일리지할인 | STRING | 256 |
| 연간주행거리 | STRING | 256 |
| 현재주행거리 | STRING | 256 |
| 블랙박스할인 | STRING | 256 |
| 주행거리할인 | STRING | 256 |
| 긴급출동 | STRING | 256 |
| 법적비용 | STRING | 256 |
| 지정1인번호 | STRING | 256 |
| 최저운전자번호 | STRING | 256 |
| 배우자번호 | STRING | 256 |
| 지정1인명 | STRING | 256 |
| 최저운전자명 | STRING | 256 |
| 배우자명 | STRING | 256 |
| 피보험자HP | STRING | 256 |
| 피보험자TEL | STRING | 256 |
| 계약자관계 | STRING | 256 |
| 지정1인관계 | STRING | 256 |
| 피보험자전자주소 | STRING | 256 |
| 피보험자우편번호 | STRING | 256 |
| 피보험자주소 | STRING | 256 |
| 피보험자상세주소 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 계약자HP | STRING | 256 |
| 계약자TEL | STRING | 256 |
| 계약자전자주소 | STRING | 256 |
| 계약자은행코드 | STRING | 256 |
| 계약자계좌번호 | STRING | 256 |
| 가상계좌은행코드 | STRING | 256 |
| 가상계좌번호 | STRING | 256 |
| 계약자우편번호 | STRING | 256 |
| 계약자주소 | STRING | 256 |
| 계약자상세주소 | STRING | 256 |
| 기타사항 | STRING | 256 |
| 설계사원코드 | STRING | 256 |
| 설계사원명 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 구분 | STRING | 256 |
| 계약코드 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_sawonTree` (15 cols)

| Column | Type | Size |
|---|---|---|
| 자신 | STRING | 256 |
| 상위 | STRING | 256 |
| 레벨 | STRING | 256 |
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 재직구분 | STRING | 256 |

### `innerdataset` (8 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (19)
- `stc_07`: 15
- `sta_collectFP01`: 조회일자
- `stc_02`: 10
- `stc_35`: 10
- `sta_collectFP00`: 보험사
- `stc_04`: 10
- `sta_collectFP02`: 직접입력
- `stc_05`: 15
- `stc_00`: 10
- `stc_01`: 10
- `sta_collectFP`: 설계사(FC)
- `sta_collectFP03`: 영업조직
- `stc_03`: 10
- `stc_06`: 10
- `stc_08`: 5
- `stc_09`: 5
- `stc_10`: 20
- `stc_11`: 20
- `stc_12`: 20

### Input Controls (7)
- **Edit** (3): edt_filter, edt_empName, edt_empCode
- **Combo** (4): cmb_company, cmb_dateType, cmb_filter, cmb_empGbn

### Combo/Radio Options
- **cmb_dateType** (Combo): 계약일자=계약일자 | 보험기간=보험시작일자 | 만기일자=보험종료일자
- **cmb_filter** (Combo):  | 증권번호=증권번호 | 피보험자번호=피보험자번호 | 피보험자명=피보험자명 | 차량번호=차량번호 | 계약자명=계약자명
- **cmb_empGbn** (Combo): 전체=전체 | 수금사원=수금사원 | 설계사원=설계사원

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 계약일자 | 계약일자 |  |
| 2 | 보험시작일자 | 보험시작일자 |  |
| 3 | 보험종료일자 | 보험종료일자 |  |
| 4 | 보험종목 | 보험종목명 |  |
| 5 | 보험사명 | 보험사명 |  |
| 6 | 증권번호 | 증권번호 |  |
| 7 | 수금사원코드 | 수금사원코드 |  |
| 8 | 수금사원명 | 수금사원명 |  |
| 9 | 피보험자 | 피보험자명 |  |
| 10 | 피보험자번호 | 피보험자번호 |  |
| 11 | 계약자 | 계약자명 |  |
| 12 | 차량번호 | 차량번호 |  |
| 13 | 초회보험료 | 초회보험료 |  |
| 14 | 최종보험료 | 최종보험료 |  |
| 15 | 사업단 | 사업단명 |  |
| 16 | 본부 | 본부명 |  |
| 17 | 지점 | 지점명 |  |
| 18 | 센터(팀) | 센터명 |  |
| 19 | 팀 | 팀명 |  |
| 20 | 설계사원코드 | 설계사원코드 |  |
| 21 | 설계사원명 | 설계사원명 |  |
| 22 | 비고 | 비고 |  |
|  | 구분 | 구분 |  |

### Buttons (8)
- `btn_clearEmp`: **..** → `fn_clearEmp_onclick`
- `btn_CSV`: **CSV** → `fn_csv`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
