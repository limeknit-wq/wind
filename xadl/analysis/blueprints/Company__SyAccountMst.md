# Company\SyAccountMst.xfdl

## API Calls (4)

**1. line 58** — callback: `fn_afterSearch`
- outDatasets: ds_list=ds_output

**2. line 105** — callback: `fn_afterSave`
- args: `"NO_MODIFY="+gv_userId`
- inDatasets: ds_input=ds_list:U

**3. line 208** — callback: `fn_afterSearchOrg`
- args: `구분=A`
- outDatasets: ds_org=ds_output

**4. line 261** — callback: `fn_afterExcel`
- args: `"주민번호="+sJUMIN`
- outDatasets: ds_insure=ds_output1

## DTOs (Datasets)

### `ds_excel` (64 cols)

| Column | Type | Size |
|---|---|---|
| 주민번호 | STRING | 8 |
| 사원명 | STRING | 10 |
| 교보생명사용인코드 | STRING | 100 |
| 교보생명위촉일자 | STRING | 8 |
| 동부생명사용인코드 | STRING | 20 |
| 동부생명위촉일자 | STRING | 8 |
| 동양생명사용인코드 | STRING | 100 |
| 동양생명위촉일자 | STRING | 256 |
| 흥국생명사용인코드 | STRING | 256 |
| 흥국생명위촉일자 | STRING | 256 |
| KDB생명사용인코드 | STRING | 256 |
| KDB생명위촉일자 | STRING | 256 |
| 미래에셋사용인코드 | STRING | 256 |
| 미래에셋위촉일자 | STRING | 256 |
| 한화생명사용인코드 | STRING | 256 |
| 한화생명위촉일자 | STRING | 256 |
| 삼성생명사용인코드 | STRING | 256 |
| 삼성생명위촉일자 | STRING | 256 |
| AIA생명사용인코드 | STRING | 256 |
| AIA생명위촉일자 | STRING | 256 |
| 알리안츠생명사용인코드 | STRING | 256 |
| 알리안츠생명위촉일자 | STRING | 256 |
| 신한생명사용인코드 | STRING | 256 |
| 신한생명위촉일자 | STRING | 256 |
| 메트라이프생명사용인코드 | STRING | 256 |
| 메트라이프생명위촉일자 | STRING | 256 |
| DGB생명사용인코드 | STRING | 256 |
| DGB생명위촉일자 | STRING | 256 |
| 라이나생명사용인코드 | STRING | 256 |
| 라이나생명위촉일자 | STRING | 256 |
| PCA생명사용인코드 | STRING | 256 |
| PCA생명위촉일자 | STRING | 256 |
| 농협생명사용인코드 | STRING | 256 |
| 농협생명위촉일자 | STRING | 256 |
| 현대라이프사용인코드 | STRING | 256 |
| 현대라이프위촉일자 | STRING | 256 |
| ING생명사용인코드 | STRING | 256 |
| ING생명위촉일자 | STRING | 256 |
| KB생명사용인코드 | STRING | 256 |
| KB생명위촉일자 | STRING | 256 |
| KB손보사용인코드 | STRING | 256 |
| KB손보위촉일자 | STRING | 256 |
| 동부화재사용인코드 | STRING | 256 |
| 동부화재위촉일자 | STRING | 256 |
| MG손보사용인코드 | STRING | 256 |
| MG손보위촉일자 | STRING | 256 |
| AIG손보사용인코드 | STRING | 256 |
| AIG손보위촉일자 | STRING | 256 |
| 메리츠화재사용인코드 | STRING | 256 |
| 메리츠화재위촉일자 | STRING | 256 |
| 한화손보사용인코드 | STRING | 256 |
| 한화손보위촉일자 | STRING | 256 |
| 현대해상사용인코드 | STRING | 256 |
| 현대해상위촉일자 | STRING | 256 |
| 흥국화재사용인코드 | STRING | 256 |
| 흥국화재위촉일자 | STRING | 256 |
| 롯데손보사용인코드 | STRING | 256 |
| 롯데손보위촉일자 | STRING | 256 |
| 삼성화재사용인코드 | STRING | 256 |
| 삼성화재위촉일자 | STRING | 256 |
| 제일화재사용인코드 | STRING | 256 |
| 제일화재위촉일자 | STRING | 256 |
| 농협손보사용인코드 | STRING | 256 |
| 농협손보위촉일자 | STRING | 256 |

### `ds_info` (6 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 대표자 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원 | STRING | 50 |

### `ds_list` (11 cols)

| Column | Type | Size |
|---|---|---|
| ACCOUNTNUM | STRING | 20 |
| BANKNM | STRING | 30 |
| DEPOSITOR | STRING | 30 |
| OPENDT | STRING | 8 |
| CLOSEDT | STRING | 8 |
| BIGO | STRING | 50 |
| YN_USE | STRING | 1 |
| NO_REGIST | STRING | 20 |
| DT_REGIST | STRING | 20 |
| NO_MODIFY | STRING | 20 |
| DT_MODIFY | STRING | 20 |

### `ds_org` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_useyn` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

## UI Components

### Labels (10)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_04`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `stc_40`: 15
- `st_STitle`: 계좌 정보 등록
- `stc_23`: 5

### Input Controls (1)
- **Combo** (1): cbo_org

### UI ↔ Dataset Bindings (1)
- `div_search.cbo_org.value` ↔ `ds_input.점포코드`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 은행명 | BANKNM |  |
| 2 | 예금주 | DEPOSITOR |  |
| 3 | 신설일자 | OPENDT |  |
| 4 | 해지일자 | CLOSEDT |  |
| 5 | 비고 | BIGO |  |
| 6 | 사용유무 | YN_USE |  |
|  | 계좌번호 | ACCOUNTNUM |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[required]** `Base.isEmpty(ds_insure.getColumn(0,"사원명"))` → 사원명이 맞지 않습니다..!!, 확인후 다시 올려주세요!!
