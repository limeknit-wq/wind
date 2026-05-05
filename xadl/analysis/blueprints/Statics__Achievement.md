# Statics\Achievement.xfdl

## API Calls (2)

**1. line 209** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 263** — callback: `fn_afterSearchExcel`
- inDatasets: ds_input=ds_input
- outDatasets: ds_listSaupdan=ds_output

## DTOs (Datasets)

### `ds_input` (16 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 사업단코드 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 센터코드 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 상품구분 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 본사구분 | STRING | 256 |
| 납입방법 | STRING | 256 |

### `ds_list` (79 cols)

| Column | Type | Size |
|---|---|---|
| 사업단코드 | STRING | 10 |
| 본부코드 | STRING | 10 |
| 지점코드 | STRING | 10 |
| 센터코드 | STRING | 10 |
| 팀코드 | STRING | 10 |
| 사업단명 | STRING | 100 |
| 본부명 | STRING | 100 |
| 지점명 | STRING | 100 |
| 센터명 | STRING | 100 |
| 팀명 | STRING | 100 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 80 |
| 재직구분 | STRING | 10 |
| 당월재적 | BIGDECIMAL | 20 |
| 가동율 | BIGDECIMAL | 7 |
| 순서 | BIGDECIMAL | 20 |
| 점포레벨 | INT | 11 |
| 점포코드 | STRING | 10 |
| 당월가동 | BIGDECIMAL | 15 |
| 전월가동 | BIGDECIMAL | 15 |
| 생보_건수 | BIGDECIMAL | 15 |
| 생보_월납화보험료 | BIGDECIMAL | 15 |
| 생보_초회보험료 | BIGDECIMAL | 15 |
| 생보_월납보험료 | BIGDECIMAL | 15 |
| 생보_전월건수 | BIGDECIMAL | 15 |
| 생보_전월초회보험료 | BIGDECIMAL | 15 |
| 생보_연금 | BIGDECIMAL | 15 |
| 생보_연금보험료 | BIGDECIMAL | 15 |
| 생보_저축 | BIGDECIMAL | 15 |
| 생보_저축보험료 | BIGDECIMAL | 15 |
| 생보_보장 | BIGDECIMAL | 15 |
| 생보_보장보험료 | BIGDECIMAL | 15 |
| 생보_종신 | BIGDECIMAL | 15 |
| 생보_종신보험료 | BIGDECIMAL | 15 |
| 생보_변액 | BIGDECIMAL | 15 |
| 생보_변액보험료 | BIGDECIMAL | 15 |
| 생보_기타 | BIGDECIMAL | 15 |
| 생보_기타보험료 | BIGDECIMAL | 15 |
| 생보_변액종신 | STRING | 256 |
| 생보_변액종신보험료 | STRING | 256 |
| 생보_VA | STRING | 256 |
| 생보_VA보험료 | STRING | 256 |
| 생보_VUL | STRING | 256 |
| 생보_VUL보험료 | STRING | 256 |
| 생보_CI | STRING | 256 |
| 생보_CI보험료 | STRING | 256 |
| 생보_정기 | STRING | 256 |
| 생보_정기보험료 | STRING | 256 |
| 생보_연금저축 | STRING | 256 |
| 생보_연금저축보험료 | STRING | 256 |
| 손보_건수 | BIGDECIMAL | 15 |
| 손보_월납화보험료 | BIGDECIMAL | 15 |
| 손보_초회보험료 | BIGDECIMAL | 15 |
| 손보_월납보험료 | BIGDECIMAL | 15 |
| 손보_전월건수 | BIGDECIMAL | 15 |
| 손보_전월초회보험료 | BIGDECIMAL | 15 |
| 손보_연금 | BIGDECIMAL | 15 |
| 손보_연금보험료 | BIGDECIMAL | 15 |
| 손보_저축 | BIGDECIMAL | 15 |
| 손보_저축보험료 | BIGDECIMAL | 15 |
| 손보_보장 | BIGDECIMAL | 15 |
| 손보_보장보험료 | BIGDECIMAL | 15 |
| 손보_재물 | BIGDECIMAL | 15 |
| 손보_재물보험료 | BIGDECIMAL | 15 |
| 손보_기타 | BIGDECIMAL | 15 |
| 손보_기타보험료 | BIGDECIMAL | 15 |
| 자동차_건수 | BIGDECIMAL | 15 |
| 자동차_원수보험료 | BIGDECIMAL | 15 |
| 자동차_전월건수 | BIGDECIMAL | 15 |
| 자동차_전월원수보험료 | BIGDECIMAL | 15 |
| 일반_건수 | BIGDECIMAL | 15 |
| 일반_원수보험료 | BIGDECIMAL | 15 |
| 일반_전월건수 | BIGDECIMAL | 15 |
| 일반_전월원수보험료 | BIGDECIMAL | 15 |
| sup_사업단 | STRING | 1 |
| sup_본부 | STRING | 1 |
| sup_지점 | STRING | 1 |
| sup_센터 | STRING | 1 |
| sup_팀 | STRING | 1 |

### `ds_listSaupdan` (321 cols)

| Column | Type | Size |
|---|---|---|
| 사업단코드 | STRING | 10 |
| 사업단명 | STRING | 100 |
| 재직구분 | STRING | 10 |
| 당월재적 | BIGDECIMAL | 20 |
| 가동율 | BIGDECIMAL | 7 |
| 순서 | BIGDECIMAL | 20 |
| 점포레벨 | INT | 11 |
| 점포코드 | STRING | 10 |
| 당월가동 | BIGDECIMAL | 15 |
| 전월가동 | BIGDECIMAL | 15 |
| 생보_건수 | BIGDECIMAL | 15 |
| 생보_월납화보험료 | BIGDECIMAL | 15 |
| 생보_초회보험료 | BIGDECIMAL | 15 |
| 생보_월납보험료 | BIGDECIMAL | 15 |
| 생보_전월건수 | BIGDECIMAL | 15 |
| 생보_전월초회보험료 | BIGDECIMAL | 15 |
| 생보_연금 | BIGDECIMAL | 15 |
| 생보_연금보험료 | BIGDECIMAL | 15 |
| 생보_저축 | BIGDECIMAL | 15 |
| 생보_저축보험료 | BIGDECIMAL | 15 |
| 생보_보장 | BIGDECIMAL | 15 |
| 생보_보장보험료 | BIGDECIMAL | 15 |
| 생보_종신 | BIGDECIMAL | 15 |
| 생보_종신보험료 | BIGDECIMAL | 15 |
| 생보_변액 | BIGDECIMAL | 15 |
| 생보_변액보험료 | BIGDECIMAL | 15 |
| 생보_기타 | BIGDECIMAL | 15 |
| 생보_기타보험료 | BIGDECIMAL | 15 |
| 생보_변액종신 | STRING | 256 |
| 생보_변액종신보험료 | STRING | 256 |
| 생보_VA | STRING | 256 |
| 생보_VA보험료 | STRING | 256 |
| 생보_VUL | STRING | 256 |
| 생보_VUL보험료 | STRING | 256 |
| 생보_CI | STRING | 256 |
| 생보_CI보험료 | STRING | 256 |
| 생보_정기 | STRING | 256 |
| 생보_정기보험료 | STRING | 256 |
| 생보_연금저축 | STRING | 256 |
| 생보_연금저축보험료 | STRING | 256 |
| 손보_건수 | BIGDECIMAL | 15 |
| 손보_월납화보험료 | BIGDECIMAL | 15 |
| 손보_초회보험료 | BIGDECIMAL | 15 |
| 손보_월납보험료 | BIGDECIMAL | 15 |
| 손보_전월건수 | BIGDECIMAL | 15 |
| 손보_전월초회보험료 | BIGDECIMAL | 15 |
| 손보_연금 | BIGDECIMAL | 15 |
| 손보_연금보험료 | BIGDECIMAL | 15 |
| 손보_저축 | BIGDECIMAL | 15 |
| 손보_저축보험료 | BIGDECIMAL | 15 |
| 손보_보장 | BIGDECIMAL | 15 |
| 손보_보장보험료 | BIGDECIMAL | 15 |
| 손보_재물 | BIGDECIMAL | 15 |
| 손보_재물보험료 | BIGDECIMAL | 15 |
| 손보_기타 | BIGDECIMAL | 15 |
| 손보_기타보험료 | BIGDECIMAL | 15 |
| 자동차_건수 | BIGDECIMAL | 15 |
| 자동차_원수보험료 | BIGDECIMAL | 15 |
| 자동차_전월건수 | BIGDECIMAL | 15 |
| 자동차_전월원수보험료 | BIGDECIMAL | 15 |
| 일반_건수 | BIGDECIMAL | 15 |
| 일반_원수보험료 | BIGDECIMAL | 15 |
| 일반_전월건수 | BIGDECIMAL | 15 |
| 일반_전월원수보험료 | BIGDECIMAL | 15 |
| 교보생명_종신보험료 | BIGDECIMAL | 20 |
| 교보생명_보장보험료 | BIGDECIMAL | 20 |
| 교보생명_CI보험료 | BIGDECIMAL | 20 |
| 교보생명_경영인정기보험료 | BIGDECIMAL | 20 |
| 교보생명_정기보험료 | BIGDECIMAL | 20 |
| 교보생명_연금보험료 | BIGDECIMAL | 20 |
| 교보생명_연금저축보험료 | BIGDECIMAL | 20 |
| 교보생명_변액종신보험료 | BIGDECIMAL | 20 |
| 교보생명_VUL보험료 | BIGDECIMAL | 20 |
| 교보생명_VA보험료 | BIGDECIMAL | 20 |
| DB생명_종신보험료 | BIGDECIMAL | 20 |
| DB생명_보장보험료 | BIGDECIMAL | 20 |
| DB생명_CI보험료 | BIGDECIMAL | 20 |
| DB생명_경영인정기보험료 | BIGDECIMAL | 20 |
| DB생명_정기보험료 | BIGDECIMAL | 20 |
| DB생명_연금보험료 | BIGDECIMAL | 20 |
| DB생명_연금저축보험료 | BIGDECIMAL | 20 |
| DB생명_변액종신보험료 | BIGDECIMAL | 20 |
| DB생명_VUL보험료 | BIGDECIMAL | 20 |
| DB생명_VA보험료 | BIGDECIMAL | 20 |
| 동양생명_종신보험료 | BIGDECIMAL | 20 |
| 동양생명_보장보험료 | BIGDECIMAL | 20 |
| 동양생명_CI보험료 | BIGDECIMAL | 20 |
| 동양생명_경영인정기보험료 | BIGDECIMAL | 20 |
| 동양생명_정기보험료 | BIGDECIMAL | 20 |
| 동양생명_연금보험료 | BIGDECIMAL | 20 |
| 동양생명_연금저축보험료 | BIGDECIMAL | 20 |
| 동양생명_변액종신보험료 | BIGDECIMAL | 20 |
| 동양생명_VUL보험료 | BIGDECIMAL | 20 |
| 동양생명_VA보험료 | BIGDECIMAL | 20 |
| 흥국생명_종신보험료 | BIGDECIMAL | 20 |
| 흥국생명_보장보험료 | BIGDECIMAL | 20 |
| 흥국생명_CI보험료 | BIGDECIMAL | 20 |
| 흥국생명_경영인정기보험료 | BIGDECIMAL | 20 |
| 흥국생명_정기보험료 | BIGDECIMAL | 20 |
| 흥국생명_연금보험료 | BIGDECIMAL | 20 |
| 흥국생명_연금저축보험료 | BIGDECIMAL | 20 |
| 흥국생명_변액종신보험료 | BIGDECIMAL | 20 |
| 흥국생명_VUL보험료 | BIGDECIMAL | 20 |
| 흥국생명_VA보험료 | BIGDECIMAL | 20 |
| KDB생명_종신보험료 | BIGDECIMAL | 20 |
| KDB생명_보장보험료 | BIGDECIMAL | 20 |
| KDB생명_CI보험료 | BIGDECIMAL | 20 |
| KDB생명_경영인정기보험료 | BIGDECIMAL | 20 |
| KDB생명_정기보험료 | BIGDECIMAL | 20 |
| KDB생명_연금보험료 | BIGDECIMAL | 20 |
| KDB생명_연금저축보험료 | BIGDECIMAL | 20 |
| KDB생명_변액종신보험료 | BIGDECIMAL | 20 |
| KDB생명_VUL보험료 | BIGDECIMAL | 20 |
| KDB생명_VA보험료 | BIGDECIMAL | 20 |
| 미래에셋생명_종신보험료 | BIGDECIMAL | 20 |
| 미래에셋생명_보장보험료 | BIGDECIMAL | 20 |
| 미래에셋생명_CI보험료 | BIGDECIMAL | 20 |
| 미래에셋생명_경영인정기보험료 | BIGDECIMAL | 20 |
| 미래에셋생명_정기보험료 | BIGDECIMAL | 20 |
| 미래에셋생명_연금보험료 | BIGDECIMAL | 20 |
| 미래에셋생명_연금저축보험료 | BIGDECIMAL | 20 |
| 미래에셋생명_변액종신보험료 | BIGDECIMAL | 20 |
| 미래에셋생명_VUL보험료 | BIGDECIMAL | 20 |
| 미래에셋생명_VA보험료 | BIGDECIMAL | 20 |
| 한화생명_종신보험료 | BIGDECIMAL | 20 |
| 한화생명_보장보험료 | BIGDECIMAL | 20 |
| 한화생명_CI보험료 | BIGDECIMAL | 20 |
| 한화생명_경영인정기보험료 | BIGDECIMAL | 20 |
| 한화생명_정기보험료 | BIGDECIMAL | 20 |
| 한화생명_연금보험료 | BIGDECIMAL | 20 |
| 한화생명_연금저축보험료 | BIGDECIMAL | 20 |
| 한화생명_변액종신보험료 | BIGDECIMAL | 20 |
| 한화생명_VUL보험료 | BIGDECIMAL | 20 |
| 한화생명_VA보험료 | BIGDECIMAL | 20 |
| 삼성생명_종신보험료 | BIGDECIMAL | 20 |
| 삼성생명_보장보험료 | BIGDECIMAL | 20 |
| 삼성생명_CI보험료 | BIGDECIMAL | 20 |
| 삼성생명_경영인정기보험료 | BIGDECIMAL | 20 |
| 삼성생명_정기보험료 | BIGDECIMAL | 20 |
| 삼성생명_연금보험료 | BIGDECIMAL | 20 |
| 삼성생명_연금저축보험료 | BIGDECIMAL | 20 |
| 삼성생명_변액종신보험료 | BIGDECIMAL | 20 |
| 삼성생명_VUL보험료 | BIGDECIMAL | 20 |
| 삼성생명_VA보험료 | BIGDECIMAL | 20 |
| ABL생명_종신보험료 | BIGDECIMAL | 20 |
| ABL생명_보장보험료 | BIGDECIMAL | 20 |
| ABL생명_CI보험료 | BIGDECIMAL | 20 |
| ABL생명_경영인정기보험료 | BIGDECIMAL | 20 |
| ABL생명_정기보험료 | BIGDECIMAL | 20 |
| ABL생명_연금보험료 | BIGDECIMAL | 20 |
| ABL생명_연금저축보험료 | BIGDECIMAL | 20 |
| ABL생명_변액종신보험료 | BIGDECIMAL | 20 |
| ABL생명_VUL보험료 | BIGDECIMAL | 20 |
| ABL생명_VA보험료 | BIGDECIMAL | 20 |
| 메트라이프_종신보험료 | BIGDECIMAL | 20 |
| 메트라이프_보장보험료 | BIGDECIMAL | 20 |
| 메트라이프_CI보험료 | BIGDECIMAL | 20 |
| 메트라이프_경영인정기보험료 | BIGDECIMAL | 20 |
| 메트라이프_정기보험료 | BIGDECIMAL | 20 |
| 메트라이프_연금보험료 | BIGDECIMAL | 20 |
| 메트라이프_연금저축보험료 | BIGDECIMAL | 20 |
| 메트라이프_변액종신보험료 | BIGDECIMAL | 20 |
| 메트라이프_VUL보험료 | BIGDECIMAL | 20 |
| 메트라이프_VA보험료 | BIGDECIMAL | 20 |
| iM라이프_종신보험료 | BIGDECIMAL | 20 |
| iM라이프_보장보험료 | BIGDECIMAL | 20 |
| iM라이프_CI보험료 | BIGDECIMAL | 20 |
| iM라이프_경영인정기보험료 | BIGDECIMAL | 20 |
| iM라이프_정기보험료 | BIGDECIMAL | 20 |
| iM라이프_연금보험료 | BIGDECIMAL | 20 |
| iM라이프_연금저축보험료 | BIGDECIMAL | 20 |
| iM라이프_변액종신보험료 | BIGDECIMAL | 20 |
| iM라이프_VUL보험료 | BIGDECIMAL | 20 |
| iM라이프_VA보험료 | BIGDECIMAL | 20 |
| 라이나생명_종신보험료 | BIGDECIMAL | 20 |
| 라이나생명_보장보험료 | BIGDECIMAL | 20 |
| 라이나생명_CI보험료 | BIGDECIMAL | 20 |
| 라이나생명_경영인정기보험료 | BIGDECIMAL | 20 |
| 라이나생명_정기보험료 | BIGDECIMAL | 20 |
| 라이나생명_연금보험료 | BIGDECIMAL | 20 |
| 라이나생명_연금저축보험료 | BIGDECIMAL | 20 |
| 라이나생명_변액종신보험료 | BIGDECIMAL | 20 |
| 라이나생명_VUL보험료 | BIGDECIMAL | 20 |
| 라이나생명_VA보험료 | BIGDECIMAL | 20 |
| NH생명_종신보험료 | BIGDECIMAL | 20 |
| NH생명_보장보험료 | BIGDECIMAL | 20 |
| NH생명_CI보험료 | BIGDECIMAL | 20 |
| NH생명_경영인정기보험료 | BIGDECIMAL | 20 |
| NH생명_정기보험료 | BIGDECIMAL | 20 |
| NH생명_연금보험료 | BIGDECIMAL | 20 |
| NH생명_연금저축보험료 | BIGDECIMAL | 20 |
| NH생명_변액종신보험료 | BIGDECIMAL | 20 |
| NH생명_VUL보험료 | BIGDECIMAL | 20 |
| NH생명_VA보험료 | BIGDECIMAL | 20 |
| 푸본현대생명_종신보험료 | BIGDECIMAL | 20 |
| 푸본현대생명_보장보험료 | BIGDECIMAL | 20 |
| 푸본현대생명_CI보험료 | BIGDECIMAL | 20 |
| 푸본현대생명_경영인정기보험료 | BIGDECIMAL | 20 |
| 푸본현대생명_정기보험료 | BIGDECIMAL | 20 |
| 푸본현대생명_연금보험료 | BIGDECIMAL | 20 |
| 푸본현대생명_연금저축보험료 | BIGDECIMAL | 20 |
| 푸본현대생명_변액종신보험료 | BIGDECIMAL | 20 |
| 푸본현대생명_VUL보험료 | BIGDECIMAL | 20 |
| 푸본현대생명_VA보험료 | BIGDECIMAL | 20 |
| 신한라이프_종신보험료 | BIGDECIMAL | 20 |
| 신한라이프_보장보험료 | BIGDECIMAL | 20 |
| 신한라이프_CI보험료 | BIGDECIMAL | 20 |
| 신한라이프_경영인정기보험료 | BIGDECIMAL | 20 |
| 신한라이프_정기보험료 | BIGDECIMAL | 20 |
| 신한라이프_연금보험료 | BIGDECIMAL | 20 |
| 신한라이프_연금저축보험료 | BIGDECIMAL | 20 |
| 신한라이프_변액종신보험료 | BIGDECIMAL | 20 |
| 신한라이프_VUL보험료 | BIGDECIMAL | 20 |
| 신한라이프_VA보험료 | BIGDECIMAL | 20 |
| KB라이프_종신보험료 | BIGDECIMAL | 20 |
| KB라이프_보장보험료 | BIGDECIMAL | 20 |
| KB라이프_CI보험료 | BIGDECIMAL | 20 |
| KB라이프_경영인정기보험료 | BIGDECIMAL | 20 |
| KB라이프_정기보험료 | BIGDECIMAL | 20 |
| KB라이프_연금보험료 | BIGDECIMAL | 20 |
| KB라이프_연금저축보험료 | BIGDECIMAL | 20 |
| KB라이프_변액종신보험료 | BIGDECIMAL | 20 |
| KB라이프_VUL보험료 | BIGDECIMAL | 20 |
| KB라이프_VA보험료 | BIGDECIMAL | 20 |
| 처브라이프생명_종신보험료 | BIGDECIMAL | 20 |
| 처브라이프생명_보장보험료 | BIGDECIMAL | 20 |
| 처브라이프생명_CI보험료 | BIGDECIMAL | 20 |
| 처브라이프생명_경영인정기보험료 | BIGDECIMAL | 20 |
| 처브라이프생명_정기보험료 | BIGDECIMAL | 20 |
| 처브라이프생명_연금보험료 | BIGDECIMAL | 20 |
| 처브라이프생명_연금저축보험료 | BIGDECIMAL | 20 |
| 처브라이프생명_변액종신보험료 | BIGDECIMAL | 20 |
| 처브라이프생명_VUL보험료 | BIGDECIMAL | 20 |
| 처브라이프생명_VA보험료 | BIGDECIMAL | 20 |
| IBK연금_종신보험료 | BIGDECIMAL | 20 |
| IBK연금_보장보험료 | BIGDECIMAL | 20 |
| IBK연금_CI보험료 | BIGDECIMAL | 20 |
| IBK연금_경영인정기보험료 | BIGDECIMAL | 20 |
| IBK연금_정기보험료 | BIGDECIMAL | 20 |
| IBK연금_연금보험료 | BIGDECIMAL | 20 |
| IBK연금_연금저축보험료 | BIGDECIMAL | 20 |
| IBK연금_변액종신보험료 | BIGDECIMAL | 20 |
| IBK연금_VUL보험료 | BIGDECIMAL | 20 |
| IBK연금_VA보험료 | BIGDECIMAL | 20 |
| 카디프생명_종신보험료 | BIGDECIMAL | 20 |
| 카디프생명_보장보험료 | BIGDECIMAL | 20 |
| 카디프생명_CI보험료 | BIGDECIMAL | 20 |
| 카디프생명_경영인정기보험료 | BIGDECIMAL | 20 |
| 카디프생명_정기보험료 | BIGDECIMAL | 20 |
| 카디프생명_연금보험료 | BIGDECIMAL | 20 |
| 카디프생명_연금저축보험료 | BIGDECIMAL | 20 |
| 카디프생명_변액종신보험료 | BIGDECIMAL | 20 |
| 카디프생명_VUL보험료 | BIGDECIMAL | 20 |
| 카디프생명_VA보험료 | BIGDECIMAL | 20 |
| 하나생명_종신보험료 | BIGDECIMAL | 20 |
| 하나생명_보장보험료 | BIGDECIMAL | 20 |
| 하나생명_CI보험료 | BIGDECIMAL | 20 |
| 하나생명_경영인정기보험료 | BIGDECIMAL | 20 |
| 하나생명_정기보험료 | BIGDECIMAL | 20 |
| 하나생명_연금보험료 | BIGDECIMAL | 20 |
| 하나생명_연금저축보험료 | BIGDECIMAL | 20 |
| 하나생명_변액종신보험료 | BIGDECIMAL | 20 |
| 하나생명_VUL보험료 | BIGDECIMAL | 20 |
| 하나생명_VA보험료 | BIGDECIMAL | 20 |
| KB손보_연금보험료 | BIGDECIMAL | 20 |
| KB손보_저축보험료 | BIGDECIMAL | 20 |
| KB손보_보장보험료 | BIGDECIMAL | 20 |
| KB손보_재물보험료 | BIGDECIMAL | 20 |
| DB손보_연금보험료 | BIGDECIMAL | 20 |
| DB손보_저축보험료 | BIGDECIMAL | 20 |
| DB손보_보장보험료 | BIGDECIMAL | 20 |
| DB손보_재물보험료 | BIGDECIMAL | 20 |
| MG손보_연금보험료 | BIGDECIMAL | 20 |
| MG손보_저축보험료 | BIGDECIMAL | 20 |
| MG손보_보장보험료 | BIGDECIMAL | 20 |
| MG손보_재물보험료 | BIGDECIMAL | 20 |
| AIG손보_연금보험료 | BIGDECIMAL | 20 |
| AIG손보_저축보험료 | BIGDECIMAL | 20 |
| AIG손보_보장보험료 | BIGDECIMAL | 20 |
| AIG손보_재물보험료 | BIGDECIMAL | 20 |
| 메리츠화재_연금보험료 | BIGDECIMAL | 20 |
| 메리츠화재_저축보험료 | BIGDECIMAL | 20 |
| 메리츠화재_보장보험료 | BIGDECIMAL | 20 |
| 메리츠화재_재물보험료 | BIGDECIMAL | 20 |
| 한화손보_연금보험료 | BIGDECIMAL | 20 |
| 한화손보_저축보험료 | BIGDECIMAL | 20 |
| 한화손보_보장보험료 | BIGDECIMAL | 20 |
| 한화손보_재물보험료 | BIGDECIMAL | 20 |
| 현대해상_연금보험료 | BIGDECIMAL | 20 |
| 현대해상_저축보험료 | BIGDECIMAL | 20 |
| 현대해상_보장보험료 | BIGDECIMAL | 20 |
| 현대해상_재물보험료 | BIGDECIMAL | 20 |
| 흥국화재_연금보험료 | BIGDECIMAL | 20 |
| 흥국화재_저축보험료 | BIGDECIMAL | 20 |
| 흥국화재_보장보험료 | BIGDECIMAL | 20 |
| 흥국화재_재물보험료 | BIGDECIMAL | 20 |
| 롯데손보_연금보험료 | BIGDECIMAL | 20 |
| 롯데손보_저축보험료 | BIGDECIMAL | 20 |
| 롯데손보_보장보험료 | BIGDECIMAL | 20 |
| 롯데손보_재물보험료 | BIGDECIMAL | 20 |
| 삼성화재_연금보험료 | BIGDECIMAL | 20 |
| 삼성화재_저축보험료 | BIGDECIMAL | 20 |
| 삼성화재_보장보험료 | BIGDECIMAL | 20 |
| 삼성화재_재물보험료 | BIGDECIMAL | 20 |
| 하나손보_연금보험료 | BIGDECIMAL | 20 |
| 하나손보_저축보험료 | BIGDECIMAL | 20 |
| 하나손보_보장보험료 | BIGDECIMAL | 20 |
| 하나손보_재물보험료 | BIGDECIMAL | 20 |
| 농협손보_연금보험료 | BIGDECIMAL | 20 |
| 농협손보_저축보험료 | BIGDECIMAL | 20 |
| 농협손보_보장보험료 | BIGDECIMAL | 20 |
| 농협손보_재물보험료 | BIGDECIMAL | 20 |
| 라이나손보_연금보험료 | BIGDECIMAL | 20 |
| 라이나손보_저축보험료 | BIGDECIMAL | 20 |
| 라이나손보_보장보험료 | BIGDECIMAL | 20 |
| 라이나손보_재물보험료 | BIGDECIMAL | 20 |
| sup_사업단 | STRING | 1 |
| sup_본부 | STRING | 1 |
| sup_지점 | STRING | 1 |
| sup_센터 | STRING | 1 |
| sup_팀 | STRING | 1 |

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

### Labels (38)
- `stc_40`: 15
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_23`: 5
- `stc_01`: 20
- `sta_dept`: 조직
- `stc_00`: 15
- `stc_08`: 15
- `stc_07`: 5
- `sta_FP00`: 사번
- `stc_03`: 15
- `stc_02`: 15
- `sta_dept00`: 조회기간
- `sta_monthCal00`: 보험사
- `stc_05`: 15
- `stc_04`: 20
- `stc_06`: 5
- `stc_12`: 15
- `sta_dept01`: 계약상태
- `stc_13`: 15
- `sta_dept02`: 재직구분
- `stc_10`: 15
- `stc_11`: 15
- `sta_dept03`: 상품구분
- `stc_14`: 15
- `stc_16`: 15
- `sta_ynRetire02`: 조직레벨
- `stc_17`: 15
- `stc_18`: 15
- `stc_19`: 15
- `sta_monthCal02`: 납입방법
- `stc_20`: 15
- `stc_06`: 20
- `stc_16`: 15
- `sta_cdJobres01`: ※ 통계관리 메뉴 "월납화보험료" 일시납 합산제외 적용

### Input Controls (10)
- **Edit** (2): edt_recruitFP_cd, edt_recruitFP_nm
- **Combo** (4): cbo_insure, Combo00, Combo01, Combo02
- **Radio** (2): Radio02, Radio01
- **CheckBox** (2): CheckBox01, chk_payMth

### Combo/Radio Options
- **Combo02** (Combo): - 전체 - | A=장기 | B=일반 | C=자동차
- **Radio02** (Radio): 전체 | L=생보 | N=손보
- **Radio01** (Radio): A=사업단 | B=본부 | C=지점 | D=센터(팀) | E=팀 | F=FC

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 센터(팀) | 센터명 |  |
| 4 | 팀 | 팀명 |  |
| 5 | 사원 | 사원명 |  |
| 6 | 재적 및 가동 | 당월재적 |  |
| 6 | 인원 | 당월재적 |  |
| 7 | 가동 | 당월가동 |  |
| 8 | 가동율 | 가동율 |  |
| 9 | 생명보험 | 생보_건수 |  |
| 9 | 생보계 | 생보_건수 |  |
| 9 | 건수 | 생보_건수 |  |
| 10 | 월납화보험료 | 생보_월납화보험료 |  |
| 11 | 초회보험료 | 생보_초회보험료 |  |
| 12 | 월납보험료 | 생보_월납보험료 |  |
| 13 | 보종 (장기) | 생보_종신보험료 |  |
| 13 | 종신 | 생보_종신보험료 |  |
| 14 | 보장 | 생보_보장보험료 |  |
| 15 | CI | 생보_CI보험료 |  |
| 16 | 경영인정기 | 생보_경영인정기보험료 |  |
| 17 | 정기 | 생보_정기보험료 |  |
| 18 | 연금 | 생보_연금보험료 |  |
| 19 | 연금저축 | 생보_연금저축보험료 |  |
| 20 | 변액종신 | 생보_변액종신보험료 |  |
| 21 | VUL | 생보_VUL보험료 |  |
| 22 | VA | 생보_VA보험료 |  |
| 23 | 손해보험 | 손보_건수 |  |
| 23 | 손보 장기계 | 손보_건수 |  |
| 23 | 건수 | 손보_건수 |  |
| 24 | 월납화보험료 | 손보_월납화보험료 |  |
| 25 | 초회보험료 | 손보_초회보험료 |  |
| 26 | 월납보험료 | 손보_월납보험료 |  |
| 27 | 보종 (장기) | 손보_보장보험료 |  |
| 27 | 보장 | 손보_보장보험료 |  |
| 28 | 연금 | 손보_연금보험료 |  |
| 29 | 재물 | 손보_재물보험료 |  |
| 30 | 저축 | 손보_저축보험료 |  |
| 31 | 자동차 | 자동차_건수 |  |
| 31 | 건수 | 자동차_건수 |  |
| 32 | 원수보험료 | 자동차_원수보험료 |  |
| 33 | 일반 | 일반_건수 |  |
| 33 | 건수 | 일반_건수 |  |
| 34 | 원수보험료 | 일반_원수보험료 |  |
|  | 사업단 | 사업단명 |  |

**`exGrid_excel` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부코드 | 본부코드 |  |
| 3 | 본부 | 본부명 |  |
| 4 | 지점코드 | 지점코드 |  |
| 5 | 지점 | 지점명 |  |
| 6 | 센터(팀) | 센터명 |  |
| 7 | 팀 | 팀명 |  |
| 8 | 사원 | 사원명 |  |
| 9 | 재적 및 가동 | 당월재적 |  |
| 9 | 인원 | 당월재적 |  |
| 10 | 가동 | 당월가동 |  |
| 11 | 가동율 | 가동율 |  |
| 12 | 생명보험 | 생보_건수 |  |
| 12 | 생보계 | 생보_건수 |  |
| 12 | 건수 | 생보_건수 |  |
| 13 | 월납화보험료 | 생보_월납화보험료 |  |
| 14 | 초회보험료 | 생보_초회보험료 |  |
| 15 | 월납보험료 | 생보_월납보험료 |  |
| 16 | 보종 (장기) | 생보_연금보험료 |  |
| 16 | 연금 | 생보_연금보험료 |  |
| 17 | 저축 | 생보_저축보험료 |  |
| 18 | 보장 | 생보_보장보험료 |  |
| 19 | 종신 | 생보_종신보험료 |  |
| 20 | 변액 | 생보_변액보험료 |  |
| 21 | 경영인정기 | 생보_경영인정기보험료 |  |
| 22 | 기타 | 생보_기타보험료 |  |
| 23 | 손해보험 | 손보_건수 |  |
| 23 | 손보 장기계 | 손보_건수 |  |
| 23 | 건수 | 손보_건수 |  |
| 24 | 월납화보험료 | 손보_월납화보험료 |  |
| 25 | 초회보험료 | 손보_초회보험료 |  |
| 26 | 월납보험료 | 손보_월납보험료 |  |
| 27 | 보종 (장기) | 손보_연금보험료 |  |
| 27 | 연금 | 손보_연금보험료 |  |
| 28 | 저축 | 손보_저축보험료 |  |
| 29 | 보장 | 손보_보장보험료 |  |
| 30 | 재물 | 손보_재물보험료 |  |
| 31 | 기타 | 손보_기타보험료 |  |
| 32 | 자동차 | 자동차_건수 |  |
| 32 | 건수 | 자동차_건수 |  |
| 33 | 원수보험료 | 자동차_원수보험료 |  |
| 34 | 일반 | 일반_건수 |  |
| 34 | 건수 | 일반_건수 |  |
| 35 | 원수보험료 | 일반_원수보험료 |  |
|  | 사업단코드 | 사업단코드 |  |

**`exGrid_excelSaupdan` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 재적 및 가동 | 당월재적 |  |
| 1 | 인원 | 당월재적 |  |
| 2 | 가동 | 당월가동 |  |
| 3 | 가동율 | 가동율 |  |
| 4 | 생명보험 | 생보_건수 |  |
| 4 | 생보계 | 생보_건수 |  |
| 4 | 건수 | 생보_건수 |  |
| 5 | 월납화보험료 | (expr) |  |
| 6 | 초회보험료 | (expr) |  |
| 7 | 월납보험료 | (expr) |  |
| 8 |  | (expr) |  |
| 8 | 종신 | (expr) |  |
| 9 | 보장 | (expr) |  |
| 10 | CI | (expr) |  |
| 11 | 경영인정기 | (expr) |  |
| 12 | 정기 | (expr) |  |
| 13 | 연금 | (expr) |  |
| 14 | 연금저축 | (expr) |  |
| 15 | 변액종신 | (expr) |  |
| 16 | VUL | (expr) |  |
| 17 | VA | (expr) |  |
| 18 | 교보생명 | (expr) |  |
| 18 | 종신 | (expr) |  |
| 19 | 보장 | (expr) |  |
| 20 | CI | (expr) |  |
| 21 | 경영인정기 | (expr) |  |
| 22 | 정기 | (expr) |  |
| 23 | 연금 | (expr) |  |
| 24 | 연금저축 | (expr) |  |
| 25 | 변액종신 | (expr) |  |
| 26 | VUL | (expr) |  |
| 27 | VA | (expr) |  |
| 28 | DB생명 | (expr) |  |
| 28 | 종신 | (expr) |  |
| 29 | 보장 | (expr) |  |
| 30 | CI | (expr) |  |
| 31 | 경영인정기 | (expr) |  |
| 32 | 정기 | (expr) |  |
| 33 | 연금 | (expr) |  |
| 34 | 연금저축 | (expr) |  |
| 35 | 변액종신 | (expr) |  |
| 36 | VUL | (expr) |  |
| 37 | VA | (expr) |  |
| 38 | 동양생명 | (expr) |  |
| 38 | 종신 | (expr) |  |
| 39 | 보장 | (expr) |  |
| 40 | CI | (expr) |  |
| 41 | 경영인정기 | (expr) |  |
| 42 | 정기 | (expr) |  |
| 43 | 연금 | (expr) |  |
| 44 | 연금저축 | (expr) |  |
| 45 | 변액종신 | (expr) |  |
| 46 | VUL | (expr) |  |
| 47 | VA | (expr) |  |
| 48 | 흥국생명 | (expr) |  |
| 48 | 종신 | (expr) |  |
| 49 | 보장 | (expr) |  |
| 50 | CI | (expr) |  |
| 51 | 경영인정기 | (expr) |  |
| 52 | 정기 | (expr) |  |
| 53 | 연금 | (expr) |  |
| 54 | 연금저축 | (expr) |  |
| 55 | 변액종신 | (expr) |  |
| 56 | VUL | (expr) |  |
| 57 | VA | (expr) |  |
| 58 | KDB생명 | (expr) |  |
| 58 | 종신 | (expr) |  |
| 59 | 보장 | (expr) |  |
| 60 | CI | (expr) |  |
| 61 | 경영인정기 | (expr) |  |
| 62 | 정기 | (expr) |  |
| 63 | 연금 | (expr) |  |
| 64 | 연금저축 | (expr) |  |
| 65 | 변액종신 | (expr) |  |
| 66 | VUL | (expr) |  |
| 67 | VA | (expr) |  |
| 68 | 미래에셋생명 | (expr) |  |
| 68 | 종신 | (expr) |  |
| 69 | 보장 | (expr) |  |
| 70 | CI | (expr) |  |
| 71 | 경영인정기 | (expr) |  |
| 72 | 정기 | (expr) |  |
| 73 | 연금 | (expr) |  |
| 74 | 연금저축 | (expr) |  |
| 75 | 변액종신 | (expr) |  |
| 76 | VUL | (expr) |  |
| 77 | VA | (expr) |  |
| 78 | 한화생명 | (expr) |  |
| 78 | 종신 | (expr) |  |
| 79 | 보장 | (expr) |  |
| 80 | CI | (expr) |  |
| 81 | 경영인정기 | (expr) |  |
| 82 | 정기 | (expr) |  |
| 83 | 연금 | (expr) |  |
| 84 | 연금저축 | (expr) |  |
| 85 | 변액종신 | (expr) |  |
| 86 | VUL | (expr) |  |
| 87 | VA | (expr) |  |
| 88 | 삼성생명 | (expr) |  |
| 88 | 종신 | (expr) |  |
| 89 | 보장 | (expr) |  |
| 90 | CI | (expr) |  |
| 91 | 경영인정기 | (expr) |  |
| 92 | 정기 | (expr) |  |
| 93 | 연금 | (expr) |  |
| 94 | 연금저축 | (expr) |  |
| 95 | 변액종신 | (expr) |  |
| 96 | VUL | (expr) |  |
| 97 | VA | (expr) |  |
| 98 | ABL생명 | (expr) |  |
| 98 | 종신 | (expr) |  |
| 99 | 보장 | (expr) |  |
| 100 | CI | (expr) |  |
| 101 | 경영인정기 | (expr) |  |
| 102 | 정기 | (expr) |  |
| 103 | 연금 | (expr) |  |
| 104 | 연금저축 | (expr) |  |
| 105 | 변액종신 | (expr) |  |
| 106 | VUL | (expr) |  |
| 107 | VA | (expr) |  |
| 108 | 메트라이프 | (expr) |  |
| 108 | 종신 | (expr) |  |
| 109 | 보장 | (expr) |  |
| 110 | CI | (expr) |  |
| 111 | 경영인정기 | (expr) |  |
| 112 | 정기 | (expr) |  |
| 113 | 연금 | (expr) |  |
| 114 | 연금저축 | (expr) |  |
| 115 | 변액종신 | (expr) |  |
| 116 | VUL | (expr) |  |
| 117 | VA | (expr) |  |
| 118 | iM라이프 | (expr) |  |
| 118 | 종신 | (expr) |  |
| 119 | 보장 | (expr) |  |
| 120 | CI | (expr) |  |
| 121 | 경영인정기 | (expr) |  |
| 122 | 정기 | (expr) |  |
| 123 | 연금 | (expr) |  |
| 124 | 연금저축 | (expr) |  |
| 125 | 변액종신 | (expr) |  |
| 126 | VUL | (expr) |  |
| 127 | VA | (expr) |  |
| 128 | 라이나생명 | (expr) |  |
| 128 | 종신 | (expr) |  |
| 129 | 보장 | (expr) |  |
| 130 | CI | (expr) |  |
| 131 | 경영인정기 | (expr) |  |
| 132 | 정기 | (expr) |  |
| 133 | 연금 | (expr) |  |
| 134 | 연금저축 | (expr) |  |
| 135 | 변액종신 | (expr) |  |
| 136 | VUL | (expr) |  |
| 137 | VA | (expr) |  |
| 138 | NH생명 | (expr) |  |
| 138 | 종신 | (expr) |  |
| 139 | 보장 | (expr) |  |
| 140 | CI | (expr) |  |
| 141 | 경영인정기 | (expr) |  |
| 142 | 정기 | (expr) |  |
| 143 | 연금 | (expr) |  |
| 144 | 연금저축 | (expr) |  |
| 145 | 변액종신 | (expr) |  |
| 146 | VUL | (expr) |  |
| 147 | VA | (expr) |  |
| 148 | 푸본현대생명 | (expr) |  |
| 148 | 종신 | (expr) |  |
| 149 | 보장 | (expr) |  |
| 150 | CI | (expr) |  |
| 151 | 경영인정기 | (expr) |  |
| 152 | 정기 | (expr) |  |
| 153 | 연금 | (expr) |  |
| 154 | 연금저축 | (expr) |  |
| 155 | 변액종신 | (expr) |  |
| 156 | VUL | (expr) |  |
| 157 | VA | (expr) |  |
| 158 | 신한라이프 | (expr) |  |
| 158 | 종신 | (expr) |  |
| 159 | 보장 | (expr) |  |
| 160 | CI | (expr) |  |
| 161 | 경영인정기 | (expr) |  |
| 162 | 정기 | (expr) |  |
| 163 | 연금 | (expr) |  |
| 164 | 연금저축 | (expr) |  |
| 165 | 변액종신 | (expr) |  |
| 166 | VUL | (expr) |  |
| 167 | VA | (expr) |  |
| 168 | KB라이프 | (expr) |  |
| 168 | 종신 | (expr) |  |
| 169 | 보장 | (expr) |  |
| 170 | CI | (expr) |  |
| 171 | 경영인정기 | (expr) |  |
| 172 | 정기 | (expr) |  |
| 173 | 연금 | (expr) |  |
| 174 | 연금저축 | (expr) |  |
| 175 | 변액종신 | (expr) |  |
| 176 | VUL | (expr) |  |
| 177 | VA | (expr) |  |
| 178 | 처브라이프생명 | (expr) |  |
| 178 | 종신 | (expr) |  |
| 179 | 보장 | (expr) |  |
| 180 | CI | (expr) |  |
| 181 | 경영인정기 | (expr) |  |
| 182 | 정기 | (expr) |  |
| 183 | 연금 | (expr) |  |
| 184 | 연금저축 | (expr) |  |
| 185 | 변액종신 | (expr) |  |
| 186 | VUL | (expr) |  |
| 187 | VA | (expr) |  |
| 188 | IBK연금 | (expr) |  |
| 188 | 종신 | (expr) |  |
| 189 | 보장 | (expr) |  |
| 190 | CI | (expr) |  |
| 191 | 경영인정기 | (expr) |  |
| 192 | 정기 | (expr) |  |
| 193 | 연금 | (expr) |  |
| 194 | 연금저축 | (expr) |  |
| 195 | 변액종신 | (expr) |  |
| 196 | VUL | (expr) |  |
| 197 | VA | (expr) |  |
| 198 | 카디프생명 | (expr) |  |
| 198 | 종신 | (expr) |  |
| 199 | 보장 | (expr) |  |
| 200 | CI | (expr) |  |
| 201 | 경영인정기 | (expr) |  |
| 202 | 정기 | (expr) |  |
| 203 | 연금 | (expr) |  |
| 204 | 연금저축 | (expr) |  |
| 205 | 변액종신 | (expr) |  |
| 206 | VUL | (expr) |  |
| 207 | VA | (expr) |  |
| 208 | 하나생명 | (expr) |  |
| 208 | 종신 | (expr) |  |
| 209 | 보장 | (expr) |  |
| 210 | CI | (expr) |  |
| 211 | 경영인정기 | (expr) |  |
| 212 | 정기 | (expr) |  |
| 213 | 연금 | (expr) |  |
| 214 | 연금저축 | (expr) |  |
| 215 | 변액종신 | (expr) |  |
| 216 | VUL | (expr) |  |
| 217 | VA | (expr) |  |
| 218 | 손해보험 | 손보_건수 |  |
| 218 | 손보 장기계 | 손보_건수 |  |
| 218 | 건수 | 손보_건수 |  |
| 219 | 월납화보험료 | (expr) |  |
| 220 | 초회보험료 | (expr) |  |
| 221 | 월납보험료 | (expr) |  |
| 222 | 보종 (장기) | (expr) |  |
| 222 | 보장 | (expr) |  |
| 223 | 연금 | (expr) |  |
| 224 | 재물 | (expr) |  |
| 225 | 저축 | (expr) |  |
| 226 | KB손보 | (expr) |  |
| 226 | 보장 | (expr) |  |
| 227 | 연금 | (expr) |  |
| 228 | 재물 | (expr) |  |
| 229 | 저축 | (expr) |  |
| 230 | DB손보 | (expr) |  |
| 230 | 보장 | (expr) |  |
| 231 | 연금 | (expr) |  |
| 232 | 재물 | (expr) |  |
| 233 | 저축 | (expr) |  |
| 234 | MG손보 | (expr) |  |
| 234 | 보장 | (expr) |  |
| 235 | 연금 | (expr) |  |
| 236 | 재물 | (expr) |  |
| 237 | 저축 | (expr) |  |
| 238 | AIG손보 | (expr) |  |
| 238 | 보장 | (expr) |  |
| 239 | 연금 | (expr) |  |
| 240 | 재물 | (expr) |  |
| 241 | 저축 | (expr) |  |
| 242 | 메리츠화재 | (expr) |  |
| 242 | 보장 | (expr) |  |
| 243 | 연금 | (expr) |  |
| 244 | 재물 | (expr) |  |
| 245 | 저축 | (expr) |  |
| 246 | 한화손보 | (expr) |  |
| 246 | 보장 | (expr) |  |
| 247 | 연금 | (expr) |  |
| 248 | 재물 | (expr) |  |
| 249 | 저축 | (expr) |  |
| 250 | 현대해상 | (expr) |  |
| 250 | 보장 | (expr) |  |
| 251 | 연금 | (expr) |  |
| 252 | 재물 | (expr) |  |
| 253 | 저축 | (expr) |  |
| 254 | 흥국화재 | (expr) |  |
| 254 | 보장 | (expr) |  |
| 255 | 연금 | (expr) |  |
| 256 | 재물 | (expr) |  |
| 257 | 저축 | (expr) |  |
| 258 | 롯데손보 | (expr) |  |
| 258 | 보장 | (expr) |  |
| 259 | 연금 | (expr) |  |
| 260 | 재물 | (expr) |  |
| 261 | 저축 | (expr) |  |
| 262 | 삼성화재 | (expr) |  |
| 262 | 보장 | (expr) |  |
| 263 | 연금 | (expr) |  |
| 264 | 재물 | (expr) |  |
| 265 | 저축 | (expr) |  |
| 266 | 하나손보 | (expr) |  |
| 266 | 보장 | (expr) |  |
| 267 | 연금 | (expr) |  |
| 268 | 재물 | (expr) |  |
| 269 | 저축 | (expr) |  |
| 270 | 농협손보 | (expr) |  |
| 270 | 보장 | (expr) |  |
| 271 | 연금 | (expr) |  |
| 272 | 재물 | (expr) |  |
| 273 | 저축 | (expr) |  |
| 274 | 라이나손보 | (expr) |  |
| 274 | 보장 | (expr) |  |
| 275 | 연금 | (expr) |  |
| 276 | 재물 | (expr) |  |
| 277 | 저축 | (expr) |  |
| 278 | 자동차 | 자동차_건수 |  |
| 278 | 건수 | 자동차_건수 |  |
| 279 | 원수보험료 | (expr) |  |
| 280 | 일반 | 일반_건수 |  |
| 280 | 건수 | 일반_건수 |  |
| 281 | 원수보험료 | (expr) |  |
|  | 사업단 | 사업단명 |  |
|  | 보종 (장기) | 사업단명 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initRecruitFP`: **..** → `div_search_btn_initRecruitFP_onclick`
- `btn_CSV`: **CSV** → `fn_csv`

### Popups (1)
- `pdp_commonBtn`: url=``
