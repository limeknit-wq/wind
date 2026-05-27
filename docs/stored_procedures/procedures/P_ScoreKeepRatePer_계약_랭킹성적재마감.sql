-- 성적 재마감처리..
-- exec P_ScoreKeepRatePer_계약_랭킹성적재마감 '201907'

create proc P_ScoreKeepRatePer_계약_랭킹성적재마감 
 @산출년월  varchar(6)
 as 
	 
  /**************************************************************************************************
	                계약_랭킹성적재마감 추출  (시작)
   ***************************************************************************************************/	
   
	DECLARE
		@산출전년월		VARCHAR(6)	= ''
		,@산출후년월	VARCHAR(6)	= ''
		,@마감아이디    int = 0



    --계약마감테이블 참조
	-------------------------------------------------------------------//시작	 
	SELECT @마감아이디 =   isnull((CASE WHEN 계약마감 = 'Y' THEN 마감아이디 ELSE 0 END),0)
	  FROM 마감마스터
	 WHERE 업적년월 =  @산출년월
	-------------------------------------------------------------------//끝

	   SELECT A.증권번호, A.보험사코드, ISNULL(SUM(C.공유율),0) AS 공유율합  --ShareRateReal
		INTO #계약공유율합
		FROM 계약마스터 A (NOLOCK)            
			 INNER JOIN 수수료공유자 C (NOLOCK) ON A.증권번호 = C.증권번호 AND A.보험사코드 = C.보험사코드 
	   WHERE ISNULL(A.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
	   GROUP BY A.증권번호, A.보험사코드  

	   -- 1. 월납, 비월납, 일시납
		select  C.사원코드, 
				A.보험사코드,     
				ISNULL(SUM(CASE WHEN A.보종코드 IN ('자차', '일반') THEN 0 
						  ELSE CASE WHEN A.납입주기 = '월납' AND (B.계약상태 = 'C01' AND B.계약상세상태 = '001') --C01+001:정상
							THEN ROUND(B.납입보험료 * (ISNULL(C.공유율,0) * 100 / R1.공유율합) / 100,0) 
						ELSE 0 
						END 
				  END), 0) AS 월납,
				ISNULL(SUM(CASE WHEN A.보종코드 IN ('자차', '일반') THEN 0 
						  ELSE CASE WHEN A.납입주기 NOT IN ('월납', '일시납') AND (B.계약상태 = 'C01' AND B.계약상세상태 = '001') --C01+001:정상
							THEN ROUND(B.납입보험료 * (ISNULL(C.공유율,0) * 100 / R1.공유율합) / 100,0) 
						ELSE 0 
						END 
					END), 0) AS 비월납,
				-- 비월납(일시납과 월납이 아닌것)          
				ISNULL(SUM(CASE WHEN A.보종코드 IN ('자차', '일반') THEN 0 
						  ELSE CASE WHEN A.납입주기 = '일시납' AND (B.계약상태 = 'C01' AND B.계약상세상태 = '001')  --C01+001:정상
							THEN ROUND(B.납입보험료 * (ISNULL(C.공유율,0) * 100 / R1.공유율합) / 100,0) 
						ELSE 0 
						END 
				  END), 0) AS 일시납 
		into #tmp_계약정보
		FROM  계약마스터 A WITH(NOLOCK)
				INNER JOIN 계약상태이력 B WITH(NOLOCK)
							 ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드  
				INNER JOIN 수수료공유자 C WITH(NOLOCK)
							 ON A.증권번호 = C.증권번호 AND A.보험사코드 = C.보험사코드 
				INNER JOIN #계약공유율합 AS R1 
						   ON A.증권번호 = R1.증권번호  AND A.보험사코드 = R1.보험사코드 
		  WHERE B.마감아이디 =  @마감아이디
			AND (B.회차 < 25 OR B.계약상태 = 'C05')  --C05 : 해지
			AND	A.계약상태 NOT IN ('C02', 'C04')    --C02 : 청약철회, C04 : 반송 제외
			AND ISNULL(A.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음		
			AND (A.계약일자 like @산출년월 +'%')
		 
		   GROUP BY C.사원코드, A.보험사코드  

	   
		-- 2.산출년월 자료 삭제
		   DELETE FROM 계약_랭킹성적재마감 WHERE 산출년월 =   @산출년월;
   
	    -- 3.결과 저장  
		   INSERT INTO 계약_랭킹성적재마감(산출년월, 사원코드, 보험사코드, 계약건수, MC, NMC, 월납P, 비월납, 일시납, 환수성적)
		    
			select @산출년월, a.사원코드, a.보험사코드, 신계약건수, MC, NMC, isnull(b.월납,0) as 월납P, isnull(b.비월납,0), isnull(b.일시납,0), isnull(환수성적,0) 환수성적 
			 FROM 계약_유지율_보험사별 a
			  left outer join #tmp_계약정보 b on a.사원코드 = b.사원코드 and a.보험사코드 = b.보험사코드 
			 WHERE 산출년월 =   @산출년월  
	 
  
  /**************************************************************************************************
	                계약_랭킹성적재마감 추출  (종료)
   ***************************************************************************************************/	
   