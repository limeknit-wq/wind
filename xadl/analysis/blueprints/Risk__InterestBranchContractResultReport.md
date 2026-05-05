# Risk\InterestBranchContractResultReport.xfdl

## API Calls (1)

**1. line 89** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_report=ds_out_intRpt

## DTOs (Datasets)

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| NO_EMP | STRING | 256 |
| NM_EMP | STRING | 256 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 접수상태 | STRING | 256 |
| 계약시작일자 | STRING | 256 |
| 계약종료일자 | STRING | 256 |
| 업적년월 | STRING | 256 |

### `ds_report` (35 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책명 | STRING | 256 |
| 재적 | STRING | 256 |
| 전체_유실적 | STRING | 256 |
| 장기_유실적 | STRING | 256 |
| 자동차_유실적 | STRING | 256 |
| 일반_유실적 | STRING | 256 |
| 장기_생보건수 | STRING | 256 |
| 장기_생보월납P | STRING | 256 |
| 장기_손보건수 | STRING | 256 |
| 장기_손보월납P | STRING | 256 |
| 자동차_건수 | STRING | 256 |
| 자동차_보험료 | STRING | 256 |
| 일반_건수 | STRING | 256 |
| 일반_보험료 | STRING | 256 |
| 순서3 | STRING | 256 |
| 순서4 | STRING | 256 |
| 수수료_합계 | STRING | 256 |
| 수수료_생보 | STRING | 256 |
| 수수료_손보 | STRING | 256 |
| 수수료_자동차 | STRING | 256 |
| RATE_0213 | STRING | 256 |
| RATE_0218 | STRING | 256 |
| RATE_0314 | STRING | 256 |
| RATE_0319 | STRING | 256 |
| 전체_유실적율 | STRING | 256 |
| 장기_유실적율 | STRING | 256 |
| 장기생손보_건수_합계 | STRING | 256 |
| 장기생손보_월납P_합계 | STRING | 256 |

### `ds_tab00` (229 cols)

| Column | Type | Size |
|---|---|---|
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책명 | STRING | 256 |
| 특별위촉재적 | STRING | 256 |
| 재적 | STRING | 256 |
| 실적인원 | STRING | 256 |
| 인당생산성 | STRING | 256 |
| 전체_건수 | STRING | 256 |
| 전체_보험료 | STRING | 256 |
| 전체_월납P | STRING | 256 |
| 누계_전체_월납P | STRING | 256 |
| 전체_월납환산P | STRING | 256 |
| 전체_환산성적 | STRING | 256 |
| 생보전체_건수 | STRING | 256 |
| 생보전체_보험료 | STRING | 256 |
| 생보전체_월납P | STRING | 256 |
| 누계_생보전체_월납P | STRING | 256 |
| 생보전체_월납환산P | STRING | 256 |
| 생보전체_환산성적 | STRING | 256 |
| 생보전체_점유율 | STRING | 256 |
| 손보전체_건수 | STRING | 256 |
| 손보전체_보험료 | STRING | 256 |
| 손보전체_월납P | STRING | 256 |
| 누계_손보전체_월납P | STRING | 256 |
| 손보전체_월납환산P | STRING | 256 |
| 손보전체_환산성적 | STRING | 256 |
| 손보전체_점유율 | STRING | 256 |
| 교보생명_건수 | STRING | 256 |
| 교보생명_보험료 | STRING | 256 |
| 교보생명_월납P | STRING | 256 |
| 교보생명_월납환산P | STRING | 256 |
| 교보생명_환산성적 | STRING | 256 |
| 교보생명_점유율 | STRING | 256 |
| 동부생명_건수 | STRING | 256 |
| 동부생명_보험료 | STRING | 256 |
| 동부생명_월납P | STRING | 256 |
| 동부생명_월납환산P | STRING | 256 |
| 동부생명_환산성적 | STRING | 256 |
| 동부생명_점유율 | STRING | 256 |
| 동양생명_건수 | STRING | 256 |
| 동양생명_보험료 | STRING | 256 |
| 동양생명_월납P | STRING | 256 |
| 동양생명_월납환산P | STRING | 256 |
| 동양생명_환산성적 | STRING | 256 |
| 동양생명_점유율 | STRING | 256 |
| 흥국생명_건수 | STRING | 256 |
| 흥국생명_보험료 | STRING | 256 |
| 흥국생명_월납P | STRING | 256 |
| 흥국생명_월납환산P | STRING | 256 |
| 흥국생명_환산성적 | STRING | 256 |
| 흥국생명_점유율 | STRING | 256 |
| KDB생명_건수 | STRING | 256 |
| KDB생명_보험료 | STRING | 256 |
| KDB생명_월납P | STRING | 256 |
| KDB생명_월납환산P | STRING | 256 |
| KDB생명_환산성적 | STRING | 256 |
| KDB생명_점유율 | STRING | 256 |
| 미래에셋_건수 | STRING | 256 |
| 미래에셋_보험료 | STRING | 256 |
| 미래에셋_월납P | STRING | 256 |
| 미래에셋_월납환산P | STRING | 256 |
| 미래에셋_환산성적 | STRING | 256 |
| 미래에셋_점유율 | STRING | 256 |
| 한화생명_건수 | STRING | 256 |
| 한화생명_보험료 | STRING | 256 |
| 한화생명_월납P | STRING | 256 |
| 한화생명_월납환산P | STRING | 256 |
| 한화생명_환산성적 | STRING | 256 |
| 한화생명_점유율 | STRING | 256 |
| 삼성생명_건수 | STRING | 256 |
| 삼성생명_보험료 | STRING | 256 |
| 삼성생명_월납P | STRING | 256 |
| 삼성생명_월납환산P | STRING | 256 |
| 삼성생명_환산성적 | STRING | 256 |
| 삼성생명_점유율 | STRING | 256 |
| AIA생명_건수 | STRING | 256 |
| AIA생명_보험료 | STRING | 256 |
| AIA생명_월납P | STRING | 256 |
| AIA생명_월납환산P | STRING | 256 |
| AIA생명_환산성적 | STRING | 256 |
| AIA생명_점유율 | STRING | 256 |
| 알리안츠생명_건수 | STRING | 256 |
| 알리안츠생명_보험료 | STRING | 256 |
| 알리안츠생명_월납P | STRING | 256 |
| 알리안츠생명_월납환산P | STRING | 256 |
| 알리안츠생명_환산성적 | STRING | 256 |
| 알리안츠생명_점유율 | STRING | 256 |
| 신한생명_건수 | STRING | 256 |
| 신한생명_보험료 | STRING | 256 |
| 신한생명_월납P | STRING | 256 |
| 신한생명_월납환산P | STRING | 256 |
| 신한생명_환산성적 | STRING | 256 |
| 신한생명_점유율 | STRING | 256 |
| 메트라이프생명_건수 | STRING | 256 |
| 메트라이프생명_보험료 | STRING | 256 |
| 메트라이프생명_월납P | STRING | 256 |
| 메트라이프생명_월납환산P | STRING | 256 |
| 메트라이프생명_환산성적 | STRING | 256 |
| 메트라이프생명_점유율 | STRING | 256 |
| DGB생명_건수 | STRING | 256 |
| DGB생명_보험료 | STRING | 256 |
| DGB생명_월납P | STRING | 256 |
| DGB생명_월납환산P | STRING | 256 |
| DGB생명_환산성적 | STRING | 256 |
| DGB생명_점유율 | STRING | 256 |
| 라이나생명_건수 | STRING | 256 |
| 라이나생명_보험료 | STRING | 256 |
| 라이나생명_월납P | STRING | 256 |
| 라이나생명_월납환산P | STRING | 256 |
| 라이나생명_환산성적 | STRING | 256 |
| 라이나생명_점유율 | STRING | 256 |
| PCA생명_건수 | STRING | 256 |
| PCA생명_보험료 | STRING | 256 |
| PCA생명_월납P | STRING | 256 |
| PCA생명_월납환산P | STRING | 256 |
| PCA생명_환산성적 | STRING | 256 |
| PCA생명_점유율 | STRING | 256 |
| 농협생명_건수 | STRING | 256 |
| 농협생명_보험료 | STRING | 256 |
| 농협생명_월납P | STRING | 256 |
| 농협생명_월납환산P | STRING | 256 |
| 농협생명_환산성적 | STRING | 256 |
| 농협생명_점유율 | STRING | 256 |
| 현대라이프_건수 | STRING | 256 |
| 현대라이프_보험료 | STRING | 256 |
| 현대라이프_월납P | STRING | 256 |
| 현대라이프_월납환산P | STRING | 256 |
| 현대라이프_환산성적 | STRING | 256 |
| 현대라이프_점유율 | STRING | 256 |
| ING생명_건수 | STRING | 256 |
| ING생명_보험료 | STRING | 256 |
| ING생명_월납P | STRING | 256 |
| ING생명_월납환산P | STRING | 256 |
| ING생명_환산성적 | STRING | 256 |
| ING생명_점유율 | STRING | 256 |
| KB생명_건수 | STRING | 256 |
| KB생명_보험료 | STRING | 256 |
| KB생명_월납P | STRING | 256 |
| KB생명_월납환산P | STRING | 256 |
| KB생명_환산성적 | STRING | 256 |
| KB생명_점유율 | STRING | 256 |
| 처브라이프_건수 | STRING | 256 |
| 처브라이프_보험료 | STRING | 256 |
| 처브라이프_월납P | STRING | 256 |
| 처브라이프_월납환산P | STRING | 256 |
| 처브라이프_환산성적 | STRING | 256 |
| 처브라이프_점유율 | STRING | 256 |
| KB손보_건수 | STRING | 256 |
| KB손보_보험료 | STRING | 256 |
| KB손보_월납P | STRING | 256 |
| KB손보_월납환산P | STRING | 256 |
| KB손보_환산성적 | STRING | 256 |
| KB손보_점유율 | STRING | 256 |
| 동부화재_건수 | STRING | 256 |
| 동부화재_보험료 | STRING | 256 |
| 동부화재_월납P | STRING | 256 |
| 동부화재_월납환산P | STRING | 256 |
| 동부화재_환산성적 | STRING | 256 |
| 동부화재_점유율 | STRING | 256 |
| MG손보_건수 | STRING | 256 |
| MG손보_보험료 | STRING | 256 |
| MG손보_월납P | STRING | 256 |
| MG손보_월납환산P | STRING | 256 |
| MG손보_환산성적 | STRING | 256 |
| MG손보_점유율 | STRING | 256 |
| AIG손보_건수 | STRING | 256 |
| AIG손보_보험료 | STRING | 256 |
| AIG손보_월납P | STRING | 256 |
| AIG손보_월납환산P | STRING | 256 |
| AIG손보_환산성적 | STRING | 256 |
| AIG손보_점유율 | STRING | 256 |
| 메리츠화재_건수 | STRING | 256 |
| 메리츠화재_보험료 | STRING | 256 |
| 메리츠화재_월납P | STRING | 256 |
| 메리츠화재_월납환산P | STRING | 256 |
| 메리츠화재_환산성적 | STRING | 256 |
| 메리츠화재_점유율 | STRING | 256 |
| 한화손보_건수 | STRING | 256 |
| 한화손보_보험료 | STRING | 256 |
| 한화손보_월납P | STRING | 256 |
| 한화손보_월납환산P | STRING | 256 |
| 한화손보_환산성적 | STRING | 256 |
| 한화손보_점유율 | STRING | 256 |
| 현대해상_건수 | STRING | 256 |
| 현대해상_보험료 | STRING | 256 |
| 현대해상_월납P | STRING | 256 |
| 현대해상_월납환산P | STRING | 256 |
| 현대해상_환산성적 | STRING | 256 |
| 현대해상_점유율 | STRING | 256 |
| 흥국화재_건수 | STRING | 256 |
| 흥국화재_보험료 | STRING | 256 |
| 흥국화재_월납P | STRING | 256 |
| 흥국화재_월납환산P | STRING | 256 |
| 흥국화재_환산성적 | STRING | 256 |
| 흥국화재_점유율 | STRING | 256 |
| 롯데손보_건수 | STRING | 256 |
| 롯데손보_보험료 | STRING | 256 |
| 롯데손보_월납P | STRING | 256 |
| 롯데손보_월납환산P | STRING | 256 |
| 롯데손보_환산성적 | STRING | 256 |
| 롯데손보_점유율 | STRING | 256 |
| 삼성화재_건수 | STRING | 256 |
| 삼성화재_보험료 | STRING | 256 |
| 삼성화재_월납P | STRING | 256 |
| 삼성화재_월납환산P | STRING | 256 |
| 삼성화재_환산성적 | STRING | 256 |
| 삼성화재_점유율 | STRING | 256 |
| 제일화재_건수 | STRING | 256 |
| 제일화재_보험료 | STRING | 256 |
| 제일화재_월납P | STRING | 256 |
| 제일화재_월납환산P | STRING | 256 |
| 제일화재_환산성적 | STRING | 256 |
| 제일화재_점유율 | STRING | 256 |
| 농협손보_건수 | STRING | 256 |
| 농협손보_보험료 | STRING | 256 |
| 농협손보_월납P | STRING | 256 |
| 농협손보_월납환산P | STRING | 256 |
| 농협손보_환산성적 | STRING | 256 |
| 농협손보_점유율 | STRING | 256 |
| 순서3 | STRING | 256 |
| 순서4 | STRING | 256 |

### `ds_tab01` (43 cols)

| Column | Type | Size |
|---|---|---|
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재적 | STRING | 256 |
| 실적인원 | STRING | 256 |
| 유실적인원 | STRING | 256 |
| 전체_건수 | STRING | 256 |
| 전체_보험료 | STRING | 256 |
| 손보전체_건수 | STRING | 256 |
| 손보전체_보험료 | STRING | 256 |
| KB손보_건수 | STRING | 256 |
| KB손보_보험료 | STRING | 256 |
| 동부화재_건수 | STRING | 256 |
| 동부화재_보험료 | STRING | 256 |
| MG손보_건수 | STRING | 256 |
| MG손보_보험료 | STRING | 256 |
| AIG손보_건수 | STRING | 256 |
| AIG손보_보험료 | STRING | 256 |
| 메리츠화재_건수 | STRING | 256 |
| 메리츠화재_보험료 | STRING | 256 |
| 한화손보_건수 | STRING | 256 |
| 한화손보_보험료 | STRING | 256 |
| 현대해상_건수 | STRING | 256 |
| 현대해상_보험료 | STRING | 256 |
| 흥국화재_건수 | STRING | 256 |
| 흥국화재_보험료 | STRING | 256 |
| 롯데손보_건수 | STRING | 256 |
| 롯데손보_보험료 | STRING | 256 |
| 삼성화재_건수 | STRING | 256 |
| 삼성화재_보험료 | STRING | 256 |
| 제일화재_건수 | STRING | 256 |
| 제일화재_보험료 | STRING | 256 |
| 농협손보_건수 | STRING | 256 |
| 농협손보_보험료 | STRING | 256 |
| 순서3 | STRING | 256 |
| 순서4 | STRING | 256 |

### `ds_tab02` (42 cols)

| Column | Type | Size |
|---|---|---|
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 재적 | STRING | 256 |
| 실적전체인원 | STRING | 256 |
| 전체_건수 | STRING | 256 |
| 전체_보험료 | STRING | 256 |
| 손보전체_건수 | STRING | 256 |
| 손보전체_보험료 | STRING | 256 |
| KB손보_건수 | STRING | 256 |
| KB손보_보험료 | STRING | 256 |
| 동부화재_건수 | STRING | 256 |
| 동부화재_보험료 | STRING | 256 |
| MG손보_건수 | STRING | 256 |
| MG손보_보험료 | STRING | 256 |
| AIG손보_건수 | STRING | 256 |
| AIG손보_보험료 | STRING | 256 |
| 메리츠화재_건수 | STRING | 256 |
| 메리츠화재_보험료 | STRING | 256 |
| 한화손보_건수 | STRING | 256 |
| 한화손보_보험료 | STRING | 256 |
| 현대해상_건수 | STRING | 256 |
| 현대해상_보험료 | STRING | 256 |
| 흥국화재_건수 | STRING | 256 |
| 흥국화재_보험료 | STRING | 256 |
| 롯데손보_건수 | STRING | 256 |
| 롯데손보_보험료 | STRING | 256 |
| 삼성화재_건수 | STRING | 256 |
| 삼성화재_보험료 | STRING | 256 |
| 제일화재_건수 | STRING | 256 |
| 제일화재_보험료 | STRING | 256 |
| 농협손보_건수 | STRING | 256 |
| 농협손보_보험료 | STRING | 256 |
| 순서3 | STRING | 256 |
| 순서4 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (15)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_35`: 10
- `stc_23`: 5
- `sta_ynRetire`: 업적년월
- `stc_10`: 15
- `stc_18`: 20
- `stc_01`: 5
- `stc_06`: 15
- `sta_type`: 실적기준
- `stc_14`: 15
- `stc_13`: 15
- `stc_00`: 5
- `stc_02`: 15
- `sta_dept`: 조직

### Input Controls (1)
- **Combo** (1): cbo_type

### Combo/Radio Options
- **cbo_type** (Combo): 접수 | 정산=정산 | 접수=미정산

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | 업적년월 | ####-## |
| 2 | 소속 | 본부명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지사 | 지사명 |  |
| 4 | 지점 | 지점명 |  |
| 5 | 재적 | 재적 |  |
| 6 | 유실적 | 전체_유실적 |  |
| 6 | 전체 | 전체_유실적 |  |
| 6 | 명 | 전체_유실적 |  |
| 7 | 율(%) | 전체_유실적율 |  |
| 8 | 장기 | 장기_유실적 |  |
| 8 | 명 | 장기_유실적 |  |
| 9 | 율 | 장기_유실적율 |  |
| 10 | 장기생손보 | 장기생손보_건수_합계 |  |
| 10 | 합계 | 장기생손보_건수_합계 |  |
| 10 | 건 | 장기생손보_건수_합계 |  |
| 11 | 월납P | 장기생손보_월납P_합계 |  |
| 12 | 생보 | 장기_생보건수 |  |
| 12 | 건 | 장기_생보건수 |  |
| 13 | 월납P | 장기_생보월납P |  |
| 14 | 손보 | 장기_손보건수 |  |
| 14 | 건 | 장기_손보건수 |  |
| 15 | 월납P | 장기_손보월납P |  |
| 16 | 자동차 | 자동차_유실적 |  |
| 16 | 유실적 | 자동차_유실적 |  |
| 17 | 건 | 자동차_건수 |  |
| 18 | 보험료 | 자동차_보험료 |  |
| 19 | 일반보험 | 일반_유실적 |  |
| 19 | 유실적 | 일반_유실적 |  |
| 20 | 건 | 일반_건수 |  |
| 21 | 보험료 | 일반_보험료 |  |
| 22 | 수수료 | 수수료_합계 |  |
| 22 | 합계 | 수수료_합계 |  |
| 23 | 생보 | 수수료_생보 |  |
| 24 | 손보 | 수수료_손보 |  |
| 25 | 자동차 | 수수료_자동차 |  |
| 26 | 합산유지율 | RATE_0213 |  |
| 26 | 2연체 | RATE_0213 |  |
| 26 | 2~13 | RATE_0213 |  |
| 27 | 2~18 | RATE_0218 |  |
| 28 | 해당월 | RATE_0314 |  |
| 28 | 3~14 | RATE_0314 |  |
| 29 | 3~19 | RATE_0319 |  |
|  | No |  |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button01`: **엑셀2** → `div_search_Button01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
