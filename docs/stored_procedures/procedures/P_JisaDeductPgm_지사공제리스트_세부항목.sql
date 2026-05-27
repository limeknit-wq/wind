/*
  지사공제 항목별집계,  기타공제1,기타공제2
  select * from 지사공제_기타공제_항목관리 
  작성일 : 2016.04.05
  작업자 : IC,kim
   

  EXEC P_JisaDeductPgm_지사공제리스트_세부항목 '201701','지사간대체공제(기타2)','0000000590'
   
 */ 
CREATE proc [dbo].[P_JisaDeductPgm_지사공제리스트_세부항목]
  @업적년월     nvarchar(6)  = '',
  @공제항목명   nvarchar(50) = '',
  @점포코드     nvarchar(10) = ''
as
 set nocount on

 declare @공제_항목코드    varchar(10)='',
         @업적년월_선지급  varchar(6) 
    

	-- 1. 공제항목명으로 공제_항목코드 추출	
	if (@공제항목명 like '%(기타2)%' ) 

	        select  @공제_항목코드 = 공제_상세코드 from 지사공제_기타공제_항목관리 
			 where  사용여부 ='T' 
			   and  공제_항목코드 not in ('*')
			   and  공제_상세코드 not in ('*')
			   and  공제항목명 = replace(@공제항목명,'(기타2)','')
			   and  공제구분 = '기타공제2'
			    
    else 
		select @공제_항목코드 = 공제_항목코드 from 지사공제_기타공제_항목관리 
		 where  사용여부 ='T' 
		   and  공제_항목코드 not in ('*')
		   and  공제_상세코드 in ('*')
		   and  공제항목명 = @공제항목명
		    
	    
    -- select * from 지사공제_기타공제내역_상세 where 업적년월 ='201702' and 공제_항목코드 = @공제_항목코드
 
     -- if (@공제항목명 like '%기타2%') begin
	    
	 --	select * from 지사공제_기타공제내역_상세 where 업적년월 ='201701'
	 
	 -- select DISTINCT 항목구분 from 지사공제_기타공제2 where 업적년월='201701' and 점포코드 ='0000000590'

	 set @공제항목명 = replace(@공제항목명,'(기타2)','')


	  if @공제항목명 in ('지사간대체공제') 

	      SELECT	 a.점포명 as 본점명,a.점포명, ETC.항목구분, ETC.업적년월,c.공제항목명, 
		             ETC.일련번호, ETC.점포코드, ETC.입력구분, ETC.회차, '세후' AS 공제구분, ETC.공제금액, ETC.공제내용 AS 비고, ETC.상태 
		 	FROM	지사공제_기타공제2 ETC	
					INNER JOIN	지사공제_기타공제_항목관리	c	ON c.공제_대분류코드 = 'D' AND c.공제_항목코드 = 'D001' AND c.공제_상세코드 <> '*' AND ETC.항목구분 = c.공제_상세코드
					INNER JOIN	점포마스터 a	ON ETC.점포코드 = a.점포코드
											
			WHERE	ETC.업적년월 =   @업적년월
			  AND	ETC.항목구분 =   @공제_항목코드 
			  AND   ETC.점포코드 =   @점포코드 
			 
      
     if @공제항목명 in ('선지급') begin

	        SET @업적년월_선지급 = convert(varchar(6),dateadd(m,1,@업적년월+'01'),112) 
			
			SELECT     '' as 본점명, B.점포명, '선지급공제' 공제항목명, @업적년월 as 업적년월, '세후' as 공제구분, A.금월공제액 as 공제금액, 
			           A.관리번호 + ' ' + isnull(A.비고,'') as 비고  		
			-- C.차입기준일, C.관리번호, A.점포코드, B.점포명, C.차입원금, A.차입상환일, A.상환, A.이자, A.금월공제액, A.비고, A.상태 
			FROM		지사공제_선지급상환등록_이자 A	INNER JOIN F_ORG_TopDown(@점포코드)	B	ON A.점포코드 = B.점포코드
														INNER JOIN 지사공제_선지급등록		C	ON A.관리번호 = C.관리번호 
														
			WHERE		A.차입상환일 LIKE @업적년월_선지급+'%' 
			 AND		A.점포코드 = @점포코드 
			ORDER BY	B.순서3
			 

         end

     if @공제항목명 in ('추가공제') 

	      SELECT '' as 본점명,a.점포명,	ETC.항목구분, ETC.업적년월, ETC.점포코드,  ETC.입력구분, ETC.회차,'세후' as 공제구분, ETC.공제금액, ETC.공제내용 비고, c.공제항목명  --, ETC.비고 
			FROM	지사공제_기타공제2 ETC	
					INNER JOIN	지사공제_기타공제_항목관리	c	ON c.공제_대분류코드 = 'D' AND c.공제_항목코드 = 'D002' AND c.공제_상세코드 <> '*' AND ETC.항목구분 = c.공제_상세코드
					INNER JOIN	F_ORG_TopDown(@점포코드)	a	ON ETC.점포코드 = a.점포코드
											
			WHERE	ETC.업적년월 = @업적년월 
			  and   ETC.점포코드 = @점포코드 


     if @공제항목명 in ('상조용품')

			select a.*,b.점포명 as 본점명  from (
				select  '상조용품' 공제항목명, a.업적년월
						,(case when b.지점합산여부 = 'T' then b.직할점포코드 else b.점포코드 end) 직할점포코드
						,b.점포코드,b.점포명
						,공제대상금액 as 공제금액, '세전' 공제구분
						,받는사원명 +' / '+ 신청일자 + ' / '+장소 as 비고 
					from 지사공제_기타공제1_상조용품 a
						  left outer join 점포마스터 b on b.점포코드 = a.지점 
					   where a.업적년월 =  @업적년월
						 and b.본부 not in ('0000000010')
				 		 -- and a.지점 = @점포코드
						 and b.직할점포코드 = @점포코드 
			  ) a
			  left outer join 점포마스터 b on a.직할점포코드 = b.점포코드 
			 
     if @공제항목명 in ('증권파일')

		   select a.*,b.점포명 as 본점명  from (
				  select '기타공제1' 구분,'증권파일' 공제항목명,b.점포명,a.업적년월,
						 (case when b.지점합산여부 = 'T' then b.직할점포코드 else b.점포코드 end) 직할점포코드,a.지점 as 점포코드, 
						 'B002' 공제코드,isnull(적립금사용액,0) as 공제금액 , c.사원명 +' / '+ a.적요 as 비고, '세전' 공제구분
					 from 지사공제_기타공제1_증권파일 a
					 left outer join 점포마스터 b on b.점포코드 = a.지점 
					 inner join 사원마스터 c on a.구매사원코드 = c.사원코드 
				   where a.업적년월 =  @업적년월
					 --and a.지점     =  @점포코드 
					 and b.직할점포코드 = @점포코드 
					 and b.본부 not in ('0000000010')
			 ) a
			  left outer join 점포마스터 b on a.직할점포코드 = b.점포코드 
     
	  if @공제항목명 in ('화재보험')

		   select a.*,b.점포명 as 본점명  from (
				 select '기타공제1' 구분,'화재보험' 공제항목명, b.점포명 ,  '세전' 공제구분,a.업적년월,
						 (case when b.지점합산여부 = 'T' then b.직할점포코드 else b.점포코드 end) 직할점포코드,a.지점 as 점포코드, 
						 'B003' 공제코드,isnull(보험료공제액,0) as 공제금액 , '증권번호: '+a.증권번호 as 비고
				-- select *
					from 지사공제_기타공제1_화재보험 a
					left outer join 점포마스터 b on b.점포코드 = a.지점 
				   where a.업적년월 =  @업적년월
					 -- and a.지점 = @점포코드 
					 and b.직할점포코드 = @점포코드 
					 and b.본부 not in ('0000000010')
			  ) a
			  left outer join 점포마스터 b on a.직할점포코드 = b.점포코드 

     /*
     if @공제항목명 in ('문자서비스') begin
				SELECT	D.점포명 as  본점명, C.지점명 as 점포명	, '문자서비스' as 공제항목명,@업적년월 as 업적년월
				,		사원명 + ' (건수:'+	convert(varchar(4),총성공건수) +')' as 비고
				--,		S성공	AS SMS건수
				--,		M성공	AS MMS건수
				,		S성공 * 12 + M성공 * 30		AS 공제금액, '세전' 공제구분
				--into #tmp_SMS
				FROM	(
						SELECT	사원코드
						,		SUM(성공건수)		AS 총성공건수	
						,		SUM(S성공) S성공
						,		SUM(M성공) M성공
						FROM	(
								SELECT	사원코드
								,		성공건수
								,		CASE WHEN 구분 = 'S' THEN 성공건수 ELSE 0 END S성공
								,		CASE WHEN 구분 = 'M' THEN 성공건수 ELSE 0 END M성공
								FROM	(
										SELECT  'S'					AS 구분
										,		A.TR_ETC1			AS 사원코드
										,		1 성공건수
										FROM	dbo.SC_LOG A
										WHERE	CONVERT(VARCHAR(6),A.TR_SENDDATE,112) =  @업적년월
										AND		TR_RSLTSTAT = '06'
										UNION ALL
										SELECT  'M'				AS 구분
										,		A.ETC1			AS 사원코드
										,		1 성공건수
										FROM	dbo.MMS_LOG A
										WHERE	CONVERT(VARCHAR(6),A.REQDATE,112) =  @업적년월
										AND		STATUS = '3'
								)  T1
						) T2
						GROUP BY 사원코드
				) T3
				LEFT OUTER JOIN 사원마스터_시점별v B ON T3.사원코드 = B.사원코드 and @업적년월 between B.시작년월 and B.종료년월
				LEFT OUTER JOIN 점포마스터_시점별v C ON B.점포코드 = C.점포코드 and @업적년월 between C.시작년월 and C.종료년월 
				left outer join 점포마스터 D on C.직할점포코드 = D.점포코드 			 
				where C.직할점포코드 = @점포코드
				order by C.순서3 
	  end
      */

	  if @공제항목명 in ('FP이행보증보험')
	   
	   
			  select a.송금월 as 업적년월, c.점포명 as 본점명, b.점포명 as 점포명, '이행보증보험' 공제항목명, '세전' as 공제구분,
			         isnull(보험료,0)  공제금액, HU.사원명+'('+직책+')  '+ dbo.UFN_GET_NMCODE('IS85', a.가입방식) as 비고 
				 from 사원_FP입보관리 a
				 LEFT OUTER JOIN 사원마스터v	HU	ON	a.사원코드 = HU.사원코드
				 --left outer join 점포마스터_시점별v b on a.소속지점코드 = HU.점포코드 and @업적년월 between b.시작년월 and b.종료년월
				 left outer join 점포마스터_시점별v b on b.점포코드  = HU.점포코드 and @업적년월 between b.시작년월 and b.종료년월
			     left outer join 점포마스터 c on b.직할점포코드 = c.점포코드 
				where a.송금월   =  @업적년월
				  and a.송금상태 = 'T'
				  and a.가입방식 = 'A'
				  AND a.심사상태 = 'S02'	 
				  and b.본부 not in ('0000000010')
				  and b.직할점포코드 = @점포코드
			   
			    

	 if @공제항목명 in ('약속어음공증료') 
	  
		  select a.송금월 as 업적년월, c.점포명 as 본점명, b.점포명 as 점포명, '약속어음공증료' 공제항목명, '세전' as 공제구분,
		         isnull(보험료,0)  공제금액, HU.사원명+'('+직책+')  '+ dbo.UFN_GET_NMCODE('IS85', a.가입방식)+ ' '+비고1 as 비고 
		     from 사원_FP입보관리 a
			 LEFT OUTER JOIN 사원마스터v	HU	ON	a.사원코드 = HU.사원코드
			 left outer join 점포마스터_시점별v b on b.점포코드 = HU.점포코드 and @업적년월 between b.시작년월 and b.종료년월
			 left outer join 점포마스터 c on b.직할점포코드 = c.점포코드 
			where a.송금월 =   @업적년월
			  and a.송금상태 = 'T'
			  and a.가입방식 = 'B'
			  and a.심사상태 = 'S02' 
			  and b.본부 not in ('0000000010')
              and b.직할점포코드 =   @점포코드 
	 else
		  select c.점포명 as 본점명,b.공제항목명, d.점포명 as 점포명,a.업적년월, case when a.공제구분='1' then '세전' else '세후' end 공제구분, a.공제금액 , a.비고
			from 지사공제_기타공제내역_상세 a
				inner join 지사공제_기타공제_항목관리 b on a.공제_항목코드 = b.공제_항목코드 and b.공제_상세코드 = '*' 
				inner join F_ORG_TopDown(@점포코드) c on a.직상점포코드 = c.점포코드  
				left outer join 점포마스터 d on a.점포코드 = d.점포코드 
			where a.업적년월 = @업적년월 
			  and a.공제_항목코드 = @공제_항목코드
		    order by d.순서3 
	    

