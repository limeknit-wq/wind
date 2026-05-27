
/*********************************************************************
-- 설명		:	지급수수료 정산 현황조회.
-- 작성일	:	2019.02.13
-- 작성자	:	B.S.H

-- 마감정보 테이블 :  select * from SY_마감관리_지사수수료_정산마감

-- EXEC P_CloseMasterPgm_P10_PayBonus_현황 'S','201906','','','','','','ADMIN',''
**********************************************************************/
CREATE PROC [dbo].[P_CloseMasterPgm_P10_PayBonus_현황_백업_20190712]
 @구분				  VARCHAR(1)   = 'S',
 @지급년월			  VARCHAR(6)   = '',
 @보험사코드		  VARCHAR(10)  = '',    --수수료코드
 @건별마감			  VARCHAR(1)   = '',	--A/B/C/D
 @건별마감_비고		  VARCHAR(500) = '',
 @수수료정산		  VARCHAR(1)   = '',	-- T/F
 @수수료정산_지사오픈 VARCHAR(1)   = '',	-- T/F
 @등록사원코드		  VARCHAR(10)  = '',
 @비고				  VARCHAR(500) = ''
AS
  SET NOCOUNT ON;
   
  DECLARE @업적년월 VARCHAR(6) = '';
  SET @업적년월 = CONVERT(VARCHAR(6),DATEADD(MM,-1,@지급년월+'01'),112);

  IF @구분 = 'S'-- 수수료항목별 마감조회
  BEGIN  
       --1.마감년월에 자료가 없으면 기본값 저장
       IF NOT EXISTS(SELECT 'X' FROM SY_마감관리_지사수수료_정산마감 WHERE 지급년월 = @지급년월 AND 마감구분 = '지급') 
	   BEGIN
	      --지급년월 <= 2019.05월 이전자료는 기본값으로 마감처리함.
          INSERT INTO SY_마감관리_지사수수료_정산마감(업적년월,지급년월,보험사코드,마감구분,건별마감,수수료정산,수수료정산_지사오픈,등록사원코드,등록일자,수정사원코드,수정일자)
	      SELECT @업적년월
		        ,@지급년월
				,CD_CODE     --마감항목코드
				,'지급'
				,(CASE WHEN @지급년월 <= '201905' THEN 'B' ELSE 'A' END) AS 건별마감
				,(CASE WHEN @지급년월 <= '201905' THEN 'T' ELSE 'F' END) AS 수수료정산_지사오픈
				,(CASE WHEN @지급년월 <= '201905' THEN 'T' ELSE 'F' END) AS 수수료정산
		        ,@등록사원코드
				,GETDATE()
				,@등록사원코드
				,GETDATE() 
		   FROM SY_HRCODE 
		  WHERE CL_CODE = 'IS900' 
		    AND CD_CODE <> '*' 
			AND LTRIM(RTRIM(STR_RELATION6)) = 'T'    --지급수수료계산/마감항목(중분류)
       END
       
	   --2.마감년월 자료 조회
	   --인사수수료는 관리자 승인(-> 마감) / 취소(-> 마감전) 반영됨.
      SELECT A.업적년월
	        ,A.지급년월
	        ,A.보험사코드 AS 수수료코드
			,A.마감구분
			,LTRIM(RTRIM(B.STR_RELATION2)) AS 수수료분류
	        ,(CASE WHEN (LTRIM(RTRIM(B.STR_RELATION7)) <> '') THEN LTRIM(RTRIM(B.STR_RELATION7)) ELSE B.NM_CODE END) AS 수수료명
			,건별마감
			,건별마감_비고
			,수수료정산
			,수수료정산_지사오픈
			,A.등록사원코드
			,C.사원명
			,A.등록일자
			,(CASE WHEN A.보험사코드 LIKE 'HR%' THEN 'Y' ELSE '' END) AS 수정불가여부  
	    FROM SY_마감관리_지사수수료_정산마감 A
	         LEFT OUTER JOIN SY_HRCODE B  (NOLOCK) ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS900' AND LTRIM(RTRIM(B.STR_RELATION6)) = 'T'    --지급수수료계산/마감항목(중분류)
	         LEFT OUTER JOIN 사원마스터 C (NOLOCK) ON A.등록사원코드 = C.사원코드 
	   WHERE A.지급년월 = @지급년월
	     AND A.마감구분 = '지급'  
       ORDER BY B.NO_SORT
  END
  ELSE IF @구분 = 'U'   -- 수정  
  BEGIN
       UPDATE A 
          SET  건별마감				= @건별마감
		      ,건별마감_비고		= @건별마감_비고
		      ,수수료정산			= @수수료정산
		      ,수수료정산_지사오픈	= @수수료정산_지사오픈
			  ,비고                 = @비고
		      ,수정사원코드			= @등록사원코드
		      ,수정일자				= GETDATE()
	    FROM SY_마감관리_지사수수료_정산마감 A
       WHERE 지급년월 = @지급년월
	     AND 보험사코드 = @보험사코드   --수수료코드 값임.
		 AND 마감구분 = '지급'    
  END
  
  /******************************************************************************************
                      관리자 승인/취소시 마감처리 (시작)
    1.구분값(H) : 인사수수료에서 수수료코드 관리자 [승인시 -> 마감/취소시 -> 마감전] 처리
  *******************************************************************************************/
  ELSE IF @구분 = 'H'
  BEGIN  
       --1.마감년월에 자료가 없으면 기본값 저장
       IF NOT EXISTS(SELECT 'X' FROM SY_마감관리_지사수수료_정산마감 WHERE 지급년월 = @지급년월 AND 마감구분 = '지급') 
	   BEGIN
	        --지급년월 <= 2019.05월 이전자료는 기본값으로 마감처리함.
            INSERT INTO SY_마감관리_지사수수료_정산마감(업적년월,지급년월,보험사코드,마감구분,건별마감,수수료정산,수수료정산_지사오픈,등록사원코드,등록일자,수정사원코드,수정일자)
	        SELECT @업적년월
		          ,@지급년월
		    	  ,CD_CODE     --마감항목코드
		    	  ,'지급'
		    	  ,(CASE WHEN @지급년월 <= '201905' THEN 'B' ELSE 'A' END) AS 건별마감
		    	  ,(CASE WHEN @지급년월 <= '201905' THEN 'T' ELSE 'F' END) AS 수수료정산_지사오픈
		    	  ,(CASE WHEN @지급년월 <= '201905' THEN 'T' 
				         WHEN CD_CODE = @보험사코드 THEN 'T'   --수수료코드값임.
				         ELSE 'F' END) AS 수수료정산
		          ,@등록사원코드
		    	  ,GETDATE()
		    	  ,@등록사원코드
		    	  ,GETDATE() 
		     FROM SY_HRCODE 
		    WHERE CL_CODE = 'IS900' 
		      AND CD_CODE <> '*' 
		      AND LTRIM(RTRIM(STR_RELATION6)) = 'T'    --지급수수료계산/마감항목(중분류)
       END
       BEGIN
            UPDATE A 
               SET  수수료정산   = @수수료정산
		           ,수정사원코드 = @등록사원코드
		           ,수정일자	 = GETDATE()
	          FROM SY_마감관리_지사수수료_정산마감 A
             WHERE 지급년월   = @지급년월
	           AND 보험사코드 = @보험사코드   --수수료코드 값임.
	          AND 마감구분 = '지급'    
       END
  END
  /******************************************************************************************
                      관리자 승인/취소시 마감처리 (끝)
  *******************************************************************************************/
