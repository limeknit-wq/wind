# Pay\JisaPayListMasterViewPoint.xfdl

## API Calls (3)

**1. line 90** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 191** — callback: ``
- outDatasets: ds_WSSCD=ds_output_insure

**3. line 232** — callback: `fn_afterBatch`
- inDatasets: ds_input=ds_input2

## DTOs (Datasets)

### `ds_WSSCD` (3 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| ISRCORPNM | STRING | 256 |
| NO_SORT | STRING | 256 |

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 구분 | STRING | 256 |

### `ds_input2` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 등록사원코드 | STRING | 256 |

### `ds_list` (33 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| ISRCORPNM | STRING | 256 |
| ROW_LEVEL | STRING | 256 |
| G_SORT | STRING | 256 |
| NO_SORT | STRING | 256 |
| NEWREC_CNT | STRING | 256 |
| NEWREC_MNP | STRING | 256 |
| CONVERTP | STRING | 256 |
| ACCP_CAR | STRING | 256 |
| LIFE213_GNR | STRING | 256 |
| GNRREC_CNT | STRING | 256 |
| GNRREC_INSURANCE | STRING | 256 |
| S_AMOUNT | STRING | 256 |
| M_AMOUNT | STRING | 256 |
| U_AMOUNT | STRING | 256 |
| E_AMOUNT | STRING | 256 |
| GNR_AMOUNT | STRING | 256 |
| RETURN_AMT | STRING | 256 |
| LEASERETURN_AMT | STRING | 256 |
| DV_PROMOTION1 | STRING | 256 |
| DV_PROMOTION2 | STRING | 256 |
| BR_PROMOTION1 | STRING | 256 |
| FP_PROMOTION1 | STRING | 256 |
| PRO_TOTAL | STRING | 256 |
| PREMIUM_TOTAL | STRING | 256 |
| DEDUCT_AMT01 | STRING | 256 |
| DEDUCT_AMT02 | STRING | 256 |
| DEDUCT_AMT03 | STRING | 256 |
| DEDUCT_AMT04 | STRING | 256 |
| DEDUCT_AMT05 | STRING | 256 |
| DEDUCT_AMT06 | STRING | 256 |
| DEDUCT_TAX | STRING | 256 |
| SEND_AMOUNT | STRING | 256 |

### `ds_list2` (33 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| ISRCORPNM | STRING | 256 |
| ROW_LEVEL | STRING | 256 |
| G_SORT | STRING | 256 |
| NO_SORT | STRING | 256 |
| NEWREC_CNT | STRING | 256 |
| NEWREC_MNP | STRING | 256 |
| CONVERTP | STRING | 256 |
| ACCP_CAR | STRING | 256 |
| LIFE213_GNR | STRING | 256 |
| GNRREC_CNT | STRING | 256 |
| GNRREC_INSURANCE | STRING | 256 |
| S_AMOUNT | STRING | 256 |
| M_AMOUNT | STRING | 256 |
| U_AMOUNT | STRING | 256 |
| E_AMOUNT | STRING | 256 |
| GNR_AMOUNT | STRING | 256 |
| RETURN_AMT | STRING | 256 |
| LEASERETURN_AMT | STRING | 256 |
| DV_PROMOTION1 | STRING | 256 |
| DV_PROMOTION2 | STRING | 256 |
| BR_PROMOTION1 | STRING | 256 |
| FP_PROMOTION1 | STRING | 256 |
| PRO_TOTAL | STRING | 256 |
| PREMIUM_TOTAL | STRING | 256 |
| DEDUCT_AMT01 | STRING | 256 |
| DEDUCT_AMT02 | STRING | 256 |
| DEDUCT_AMT03 | STRING | 256 |
| DEDUCT_AMT04 | STRING | 256 |
| DEDUCT_AMT05 | STRING | 256 |
| DEDUCT_AMT06 | STRING | 256 |
| DEDUCT_TAX | STRING | 256 |
| SEND_AMOUNT | STRING | 256 |

### `ds_list3` (33 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| ISRCORPNM | STRING | 256 |
| ROW_LEVEL | STRING | 256 |
| G_SORT | STRING | 256 |
| NO_SORT | STRING | 256 |
| NEWREC_CNT | STRING | 256 |
| NEWREC_MNP | STRING | 256 |
| CONVERTP | STRING | 256 |
| ACCP_CAR | STRING | 256 |
| LIFE213_GNR | STRING | 256 |
| GNRREC_CNT | STRING | 256 |
| GNRREC_INSURANCE | STRING | 256 |
| S_AMOUNT | STRING | 256 |
| M_AMOUNT | STRING | 256 |
| U_AMOUNT | STRING | 256 |
| E_AMOUNT | STRING | 256 |
| GNR_AMOUNT | STRING | 256 |
| RETURN_AMT | STRING | 256 |
| LEASERETURN_AMT | STRING | 256 |
| DV_PROMOTION1 | STRING | 256 |
| DV_PROMOTION2 | STRING | 256 |
| BR_PROMOTION1 | STRING | 256 |
| FP_PROMOTION1 | STRING | 256 |
| PRO_TOTAL | STRING | 256 |
| PREMIUM_TOTAL | STRING | 256 |
| DEDUCT_AMT01 | STRING | 256 |
| DEDUCT_AMT02 | STRING | 256 |
| DEDUCT_AMT03 | STRING | 256 |
| DEDUCT_AMT04 | STRING | 256 |
| DEDUCT_AMT05 | STRING | 256 |
| DEDUCT_AMT06 | STRING | 256 |
| DEDUCT_TAX | STRING | 256 |
| SEND_AMOUNT | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (14)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority00`: 업적년월
- `sta_cdAuthority01`: 구분
- `stc_03`: 20
- `stc_04`: 15
- `stc_02`: 15
- `sta_cdAuthority02`: 보험사
- `stc_05`: 10

### Input Controls (2)
- **Combo** (2): cbo_gbn, cbo_insure

### Combo/Radio Options
- **cbo_gbn** (Combo): 지사=지사계 | 회사=회사계

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사 | ISRCORPNM |  |
| 2 | 업적부문 | NEWREC_CNT |  |
| 2 | 신계약
 건수 | NEWREC_CNT |  |
| 3 | 신계약
 월P | NEWREC_MNP |  |
| 4 | 환산P | CONVERTP |  |
| 5 | 정산P | ACCP_CAR |  |
| 6 | 유지율 | LIFE213_GNR | 0.00 |
| 7 | 수수료부문 | S_AMOUNT |  |
| 7 | 성과수수료 | S_AMOUNT |  |
| 8 | 모집+유지 | M_AMOUNT |  |
| 9 | 임차환수 | LEASERETURN_AMT |  |
| 10 | 기타수수료 | E_AMOUNT |  |
| 11 | 환수수수료 | RETURN_AMT |  |
| 12 |  |  |  |
| 13 | Promotion(시상) | DV_PROMOTION1 |  |
| 13 | 지사 | DV_PROMOTION1 |  |
| 14 | FP | FP_PROMOTION1 |  |
| 15 | 지역 | BR_PROMOTION1 |  |
| 16 | 계 | PRO_TOTAL |  |
| 17 | 수수료합계 | PREMIUM_TOTAL |  |
|  | No |  |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사 | ISRCORPNM |  |
| 2 | 업적부문 | NEWREC_CNT |  |
| 2 | 신계약
 건수 | NEWREC_CNT |  |
| 3 | 신계약
 월P | NEWREC_MNP |  |
| 4 | 수정P | CONVERTP |  |
| 5 | 일반
 건수 | GNRREC_CNT |  |
| 6 | 일반보험료 | GNRREC_INSURANCE |  |
| 7 | 수수료부문 | S_AMOUNT |  |
| 7 | 성과수수료 | S_AMOUNT |  |
| 8 | 비례수수료 | M_AMOUNT |  |
| 9 | 일반수수료 | GNR_AMOUNT |  |
| 10 | 기타수수료 | E_AMOUNT |  |
| 11 | 환수수수료 | RETURN_AMT |  |
| 12 | 자동차 | ACCP_CAR |  |
| 13 | Promotion(시상) | DV_PROMOTION1 |  |
| 13 | 지사 | DV_PROMOTION1 |  |
| 14 | FP | FP_PROMOTION1 |  |
| 15 | 지역 | BR_PROMOTION1 |  |
| 16 | 계 | PRO_TOTAL |  |
| 17 | 수수료합계 | PREMIUM_TOTAL |  |
|  | No |  |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사 | ISRCORPNM |  |
| 2 | 업적부문 | NEWREC_CNT |  |
| 2 | 신계약
 건수 | NEWREC_CNT |  |
| 3 | 신계약
 월P | NEWREC_MNP |  |
| 4 | [생]환산P
 [손]수정P | CONVERTP |  |
| 5 | [생]정산P
 [손]자동차 | ACCP_CAR |  |
| 6 | [생]유지율 | LIFE213_GNR |  |
| 7 |  | GNRREC_CNT |  |
| 7 | [손]일반건수 | GNRREC_CNT |  |
| 8 |  | GNRREC_INSURANCE |  |
| 8 | [손]일반보험료 | GNRREC_INSURANCE |  |
| 9 | 수수료부문 | S_AMOUNT |  |
| 9 | 성과수수료 | S_AMOUNT |  |
| 10 | [생]모집+유지
 [손]비례수수료 | M_AMOUNT |  |
| 11 | [생]임차환수 | LEASERETURN_AMT |  |
| 12 | 기타수수료 | E_AMOUNT |  |
| 13 | 환수수수료 | RETURN_AMT |  |
| 14 | [손]일반수수료 | GNR_AMOUNT |  |
| 15 | Promotion(시상) | DV_PROMOTION1 |  |
| 15 | 지사 | DV_PROMOTION1 |  |
| 16 | FP | FP_PROMOTION1 |  |
| 17 | 지역 | BR_PROMOTION1 |  |
| 18 | 계 | PRO_TOTAL |  |
| 19 | 수수료합계 | PREMIUM_TOTAL |  |
|  | No |  |  |

### Buttons (8)
- `btn_01`: **자료생성** → `fn_batch`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
