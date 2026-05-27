/*
 exec P_수수료상세_사원  '20160331', '00559', '130001'   --코인스
 exec P_수수료집계_사원2 '20150731', '00001', '130001'   --코인스

 exec P_수수료상세_사원 '201801','0000000007','ADMIN'

 select *
 from 점포마스터
 where 점포명 like 'MTA%'
*/
CREATE procedure [dbo].[P_수수료상세_사원]
  @업적년월  varchar(10) = '',
  @점포코드	 varchar(20) = '',
  @등록자    varchar(15) = ''
as
set nocount on

/* 자체개발인 경우에 데이터 가저오는 로직 
delete from Pay_증권번호별수수료 
 where 마감일자 = @업적년월

insert Pay_증권번호별수수료
select * from koins..Pay_증권번호별수수료 
 where 마감일자 = @업적년월
   and 지사코드 = '00009'
*/

--update Pay_증권번호별수수료 set 수령사원코드 = (select 사원코드 from 사원마스터 where 연결사원코드 = Pay_증권번호별수수료.수령사원코드)
select a.*,
       space(10) as 지사장코드,
       space(10) as 지점장코드,
	   space(10) as 팀장코드,

	   convert(float, 0) as 지사장지급율,
	   space(10) as 지사장지급기준,
	   convert(float, 0) as 지사장적립율,

	   convert(float, 0) as 지점장지급율,
	   space(10) as 지점장지급기준,
	   convert(float, 0) as 지점장적립율,

	   convert(float, 0) as 팀장지급율,
	   space(10) as 팀장지급기준,
	   convert(float, 0) as 팀장적립율,

	   convert(float, 0) as FC지급율,
	   space(10) as FC지급기준,
	   convert(float, 0) as FC적립율,
	  
       (isnull(a.성과수수료,0)
	   +isnull(a.모집유지수수료,0)
	   +isnull(a.기타수수료,0)	   
	   +isnull(a.환수수수료,0)
	   +isnull(a.일반수수료,0)
	   +isnull(a.일반성과수수료,0)
	   +isnull(a.자동차수수료,0)
	   +isnull(a.자동차성과수수료,0)
	   ) as 수수료계,

       convert(numeric(18,0),0) 지사장지급액,
       convert(numeric(18,0),0) 지점장지급액,
       convert(numeric(18,0),0) 팀장지급액,
       convert(numeric(18,0),0) FC지급액,

	   (case when isnull(a.모집유지수수료,0) <> 0 then '모집유지수수료'
			     else case when isnull(a.환수수수료,0) <> 0 then '환수수수료'
				       else case when isnull(a.기타수수료,0) <> 0 then '기타수수료' end end end) as 수수료명,
		'N' AS 공유여부,   -- Y : 공유건
		convert(numeric(10,4),0) 공유율,
		납입회차 AS 원납입회차,
		납입회차 AS 최종회차
  into #증번별수수료 
  from Pay_증권번호별수수료V a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.FP코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월 and b.본부 NOT IN ('0000000008')	-- CS라이프 
			inner join F_ORG_TopDown(@점포코드) as c
					on b.직상점포코드 = c.점포코드
 where 업적년월 =  @업적년월    
   and isnull(a.증권번호,'') <> ''

   select 보험사코드, 증권번호, max(a.최종회차) 최종회차
   into #최종회차
   from #증번별수수료 a
   group by 보험사코드, 증권번호

   update a
   set a.최종회차 = b.최종회차
   from #증번별수수료 a
   inner join #최종회차 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호



   --환산방식 데이터 삭제 CS라이프, 직영파트-지점채널
   delete from #증번별수수료 where 본부 = '0000000008'
   delete from #증번별수수료 where 본부 = '0000000006' and 지점 = '0000000017'


   /**************************************************************************************************
	                        3.쉐어링 계약 처리 (시작)
    **************************************************************************************************/	
	--0. 증권번호 앞 '0' 제거
    WHILE 1=1 
    BEGIN
		UPDATE A 
		SET A.수수료증권번호 = SUBSTRING(A.수수료증권번호, 2, 50)
		FROM 수수료공유자 A
		WHERE 수수료증권번호 LIKE '0%'
    	
		IF @@ROWCOUNT = 0  BREAK;
    END

    --1. 쉐어링 계약 처리
	SELECT A.업적년월,A.점포코드,A.보험사코드,A.증권번호,A.납입회차, A.원납입회차, A.최종회차
		  ,B.사원코드 AS FP코드		--공유자
		  ,A.계약구분정보,A.일련번호,A.계약상세정보
		  ,A.계약일자,A.계약자명,A.피보험자명,A.보종코드,A.상품명,A.납입방법,A.최종월도,A.입금건수,A.보험료,A.환산성적
		  ,A.환수성적,A.부활성적,A.성과지급율,A.성과수수료,A.모집유지수수료,A.기타수수료,A.환수수수료,A.일반수수료
		  ,A.일반성과수수료,A.자동차수수료,A.자동차성과수수료,A.수수료합계,A.비고,A.원장건수,A.증권번호건수,A.보험료최소값
		  ,A.보험료최대값,A.보험료합계,A.성적최소값,A.성적최대값,A.성적합계,A.회사코드,A.채널,A.본부,A.사업단,A.지사,A.지점,A.팀
		  ,A.점포코드01,A.점포코드02,A.점포코드03,A.점포코드04,A.수정자,A.수정일자,A.등록자,A.등록일자,A.사원명,A.직상점포코드
		  ,A.채널명,A.본부명,A.사업단명,A.지사명,A.지점명,A.팀명,A.지사장코드,A.지점장코드,A.팀장코드
		  ,A.지사장지급율,A.지사장지급기준,A.지사장적립율,A.지점장지급율,A.지점장지급기준,A.지점장적립율
		  ,A.팀장지급율,A.팀장지급기준,A.팀장적립율,A.FC지급율,A.FC지급기준,A.FC적립율,A.수수료계,A.지사장지급액,A.지점장지급액,A.팀장지급액,A.FC지급액,A.수수료명
		  ,'Y'      AS 공유여부
		  ,B.공유율 AS 공유율

      INTO #계약_공유
      FROM #증번별수수료 A
	       INNER JOIN 수수료공유자 B (NOLOCK) ON A.증권번호 = B.수수료증권번호 AND A.보험사코드 = B.보험사코드 
     
	--2.공유계약건 삭제         
    DELETE A 
	  FROM #증번별수수료 A
	       INNER JOIN #계약_공유 B ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드
      	
    --3.공유 계약건 저장
	INSERT INTO #증번별수수료(업적년월,점포코드,보험사코드,증권번호,납입회차, 원납입회차, 최종회차,FP코드,계약구분정보,일련번호,계약상세정보
							 ,계약일자,계약자명,피보험자명,보종코드,상품명,납입방법,최종월도,입금건수,보험료,환산성적
							 ,환수성적,부활성적,성과지급율,성과수수료,모집유지수수료,기타수수료,환수수수료,일반수수료
							 ,일반성과수수료,자동차수수료,자동차성과수수료,수수료합계,비고,원장건수,증권번호건수,보험료최소값
							 ,보험료최대값,보험료합계,성적최소값,성적최대값,성적합계,회사코드,채널,본부,사업단,지사,지점,팀
							 ,점포코드01,점포코드02,점포코드03,점포코드04,수정자,수정일자,등록자,등록일자,사원명,직상점포코드
							 ,채널명,본부명,사업단명,지사명,지점명,팀명,지사장코드,지점장코드,팀장코드
							 ,지사장지급율,지사장지급기준,지사장적립율,지점장지급율,지점장지급기준,지점장적립율
							 ,팀장지급율,팀장지급기준,팀장적립율,FC지급율,FC지급기준,FC적립율,수수료계,지사장지급액,지점장지급액,팀장지급액,FC지급액,수수료명,공유여부,공유율)
     SELECT 업적년월,점포코드,보험사코드,증권번호,납입회차, 원납입회차, 최종회차,FP코드,계약구분정보,일련번호,계약상세정보
		   ,계약일자,계약자명,피보험자명,보종코드,상품명,납입방법,최종월도,입금건수,보험료,환산성적
		   ,환수성적,부활성적,성과지급율,성과수수료,모집유지수수료,기타수수료,환수수수료,일반수수료
		   ,일반성과수수료,자동차수수료,자동차성과수수료,수수료합계,비고,원장건수,증권번호건수,보험료최소값
		   ,보험료최대값,보험료합계,성적최소값,성적최대값,성적합계,회사코드,채널,본부,사업단,지사,지점,팀
		   ,점포코드01,점포코드02,점포코드03,점포코드04,수정자,수정일자,등록자,등록일자,사원명,직상점포코드
		   ,채널명,본부명,사업단명,지사명,지점명,팀명,지사장코드,지점장코드,팀장코드
		   ,지사장지급율,지사장지급기준,지사장적립율,지점장지급율,지점장지급기준,지점장적립율
		   ,팀장지급율,팀장지급기준,팀장적립율,FC지급율,FC지급기준,FC적립율
		   ,수수료계 * 공유율/100.0	-- ,(case when isnull(b.공유율,0) = 0 then a.수입수수료 else a.수입수수료 * isnull(b.공유율,0) / 100.0 end) as 수입수수료
		   ,지사장지급액,지점장지급액,팀장지급액,FC지급액,수수료명,공유여부,공유율
	   FROM #계약_공유   

   DROP TABLE #계약_공유;
   /**************************************************************************************************
	                        3.쉐어링 계약 처리 (끝)
    **************************************************************************************************/	

	/**************************************************************************************************
	                        KB손보 중복증번 납입회차, 계약일자 처리 (시작)
    **************************************************************************************************/	
	
	IF ( @업적년월 = '201809' AND @점포코드 = '0000001348' )  -- 201809 업적은 MTA 만 반영
	BEGIN
		select 증권번호,  min(납입회차) MIN_납입회차, max(납입회차) MAX_납입회차, min(계약일자) MIN_계약일자, max(계약일자) MAX_계약일자
		into #KB손보검증
		from #증번별수수료
		where 보험사코드 = 'ISR201'
		group by 증권번호
		having count(증권번호) > 1

		update a set a.납입회차 = b.MAX_납입회차, a.계약일자 = b.MIN_계약일자
		from #증번별수수료 a
		inner join #KB손보검증 b on a.증권번호 = b.증권번호
		where a.보험사코드 = 'ISR201'
		and b.MIN_계약일자 <> b.MAX_계약일자
		and b.MIN_납입회차 <> 1
		AND a.본부 <> '0000000007'

		drop table #KB손보검증;
	END
	ELSE
	BEGIN
		select 증권번호,  min(납입회차) MIN_납입회차, max(납입회차) MAX_납입회차, min(계약일자) MIN_계약일자, max(계약일자) MAX_계약일자
		into #KB손보검증1
		from #증번별수수료
		where 보험사코드 = 'ISR201'
		group by 증권번호
		having count(증권번호) > 1

		update a set a.납입회차 = b.MAX_납입회차, a.계약일자 = b.MIN_계약일자
		from #증번별수수료 a
		inner join #KB손보검증1 b on a.증권번호 = b.증권번호
		where a.보험사코드 = 'ISR201'
		and b.MIN_계약일자 <> b.MAX_계약일자
		and b.MIN_납입회차 <> 1
		AND a.본부 <> '0000000007'

		drop table #KB손보검증1;
	END
	
	/**************************************************************************************************
	                        KB손보 중복증번 납입회차, 계약일자 처리 (끝)
    **************************************************************************************************/	

	update AA
	set AA.납입회차 = CASE WHEN ISDATE(AA.계약일자) = 1 
						  THEN datediff(mm,AA.계약일자,@업적년월+'01') + 1
						  ELSE CASE WHEN ISDATE(AA.계약일자+'01') = 1 
									THEN datediff(mm,AA.계약일자+'01',@업적년월+'01') + 1
									ELSE AA.납입회차
									END
						  END
	from #증번별수수료 AA
	WHERE LEFT(AA.보험사코드,4) = 'ISR2'  
	AND AA.납입회차 = 1
	AND LEFT(AA.계약일자,6) <> @업적년월		-- 2월 업적이후 수정 LEFT(AA.계약일자,6) < @업적년월
	AND AA.본부 <> '0000000007'

	update AA
	set AA.납입회차 = CASE WHEN ISDATE(AA.계약일자) = 1 
						  THEN datediff(mm,AA.계약일자,@업적년월+'01') + 1
						  ELSE CASE WHEN ISDATE(AA.계약일자+'01') = 1 
									THEN datediff(mm,AA.계약일자+'01',@업적년월+'01') + 1
									ELSE AA.납입회차
									END
						  END
	from #증번별수수료 AA
	WHERE LEFT(AA.보험사코드,4) = 'ISR2'  
	AND AA.납입회차 = 1
	AND LEFT(AA.계약일자,6) < @업적년월		-- 2월 업적이후 수정 LEFT(AA.계약일자,6) < @업적년월
	AND AA.본부 = '0000000007'




select a.사원코드,		b.재직구분,			a.직책코드,			a.직책, 
       a.본부명,		a.지사명,			a.지점명,			a.팀명,
	   a.본부,			a.지사,				a.지점,				a.팀 
  into #사원
  from 사원마스터_시점별V a
	left outer join 사원마스터V b on a.사원코드 = b.사원코드
	inner join F_ORG_TopDown(@점포코드) as c
					on b.직상점포코드 = c.점포코드
 where @업적년월 between a.시작년월 and a.종료년월
 --where 본부 = @본부코드

   --환산방식 데이터 삭제 CS라이프, 직영파트-지점채널
   delete from #사원 where 본부 = '0000000008'
   delete from #사원 where 본부 = '0000000006' and 지점 = '0000000017'


/********************************************************************************************
   알피 팀등록 (팀장수수료 때문에.../Pay_증권번호별수수료 테이블 에서는 지점까지만 검증)
********************************************************************************************/
update a set a.팀 = b.팀
  from #증번별수수료 a, #사원 b
 where a.지사 = '0000000025' and a.FP코드 = b.사원코드 and isnull(b.팀,'') <> ''	--a.지사 = '00019'


-- 전략파트(0000000007) 오버라이드 발생하지 않는다. ※이교연 상무 협의 (2018.03.06 백성흠 추가)
------------------------------------------------------------------------------------------------------------------------------------
update a set a.지사장코드	= isnull((select top 1 사원코드 from #사원 where a.지사	= 지사 and a.지사 <> '' and 직책코드 = 'C00'),''),
             a.지점장코드	= isnull((select top 1 사원코드 from #사원 where a.지점	= 지점 and a.지점 <> '' and 직책코드 = 'E00'),''),
			 a.팀장코드		= isnull((select top 1 사원코드 from #사원 where a.팀	= 팀   and a.팀   <> '' and 직책코드 = 'F00'),'')
  from #증번별수수료 a
 where 본부 <> '0000000007'    --0000000007	전략파트

CREATE NONCLUSTERED INDEX BB_IDX on #증번별수수료(보험사코드, FP코드, 지사장코드,지점장코드,팀장코드,계약구분정보, 납입회차)
------------------------------------------------------------------------------------------------------------------------------------

select *
into #지급_유지규정_표준_사원
from 지급_유지규정_표준_사원
--where CONVERT(NVARCHAR,getdate(), 112) between 시작일자 and 종료일자 

CREATE NONCLUSTERED INDEX CC_IDX on #지급_유지규정_표준_사원(사원코드)



-- 계약일자 정리 -------------------------------------------------------------------------------------------
update #증번별수수료 set 계약일자 = left(replace(replace(계약일자,'-',''),'.',''),8)

update a set a.계약일자 = isnull((select top 1 계약일자 from 계약마스터 
                                   where 증권번호 = a.증권번호 
								     and isnull(계약일자,'') <> ''),a.계약일자)
  from #증번별수수료 a
 where 지사 = '0000000038'
   and isnull(a.계약일자,'') = ''

update #증번별수수료 set 계약일자 = left(@업적년월,4)+'0101' where isnull(계약일자,'') = '' and 본부 <> '0000000007'


update a set a.계약일자 = isnull((select top 1 계약일자 from 계약마스터 (nolock) 
									   where 증권번호 = a.증권번호
										 and 보험사코드 = a.보험사코드 
										 and isnull(계약일자,'') <> ''),a.계약일자)
	 from #증번별수수료 a
	where isnull(a.계약일자,'') = ''
	  and 본부 = '0000000007'

-- 과거 증번별 데이터에 값이 있으면 업데이트
update a
	set 계약일자 = ISNULL((select min(계약일자) from Pay_증권번호별수수료V b(nolock) 
						   where b.증권번호 = a.증권번호 
							 and a.보험사코드 = b.보험사코드 
							 and isnull(계약일자,'') <> ''),'')
	 from #증번별수수료 a
	where isnull(계약일자,'') = '' 
	  and 본부 = '0000000007'

-- 그래도 공백이면 당월처리
update #증번별수수료 set 계약일자 = @업적년월+'01' where isnull(계약일자,'') = '' and 본부 = '0000000007'

-- 계약일자를 못 찾아 올결우 현재규정으로 지급
update #증번별수수료 set 계약일자 = @업적년월+'01' where isnull(계약일자,'') = '' and 본부 = '0000000007'
update #증번별수수료 set 계약일자 = left(계약일자+'01',8) where 본부 = '0000000007'

--납입회차 0 인것 처리
update #증번별수수료 
	set 납입회차 = case when left(계약일자,1) in ('1','2') then  datediff(month, case when len(계약일자) = 6 then 계약일자+'01' else left(계약일자,8) end, @업적년월+'01')+1 else 0 end
	where 납입회차 = 0

-- 2월 업적 이후 작업
-- 3월 업적에는 전략파트부분으로 전체 반영

	update #증번별수수료 
		set 납입회차 = case when left(계약일자,1) in ('1','2') then  datediff(month, case when len(계약일자) = 6 then 계약일자+'01' else left(계약일자,8) end, @업적년월+'01')+1 else 0 end
		where 납입회차 = 99999
		and	보험사코드 = 'ISR114'
		and 본부 = '0000000007'


/************************************************
	FC
************************************************/

--생보전체, 장기
update a 
set a.FC지급율 =  case A.납입회차
		when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
		when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
		when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
		when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
		when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
		when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
		when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
		when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
		when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
		when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
		when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
		when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
		else 0
		end
		,a.FC지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.FP코드 = b.사원코드 and b.보험사구분 = '생보' and b.상품보종 = '장기'
where LEFT(a.보험사코드,4) = 'ISR1'
and a.계약구분정보 NOT IN ('C13','CAR')
and b.보험사코드 = ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end		-- select * from 점포마스터 where 점포코드 = '0000000007'

--생보 보험사별, 장기
update a 
set a.FC지급율 =  case A.납입회차
		when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
		when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
		when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
		when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
		when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
		when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
		when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
		when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
		when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
		when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
		when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
		when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
		else 0
		end 
		,a.FC지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.FP코드 = b.사원코드 and b.보험사구분 = '생보' and b.상품보종 = '장기' and a.보험사코드 = b.보험사코드
where LEFT(a.보험사코드,4) = 'ISR1'
and a.계약구분정보 NOT IN ('C13','CAR')
and b.보험사코드 <> ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보전체, 장기
update a 
set a.FC지급율 =  case A.납입회차
		when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
		when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
		when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
		when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
		when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
		when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
		when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
		when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
		when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
		when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
		when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
		when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
		else 
			case when A.납입회차 > 60 then 지급율60 else 0 end
		end 
		,a.FC지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.FP코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '장기'
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 NOT IN ('C13','CAR')
and b.보험사코드 = ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보 보험사별, 장기
update a 
set a.FC지급율 =  case A.납입회차
		when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
		when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
		when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
		when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
		when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
		when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
		when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
		when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
		when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
		when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
		when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
		when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
		else 
			case when A.납입회차 > 60 then 지급율60 else 0 end
		end 
		,a.FC지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.FP코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '장기' and a.보험사코드 = b.보험사코드
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 NOT IN ('C13','CAR')
and b.보험사코드 <> ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보전체, 일반
update a 
set a.FC지급율 =  지급율01 
,a.FC지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.FP코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '일반'
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 = 'C13'
and b.보험사코드 = ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보 보험사별, 일반
update a 
set a.FC지급율 =  지급율01
,a.FC지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.FP코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '일반' and a.보험사코드 = b.보험사코드
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 = 'C13'
and b.보험사코드 <> ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보전체, 자동차
update a 
set a.FC지급율 =  지급율01 
,a.FC지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.FP코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '자동차'
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 = 'CAR'
and b.보험사코드 = ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보 보험사별, 자동차
update a 
set a.FC지급율 =  지급율01
,a.FC지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.FP코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '자동차' and a.보험사코드 = b.보험사코드
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 = 'CAR'
and b.보험사코드 <> ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

/************************************************
	지사장
************************************************/

--생보전체, 장기
update a 
set a.지사장지급율 =  case A.납입회차
		when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
		when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
		when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
		when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
		when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
		when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
		when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
		when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
		when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
		when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
		when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
		when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
		else 0
		end 
		,a.지사장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.지사장코드 = b.사원코드 and b.보험사구분 = '생보' and b.상품보종 = '장기'
where LEFT(a.보험사코드,4) = 'ISR1'
and a.계약구분정보 NOT IN ('C13','CAR')
and b.보험사코드 = ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--생보 보험사별, 장기
update a 
set a.지사장지급율 =  case A.납입회차
		when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
		when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
		when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
		when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
		when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
		when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
		when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
		when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
		when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
		when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
		when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
		when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
		else 0
		end 
		,a.지사장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.지사장코드 = b.사원코드 and b.보험사구분 = '생보' and b.상품보종 = '장기' and a.보험사코드 = b.보험사코드
where LEFT(a.보험사코드,4) = 'ISR1'
and a.계약구분정보 NOT IN ('C13','CAR')
and b.보험사코드 <> ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end


--손보전체, 장기
update a 
set a.지사장지급율 =  case A.납입회차
		when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
		when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
		when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
		when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
		when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
		when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
		when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
		when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
		when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
		when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
		when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
		when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
		else 
			case when A.납입회차 > 60 then 지급율60 else 0 end
		end 
		,a.지사장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.지사장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '장기'
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 NOT IN ('C13','CAR')
and b.보험사코드 = ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보 보험사별, 장기
update a 
set a.지사장지급율 =  case A.납입회차
		when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
		when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
		when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
		when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
		when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
		when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
		when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
		when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
		when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
		when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
		when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
		when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
		else 
			case when A.납입회차 > 60 then 지급율60 else 0 end
		end 
		,a.지사장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.지사장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '장기' and a.보험사코드 = b.보험사코드
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 NOT IN ('C13','CAR')
and b.보험사코드 <> ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end


--손보전체, 일반
update a 
set a.지사장지급율 =  지급율01 
,a.지사장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.지사장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '일반'
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 = 'C13'
and b.보험사코드 = ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보 보험사별, 일반
update a 
set a.지사장지급율 =  지급율01
,a.지사장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.지사장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '일반' and a.보험사코드 = b.보험사코드
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 = 'C13'
and b.보험사코드 <> ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보전체, 자동차
update a 
set a.지사장지급율 =  지급율01 
,a.지사장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.지사장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '자동차'
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 = 'CAR'
and b.보험사코드 = ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보 보험사별, 자동차
update a 
set a.지사장지급율 =  지급율01
,a.지사장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.지사장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '자동차' and a.보험사코드 = b.보험사코드
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 = 'CAR'
and b.보험사코드 <> ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

/************************************************
	지점장
************************************************/

--생보전체, 장기
update a 
set a.지점장지급율 =  case A.납입회차
		when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
		when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
		when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
		when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
		when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
		when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
		when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
		when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
		when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
		when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
		when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
		when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
		else 0
		end 
		,a.지점장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.지점장코드 = b.사원코드 and b.보험사구분 = '생보' and b.상품보종 = '장기'
where LEFT(a.보험사코드,4) = 'ISR1'
and a.계약구분정보 NOT IN ('C13','CAR')
and b.보험사코드 = ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--생보 보험사별, 장기
update a 
set a.지점장지급율 =  case A.납입회차
		when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
		when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
		when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
		when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
		when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
		when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
		when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
		when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
		when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
		when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
		when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
		when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
		else 0
		end 
		,a.지점장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.지점장코드 = b.사원코드 and b.보험사구분 = '생보' and b.상품보종 = '장기' and a.보험사코드 = b.보험사코드
where LEFT(a.보험사코드,4) = 'ISR1'
and a.계약구분정보 NOT IN ('C13','CAR')
and b.보험사코드 <> ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end


--손보전체, 장기
update a 
set a.지점장지급율 =  case A.납입회차
		when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
		when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
		when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
		when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
		when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
		when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
		when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
		when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
		when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
		when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
		when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
		when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
		else 
			case when A.납입회차 > 60 then 지급율60 else 0 end
		end 
		,a.지점장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.지점장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '장기'
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 NOT IN ('C13','CAR')
and b.보험사코드 = ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보 보험사별, 장기
update a 
set a.지점장지급율 =  case A.납입회차
		when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
		when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
		when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
		when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
		when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
		when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
		when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
		when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
		when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
		when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
		when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
		when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
		else 
			case when A.납입회차 > 60 then 지급율60 else 0 end
		end 
		,a.지점장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.지점장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '장기' and a.보험사코드 = b.보험사코드
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 NOT IN ('C13','CAR')
and b.보험사코드 <> ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end


--손보전체, 일반
update a 
set a.지점장지급율 =  지급율01 
,a.지점장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.지점장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '일반'
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 = 'C13'
and b.보험사코드 = ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보 보험사별, 일반
update a 
set a.지점장지급율 =  지급율01
,a.지점장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.지점장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '일반' and a.보험사코드 = b.보험사코드
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 = 'C13'
and b.보험사코드 <> ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보전체, 자동차
update a 
set a.지점장지급율 =  지급율01 
,a.지점장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.지점장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '자동차'
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 = 'CAR'
and b.보험사코드 = ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보 보험사별, 자동차
update a 
set a.지점장지급율 =  지급율01
,a.지점장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.지점장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '자동차' and a.보험사코드 = b.보험사코드
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 = 'CAR'
and b.보험사코드 <> ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

/************************************************
	팀장
************************************************/

--생보전체, 장기
update a 
set a.팀장지급율 =  case A.납입회차
		when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
		when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
		when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
		when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
		when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
		when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
		when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
		when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
		when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
		when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
		when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
		when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
		else 0
		end 
		,a.팀장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.팀장코드 = b.사원코드 and b.보험사구분 = '생보' and b.상품보종 = '장기'
where LEFT(a.보험사코드,4) = 'ISR1'
and a.계약구분정보 NOT IN ('C13','CAR')
and b.보험사코드 = ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--생보 보험사별, 장기
update a 
set a.팀장지급율 =  case A.납입회차
		when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
		when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
		when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
		when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
		when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
		when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
		when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
		when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
		when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
		when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
		when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
		when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
		else 0
		end 
		,a.팀장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.팀장코드 = b.사원코드 and b.보험사구분 = '생보' and b.상품보종 = '장기' and a.보험사코드 = b.보험사코드
where LEFT(a.보험사코드,4) = 'ISR1'
and a.계약구분정보 NOT IN ('C13','CAR')
and b.보험사코드 <> ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end


--손보전체, 장기
update a 
set a.팀장지급율 =  case A.납입회차
		when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
		when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
		when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
		when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
		when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
		when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
		when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
		when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
		when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
		when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
		when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
		when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
		else 
			case when A.납입회차 > 60 then 지급율60 else 0 end
		end 
		,a.팀장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.팀장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '장기'
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 NOT IN ('C13','CAR')
and b.보험사코드 = ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보 보험사별, 장기
update a 
set a.팀장지급율 =  case A.납입회차
		when 1  then 지급율01	when 2  then 지급율02	when 3  then 지급율03	when 4  then 지급율04	when 5  then 지급율05
		when 6  then 지급율06	when 7  then 지급율07	when 8  then 지급율08	when 9  then 지급율09	when 10 then 지급율10
		when 11 then 지급율11	when 12 then 지급율12	when 13 then 지급율13	when 14 then 지급율14	when 15 then 지급율15
		when 16 then 지급율16	when 17 then 지급율17	when 18 then 지급율18	when 19 then 지급율19	when 20 then 지급율20
		when 21 then 지급율21	when 22 then 지급율22	when 23 then 지급율23	when 24 then 지급율24	when 25 then 지급율25
		when 26 then 지급율26	when 27 then 지급율27	when 28 then 지급율28	when 29 then 지급율29	when 30 then 지급율30
		when 31 then 지급율31	when 32 then 지급율32	when 33 then 지급율33	when 34 then 지급율34	when 35 then 지급율35
		when 36 then 지급율36   when 37 then 지급율37   when 38 then 지급율38   when 39 then 지급율39   when 40 then 지급율40
		when 41 then 지급율41   when 42 then 지급율42   when 43 then 지급율43   when 44 then 지급율44   when 45 then 지급율45
		when 46 then 지급율46   when 47 then 지급율47   when 48 then 지급율48   when 49 then 지급율49   when 50 then 지급율50
		when 51 then 지급율51   when 52 then 지급율52   when 53 then 지급율53   when 54 then 지급율54   when 55 then 지급율55
		when 56 then 지급율56   when 57 then 지급율57   when 58 then 지급율58   when 59 then 지급율59   when 60 then 지급율60
		else 
			case when A.납입회차 > 60 then 지급율60 else 0 end
		end 
		,a.팀장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.팀장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '장기' and a.보험사코드 = b.보험사코드
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 NOT IN ('C13','CAR')
and b.보험사코드 <> ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end


--손보전체, 일반
update a 
set a.팀장지급율 =  지급율01 
,a.팀장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.팀장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '일반'
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 = 'C13'
and b.보험사코드 = ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보 보험사별, 일반
update a 
set a.팀장지급율 =  지급율01
,a.팀장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.팀장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '일반' and a.보험사코드 = b.보험사코드
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 = 'C13'
and b.보험사코드 <> ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보전체, 자동차
update a 
set a.팀장지급율 =  지급율01 
,a.팀장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.팀장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '자동차'
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 = 'CAR'
and b.보험사코드 = ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end

--손보 보험사별, 자동차
update a 
set a.팀장지급율 =  지급율01
,a.팀장지급기준 = b.지급기준
from #증번별수수료 a
inner join #지급_유지규정_표준_사원 b on a.팀장코드 = b.사원코드 and b.보험사구분 = '손보' and b.상품보종 = '자동차' and a.보험사코드 = b.보험사코드
where LEFT(a.보험사코드,4) = 'ISR2'
and a.계약구분정보 = 'CAR'
and b.보험사코드 <> ''
and a.계약일자 between b.시작일자 and b.종료일자
--and case when 본부 = '0000000007' then 계약일자 else '1' end
-->= case when 본부 = '0000000007' then b.시작일자 else '1' end
--and case when 본부 = '0000000007' then 계약일자 else '1' end
--<= case when 본부 = '0000000007' then b.종료일자 else '1' end



  
-- 수수료금액 계산 ------------------------------------------------------------------------------------------
update a
   set a.지사장지급액 = 수수료계 * (지사장지급율/100),
       a.지점장지급액 = 수수료계 * (지점장지급율/100),
	   a.팀장지급액	  = 수수료계 * (팀장지급율/100),
	   a.FC지급액	  = 수수료계 * (FC지급율/100)
  from #증번별수수료 a
  where LEFT(a.보험사코드,4) = 'ISR1'
  and  isnull(FC지급율,0) <> 0   --FC지급율이 없어도 상위지급율이 존재할 수 있음(※2017.10.25 백성흠 추가) > 원복(기존 코인스넷 로직에 FC지급율이 NULL 인 경우 OV 발생안함)

update a
   set a.지사장지급액 = 수수료계 * (지사장지급율/100),
       a.지점장지급액 = 수수료계 * (지점장지급율/100),
	   a.팀장지급액	  = 수수료계 * (팀장지급율/100),
	   a.FC지급액	  = 수수료계 * (FC지급율/100)
  from #증번별수수료 a
  where LEFT(a.보험사코드,4) = 'ISR2'
   and  a.계약구분정보 NOT IN ('C13','CAR')
   and  isnull(FC지급율,0) <> 0  --FC지급율이 없어도 상위지급율이 존재할 수 있음(※2017.10.25 백성흠 추가)

update a
   set a.지사장지급액 = case when a.지사장지급기준 = '보험료' then 보험료 else 수수료계 end * (지사장지급율/100),
       a.지점장지급액 = case when a.지점장지급기준 = '보험료' then 보험료 else 수수료계 end * (지점장지급율/100),
	   a.팀장지급액	  = case when a.팀장지급기준 = '보험료' then 보험료 else 수수료계 end * (팀장지급율/100),
	   a.FC지급액	  = case when a.FC지급기준 = '보험료' then 보험료 else 수수료계 end * (FC지급율/100)
  from #증번별수수료 a
  where LEFT(a.보험사코드,4) = 'ISR2'
  and a.계약구분정보 IN ('C13','CAR')
  and  isnull(FC지급율,0) <> 0  --FC지급율이 없어도 상위지급율이 존재할 수 있음(※2017.10.25 백성흠 추가)

 
-------------------------------------------------------------------------------------------------------------

-- 수수료 금액 계산 종료 --------------------------------------------------------------------------------------------------------
-- 20181130 자동차는 계약일자가 >= 업적월 인 경우 초회, 그외 유지로 변경
select 증권번호, 보험사코드, 본부, 지사, 지점, 팀, 보험료, 0 AS 환산보험료, 납입회차, 원납입회차, 최종회차, case 계약구분정보 when 'C13' then '일반'
																									    when 'CAR' then '자동차'
																										else '장기' end AS 상품구분, 상품명, 
       case when 계약구분정보 = 'CAR' THEN 
				case when left(계약일자,6) >= @업적년월 
					then '초회수수료'
					else '유지수수료'
					end
			ELSE case when left(계약일자,6) = @업적년월 
	        then '초회수수료'
			else '유지수수료'
			end END  수수료명, 
			
	  'FC'		as 수수료구분, '지급' as 지급구분, FP코드 as 사원코드, FC지급액 as 지급액, FP코드 AS 수령사원코드, 계약일자
  into #FC수수료
  from #증번별수수료

  -- 팀장 추가 20171207
select 증권번호, 보험사코드, 본부, 지사, 지점, 팀, 보험료, 0 AS 환산보험료, 납입회차, 원납입회차, 최종회차, case 계약구분정보 when 'C13' then '일반'
																									    when 'CAR' then '자동차'
																										else '장기' end AS 상품구분, 상품명, 
       '지급수수료' as 수수료명, '팀장' as 수수료구분, '지급' as 지급구분, 팀장코드 as 사원코드, 팀장지급액-FC지급액 지급액, FP코드 AS 수령사원코드, 계약일자
  into #팀장수수료
  from #증번별수수료
 where 팀장지급액 <> 0

-- drop table #지점장수수료

select 증권번호, 보험사코드, 본부, 지사, 지점, 팀, 보험료, 0 AS 환산보험료, 납입회차, 원납입회차, 최종회차, case 계약구분정보 when 'C13' then '일반'
																									    when 'CAR' then '자동차'
																										else '장기' end AS 상품구분, 상품명, 
       '지급수수료' as 수수료명, '지점장' as 수수료구분, '지급' as 지급구분, 지점장코드 as 사원코드, 
	   case when FC지급액 > 0 and 팀장지급액 > 0 then 지점장지급액-팀장지급액   else 
	   case when FC지급액 > 0 and 팀장지급액 = 0 then 지점장지급액-FC지급액       else
	   case when FC지급액 < 0 and 팀장지급액 < 0 then 지점장지급액-팀장지급액   else 
	   case when FC지급액 < 0 and 팀장지급액 = 0 then 지점장지급액-FC지급액       else 0 
	   end end end end as 지급액,
		 FP코드 AS 수령사원코드, 계약일자
  into #지점장수수료
  from #증번별수수료
 where 지점장지급액 <> 0

 -- drop table #지사장수수료

select 증권번호, 보험사코드, 본부, 지사, 지점, 팀, 보험료, 0 AS 환산보험료, 납입회차, 원납입회차, 최종회차, case 계약구분정보 when 'C13' then '일반'
																									    when 'CAR' then '자동차'
																										else '장기' end AS 상품구분, 상품명, 
       '지급수수료' as 수수료명, '지사장' as 수수료구분, '지급' as 지급구분, 지사장코드 as 사원코드,
	   case when FC지급액 > 0 and 지점장지급액 > 0						then 지사장지급액-지점장지급액   else 
	   case when FC지급액 > 0 and 지점장지급액 = 0 and 팀장지급액 > 0	then 지사장지급액-팀장지급액     else
	   case when FC지급액 > 0 and 지점장지급액 = 0 and 팀장지급액 = 0	then 지사장지급액-FC지급액       else
	   case when FC지급액 < 0 and 지점장지급액 < 0						then 지사장지급액-지점장지급액   else 
	   case when FC지급액 < 0 and 지점장지급액 = 0 and 팀장지급액 < 0	then 지사장지급액-팀장지급액     else 
	   case when FC지급액 < 0 and 지점장지급액 = 0 and 팀장지급액 = 0	then 지사장지급액-FC지급액       else 0 
	   end end end end end end as 지급액, 
	   FP코드 AS 수령사원코드, 계약일자
  into #지사장수수료
  from #증번별수수료
  where 지사장지급율 <> 0

-- drop table #지급상세결과

select * into #지급상세결과 from #FC수수료
union all
select * from #팀장수수료
union all
select * from #지점장수수료
union all
select * from #지사장수수료

delete #지급상세결과 where 지사 = '0000000025'		--	select * from 점포마스터 where 과거조직코드 = '00118'

-- 알피 팀장까지 계산 ------------------------------------------------------------------------------------------------------------------------------------------------------------
insert #지급상세결과
select 증권번호, 보험사코드, 본부, 지사, 지점, 팀, 보험료, 0 AS 환산보험료, 납입회차, 원납입회차, 최종회차, case 계약구분정보 when 'C13' then '일반'
																									    when 'CAR' then '자동차'
																										else '장기' end AS 상품구분, 상품명, 
       '지급수수료' as 수수료명, '지사장' as 수수료구분, '지급' as 지급구분, 지사장코드 as 사원코드, 	   case when 지사장지급액 = 0 then 0
	   else case when 지점장지급액 <> 0 then 지사장지급액 - 지점장지급액
	        else case when 팀장지급액 <> 0 then 지사장지급액 - 팀장지급액 else 지사장지급액 - FC지급액
	   end end end as 지급액, FP코드 as 수령사원코드, 계약일자
  from #증번별수수료
 where 지사 = '0000000025'
union all
select 증권번호, 보험사코드, 본부, 지사, 지점, 팀, 보험료, 0 AS 환산보험료, 납입회차, 원납입회차, 최종회차, case 계약구분정보 when 'C13' then '일반'
																									    when 'CAR' then '자동차'
																										else '장기' end AS 상품구분, 상품명, 
       '지급수수료' as 수수료명, '지점장' as 수수료구분, '지급' as 지급구분, 지점장코드, 
	   case when 지점장지급액 = 0 then 0
	   else case when 팀장지급액 <> 0 then 지점장지급액-팀장지급액 else 지점장지급액-FC지급액
	   end end 지급액, FP코드, 계약일자
  from #증번별수수료
 where 지사 = '0000000025'
union all
select 증권번호, 보험사코드, 본부, 지사, 지점, 팀, 보험료, 0 AS 환산보험료, 납입회차, 원납입회차, 최종회차, case 계약구분정보 when 'C13' then '일반'
																									    when 'CAR' then '자동차'
																										else '장기' end AS 상품구분, 상품명, 
       '지급수수료' as 수수료명, '팀장' as 수수료구분, '지급' as 지급구분, 팀장코드 as 수령사원코드, 
	   case when 팀장지급액 = 0 or abs(팀장지급액) < abs(FC지급액) then 0 else 팀장지급액-FC지급액 end 지급액, FP코드, 계약일자
  from #증번별수수료
 where 지사 = '0000000025'
union all
select 증권번호, 보험사코드, 본부, 지사, 지점, 팀, 보험료, 0 AS 환산보험료, 납입회차, 원납입회차, 최종회차, case 계약구분정보 when 'C13' then '일반'
																									    when 'CAR' then '자동차'
																										else '장기' end AS 상품구분, 상품명, 
       (case when (계약일자 like Left(@업적년월,6)+'%') then '초회수수료' else '유지수수료' end) as 수수료명, 'FC'		as 수수료구분, '지급', FP코드, FC지급액, FP코드, 계약일자
  from #증번별수수료
 where 지사 = '0000000025'
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

update a
   set a.본부 = b.본부, a.지사 = b.지사, a.지점 = b.지점, a.팀 = ''
  from #지급상세결과 a, #사원 b
 where b.지사 = '0000000038'
   and a.수령사원코드 = b.사원코드

/*
delete x 
  from #지급상세결과 x, 
       (select 지점코드, 운영시작일자 from 지점 a (nolock)
	     where exists (select 'x' from 조직마스터 b where b.지사코드 = '00118' and b.지점코드 = a.지점코드)) y
 where x.지점코드 = y.지점코드
   and left(x.계약일자,6) < left(y.운영시작일자,6)
   and x.수령사원코드 in ('140551','140552','140553','140554','140555','140604','140751','140912','140810','140811','80806')
*/

-- select * from #증번별수수료 where 수령사원코드 in('160233','160312')



-- 코인스 지사 유치자수수료 계산 -------------------------------------------------------------------------------------------------------
delete a
from Pay_예외처리_수입 a
		inner join 사원마스터_시점별V b (nolock) on a.수금사원 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월 and b.본부 = '0000000007'	-- 전략파트 
		inner join F_ORG_TopDown(@점포코드) as c
					on b.직상점포코드 = c.점포코드
 where a.업적년월 = @업적년월 
   --and 본부코드 = '0000000007'		--전략파트
   --and 지사코드 = '0000000039'		--코인스
   and a.지급_공제항목 ='유치자수수료'
  -- and 수수료명 = '유치자수수료' -- 코인스지사 유치자수수료 예외처리 삭제

select 사원코드, sum(지급액) as 지급액, convert(varchar(15),'') as 유치사원코드, 0 as 유치수수료
  into #유치자결과
  from #지급상세결과
 where 본부 = '0000000007'
   --and 지사 = '0000000039'
 group by 사원코드

update a
   set a.유치사원코드 = isnull((select 도입자사원코드 from 사원마스터(nolock) where 사원코드 = a.사원코드),''),
       a.유치수수료	= isnull(a.지급액,0) * 0.03
  from #유치자결과 a
 where a.지급액 > 0

insert Pay_예외처리_수입
       (업적년월, 수금사원,예외처리구분,과표여부,기지급공제여부,원천세공제여부, 보험사코드, 증권번호, 본부코드, 지사코드, 지점코드, 팀코드,해당사원직접반영, 분담금반영여부,시책여부, 지급_공제항목, 지급액,공제액, 비고, 등록사원코드)
select @업적년월, 유치사원코드,'수수료', 'Y','N','N', '', '', isnull(b.본부,''), isnull(b.지사,''), isnull(b.지점,''), isnull(b.팀,''),
       'Y','Y','N', '유치자수수료', case when a.유치수수료 >= 0 then a.유치수수료 else 0 end,case when a.유치수수료 < 0 then a.유치수수료*-1 else 0 end,  
	   '코인스지사 3% ('+isnull((select 사원명 from 사원마스터(nolock) where 사원코드 = a.사원코드),'')+')', 'system'
  from #유치자결과 a, #사원 b
 where isnull(a.유치사원코드,'') <> ''
   and a.유치사원코드 = b.사원코드
   and a.유치수수료 <> 0



-----------------------------------------------------------------------------------------------------------------------------------
delete a
from 수수료상세_사원 a
		inner JOIN 사원마스터_시점별V B (NOLOCK) ON A.사원코드 = B.사원코드 AND @업적년월 BETWEEN B.시작년월 AND B.종료년월
		inner join F_ORG_TopDown(@점포코드) as c ON b.직상점포코드 = c.점포코드
where LEFT(a.업적년월,6) = @업적년월	--and 수수료집계구분 = '지급율' and 본부코드 = @본부코드

delete from #지급상세결과 where isnull(지급액,0) = 0
delete from #지급상세결과 where 사원코드 = '140231' and 수수료구분 = '지사장'

update #지급상세결과 set 상품구분 = case when 상품구분 in ('자동차','일반') then 상품구분 else '장기' end

insert 수수료상세_사원
       (업적년월, 사원코드, 본부코드, 지사코드, 지점코드, 팀코드, 수수료명, 보험사코드, 증권번호, 회차, 계산용납입회차, 실회차, 상품명, 상품종류,
        수수료구분,지급구분, 수수료집계구분, 납입보험료, 환산보험료, 지급율, 지급액, 기지급일, 마감구분, 수금사원코드, 등록사원코드, 비고, 등록일자)
select @업적년월, 사원코드, isnull(본부,'') 본부, isnull(지사,'') 지사, isnull(지점,'') 지점, isnull(팀,'') 팀, isnull(수수료명,'') 수수료명, 보험사코드, 증권번호, 최종회차, 납입회차, 원납입회차, max(상품명), max(상품구분), 
        수수료구분, 지급구분, '수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY @업적년월 ORDER BY @업적년월)) as 수수료집계구분, 보험료, 환산보험료, 0, sum(지급액), '', 'Y', 수령사원코드, @등록자,'',GETDATE()  
  from #지급상세결과 a
 where 사원코드 is not null
   and 본부 is not null
   and 증권번호 <> ''
 group by 수령사원코드, 본부, 지사, 지점, 팀, 수수료명, 보험사코드, 증권번호, 납입회차, 원납입회차, 최종회차,
        수수료구분, 지급구분, 보험료, 환산보험료, 사원코드

insert 수수료상세_사원
       (업적년월, 사원코드, 본부코드, 지사코드, 지점코드, 팀코드, 
	    수수료명, 보험사코드, 증권번호, 회차, 상품명,
        수수료구분, 지급구분, 
		수수료집계구분, 납입보험료, 환산보험료, 지급율, 
		지급액, 기지급일, 마감구분, 수금사원코드, 등록사원코드, 비고, 등록일자)
select @업적년월, 수금사원, isnull(본부코드,''), isnull(지사코드,''), isnull(지점코드,''), isnull(팀코드,''), 
       지급_공제항목, isnull(보험사코드,''), 일련번호, 0, '',
       case when 시책여부='Y' then '시책' else '예외처리' end ,
	   case when 과표여부='Y' then '과표' else '비과표' end, 
	   '지급율', 0, 0, 0, 
	   isnull(지급액,0)-isnull(공제액,0), '', 'Y', '', @등록자, 지급_공제항목+' / '+비고, getdate() 
  from Pay_예외처리_수입V a (NOLOCK)
		inner JOIN 사원마스터_시점별V B (NOLOCK) ON A.수금사원 = B.사원코드 AND @업적년월 BETWEEN B.시작년월 AND B.종료년월
		inner join F_ORG_TopDown(@점포코드) as c
						on b.직상점포코드 = c.점포코드
 where 업적년월 = @업적년월
   --and 본부코드 = @본부코드
   and a.수금사원 in (select 사원코드 from #지급_유지규정_표준_사원 group by 사원코드)
   --and 과표여부 = 'Y' 
   --and 원천세공제여부 <> 'Y'


--#####################################################################
--	분담금 (START)

insert 수수료상세_사원
       (업적년월, 사원코드, 본부코드, 지사코드, 지점코드, 팀코드, 
	    수수료명, 보험사코드, 증권번호, 회차, 상품명,
        수수료구분, 지급구분, 
		수수료집계구분, 납입보험료, 환산보험료, 지급율, 
		지급액, 기지급일, 마감구분, 수금사원코드, 등록사원코드, 비고, 등록일자)
select @업적년월, A.사원코드, isnull(B.본부,''), isnull(B.지사,''), isnull(B.지점,''), isnull(B.팀,''), 
	  '분담금','', RIGHT(ISNULL(B.본부,'00000'),5)+RIGHT(ISNULL(B.지사,'00000'),5)+RIGHT(ISNULL(B.지점,'00000'),5)+LEFT(A.업적년월 + A.사원코드 + CONVERT(VARCHAR(10),A.분담금총액) + '00000',20), 0, '',
       '예외처리',
	   '과표', 
	   '지급율', 0, 0, 0, 
	   -1 * isnull(분담금총액,0), '', 'Y', '', @등록자, '분담금 / '+ISNULL(비고,''), GETDATE() 
from Pay_지사분담금관리 A (NOLOCK)
	inner JOIN 사원마스터_시점별V B (NOLOCK) ON A.사원코드 = B.사원코드 AND @업적년월 BETWEEN B.시작년월 AND B.종료년월
	inner join F_ORG_TopDown(@점포코드) as c
					on b.직상점포코드 = c.점포코드
where A.업적년월 = @업적년월 
and A.분담금대상여부 ='T'
and A.분담금총액 <> 0
and ISNULL(A.사원코드,'') <> ''

--	분담금 (END)
--#####################################################################
