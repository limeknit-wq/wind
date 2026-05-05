# Insaorg\StoreCostManagement.xfdl

## API Calls (10)

**1. line 101** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_tab1_list=ds_output

**2. line 124** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_tab2_master=ds_output

**3. line 150** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_tab3_list=ds_output

**4. line 208** — callback: `fn_afterSaveL`
- inDatasets: ds_input=ds_tab2_list:U

**5. line 383** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input00
- outDatasets: ds_list=ds_output

**6. line 459** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_tab2_detail:U

**7. line 496** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_input:U

**8. line 536** — callback: `fn_afterSearch`
- args: `"GBN=S 신청일련번호="+sSEQ +" 점포코드="+sCd_Dept`
- outDatasets: ds_list=ds_output

**9. line 665** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_tab2_list=ds_output

**10. line 698** — callback: `fn_afterSearchD`
- inDatasets: ds_input=ds_input
- outDatasets: ds_tab2_detail=ds_output

## DTOs (Datasets)

### `ds_YN` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 조회기준년 | STRING | 256 |
| 조회기준월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 임대료_일련번호 | STRING | 256 |
| 집행년월 | STRING | 256 |

### `ds_tab1_list` (81 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 대표지점명 | STRING | 256 |
| 쉐어링지점명 | STRING | 256 |
| 건물명 | STRING | 256 |
| 일월_임차료 | STRING | 256 |
| 일월_정액관리비 | STRING | 256 |
| 일월_실비 | STRING | 256 |
| 일월_전기료 | STRING | 256 |
| 일월_청소비 | STRING | 256 |
| 일월_소계 | STRING | 256 |
| 이월_임차료 | STRING | 256 |
| 이월_정액관리비 | STRING | 256 |
| 이월_실비 | STRING | 256 |
| 이월_전기료 | STRING | 256 |
| 이월_청소비 | STRING | 256 |
| 이월_소계 | STRING | 256 |
| 삼월_임차료 | STRING | 256 |
| 삼월_정액관리비 | STRING | 256 |
| 삼월_실비 | STRING | 256 |
| 삼월_전기료 | STRING | 256 |
| 삼월_청소비 | STRING | 256 |
| 삼월_소계 | STRING | 256 |
| 사월_임차료 | STRING | 256 |
| 사월_정액관리비 | STRING | 256 |
| 사월_실비 | STRING | 256 |
| 사월_전기료 | STRING | 256 |
| 사월_청소비 | STRING | 256 |
| 사월_소계 | STRING | 256 |
| 오월_임차료 | STRING | 256 |
| 오월_정액관리비 | STRING | 256 |
| 오월_실비 | STRING | 256 |
| 오월_전기료 | STRING | 256 |
| 오월_청소비 | STRING | 256 |
| 오월_소계 | STRING | 256 |
| 유월_임차료 | STRING | 256 |
| 유월_정액관리비 | STRING | 256 |
| 유월_실비 | STRING | 256 |
| 유월_전기료 | STRING | 256 |
| 유월_청소비 | STRING | 256 |
| 유월_소계 | STRING | 256 |
| 칠월_임차료 | STRING | 256 |
| 칠월_정액관리비 | STRING | 256 |
| 칠월_실비 | STRING | 256 |
| 칠월_전기료 | STRING | 256 |
| 칠월_청소비 | STRING | 256 |
| 칠월_소계 | STRING | 256 |
| 팔월_임차료 | STRING | 256 |
| 팔월_정액관리비 | STRING | 256 |
| 팔월_실비 | STRING | 256 |
| 팔월_전기료 | STRING | 256 |
| 팔월_청소비 | STRING | 256 |
| 팔월_소계 | STRING | 256 |
| 구월_임차료 | STRING | 256 |
| 구월_정액관리비 | STRING | 256 |
| 구월_실비 | STRING | 256 |
| 구월_전기료 | STRING | 256 |
| 구월_청소비 | STRING | 256 |
| 구월_소계 | STRING | 256 |
| 시월_임차료 | STRING | 256 |
| 시월_정액관리비 | STRING | 256 |
| 시월_실비 | STRING | 256 |
| 시월_전기료 | STRING | 256 |
| 시월_청소비 | STRING | 256 |
| 시월_소계 | STRING | 256 |
| 십일월_임차료 | STRING | 256 |
| 십일월_정액관리비 | STRING | 256 |
| 십일월_실비 | STRING | 256 |
| 십일월_전기료 | STRING | 256 |
| 십일월_청소비 | STRING | 256 |
| 십일월_소계 | STRING | 256 |
| 십이월_임차료 | STRING | 256 |
| 십이월_정액관리비 | STRING | 256 |
| 십이월_실비 | STRING | 256 |
| 십이월_전기료 | STRING | 256 |
| 십이월_청소비 | STRING | 256 |
| 십이월_소계 | STRING | 256 |
| Total_임차료합계 | STRING | 256 |
| Total_정액관리비합계 | STRING | 256 |
| Total_실비합계 | STRING | 256 |
| Total_전기료합계 | STRING | 256 |
| Total_청소비합계 | STRING | 256 |

### `ds_tab2_delete` (20 cols)

| Column | Type | Size |
|---|---|---|
| 집행년월 | STRING | 6 |
| 본부명 | STRING | 50 |
| 대표지점명 | STRING | 50 |
| 쉐어링지점명 | STRING | 200 |
| 건물명 | STRING | 80 |
| 지급항목_실납입일 | STRING | 10 |
| 지급항목_은행코드 | STRING | 4 |
| 지급항목_계좌번호 | STRING | 30 |
| 지급항목_예금주 | STRING | 50 |
| 지급항목 | STRING | 2 |
| 지급금액 | INT | 11 |
| 실지급일자 | STRING | 10 |
| 집행여부 | STRING | 1 |
| 지급항목_월납입일 | STRING | 256 |
| 임대료_일련번호 | STRING | 256 |
| 집행여부_임차료 | STRING | 256 |
| 집행여부_정액관리비 | STRING | 256 |
| 집행여부_실비 | STRING | 256 |
| 집행여부_전기료 | STRING | 256 |
| 집행여부_청소비 | STRING | 256 |

### `ds_tab2_detail` (14 cols)

| Column | Type | Size |
|---|---|---|
| 집행년월 | STRING | 6 |
| 본부명 | STRING | 50 |
| 대표지점명 | STRING | 50 |
| 쉐어링지점명 | STRING | 200 |
| 건물명 | STRING | 80 |
| 지급항목_실납입일 | STRING | 10 |
| 지급항목_은행코드 | STRING | 4 |
| 지급항목_계좌번호 | STRING | 30 |
| 지급항목_예금주 | STRING | 50 |
| 지급항목_코드 | STRING | 2 |
| 지급금액 | INT | 11 |
| 실지급일자 | STRING | 1 |
| 집행여부 | STRING | 1 |
| 지급항목_월납입일 | STRING | 256 |

### `ds_tab2_list` (21 cols)

| Column | Type | Size |
|---|---|---|
| 집행년월 | STRING | 6 |
| 본부명 | STRING | 50 |
| 대표지점명 | STRING | 50 |
| 쉐어링지점명 | STRING | 200 |
| 건물명 | STRING | 80 |
| 지급항목_실납입일 | STRING | 10 |
| 지급항목_은행코드 | STRING | 4 |
| 지급항목_계좌번호 | STRING | 30 |
| 지급항목_예금주 | STRING | 50 |
| 지급항목 | STRING | 2 |
| 지급금액 | INT | 11 |
| 실지급일자 | STRING | 10 |
| 집행여부 | STRING | 1 |
| 지급항목_월납입일 | STRING | 256 |
| 임대료_일련번호 | STRING | 256 |
| 집행여부_임차료 | STRING | 256 |
| 집행여부_정액관리비 | STRING | 256 |
| 집행여부_실비 | STRING | 256 |
| 집행여부_전기료 | STRING | 256 |
| 집행여부_청소비 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_tab2_master` (3 cols)

| Column | Type | Size |
|---|---|---|
| 대표지점명 | STRING | 256 |
| 쉐어링지점명 | STRING | 256 |
| 임대료_일련번호 | STRING | 256 |

### `ds_tab3_list` (8 cols)

| Column | Type | Size |
|---|---|---|
| 지급예상일 | STRING | 256 |
| 본부명 | STRING | 256 |
| 대표지점명 | STRING | 256 |
| 쉐어링지점명 | STRING | 256 |
| 건물명 | STRING | 256 |
| 지급항목 | STRING | 256 |
| 지급비용 | STRING | 256 |
| 집행여부 | STRING | 256 |

## UI Components

### Labels (40)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_03`: 15
- `sta_cdJobres00`: 해당년
- `stc_01`: 20
- `stc_40`: 15
- `stc_15`: 10
- `st_STitle`: 월별 점포비용 조회
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_cdJobres00`: 해당월
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_03`: 15
- `stc_01`: 20
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `st_STitle`: 점포비용 입력
- `st_STitle`: 날짜별 점포비용 조회
- `stc_40`: 15
- `stc_15`: 10
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_03`: 15
- `sta_cdJobres00`: 해당월
- `stc_01`: 20
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 15

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 대표지점명 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 1 | 본부명 | 본부명 |  |
| 2 | Sharing지점 | 대표지점명 |  |
| 2 | 대표지점명 | 대표지점명 |  |
| 2 | 대표지점명 | 대표지점명 |  |
| 3 | 건물명 | 쉐어링지점명 |  |
| 3 | Sharing지점 | 쉐어링지점명 |  |
| 3 | 쉐어링지점명 | 쉐어링지점명 |  |
| 4 | 구분 | 건물명 |  |
| 4 | 건물명 | 건물명 |  |
| 4 | 건물명 | 건물명 |  |
| 5 | 1월 | 지급항목 |  |
| 5 | 집행여부 | 지급항목 |  |
| 5 | 임차료 | 지급항목 |  |
| 5 | 지급항목 | 지급항목 |  |
| 6 | 2월 | 지급비용 |  |
| 6 | 정액관리비 | 지급비용 |  |
| 6 | 지급비용 | 지급비용 |  |
| 7 | 3월 | 집행여부 |  |
| 7 | 실비 | 집행여부 |  |
| 7 | 집행여부 | 집행여부 |  |
| 8 | 4월 | 집행여부_전기료 |  |
| 8 | 전력 기금 | 집행여부_전기료 |  |
| 9 | 5월 | 집행여부_청소비 |  |
| 9 | 청소비 | 집행여부_청소비 |  |
| 10 | 6월 | 비고 |  |
| 10 | 비고 | 비고 |  |
| 11 | 7월 | 칠월_소계 |  |
| 12 | 8월 | 팔월_소계 |  |
| 13 | 9월 | 구월_소계 |  |
| 14 | 10월 | 시월_소계 |  |
| 15 | 11월 | 십일월_소계 |  |
| 16 | 12월 | 십이월_소계 |  |
| 17 | TOTAL |  |  |
|  | 본부 | 지급예상일 |  |
|  | 집행년월 | 지급예상일 |  |
|  | 지급예상일 | 지급예상일 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 쉐어지점 | 쉐어링지점명 |  |
|  | 대표지점 | 대표지점명 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 실지급일자 | 실지급일자 |  |
| 2 | 지급금액 | 지급금액 |  |
| 3 | 집행여부 | 집행여부 |  |
|  | 지급항목 | 지급항목 |  |

### Buttons (10)
- `btn_making`: **이번 달 데이터 일괄추가** → `btn_making_onclick`
- `btn_subSave`: **저장** → `Tab00_tabpage2_btn_subSave_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_del`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[business]** `comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")` → 비용조회
