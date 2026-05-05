# frame\frameHome.xfdl

## API Calls (3)

**1. line 95** — callback: `fn_afterSearch`
- outDatasets: ds_NoticeList=ds_output_notice_1", ds_NoticeList01=ds_output_notice_2", ds_NoticeList02=ds_output_notice_3", ds_insaList=ds_output_notice_4", ds_EduList00=ds_output_notice_5", ds_EduList=ds_output_notice_6", ds_NoticeList03=ds_output_notice_7", ds_NoticeList04=ds_output_notice_8", ds_NoticeList05=ds_output_notice_9", ds_person_info=ds_output_person", ds_mainImg=ds_out_mi

**2. line 317** — callback: `fn_after_schedule`
- inDatasets: ds_input=ds_Schedule
- outDatasets: ds_Schedule=ds_out_sc

**3. line 352** — callback: `fn_afterPopup`
- args: `"점포코드="+deptCd`
- outDatasets: ds_popup=ds_output_pop

## DTOs (Datasets)

### `Dataset01` (2 cols)

| Column | Type | Size |
|---|---|---|
| Column0 | STRING | 256 |
| Column1 | STRING | 256 |

### `ds_EduList` (10 cols)

| Column | Type | Size |
|---|---|---|
| 교육번호 | BIGDECIMAL | 20 |
| 교육과정명 | STRING | 200 |
| 교육유형 | STRING | 100 |
| 교육대상 | STRING | 100 |
| 교육시작일 | STRING | 10 |
| 교육종료일 | STRING | 10 |
| 시작시간 | STRING | 4 |
| 종료시간 | STRING | 4 |
| 교육시간 | STRING | 4 |
| 교육강사 | STRING | 200 |

### `ds_EduList00` (4 cols)

| Column | Type | Size |
|---|---|---|
| TITLE | STRING | 256 |
| NM_KORNAME | STRING | 30 |
| REGDATE | STRING | 8 |
| BO_TYPE | STRING | 256 |

### `ds_NoticeList` (4 cols)

| Column | Type | Size |
|---|---|---|
| TITLE | STRING | 256 |
| NM_KORNAME | STRING | 30 |
| REGDATE | STRING | 8 |
| BO_TYPE | STRING | 256 |

### `ds_NoticeList01` (4 cols)

| Column | Type | Size |
|---|---|---|
| TITLE | STRING | 256 |
| NM_KORNAME | STRING | 30 |
| REGDATE | STRING | 8 |
| BO_TYPE | STRING | 256 |

### `ds_NoticeList02` (4 cols)

| Column | Type | Size |
|---|---|---|
| TITLE | STRING | 256 |
| NM_KORNAME | STRING | 30 |
| REGDATE | STRING | 8 |
| BO_TYPE | STRING | 256 |

### `ds_NoticeList03` (4 cols)

| Column | Type | Size |
|---|---|---|
| TITLE | STRING | 256 |
| NM_KORNAME | STRING | 30 |
| REGDATE | STRING | 8 |
| BO_TYPE | STRING | 256 |

### `ds_NoticeList04` (4 cols)

| Column | Type | Size |
|---|---|---|
| TITLE | STRING | 256 |
| NM_KORNAME | STRING | 30 |
| REGDATE | STRING | 8 |
| BO_TYPE | STRING | 256 |

### `ds_NoticeList05` (4 cols)

| Column | Type | Size |
|---|---|---|
| TITLE | STRING | 256 |
| NM_KORNAME | STRING | 30 |
| REGDATE | STRING | 8 |
| BO_TYPE | STRING | 256 |

### `ds_Schedule` (15 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사원번호 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 시작시간 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 종료시간 | STRING | 256 |
| 일정제목 | STRING | 256 |
| 일정내용 | STRING | 256 |
| 순서여부 | STRING | 256 |
| 일정순서 | STRING | 256 |
| 종일여부 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 조회날짜 | STRING | 256 |
| 이미지경로 | STRING | 256 |
| GBN | STRING | 256 |
| 간소일정 | STRING | 256 |

### `ds_contents` (3 cols)

| Column | Type | Size |
|---|---|---|
| Column0 | STRING | 256 |
| Column1 | STRING | 256 |
| Column2 | STRING | 256 |

### `ds_contractList00` (10 cols)

| Column | Type | Size |
|---|---|---|
| 생보_건수 | INT | 11 |
| 생보_금액 | BIGDECIMAL | 20 |
| 손보_건수 | INT | 11 |
| 손보_금액 | BIGDECIMAL | 20 |
| 일반화재_건수 | INT | 11 |
| 일반화재_금액 | BIGDECIMAL | 20 |
| 자동차_건수 | INT | 11 |
| 자동차_금액 | BIGDECIMAL | 20 |
| 생손보_건수 | INT | 11 |
| 생손보_금액 | BIGDECIMAL | 20 |

### `ds_dailyNews` (6 cols)

| Column | Type | Size |
|---|---|---|
| TITLE | STRING | 256 |
| NM_KORNAME | STRING | 30 |
| REGDATE | STRING | 8 |
| BO_TYPE | STRING | 256 |
| TABLE_NM | STRING | 256 |
| TABLE_ID | STRING | 256 |

### `ds_insaList` (4 cols)

| Column | Type | Size |
|---|---|---|
| TITLE | STRING | 256 |
| NM_KORNAME | STRING | 30 |
| REGDATE | STRING | 8 |
| BO_TYPE | STRING | 256 |

### `ds_link` (4 cols)

| Column | Type | Size |
|---|---|---|
| NM_ICON | STRING | 256 |
| CLASS_ICON | STRING | 256 |
| LINKTYPE | STRING | 256 |
| URL | STRING | 256 |

### `ds_mainImg` (1 cols)

| Column | Type | Size |
|---|---|---|
| 이미지경로 | STRING | 256 |

### `ds_notice_manual` (4 cols)

| Column | Type | Size |
|---|---|---|
| TITLE | STRING | 256 |
| NM_KORNAME | STRING | 30 |
| REGDATE | STRING | 8 |
| BO_TYPE | STRING | 256 |

### `ds_person_info` (13 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 사진 | STRING | 100 |
| 사진경로 | STRING | 148 |
| 생보건수 | INT | 11 |
| 생보료 | BIGDECIMAL | 40 |
| 손보건수 | INT | 11 |
| 손보료 | BIGDECIMAL | 40 |
| 이수기간 | STRING | 30 |
| 민원건수 | INT | 11 |
| 모니터링건수 | INT | 11 |
| 전자서명여부 | STRING | 1 |
| 사업단코드 | STRING | 10 |

### `ds_popup` (15 cols)

| Column | Type | Size |
|---|---|---|
| NSEQNO | INT | 22 |
| TITLE | STRING | 100 |
| OPEN_WIDTH | INT | 11 |
| OPEN_HEIGHT | INT | 11 |
| BBS_NO | STRING | 10 |
| LINK_NO | INT | 22 |
| OPEN_TYPE | STRING | 10 |
| POPUP_TYPE | STRING | 10 |
| POPUP_PATH | STRING | 10 |
| CON | STRING | 2000 |
| NO_SORT | INT | 11 |
| X_COOR | STRING | 256 |
| Y_COOR | STRING | 256 |
| X_COOR2 | STRING | 256 |
| Y_COOR2 | STRING | 256 |

### `ds_select_row` (12 cols)

| Column | Type | Size |
|---|---|---|
| 사원번호 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 시작시간 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 종료시간 | STRING | 256 |
| 일정제목 | STRING | 256 |
| 일정내용 | STRING | 256 |
| 일정순서 | STRING | 256 |
| 종일여부 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 조회날짜 | STRING | 256 |
| 순서여부 | STRING | 256 |

## UI Components

### Labels (19)
- `Static00`: Static00
- `Static05`: 전사공지
- `Static09`: 2018-01-10
- `Static14`: 미처리 리스트
- `Static50`: 0
- `Static51`: 0
- `Static01`: 당월실적
- `Static07`: 생보 건수
- `Static08`: 생보 보험료
- `Static11`: 내 정보
- `Static04`: 0
- `Static12`: 0
- `Static13`: 손보 건수
- `Static15`: 손보 보험료
- `Static16`: 민원
- `Static19`: 모니터링
- `Static22`: 보수교육 이수기간
- `Static00`: Static00
- `Static05`: 업무알림방

### UI ↔ Dataset Bindings (7)
- `div_container.Div03.Static51.text` ↔ `ds_person_info.생보건수`
- `div_container.Div03.Static50.text` ↔ `ds_person_info.생보료`
- `div_container.Div03.Static44.text` ↔ `ds_person_info.이수기간`
- `div_container.Div03.Static04.text` ↔ `ds_person_info.손보료`
- `div_container.Div03.Static12.text` ↔ `ds_person_info.손보건수`
- `div_container.Div03.Static18.text` ↔ `ds_person_info.민원건수`
- `div_container.Div03.Static20.text` ↔ `ds_person_info.모니터링건수`

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 교육유형 | 교육유형 |  |
| 2 | 교육대상 | 교육대상 |  |
| 3 | 교육시작일 | 교육시작일 |  |
| 4 | 교육종료일 | 교육종료일 |  |
|  | 교육과정명 | 교육과정명 |  |

### Buttons (27)
- `Button00`: **MORE +** → `div_container_Div05_Button00_onclick`
- `btn_incmpSale`: **보험상품
비교확인서
(서면출력) ** → `fn_btnGoUrl`
- `btn_paystub`: **급여명세서** → `fn_btnGoOpen`
- `btn_GoodsData`: **상품자료실** → `fn_btnGoOpen`
- `btn_certificate`: **증명서발급** → `fn_btnGoOpen`
- `btn_insCmpr`: **보험상품
비교확인서
(모바일)** → `fn_btnGoUrl`
- `btn_mntnRate`: **후보자 등록** → `fn_btnGoOpen`
- `btn_cntrSch`: **계약조회** → `fn_btnGoOpen`
- `btn_carCmpr`: **자동차비교견적** → `fn_btnGoOpen`
- `Button00`: **MORE +** → `div_container_Div04_Button00_onclick`
- `btn_joinPlan`: **가입설계** → `fn_btnGoUrl`
- `btn_megaHome`: **MEGA 홈페이지** → `fn_btnGoUrl`
- `btn_insHome`: **보험사 홈페이지** → `fn_btnGoUrl`
- `btn_mymng`: **마이매니저
(보장분석)** → `fn_btnGoUrl`
- `btn_invRcm`: **고객용필수서류
(모바일)** → `fn_btnGoUrl`
- `btn_insTexEdu`: **복지혜택** → `fn_btnGoUrl`
- `btn_exprtGroup`: **전문가 그룹** → `fn_btnGoUrl`
- `btn_no1`: **1** → `div_layout_div_main_div_pageNavigation_div_navigation_btn_no_onclick`
- `btn_no2`: **2** → `div_layout_div_main_div_pageNavigation_div_navigation_btn_no_onclick`
- `btn_no3`: **3** → `div_layout_div_main_div_pageNavigation_div_navigation_btn_no_onclick`
- `btn_no4`: **4** → `div_layout_div_main_div_pageNavigation_div_navigation_btn_no_onclick`
- `btn_no5`: **5** → `div_layout_div_main_div_pageNavigation_div_navigation_btn_no_onclick`
- `btn_no6`: **6** → `div_layout_div_main_div_pageNavigation_div_navigation_btn_no_onclick`
- `btn_no7`: **7** → `div_layout_div_main_div_pageNavigation_div_navigation_btn_no_onclick`
- `btn_no8`: **8** → `div_layout_div_main_div_pageNavigation_div_navigation_btn_no_onclick`
- _... and 2 more_
