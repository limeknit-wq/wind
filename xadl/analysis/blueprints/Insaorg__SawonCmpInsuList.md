# Insaorg\SawonCmpInsuList.xfdl

## API Calls (1)

**1. line 149** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_insuSawon=ds_output

## DTOs (Datasets)

### `ds_Bonbu` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_ErrCode` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_Jijum` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_Jisa` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_SawonList` (43 cols)

| Column | Type | Size |
|---|---|---|
| 본부 | STRING | 256 |
| 지사 | STRING | 256 |
| 지점 | STRING | 256 |
| 팀 | STRING | 256 |
| 성명 | STRING | 256 |
| 직책 | STRING | 256 |
| 사번 | STRING | 256 |
| 입사일 | STRING | 256 |
| 위촉일 | STRING | 256 |
| 해촉일 | STRING | 256 |
| 퇴사일 | STRING | 256 |
| 한화생명 | STRING | 256 |
| 미래에셋생명 | STRING | 256 |
| 동부생명 | STRING | 256 |
| 동양생명 | STRING | 256 |
| 신한생명 | STRING | 256 |
| 삼성생명 | STRING | 256 |
| 교보생명 | STRING | 256 |
| KDB생명 | STRING | 256 |
| 메트라이프생명 | STRING | 256 |
| AIA생명 | STRING | 256 |
| PCA생명 | STRING | 256 |
| 흥국생명 | STRING | 256 |
| 라이나생명 | STRING | 256 |
| 알리안츠생명 | STRING | 256 |
| NH생명 | STRING | 256 |
| 현대라이프 | STRING | 256 |
| 메리츠화재 | STRING | 256 |
| 현대해상 | STRING | 256 |
| KB손보 | STRING | 256 |
| 한화손보 | STRING | 256 |
| 삼성화재 | STRING | 256 |
| 동부화재 | STRING | 256 |
| 흥국화재 | STRING | 256 |
| MG손보 | STRING | 256 |
| 롯데손보 | STRING | 256 |
| AIG손보 | STRING | 256 |
| DGB생명 | STRING | 256 |
| IBK연금 | STRING | 256 |
| KB생명 | STRING | 256 |
| 농협손보 | STRING | 256 |
| ING생명 | STRING | 256 |
| 주민번호 | STRING | 256 |

### `ds_Team` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_gds_UserInfo` (13 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 100 |
| 사원명 | STRING | 100 |
| 권한 | STRING | 100 |
| 본부코드 | STRING | 100 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 100 |
| 지사명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 100 |
| 팀코드 | STRING | 256 |
| 팀명 | STRING | 100 |
| 버전 | STRING | 100 |
| 디비 | STRING | 256 |

### `ds_input` (9 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사용인코드 | STRING | 256 |
| 오류코드 | STRING | 256 |
| 작업일자 | STRING | 256 |
| 작업종료일자 | STRING | 256 |
| 재직구분 | STRING | 256 |

### `ds_insuSawon` (33 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 1 |
| 작업일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 사용인코드 | STRING | 256 |
| 이름 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 해촉일자 | STRING | 256 |
| 위해촉상태 | STRING | 256 |
| 소속명 | STRING | 256 |
| 처리상태 | STRING | 256 |
| 작업로그 | STRING | 256 |
| 사업단 | STRING | 256 |
| 지사 | STRING | 256 |
| 지점 | STRING | 256 |
| 팀 | STRING | 256 |
| 직책 | STRING | 256 |
| 본부코드 | STRING | 10 |
| 지사코드 | STRING | 10 |
| 지점코드 | STRING | 10 |
| 팀코드 | STRING | 10 |
| 재직구분 | STRING | 10 |
| 사용인코드반영여부 | STRING | 1 |
| 보험사코드 | STRING | 10 |
| SNO | STRING | 10 |
| 오류코드명 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |

### `ds_insuSawon00` (28 cols)

| Column | Type | Size |
|---|---|---|
| CHK | STRING | 1 |
| 작업일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 사용인코드 | STRING | 256 |
| 이름 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 해촉일자 | STRING | 256 |
| 위해촉상태 | STRING | 256 |
| 소속명 | STRING | 256 |
| 처리상태 | STRING | 256 |
| 작업로그 | STRING | 256 |
| 사업단 | STRING | 256 |
| 지사 | STRING | 256 |
| 지점 | STRING | 256 |
| 팀 | STRING | 256 |
| 직책 | STRING | 256 |
| 본부코드 | STRING | 10 |
| 지사코드 | STRING | 10 |
| 지점코드 | STRING | 10 |
| 팀코드 | STRING | 10 |
| 재직구분 | STRING | 10 |
| 사용인코드반영여부 | STRING | 1 |
| 보험사코드 | STRING | 10 |
| SNO | STRING | 10 |
| 오류코드명 | STRING | 256 |

### `ds_insureCode` (3 cols)

| Column | Type | Size |
|---|---|---|
| 결과1 | STRING | 256 |
| 결과2 | STRING | 256 |
| 결과3 | STRING | 256 |

### `ds_sawonInfo` (9 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 직책명 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 조직도 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |

### `innerdataset` (6 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (33)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_10`: 15
- `sta_riceiveDT`: 작업일자
- `stc_03`: 20
- `stc_06`: 10
- `stc_07`: 20
- `stc_11`: 5
- `sta_state00`: 보험사
- `stc_02`: 15
- `sta_FP`: 사원
- `sta_FP00`: 반영상태
- `stc_04`: 15
- `stc_08`: 15
- `stc_12`: 15
- `sta_state01`: 오류코드
- `stc_13`: 15
- `stc_14`: 15
- `stc_05`: 15
- `sta_FP01`: 재직구분
- `stc_15`: 15
- `stc_16`: 15
- `sta_FP02`: 사용인코드조회
- `stc_17`: 15
- `stc_01`: 15
- `stc_01`: 15
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 위촉코드인사반영
- `Static00`: ※ 반영 완료 시 보험사 잘못 업로드된 경우 초기화가 불가능합니다. 보험사 및 데이터 확인 후 반영 부탁 드립니다.

### Input Controls (8)
- **Edit** (4): edt_SawonCd, edt_dbName, str_org, edt_SawonNm
- **Combo** (3): cbo_YN00, cbo_YN01, cbo_YN02
- **Radio** (1): Radio00

### Combo/Radio Options
- **cbo_YN02** (Combo): - 전체 - | 위촉=위촉 | 해촉=해촉 | 재직=재직 | 퇴직=퇴직
- **Radio00** (Radio): Z=인사미반영 | N=비매칭 | Y=매칭 | K=전체

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 작업일자 |  |
| 1 | 작업일자 | 작업일자 |  |
| 2 | 직책명 | 사원코드 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 주민번호 | 보험사명 |  |
| 3 | 보험사명 | 보험사명 |  |
| 4 | 조직도 | 사용인코드 |  |
| 4 | 사용인코드 | 사용인코드 |  |
| 5 | 이름 | 이름 |  |
| 6 | 생년월일 | 생년월일 |  |
| 7 | 위촉일자 | 위촉일자 |  |
| 8 | 해촉일자 | 해촉일자 |  |
| 9 | 소속명 | 소속명 |  |
| 10 | 처리상태 | 처리상태 |  |
| 11 | 오류코드명 | 오류코드명 |  |
| 12 | 작업로그 | 작업로그 |  |
| 13 | 재직구분 | 재직구분 |  |
| 14 | 사업단 | 사업단명 |  |
| 15 | 본부 | 본부명 |  |
| 16 | 지점 | 지점명 |  |
| 17 | 센터(팀) | 센터명 |  |
| 18 | 팀 | 팀명 |  |
| 19 | 직책 | 직책 |  |
|  | 사원코드 | CHK |  |
|  |  | CHK |  |

### Buttons (10)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **사용인코드 인사반영** → `Button00_onclick`
- `btn_02`: **오류건 매칭처리** → `Button01_onclick`
- `btn_reset`: **...** → `btn_new00_onclick`
- `btn_dwnExcel00`: **csv** → `btn_dwnExcel00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (10)

- **[required]** `CodeGbn =='Y' && comSys.transNullToEmpty(div_search.edt_SawonNm.value)!="" && co` → 없는 사원입니다!
- **[range]** `nErrorCode < 0` → 저장 실패 :
- **[range]** `nErrorCode < 0` → 저장 완료!!! (
- **[range]** `nErrorCode < 0` → 저장 실패 :
- **[range]** `nErrorCode < 0` → 저장처리 완료!!!
- **[business]** `nCnt == 0` → 선택된 리스트가 없습니다. !
- **[range]** `nCnt_errCode_004 > 0` → 비매칭이거나(기반영) 및 해촉일자반영건이 안닌건이 있습니다. !
- **[range]** `nCnt_errCode_004 > 0` → 비매칭이거나 해촉일자반영건이 안닌건이 있습니다. !
- **[range]** `nCnt_errCode_004 > 0` → ...사용인코드 반영 작업중....
- **[business]** `errCode == ''` → 오류코드를 선택하세요!
