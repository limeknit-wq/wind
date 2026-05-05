# frame\frameHome_FP.xfdl

## API Calls (5)

**1. line 77** — callback: ``
- outDatasets: ds_contractList=ds_output_fp2

**2. line 98** — callback: `fn_searchBoardInfo2`
- args: `BOARD_ID=00001`
- outDatasets: ds_boardInfo=ds_output

**3. line 121** — callback: ``
- args: `BOARD_ID=00009`
- outDatasets: ds_boardInfo00=ds_output

**4. line 143** — callback: `fn_JijumNoticeSearch`
- args: `MOD=NT`
- outDatasets: ds_NoticeList=ds_output_notice

**5. line 190** — callback: `fn_afterPopup`
- outDatasets: ds_popup=ds_output_pop

## DTOs (Datasets)

### `Dataset01` (2 cols)

| Column | Type | Size |
|---|---|---|
| Column0 | STRING | 256 |
| Column1 | STRING | 256 |

### `ds_NoticeList` (4 cols)

| Column | Type | Size |
|---|---|---|
| TITLE | STRING | 256 |
| NM_KORNAME | STRING | 30 |
| REGDATE | STRING | 8 |
| BO_TYPE | STRING | 256 |

### `ds_NoticeList_J` (4 cols)

| Column | Type | Size |
|---|---|---|
| TITLE | STRING | 256 |
| NM_KORNAME | STRING | 30 |
| REGDATE | STRING | 8 |
| BO_TYPE | STRING | 256 |

### `ds_Schedule` (15 cols)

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

### `ds_contractList` (8 cols)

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

### `ds_link` (4 cols)

| Column | Type | Size |
|---|---|---|
| NM_ICON | STRING | 256 |
| CLASS_ICON | STRING | 256 |
| LINKTYPE | STRING | 256 |
| URL | STRING | 256 |

### `ds_popup` (11 cols)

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

### Labels (18)
- `Static01`: (당월기준, 건수)
- `Static12`: 신계약 업적
- `Static25`: 일반화재:
- `Static29`: 03
- `Static05`: 건, 
- `Static21`: 자동차:
- `Static26`: 04
- `Static27`: 건, 
- `Static52`: 02
- `Static55`: 01
- `Static32`: 원
- `Static28`: 원
- `Static49`: 원
- `Static51`: 원
- `Static23`: 건, 
- `Static48`: 손보:
- `Static50`: 건, 
- `Static53`: 생보:

### Input Controls (8)
- **MaskEdit** (8): MaskEdit03, MaskEdit13, MaskEdit14, MaskEdit12, MaskEdit15, MaskEdit04, MaskEdit17, MaskEdit16

### UI ↔ Dataset Bindings (8)
- `div_layout.div_main.Div01.MaskEdit12.value` ↔ `ds_contractList.생보_건수`
- `div_layout.div_main.Div01.MaskEdit16.value` ↔ `ds_contractList.손보_건수`
- `div_layout.div_main.Div01.MaskEdit13.value` ↔ `ds_contractList.일반화재_건수`
- `div_layout.div_main.Div01.MaskEdit14.value` ↔ `ds_contractList.자동차_건수`
- `div_layout.div_main.Div01.MaskEdit03.value` ↔ `ds_contractList.자동차_금액`
- `div_layout.div_main.Div01.MaskEdit04.value` ↔ `ds_contractList.일반화재_금액`
- `div_layout.div_main.Div01.MaskEdit15.value` ↔ `ds_contractList.손보_금액`
- `div_layout.div_main.Div01.MaskEdit17.value` ↔ `ds_contractList.생보_금액`

### Buttons (23)
- `btn_NC`: **신계약** → `fn_btnGoOpen`
- `btn_comparison`: **비교견적** → `fn_btnGoOpen`
- `btn_more`: **more** → `fn_NoticeGoOpen`
- `btn_List`: **설계목록** → `fn_btnGoOpen`
- `btn_contract`: **보유계약** → `fn_btnGoOpen`
- `btn_carContract`: **자동차계약** → `fn_btnGoOpen`
- `btn_OL`: **미유지
(연체,실효)** → `fn_btnGoOpen`
- `btn_expiration`: **만기관리** → `fn_btnGoOpen`
- `btn_pay`: **수수료조회** → `fn_btnGoOpen`
- `btn_TR`: **일일리포트** → `fn_btnGoOpen`
- `btn_more00`: **more** → `fn_NoticeGoOpen`
- `btn_sugeum`: **수금관리** → `fn_btnGoOpen`
- `Button11`: **자동차
견적비교**
- `Button12`: **모집종사자
교육**
- `Button13`: **KGA쇼핑몰**
- `Button14`: **문자보내기**
- `Button15`: **사이버
교육센터**
- `Button16`: **보장분석**
- `Button10`: **이메일
(HiWork)** → `Button10_onclick`
- `Button09`: **경비처리
(BizPlay)** → `Button09_onclick`
- `btn_doc`: **서류양식** → `fn_btnGoOpen`
- `btn_PI`: **분납관리** → `fn_btnGoOpen`
- `Button17`: **상품비교설명
확인서** → `Button09_onclick`

## Validations (1)

- **[business]** `` → 화면개발중
