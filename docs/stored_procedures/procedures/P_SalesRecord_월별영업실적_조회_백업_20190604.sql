




-- MIP = 월납P  ,  3월납P/3 , 6,  연납P/12, 일시납P * commission Rate
-- MC = 성적
-- 비월납, 일시납 => 보험료를 넣어준다.


-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-18
-- Description: 월별영업실적 조회

-- exec P_SalesRecord_월별영업실적_조회_백업_20190604 '0000000001','201902','A','',''
-- ==================================================
CREATE PROCEDURE [dbo].[P_SalesRecord_월별영업실적_조회_백업_20190604]
@점포코드				AS VARCHAR(10)
,@조회년월				AS VARCHAR(6)
,@마감기준				AS VARCHAR(1)
,@사원코드				AS VARCHAR(10)=''
,@사원명				AS VARCHAR(40)=''

AS
BEGIN
	

	SET NOCOUNT ON;

	set @점포코드 = isnull(@점포코드,'')

		BEGIN	
		 
		      -- 집계대상자만 가지고 작업

			  -- drop table #tmp_업적현황_마스터
			  create table #tmp_업적현황_마스터( 
			  사원코드        varchar(10) not null,
			  사원명          varchar(50) null,
			  직상점포코드    varchar(10) null,
			  재적대상여부    varchar(1) null,
			  가동재적여부    varchar(1) null,
			  업적대상여부    varchar(1) null
			  )


  
			  insert into #tmp_업적현황_마스터( 사원코드, 사원명, 직상점포코드,재적대상여부, 가동재적여부, 업적대상여부 ) 
			  select  사원코드, 사원명, 직상점포코드, 재적대상여부, 가동재적여부, 업적대상여부 
				from dbo.F_재적기준(@점포코드,@조회년월) a
	   

			-- 신계약 건수, MIP, MC 집계 (현재 시점 계약상태로 집계)
			SELECT	SH.사원코드 AS 모집인사원코드
					,SH.보험사코드
					,G.보종코드
					,(CASE WHEN LEFT(SH.보험사코드, 4) = 'ISR1' THEN 'L' ELSE 'N' END) AS 생손보구분
					,G.납입주기 AS 납입방법
					,SUM((CASE WHEN (G.계약상태 = 'C01' AND G.계약상세상태 = '001') THEN (1 * (SH.공유율 / 100.0)) ELSE 0 END)) AS 건수
					,ISNULL(SUM((CASE	WHEN (G.계약상태 = 'C01' AND G.계약상세상태 = '001')
										THEN
											ROUND((H.납입보험료) * (SH.공유율 / 100), 0)
										ELSE
											0
										END)), 0) AS 납입보험료
					,ISNULL(SUM((CASE	WHEN (G.계약상태 = 'C01' AND G.계약상세상태 = '001')
										THEN
											ROUND((CASE	G.납입주기	WHEN '월납' THEN H.납입보험료
																	WHEN '2월납'	THEN FLOOR(H.납입보험료 / 2)
																	WHEN '3월납'	THEN FLOOR(H.납입보험료 / 3)
																	WHEN '4월납'	THEN FLOOR(H.납입보험료 / 4)
																	WHEN '6월납'	THEN FLOOR(H.납입보험료 / 6)
																	WHEN '8월납'	THEN FLOOR(H.납입보험료 / 8)
																	WHEN '36회납'	THEN FLOOR(H.납입보험료 / 36)
																	WHEN '연납'		THEN FLOOR(H.납입보험료 / 12)
																	WHEN '년납'		THEN FLOOR(H.납입보험료 / 12)
																	WHEN '일시납'	THEN FLOOR(H.납입보험료 / 100)
																	ELSE 0 END) * (SH.공유율 / 100), 0)
										ELSE
											0
										END)), 0) AS MIP
					,ISNULL(SUM((CASE WHEN (G.계약상태 = 'C01' AND G.계약상세상태 = '001') THEN ROUND((H.MC_1차년도 * (SH.공유율 / 100)), 0) ELSE 0 END)), 0) AS MC
			INTO	#TMP_신계약
			FROM	계약마스터 AS G
			INNER JOIN
					수수료공유자 AS SH
			ON		G.보험사코드 = SH.보험사코드
			AND		G.증권번호 = SH.증권번호
			INNER JOIN
					계약상태이력 AS H
			ON		G.보험사코드 = H.보험사코드
			AND		G.증권번호 = H.증권번호
			AND		H.일련번호 = (
									SELECT	MAX(H2.일련번호)
									FROM	계약상태이력 AS H2
									WHERE	H2.보험사코드 = H.보험사코드
									AND		H2.증권번호 = H.증권번호
									AND		H2.계약상태 <> 'C11'
								)
			WHERE	LEFT(G.계약일자, 6) = @조회년월
			AND		G.계약상태 NOT IN ('C02', 'C04')
			AND		ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
			GROUP BY SH.사원코드, SH.보험사코드, G.보종코드, G.납입주기


			--전체 집계
			/*
			select 
				ORG.본부 			, ORG.본부명				, ORG.지점			, ORG.지점명				, ORG.팀
				, ORG.팀명	, a.사원코드 	, HU.사원명   , ORG.순서3, 99 순서4
				--Metlife,	보험사코드(ISR112) : Metlife
				, sum(case when a.보험사코드 = 'ISR112'											then ((1*공유율) /100)			       else 0 end	) met_건수		
				, sum(case when a.보험사코드 = 'ISR112'											then (MC_1차년도 * ((1*공유율) /100))  else 0 end	) met_MC
				, sum(case when a.보험사코드 = 'ISR112' and a.납입방법='월납'					then (월납P * ((1*공유율) /100))	   else 0 end	) met_MIP
				, sum(case when a.보험사코드 = 'ISR112' and a.납입방법 not in ('월납','일시납') then (원보험료 * ((1*공유율) /100))	   else 0 end	) met_비월납
				, sum(case when a.보험사코드 = 'ISR112' and a.납입방법='일시납'					then (원보험료 * ((1*공유율) /100))	   else 0 end	) met_일시납

				--타생보, STR_RELATION2(L:생보, N:손보)
				, sum(case when a.보험사코드 <> 'ISR112' and a.보험사코드 like 'ISR1%'											then ((1*공유율) /100)			        else 0 end ) 타생보_건수
				, sum(case when a.보험사코드 <> 'ISR112' and a.보험사코드 like 'ISR1%'											then (MC_1차년도 * ((1*공유율) /100))	else 0 end ) 타생보_MC
				, sum(case when a.보험사코드 <> 'ISR112' and a.보험사코드 like 'ISR1%' and a.납입방법='월납'					then (월납P * ((1*공유율) /100))		else 0 end ) 타생보_MIP
				, sum(case when a.보험사코드 <> 'ISR112' and a.보험사코드 like 'ISR1%' and a.납입방법 not in ('월납','일시납')	then (원보험료 * ((1*공유율) /100))		else 0 end ) 타생보_비월납
				, sum(case when a.보험사코드 <> 'ISR112' and a.보험사코드 like 'ISR1%' and a.납입방법='일시납'					then (원보험료 * ((1*공유율) /100))	    else 0 end ) 타생보_일시납
	  
				--생보 합계, STR_RELATION2(L:생보, N:손보)
				, sum(case when a.보험사코드 like 'ISR1%'											then ((1*공유율) /100)			     else 0 end ) 생보_건수 
				, sum(case when a.보험사코드 like 'ISR1%'											then (MC_1차년도 * ((1*공유율) /100)) else 0 end ) 생보_MC 
				, sum(case when a.보험사코드 like 'ISR1%' and a.납입방법='월납'					    then (월납P * ((1*공유율) /100))		 else 0 end ) 생보_MIP 
				, sum(case when a.보험사코드 like 'ISR1%' and a.납입방법 not in ('월납','일시납')	then (원보험료 * ((1*공유율) /100))	 else 0 end ) 생보_비월납
				, sum(case when a.보험사코드 like 'ISR1%' and a.납입방법='일시납'					then (원보험료 * ((1*공유율) /100))	 else 0 end ) 생보_일시납 
	  
				--손보 합계, STR_RELATION2(L:생보, N:손보)
				, sum(case when a.보험사코드 like 'ISR2%'                                          and 보종코드 not in ('자차')	then ((1*공유율) /100)			     else 0 end ) 손보_건수 
				, sum(case when a.보험사코드 like 'ISR2%' and a.납입방법='월납'	                   and 보종코드 not in ('자차')	then (월납P *    ((1*공유율) /100))	 else 0 end ) 손보_MIP
				, sum(case when a.보험사코드 like 'ISR2%' and a.납입방법 not in ('월납','일시납')  and 보종코드 not in ('자차')	then (원보험료 * ((1*공유율) /100))	 else 0 end ) 손보_비월납
				, sum(case when a.보험사코드 like 'ISR2%' and a.납입방법='일시납'				   and 보종코드 not in ('자차')	then (원보험료 * ((1*공유율) /100))  else 0 end ) 손보_일시납

                -- 자동차 합계 보종 : 자차
				, sum(case when a.보험사코드 like 'ISR2%'  and 보종코드  in ('자차')	then ((1*공유율) /100)			      else 0 end ) 자동차_건수  
				, sum(case when a.보험사코드 like 'ISR2%'  and 보종코드  in ('자차')	then (원보험료 * ((1*공유율) /100))   else 0 end ) 자동차_보험료
			 
		 	 into #tmp_결과_전체   -- drop table 	#tmp_결과_전체
 
		 	from 신계약마스터2v a  --where 원보험료 <> 실납입보험료
			*/
			SELECT	ORG.본부
					,ORG.본부명
					,ORG.지점
					,ORG.지점명
					,ORG.팀
					,ORG.팀명
					,A.모집인사원코드 AS 사원코드
					,HU.사원명
					,ORG.순서3
					,99 AS 순서4
					--METLIFE,	보험사코드(ISR112) : METLIFE
					,SUM(CASE WHEN A.보험사코드 = 'ISR112'																			THEN A.건수			ELSE 0 END) AS MET_건수		
					,SUM(CASE WHEN A.보험사코드 = 'ISR112'																			THEN A.MC			ELSE 0 END) AS MET_MC
					,SUM(CASE WHEN A.보험사코드 = 'ISR112' AND A.납입방법 = '월납'													THEN A.MIP			ELSE 0 END) AS MET_MIP
					,SUM(CASE WHEN A.보험사코드 = 'ISR112' AND A.납입방법 NOT IN ('월납','일시납')									THEN A.납입보험료	ELSE 0 END) AS MET_비월납
					,SUM(CASE WHEN A.보험사코드 = 'ISR112' AND A.납입방법 = '일시납'												THEN A.납입보험료	ELSE 0 END) AS MET_일시납

					--타생보, STR_RELATION2(L:생보, N:손보)
					,SUM(CASE WHEN A.보험사코드 <> 'ISR112' AND A.보험사코드 LIKE 'ISR1%'											THEN A.건수			ELSE 0 END) AS 타생보_건수
					,SUM(CASE WHEN A.보험사코드 <> 'ISR112' AND A.보험사코드 LIKE 'ISR1%'											THEN A.MC			ELSE 0 END) AS 타생보_MC
					,SUM(CASE WHEN A.보험사코드 <> 'ISR112' AND A.보험사코드 LIKE 'ISR1%' AND A.납입방법 = '월납'					THEN A.MIP			ELSE 0 END) AS 타생보_MIP
					,SUM(CASE WHEN A.보험사코드 <> 'ISR112' AND A.보험사코드 LIKE 'ISR1%' AND A.납입방법 NOT IN ('월납','일시납')	THEN A.납입보험료	ELSE 0 END) AS 타생보_비월납
					,SUM(CASE WHEN A.보험사코드 <> 'ISR112' AND A.보험사코드 LIKE 'ISR1%' AND A.납입방법 = '일시납'					THEN A.납입보험료	ELSE 0 END) AS 타생보_일시납
	  
					--생보 합계, STR_RELATION2(L:생보, N:손보)
					,SUM(CASE WHEN A.보험사코드 LIKE 'ISR1%'																		THEN A.건수			ELSE 0 END) AS 생보_건수 
					,SUM(CASE WHEN A.보험사코드 LIKE 'ISR1%'																		THEN A.MC			ELSE 0 END) AS 생보_MC 
					,SUM(CASE WHEN A.보험사코드 LIKE 'ISR1%' AND A.납입방법 = '월납'												THEN A.MIP			ELSE 0 END) AS 생보_MIP 
					,SUM(CASE WHEN A.보험사코드 LIKE 'ISR1%' AND A.납입방법 NOT IN ('월납','일시납')								THEN A.납입보험료	ELSE 0 END) AS 생보_비월납
					,SUM(CASE WHEN A.보험사코드 LIKE 'ISR1%' AND A.납입방법 = '일시납'												THEN A.납입보험료	ELSE 0 END) AS 생보_일시납 
	  
					--손보 합계, STR_RELATION2(L:생보, N:손보)
					,SUM(CASE WHEN A.보험사코드 LIKE 'ISR2%' AND 보종코드 NOT IN ('자차')											THEN A.건수			ELSE 0 END) AS 손보_건수 
					,SUM(CASE WHEN A.보험사코드 LIKE 'ISR2%' AND A.납입방법 = '월납' AND 보종코드 NOT IN ('자차')					THEN A.MIP			ELSE 0 END) AS 손보_MIP
					,SUM(CASE WHEN A.보험사코드 LIKE 'ISR2%' AND A.납입방법 NOT IN ('월납','일시납') AND 보종코드 NOT IN ('자차')	THEN A.납입보험료	ELSE 0 END) AS 손보_비월납
					,SUM(CASE WHEN A.보험사코드 LIKE 'ISR2%' AND A.납입방법 = '일시납' AND 보종코드 NOT IN ('자차')					THEN A.납입보험료	ELSE 0 END) AS 손보_일시납

					-- 자동차 합계 보종 : 자차
					,SUM(CASE WHEN A.보험사코드 LIKE 'ISR2%' AND A.보종코드 IN ('자차')												THEN A.건수			ELSE 0 END) AS 자동차_건수  
					,SUM(CASE WHEN A.보험사코드 LIKE 'ISR2%' AND A.보종코드 IN ('자차')												THEN A.납입보험료	ELSE 0 END) AS 자동차_보험료
			INTO	#tmp_결과_전체   -- DROP TABLE 	#TMP_결과_전체
		 	FROM	#TMP_신계약 AS A
			INNER JOIN
					#tmp_업적현황_마스터 AS hu
			ON		A.모집인사원코드 = hu.사원코드 
			INNER JOIN
					F_ORG_TopDown(@점포코드) AS ORG
			ON		hu.직상점포코드	= ORG.점포코드

			/*
				--inner join SY_HRCODE s1(nolock)				ON a.보험사코드		= s1.CD_CODE	and s1.CL_CODE='IS01'	--IS01(원수사, ISR112:메트라이프생명,그외는 타생보)
				-- LEFT OUTER JOIN 사원마스터V hu				ON a.사원코드	= hu.사원코드
			where left(계약일자,6) =   @조회년월
			  and 접수상태 = '접수' /* case 
			  					when @마감기준 = 'A' then '접수'	--마감기준(월마감)
			  					when @마감기준 = 'S' then '정산'	--마감기준(정산마감)
			  				 end */
			--  and a.모집인사원코드 like ISNULL(@사원코드,'') + '%'
			*/
			GROUP BY ORG.본부, ORG.본부명, ORG.지점	, ORG.지점명, ORG.팀,ORG.팀명, A.모집인사원코드, HU.사원명, ORG.순서3
			ORDER BY ORG.순서3
			 
			-- select * from #tmp_결과_전체 where 지점 ='0000000689'
			 

			-- 0. 회사전체   -- drop table #회사
			select 
				' 전체 ' 본부명, ''  지점명, '' 팀명, '' 사원명, '' 사원코드,   '' 점포코드, CONVERT(NUMERIC(18, 0), 0) 순서3,
				   0 순서4					

				--Metlife
				, sum(met_건수) met_건수
				, sum(met_MC) met_MC
				, sum(met_MIP) met_MIP
				, sum(met_비월납) met_비월납
				, sum(met_일시납) met_일시납

				--타생보
				, sum(타생보_건수) 타생보_건수
				, sum(타생보_MC) 타생보_MC
				, sum(타생보_MIP) 타생보_MIP
				, sum(타생보_비월납) 타생보_비월납
				, sum(타생보_일시납) 타생보_일시납
	  
				--생보 합계
				, sum(생보_건수) 생보_건수
				, sum(생보_MC)  생보_MC
				, sum(생보_MIP)  생보_MIP
				, sum(생보_비월납) 생보_비월납
				, sum(생보_일시납) 생보_일시납
	  
				--손보 합계
				, sum(손보_건수) 손보_건수 
				, sum(손보_MIP)	손보_MIP
				, sum(손보_비월납) 손보_비월납
				, sum(손보_일시납) 손보_일시납

               -- 자동차 합계
			    , sum(자동차_건수)   자동차_건수
				, sum(자동차_보험료) 자동차_보험료
		    into #회사	
			from #tmp_결과_전체
			
			
			-- 1. 본부
		  select 
				본부명, ''  지점명, '' 팀명, '' 사원명, '' 사원코드,   본부 점포코드, CONVERT(NUMERIC(18, 0), 0) 순서3,
				   1 순서4					

				--Metlife
				, sum(met_건수) met_건수
				, sum(met_MC) met_MC
				, sum(met_MIP) met_MIP
				, sum(met_비월납) met_비월납
				, sum(met_일시납) met_일시납

				--타생보
				, sum(타생보_건수) 타생보_건수
				, sum(타생보_MC) 타생보_MC
				, sum(타생보_MIP) 타생보_MIP
				, sum(타생보_비월납) 타생보_비월납
				, sum(타생보_일시납) 타생보_일시납
	  
				--생보 합계
				, sum(생보_건수) 생보_건수
				, sum(생보_MC)  생보_MC
				, sum(생보_MIP)  생보_MIP
				, sum(생보_비월납) 생보_비월납
				, sum(생보_일시납) 생보_일시납
	  
				--손보 합계
				, sum(손보_건수) 손보_건수 
				, sum(손보_MIP)	손보_MIP
				, sum(손보_비월납) 손보_비월납
				, sum(손보_일시납) 손보_일시납

				-- 자동차 합계
			    , sum(자동차_건수)   자동차_건수
				, sum(자동차_보험료) 자동차_보험료
			into #본부	
			from #tmp_결과_전체
			group by 본부, 본부명
			  
			   --  순서 UPDATE
	      	UPDATE	A
		       SET	순서3 = B.순서3
		      FROM	#본부 AS A
		      INNER JOIN 점포마스터 AS B ON	A.점포코드 = B.점포코드	


			-- 2. 지점  -- drop table  #지점
			select
				본부명, 지점명, '' 팀명, '' 사원명, '' 사원코드, 지점 점포코드, CONVERT(NUMERIC(18, 0), 0) 순서3,
				   2 순서4					

				--Metlife
				, sum(met_건수) met_건수
				, sum(met_MC) met_MC
				, sum(met_MIP) met_MIP
				, sum(met_비월납) met_비월납
				, sum(met_일시납) met_일시납

				--타생보
				, sum(타생보_건수) 타생보_건수
				, sum(타생보_MC) 타생보_MC
				, sum(타생보_MIP) 타생보_MIP
				, sum(타생보_비월납) 타생보_비월납
				, sum(타생보_일시납) 타생보_일시납
	  
				--생보 합계
				, sum(생보_건수) 생보_건수
				, sum(생보_MC)  생보_MC
				, sum(생보_MIP)  생보_MIP
				, sum(생보_비월납) 생보_비월납
				, sum(생보_일시납) 생보_일시납
	  
				--손보 합계
				, sum(손보_건수) 손보_건수 
				, sum(손보_MIP)	손보_MIP
				, sum(손보_비월납) 손보_비월납
				, sum(손보_일시납) 손보_일시납

                -- 자동차 합계
			    , sum(자동차_건수)   자동차_건수
				, sum(자동차_보험료) 자동차_보험료
			into #지점	
			from #tmp_결과_전체 
			where 지점 <> ''
			group by  본부명,지점명, 지점 
			 
			 --  순서 UPDATE
	      	UPDATE	A
		       SET	순서3 = B.순서3
		      FROM	#지점 AS A
		      INNER JOIN 점포마스터 AS B ON	A.점포코드 = B.점포코드



			-- 3. 팀  -- drop table  #팀
		    select
				본부명, 지점명, 팀명, '' 사원명, '' 사원코드,   팀 점포코드, CONVERT(NUMERIC(18, 0), 0) 순서3,
				   3 순서4					

				--Metlife
				, sum(met_건수) met_건수
				, sum(met_MC) met_MC
				, sum(met_MIP) met_MIP
				, sum(met_비월납) met_비월납
				, sum(met_일시납) met_일시납

				--타생보
				, sum(타생보_건수) 타생보_건수
				, sum(타생보_MC) 타생보_MC
				, sum(타생보_MIP) 타생보_MIP
				, sum(타생보_비월납) 타생보_비월납
				, sum(타생보_일시납) 타생보_일시납
	  
				--생보 합계
				, sum(생보_건수) 생보_건수
				, sum(생보_MC)  생보_MC
				, sum(생보_MIP)  생보_MIP
				, sum(생보_비월납) 생보_비월납
				, sum(생보_일시납) 생보_일시납
	  
				--손보 합계
				, sum(손보_건수) 손보_건수 
				, sum(손보_MIP)	손보_MIP
				, sum(손보_비월납) 손보_비월납
				, sum(손보_일시납) 손보_일시납
              
			    -- 자동차 합계
			    , sum(자동차_건수)   자동차_건수
				, sum(자동차_보험료) 자동차_보험료
			into #팀	
			from #tmp_결과_전체 
			where 팀 <> ''
			 group by  본부명,지점명, 팀명, 팀
			  
			-- select * from #팀

			-- 팀 순서 UPDATE
	      	UPDATE	A
		       SET	순서3 = B.순서3
		      FROM	#팀 AS A
		      INNER JOIN 점포마스터 AS B ON	A.점포코드 = B.점포코드

			-- 4. FP  -- drop table  #FP
		    select
				본부명, 지점명, 팀명, 사원명, 사원코드,   팀 점포코드, CONVERT(NUMERIC(18, 0), 0) 순서3,
				   4 순서4					

				--Metlife
				, sum(met_건수) met_건수
				, sum(met_MC) met_MC
				, sum(met_MIP) met_MIP
				, sum(met_비월납) met_비월납
				, sum(met_일시납) met_일시납

				--타생보
				, sum(타생보_건수) 타생보_건수
				, sum(타생보_MC) 타생보_MC
				, sum(타생보_MIP) 타생보_MIP
				, sum(타생보_비월납) 타생보_비월납
				, sum(타생보_일시납) 타생보_일시납
	  
				--생보 합계
				, sum(생보_건수) 생보_건수
				, sum(생보_MC)  생보_MC
				, sum(생보_MIP)  생보_MIP
				, sum(생보_비월납) 생보_비월납
				, sum(생보_일시납) 생보_일시납
	  
				--손보 합계
				, sum(손보_건수) 손보_건수 
				, sum(손보_MIP)	손보_MIP
				, sum(손보_비월납) 손보_비월납
				, sum(손보_일시납) 손보_일시납

				 -- 자동차 합계
			    , sum(자동차_건수)   자동차_건수
				, sum(자동차_보험료) 자동차_보험료
			into #FP	
			from #tmp_결과_전체 
			where 팀 <> ''
			 group by  본부명,지점명, 팀명, 팀, 사원명, 사원코드 
			  
			-- select * from #FP

			-- 팀 순서 UPDATE
	      	UPDATE	A
		       SET	순서3 = B.순서3
		      FROM	#FP AS A
		      INNER JOIN 점포마스터 AS B ON	A.점포코드 = B.점포코드


			--result
			SELECT	* ,'1' AS sup_본부, '1' AS sup_지점, '1' AS sup_팀
			FROM	(
						SELECT	*
						FROM	#본부
						UNION ALL
						SELECT	*
						FROM	#지점
						UNION ALL
						SELECT	*
						FROM	#팀
						UNION ALL
						SELECT	*
						FROM	#FP
						UNION ALL
						SELECT	*	
						FROM	#회사  
					) AS AA

			ORDER BY 순서3, 순서4	--순서4 로 조회기준(본부별,지점별,Mento별,Fp별) 처리
		END
	
    --월별영업실적 조회 ------------------------------//끝
END



