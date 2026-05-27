-- P_지사수수료총괄장 '20140630'
CREATE procedure [dbo].[P_지사수수료총괄장_백업_20230223]
	@업적년월		varchar(10)=''
	,@로그인사원코드 varchar(10) = ''
as

set nocount on

select distinct 본부코드, 본부명 
  into #지사별     
  from Pay_증권번호별수수료V (nolock)
 where 업적년월 = @업적년월
   and 구분 = '정상'
   and 본부코드 <> ''

select * 
  into #증권번호별수수료
  from Pay_증권번호별수수료 (nolock)
  where 업적년월 = @업적년월
 

select 본부코드 , 본부명 , 
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR101'),0) as 교보생명,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR107'),0) as 한화생명,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR103'),0) as 동양생명,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR102'),0) as 동부생명,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR106'),0) as 미래에셋,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR108'),0) as 삼성생명,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR112'),0) as 메트라이프,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR111'),0) as 신한생명,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR105'),0) as KDB생명,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR114'),0) as 라이나생명,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR104'),0) as 흥국생명,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR110'),0) as ABL생명,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR116'),0) as NH생명,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from Pay_증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR117'),0) as 현대라이프,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR115'),0) as PCA생명,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR109'),0) as AIA생명,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR205'),0) as 메리츠화재,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR201'),0) as LIG손보,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR210'),0) as 삼성화재,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR208'),0) as 흥국화재,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR202'),0) as 동부화재,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR206'),0) as 한화손보,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR207'),0) as 현대해상,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR209'),0) as 롯데손보,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR203'),0) as MG손보,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR204'),0) as AIG손보,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR123'),0) as 우리아비바,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR122'),0) as IBK연금,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR119'),0) as KB생명,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR118'),0) as ING생명,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '정상' and 본부코드 <> '' and 본부코드 = a.본부코드 and 제휴사 = 'ISR212'),0) as 농협손보,

       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '과표' and 본부코드 = a.본부코드),0) as 세전지급액,
       isnull((select sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) 
	             from #증권번호별수수료
                where 업적년월 = @업적년월 and 구분 = '비과표' and 상태 = '예외처리' and 본부코드 = a.본부코드),0) as 세후지급액
  into #지사보험사별
  from #지사별 a

select 본부코드, 본부명,
       교보생명,한화생명,동양생명,동부생명,미래에셋,삼성생명,메트라이프,신한생명,KDB생명,라이나생명,흥국생명,ABL생명,NH생명,현대라이프,PCA생명,AIA생명,우리아비바,KB생명,ING생명,IBK연금,
       교보생명+한화생명+동양생명+동부생명+미래에셋+삼성생명+메트라이프+신한생명+KDB생명+라이나생명+흥국생명+ABL생명+NH생명+현대라이프+PCA생명+AIA생명+우리아비바+KB생명+ING생명+IBK연금 as 생보계,
	   메리츠화재,LIG손보,삼성화재,흥국화재,동부화재,한화손보,현대해상,롯데손보,MG손보,AIG손보,농협손보,
       메리츠화재+LIG손보+삼성화재+흥국화재+동부화재+한화손보+현대해상+롯데손보+MG손보+AIG손보+농협손보 as 손보계,
       교보생명+한화생명+동양생명+동부생명+미래에셋+삼성생명+메트라이프+신한생명+KDB생명+라이나생명+흥국생명+ABL생명+NH생명+현대라이프+PCA생명+AIA생명+우리아비바+KB생명+ING생명+IBK연금+
       메리츠화재+LIG손보+삼성화재+흥국화재+동부화재+한화손보+현대해상+롯데손보+MG손보+AIG손보+농협손보 as 수수료계,
	   세전지급액 as 세전기타지급계,
	   세후지급액 as 세후기타지급계
  into #지사보험사별02
  from #지사보험사별


select 본부코드, 본부명,
       교보생명,한화생명,동양생명,동부생명,미래에셋,삼성생명,메트라이프,신한생명,KDB생명,라이나생명,흥국생명,ABL생명,NH생명,현대라이프,PCA생명,AIA생명,우리아비바,KB생명,ING생명,IBK연금,생보계,
	   메리츠화재,LIG손보,삼성화재,흥국화재,동부화재,한화손보,현대해상,롯데손보,MG손보, AIG손보,농협손보, 손보계, 수수료계,
	   세전기타지급계,
	   세후기타지급계,
	   수수료계+세전기타지급계 as 세전지급액계,
	   FLOOR((수수료계+세전기타지급계)*1.0*3/1000)*10 as 소득세, FLOOR((수수료계+세전기타지급계)*1.0*3/10000)*10 as 주민세
  into #지사보험사별03
  from #지사보험사별02

select 본부코드 as 사업단코드, 본부명 as 사업단,
       교보생명,한화생명,동양생명,동부생명,미래에셋,삼성생명,메트라이프,신한생명,KDB생명,라이나생명,흥국생명,ABL생명,NH생명,현대라이프,PCA생명,AIA생명,우리아비바,KB생명,ING생명,IBK연금,생보계,
	   메리츠화재,LIG손보,삼성화재,흥국화재,동부화재,한화손보,현대해상,롯데손보,MG손보,AIG손보,농협손보, 손보계, 수수료계
/*
	   세전기타지급계, 세전지급액계, 소득세, 주민세, 
	   세전지급액계-소득세-주민세 as 세후지급액, 세후기타지급계,
	   세전지급액계-소득세-주민세+세후기타지급계 as 실지급액
*/
  from #지사보험사별03

/*
select distinct 구분, 상세구분, 상태
   from Pay_증권번호별수수료V
 where 업적년월 = '20150131'
   and 구분 = '과표' 

select 본부코드, 본부코드, 지점코드, 본부명, 본부명, 지점명, sum(지급액) 지급액
  from Pay_수수료_예외처리V
 where 업적년월 = @업적년월
   and 수수료여부 = 'Y'
   and 지점코드 = '00021'
   and 지급구분 <> '시책'
 group by 본부코드, 본부코드, 지점코드, 본부명, 본부명, 지점명
union all
select 본부코드, 본부코드, 지점코드, 본부명, 본부명, 지점명, sum(초회수수료+유지수수료+환수수수료+isnull(기타수수료,0)) as 지급액
  from Pay_증권번호별수수료V
 where 업적년월 = @업적년월
   and 구분 = '정상'
   and 지점코드 = '00021'
 group by 본부코드, 본부코드, 지점코드, 본부명, 본부명, 지점명
*/