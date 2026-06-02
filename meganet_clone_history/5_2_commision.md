1. /Users/kimkinam/Desktop/megalife/megalife-back/docs/수수료/14.업로드/메가라이프_계약건별현황_2602(업로드용)_1.xlsx
   /Users/kimkinam/Desktop/megalife/megalife-back/docs/수수료/14.업로드/메가라이프_계약건별현황_2602(업로드용)_2.xlsx
   /Users/kimkinam/Desktop/megalife/megalife-back/docs/수수료/14.업로드/메가라이프_계약건별현황_2602(업로드용)_3.xlsx
   여기에서 1->2->3을 모두 순서대로 수수료계약업로드에 업로드 시킨다.
2. 이유는 현재의 수수료집계 시스템이 현재의 수수료 계산 시스템을 반영하지 못해서 현재의 수수료 계산 시스템에 적용받는 FC들만 남기기 위함이다.
3. 현재 메가라이프 수수료 계산 프로세스 : /Users/kimkinam/Desktop/megalife/megalife-back/meganet_clone_history/5_1_commission.md
4. 현재의 프로세스에서는 수수료 지급율이 from #임시_계약마스터 a
   -- 2) SEQ로 총지급회차 확보
   UPDATE A SET FC총지급회차=B.총지급회차 FROM #임시_계약마스터 A
   INNER JOIN 지급_유지규정_사원 B (NOLOCK) ON A.FC초회유지SEQ=B.SEQ WHERE A.FC초회유지SEQ<>0 -- 3) 회차별 지급율(60회차 초과는 60회차율 적용 — 함수 내부 처리)
   update a set 초회지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(FC초회유지SEQ,납입회차,@마감일자),0)
   from #임시_계약마스터 a
   -- 4) 환수(수입수수료<0): 총지급회차 이내면 1회차 지급율로 환수
   update a set 초회지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(FC초회유지SEQ,1,@마감일자),0)
   from #임시_계약마스터 a where 수입수수료<0 and 납입회차<=FC총지급회차
   -- 5) 부활(계약상태='부활'): 1회차 지급율로 지급
   update a set 초회지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(FC초회유지SEQ,1,@마감일자),0)
   from #임시_계약마스터 a where 수입수수료>0 and 계약상태='부활' and 납입회차<=FC총지급회차 -- [팀장]/[지점장]/[본부장] : 위 1)~5)와 동일 패턴으로 각자 기본지급율 산출
   -- (코드상팀장초회유지SEQ/지점장초회유지SEQ/본부장초회유지SEQ및*기본지급율채움)
   -- === 오버라이드 차액 지급율 (상위자 - 하위자) ===
   update a set 팀장지급율 = (case when 팀장기본지급율<>0 then 팀장기본지급율-초회지급율 else 0 end) from #임시_계약마스터 a where isnull(팀장코드,'')<>''
   update a set 지점장지급율 = case when 지점장기본지급율<>0
   then (case when 팀장기본지급율<>0 then 지점장기본지급율-팀장기본지급율
   else 지점장기본지급율-초회지급율 end) else 0 end
   from #임시_계약마스터 a where isnull(지점장코드,'')<>''
   update a set 본부장지급율 = case when (본부장기본지급율<>0 and 초회지급율<100)
   then (case when 지점장기본지급율<>0 then 본부장기본지급율-지점장기본지급율 when 팀장기본지급율<>0 then 본부장기본지급율-팀장기본지급율
   else 본부장기본지급율-초회지급율 end)
   else 0 end
   from #임시_계약마스터 a where isnull(본부장코드,'')<>'' 이런식으로 되어 있다. (SP : P_수수료상세_사원_CJLIFE)
5. 그래서 이 방식을 적용받지 않는 FC들은 1. /Users/kimkinam/Desktop/megalife/megalife-back/docs/수수료/14.업로드/메가라이프_계약건별현황_2602(업로드용)_1.xlsx
   /Users/kimkinam/Desktop/megalife/megalife-back/docs/수수료/14.업로드/메가라이프_계약건별현황_2602(업로드용)_2.xlsx
   /Users/kimkinam/Desktop/megalife/megalife-back/docs/수수료/14.업로드/메가라이프_계약건별현황_2602(업로드용)_3.xlsx 여기서 제외를 한다.
6. 그래서 따로 작업한 곳이 /Users/kimkinam/Desktop/megalife/megalife-back/docs/수수료/15.기타평가(수작업)/1.메가라이프_직영(청주)_계약명세_2602_260324.xlsx
   /Users/kimkinam/Desktop/megalife/megalife-back/docs/수수료/15.기타평가(수작업)/2.메가라이프_메가라이프원탑_Ov산출_2502~.xlsx
   /Users/kimkinam/Desktop/megalife/megalife-back/docs/수수료/15.기타평가(수작업)/4_1.메가라이프_메가테크_Ov산출_2505~2512업적_장원기(민지연 등 해촉자건은 지급수수료0원,ov에 100%반영).xlsx
   /Users/kimkinam/Desktop/megalife/megalife-back/docs/수수료/15.기타평가(수작업)/5.메가라이프_메가중부_Ov산출_221101~(수정)_빛나_예외항목반영.xlsx
   /Users/kimkinam/Desktop/megalife/megalife-back/docs/수수료/15.기타평가(수작업)/6.메가라이프_메가라이프광주_Ov산출_2509~.xlsx 여기이고 
7. 왜 작업을 따로했는지에 대한 이유는 /Users/kimkinam/Desktop/megalife/megalife-back/docs/수수료/260320 수수료작업과정.xlsx 여기의 21~27 row에 나와 있다.
8. 최종목표는 이 수작업을 없애는것이며 이를 TEST_P_수수료상세_사원_CJLIFE(RDS에 있음) 여기에 반영해야한다.

---

## 신규 vs 기존 SP FC수수료 차이 분석 (202602)

### 차이 발생 4명
| 사원코드 | 신규FC | 기존FC | 차이 |
|----------|--------|--------|------|
| M432431 | 8,434,268 | 8,564,236 | -129,968 |
| M432205 | 1,843,612 | 1,853,001 | -9,389 |
| M431860 | 3,257,297 | 3,264,537 | -7,240 |
| M431998 | 28,184 | 33,776 | -5,592 |

### 차이 원인: 환수 10건 (모두 ISR205 메리츠화재)
증권번호+회차 기준으로 비교 시 19건 환수 중 10건만 차이 발생.
- 신규 SP: Step 1.4에서 `수입수수료 × 1.15` 적용 (환수 패널티)
- 기존 SP: Step 1.4 없음

### TODO: 10건 선정 이유 파악 필요
- 19건 환수 중 왜 10건만 차이가 나는지 근본 원인 미확인
- 기존 SP가 부활 금액을 환수에 사용하는 메커니즘 분석 필요
- 예시: 6ADJH6649 — 기존은 부활 수입수수료(-367,540) 기준 환수, 신규는 실효 수입수수료(-422,671) 기준 환수
- `/tmp/sp_old_cjlife_actual.sql` (기존 SP 전문) 정밀 분석 필요
