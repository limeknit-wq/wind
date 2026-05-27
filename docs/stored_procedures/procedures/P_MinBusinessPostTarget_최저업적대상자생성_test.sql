
/*
 
  DESC : 최저업적대상자생성 로직
  Made by IC,Kim  2019.03.04

-- 1.  13차월 이하자, 13차월 초과자 가져오기..
-- exec P_MinBusinessPostTarget_최저업적대상자생성_test '201908' ,'admin'
*/
CREATE proc [dbo].[P_MinBusinessPostTarget_최저업적대상자생성_test]

@기준년월      varchar(6) = '',
@등록사원코드  varchar(10) = ''
as

 SET NOCOUNT ON;
 SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
		-- @시작일자 VARCHAR(8) =   CONVERT(VARCHAR(8),DATEADD(M,-2,@기준년월+'01'),112)
        --,@종료일자 VARCHAR(8) =   CONVERT(VARCHAR(8),DATEADD(M,1,@기준년월+'01')-1,112)
		@시작일자 VARCHAR(8) =   CONVERT(VARCHAR(8),DATEADD(M,-3,@기준년월+'01'),112)
        ,@종료일자 VARCHAR(8) =   CONVERT(VARCHAR(8),DATEADD(M,0,@기준년월+'01')-1,112)
		,@해촉예정일 varchar(8) = CONVERT(VARCHAR(6),DATEADD(M,+1,@기준년월+'01'),112) +'01' 

	SELECT  사원코드
			,사원명
			, 입사일자
			, 위촉일자
	        , DBO.UFN_GET_위촉차월수(A.사원코드, @기준년월+'01') AS 시점_위촉차월
			, CONVERT(INT,0) AS 최적업적대상건수
			, CONVERT(INT,0) AS 계약건수
			, CONVERT(NUMERIC(13,1),0) AS MIP
			, CONVERT(NUMERIC(5,1),0) AS 공유계약건수
			, CONVERT(NUMERIC(13,1),0) AS 공유MIP
			, convert(int,0) as 유예횟수
			, convert(varchar(1),'') as 신계약입력정지
 	INTO	#TMP_최저_대상자  -- DROP TABLE #TMP_최저_대상자
 	FROM	사원마스터V AS A 
	WHERE	( 재직구분 = '001'  or 해촉일자 > @기준년월+'01' )    -- 위촉자만.
	and     A.재직상세 not in ('103','104')
	AND		내근여부 NOT IN ('T') -- 내근제외
	and     직책 = 'FP'           -- 설계사만.(직급=>FP)
    
	-- 1.... 공유제외 계약...
	-- 월납환산 25000 원 미만건 제외.(비월납포함)
	-- 일시납 2,500,000 미만건 제외
	-- 본인계약 제외 (계약자 및 피보험자가 본인인경우 제외)
	-- 생보만 대상.
	
	
	  -- 1. 기본계약자료...
					SELECT	A.사원코드 , (AA.월납P) MIP, 1 계약건  
					       ,  case when 납입주기 = '일시납' then
						           case when 실보험료 < 2500000 then 0 else 1 end
							  else 
							       case when  AA.월납P < 25000 then 0 else 1 end 
							 end 계약대상여부 
				   into #tmp_기본계약  
					FROM	#TMP_최저_대상자 AS A 
					inner JOIN 계약마스터 AS AA 
					ON		AA.모집사원코드 = A.사원코드 
					AND		AA.계약일자 BETWEEN  @시작일자 AND @종료일자
					AND		AA.계약상태 IN ('C01')  -- 정상    
					and     본인계약정보 = 0  -- 1: 본인계약임.
					and     AA.보험사코드 like 'ISR1%'  -- 생보만
				 	inner join 수수료공유자 G(nolock) on AA.보험사코드 = G.보험사코드 
					        and AA.증권번호 = G.증권번호 
					 and G.공유율 = 100  

    
					select  사원코드, sum(계약대상여부) 계약대상여부, sum(계약건) 계약건, sum(MIP) Mip
					 into #tmp_계약기본집계
					  from #tmp_기본계약 					 
					group by 사원코드     
					 
				    update a set 계약건수 = 계약건, MIP=b.Mip, 최적업적대상건수=b.계약대상여부 
					 from	 #TMP_최저_대상자 a
					   inner join #tmp_계약기본집계 b on a.사원코드 = b.사원코드 


  /*
     select 보험사명, 상품명, 납입주기, 최종납입회차,최종납입월도,실보험료,월납P,월납환산P,보험사환산P_1차년도,MC_1차년도,계약자구분,계약자명,주피보험자명,모집사원코드,본인계약정보
	  from 계약마스터v 
	  where 계약일자 like '2018%'
	   and 납입주기 <> '월납'
*/

	-- 2. 공유계약건 처리  
	-- 본인배분율로, 월납환산 25000 미만건 제외. 
				   	
	            	SELECT	A.사원코드
							, CONVERT(NUMERIC(13,1), SUM(B.공유율 / 100)) AS 공유건
							, CONVERT(NUMERIC(13,1), SUM((C.원보험료 * (B.공유율/100)))) AS 공유MIP
					into #tmp_공유
					FROM	 #TMP_최저_대상자 AS A
					INNER JOIN
							수수료공유자 AS B
					ON		A.사원코드 = B.사원코드
					AND		B.공유율 < 100
					INNER JOIN 계약마스터 AS C
					ON		B.보험사코드 = C.보험사코드
					AND		B.증권번호 = C.증권번호 
					AND		C.계약일자 BETWEEN   @시작일자 AND @종료일자
					AND		C.계약상태 IN ('C01')  -- 정상
					and     C.보험사코드 like 'ISR1%'  -- 생보만
				/*	INNER JOIN --2019.04.25 김정기 추가 생보만 
							SY_HRCODE AS BB
					ON		C.보험사코드 = BB.CD_CODE 
					AND		BB.CL_CODE = 'IS01'
					AND		BB.YN_USE = 'T' 
					AND		BB.STR_RELATION2 = 'L' -- 생보만. 
					*/
					GROUP BY A.사원코드
            
			      update a
					    set 공유계약건수 = b.공유건, 공유MIP = b.공유MIP
				  from	 #TMP_최저_대상자 a
			     inner join  #tmp_공유 b on a.사원코드 = b.사원코드 

  -- 3. 활동중지대상자 제외.

   delete a  from #TMP_최저_대상자 a
     inner join (  
            select 사원코드 
			  from 사원_활동중지관리 
	          where convert(varchar(8),getdate(),112) between 활동중지시작일 and 활동중지종료일 
	 ) b on a.사원코드 = b.사원코드 

  -- 4.유예횟수  

	 update a
	    set 유예횟수 = b.유예횟수
	   from #TMP_최저_대상자 a
	   inner join (  
	        select 사원코드, count(*) 유예횟수 from 사원_최저업적대상
	         where 기준년월 < @기준년월
			   and 해촉유예 = 'Y'
	         group by 사원코드 ) b on a.사원코드 = b.사원코드

--   -- 신계약입력정지, 해촉유예
--		SELECT	A.사원코드
--				, B.입력정지상태
--		INTO	#TMP_신계약입력정지
--		FROM	 #TMP_최저_대상자 AS A
--		INNER JOIN
--				사원_신계약입력정지V AS B
--		ON		A.사원코드 = B.사원코드
--		WHERE	B.적용년월 = @기준년월
--    
--		UPDATE	A
--		SET		신계약입력정지 = B.입력정지상태
--		FROM	#TMP_최저_대상자 A
--		INNER JOIN
--				#TMP_신계약입력정지 B 
--		ON A.사원코드 = B.사원코드 
--
--		
--		select * from #TMP_최저_대상자
--		return;



    
  -- DELETE FROM 사원_최저업적대상 WHERE 기준년월 = @기준년월 

--  INSERT INTO 사원_최저업적대상(기준년월, 사원코드, 업적구분, 승인상태, 위촉차월, 업적건수, MIP, 신계약입력정지, 해촉유예,유예횟수,해촉예정일, 등록사원코드, 수정사원코드)
   SELECT	 @기준년월  
			, B.사원코드
			, '최저업적대상자' AS 업적구분
			, '01' AS 승인상태
			, A.시점_위촉차월 AS 위촉차월
			, A.공유계약건수+A.계약건수 AS 업적건수
			, A.공유MIP + A.MIP as MIP
			, A.신계약입력정지 AS 신계약입력정지
			, 'N' AS 해촉유예
			, A.유예횟수
			, @해촉예정일
			, @등록사원코드
			, @등록사원코드
	FROM	#TMP_최저_대상자 A
	INNER JOIN
			사원마스터V B
	ON		A.사원코드 = B.사원코드 
	WHERE  	B.위촉일자 <> ''
	AND		A.시점_위촉차월 > 3 
	and     A.최적업적대상건수 = 0 and  not (공유계약건수 >= 1 and 공유MIP >= 25000 )
	 
  SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

