-- =============================================
-- Author:		오원준
-- Create date: 2020.07.28
-- Description:	<Description,,>
-- select * from 계약_항목별업로드 where 업로드번호 = 56'
-- 2021.11.08 : 필드추가 => 이관여부, 전출일, 전입일
/*
 alter table 계약마스터
  add 전출일 varchar(8) null 
 alter table 계약마스터
  add 전입일 varchar(8) null
  */ 

 -- =============================================

CREATE PROCEDURE [dbo].[P_계약_항목별업로드]
	@업로드번호   VARCHAR(200)
	,@작업일자	   VARCHAR(8)
	,@등록사원코드 VARCHAR(10)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @n업로드번호 INT

	SET @n업로드번호 = CONVERT(INT,@업로드번호)
	
	------- TEMP 테이블 생성 ----------
	SELECT  A.업로드번호,A.작업일자,A.보험사코드,A.증권번호,A.계약일자,A.계약자,A.피보험자,A.상품명,A.납입보험료,A.납입방법,A.납입기간,A.수금방법,A.이체일자
			,A.소멸일자,A.생년월일,A.비고,A.최종회차,A.최종월도,A.최종납입일, A.이관여부, A.전출일, A.전입일, A.계약반영여부
			,A.보험사상품코드, A.환산보험료, A.이차년환산, A.삼차년환산
	INTO	#업로드데이터
	FROM	계약_항목별업로드 A
	INNER JOIN
			계약마스터 B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	WHERE	업로드번호 = @업로드번호
	AND	    작업일자   = @작업일자

	------- 백업데이터 ----------
	INSERT INTO 계약_항목별업로드_백업(
				업로드번호,작업일자,보험사코드,증권번호,계약일자,계약자,피보험자,상품명,납입보험료,납입방법,납입기간,수금방법,이체일자,소멸일자
				,생년월일,비고,최종회차,최종월도,최종납입일,이관여부, 전출일, 전입일,등록사원코드
				,보험사상품코드, 환산보험료, 이차년환산, 삼차년환산
			)
	SELECT		@n업로드번호,@작업일자,A.보험사코드,A.증권번호,A.계약일자,A.계약자명,A.주피보험자명,A.상품명,A.원보험료,A.납입주기,A.납기코드,A.수금방법,A.이체일자,A.소멸일자
				,A.계약자주민번호,A.비고,A.최종납입회차,LEFT(A.최종납입월도,6),A.최종납입일, A.계약이관구분, A.전출일, A.전입일, @등록사원코드
				,A.보험사상품코드, A.환산P_1차년도, A.환산P_2차년도, A.환산P_3차년도
	FROM    계약마스터 A
	INNER JOIN
			#업로드데이터  B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호   = B.증권번호

	------- 계약마스터 UPDATE ----------
	UPDATE A
       SET A.계약일자       = CASE WHEN ISNULL(B.계약일자, '')     = '' THEN A.계약일자
	                                  ELSE	
	                                     ( case when B.계약일자 = '공란' then '' else  B.계약일자   END ) 
									  END
         , A.계약자명       = CASE WHEN ISNULL(B.계약자, '')       = '' THEN A.계약자명 
									  ELSE	
	                                     ( case when B.계약자  = '공란' then '' else  B.계약자   END ) 
									  END
         , A.주피보험자명   = CASE WHEN ISNULL(B.피보험자, '')     = '' THEN A.주피보험자명
									  ELSE	
	                                     ( case when B.피보험자 = '공란' then '' else  B.피보험자   END ) 
									  END
		 , A.상품명         = CASE WHEN ISNULL(B.상품명, '')       = '' THEN A.상품명   
									  ELSE	
	                                     ( case when B.상품명 = '공란' then '' else  B.상품명   END ) 
									  END
		 , A.원보험료       = CASE WHEN ISNULL(B.납입보험료, 0)    = 0  OR B.납입보험료= 0     THEN A.원보험료  
								      ELSE	
	                                     ( case when CONVERT(VARCHAR(10),B.납입보험료) = '공란' then 0 else  B.납입보험료   END ) 
									  END
		 , A.납입주기       = CASE WHEN ISNULL(B.납입방법, '')     = '' THEN A.납입주기 
									  ELSE	
	                                     ( case when B.납입방법 = '공란' then '' else  B.납입방법   END ) 
									  END	
		 , A.납기코드       = CASE WHEN ISNULL(B.납입기간, '')     = '' THEN A.납기코드  
		                              ELSE	
	                                     ( case when B.납입기간 = '공란' then '' else  B.납입기간   END ) 
									  END 
		 , A.수금방법       = CASE WHEN ISNULL(B.수금방법, '')     = '' THEN A.수금방법 
		                              ELSE	
	                                     ( case when B.수금방법 = '공란' then '' else  B.수금방법   END ) 
									  END
		 , A.이체일자       = CASE WHEN ISNULL(B.이체일자, '')     = '' THEN A.이체일자  
		                              ELSE	
	                                     ( case when B.이체일자 = '공란' then '' else  B.이체일자   END ) 
									  END
		 , A.소멸일자       = CASE WHEN ISNULL(B.소멸일자, '')     = '' THEN A.소멸일자 
		                              ELSE	
	                                     ( case when B.소멸일자 = '공란' then '' else  B.소멸일자   END ) 
									  END
		 , A.계약자주민번호 = CASE WHEN ISNULL(B.생년월일, '')     = '' THEN A.계약자주민번호  
		                              ELSE	
	                                     ( case when B.생년월일 = '공란' then '' else  B.생년월일   END ) 
									  END  
		 , A.최종납입회차   = CASE WHEN ISNULL(B.최종회차, '')     = '' THEN A.최종납입회차   
		                              ELSE	
	                                     ( case when CONVERT(VARCHAR(10),B.최종회차) = '공란' then 0 else  B.최종회차   END ) 
									  END
		 , A.최종납입월도   = CASE WHEN ISNULL(B.최종월도, '')     = '' THEN A.최종납입월도  
		                              ELSE	
	                                     ( case when B.최종월도 = '공란' then '' else  B.최종월도   END ) 
									  END
		 , A.최종납입일     = CASE WHEN ISNULL(B.최종납입일, '')   = '' THEN A.최종납입일   
		                              ELSE	
	                                     ( case when B.최종납입일 = '공란' then '' else  B.최종납입일   END ) 
									  END
		 , A.비고           = CASE WHEN ISNULL(B.비고, '')         = '' THEN A.비고     
		                              ELSE	
	                                     ( case when B.비고 = '공란' then '' else  B.비고   END ) 
									  END	 
		 , A.계약이관구분   = CASE WHEN ISNULL(B.이관여부, '')         = '' THEN A.계약이관구분     
		                              ELSE	
	                                     ( case when B.이관여부 = '공란' then '' else  B.이관여부   END ) 
									  END	 
		 , A.전출일           = CASE WHEN ISNULL(B.전출일, '')         = '' THEN A.전출일     
		                              ELSE	
	                                     ( case when B.전출일 = '공란' then '' else  B.전출일   END ) 
									  END	 
		 , A.전입일           = CASE WHEN ISNULL(B.전입일, '')         = '' THEN A.전입일     
		                              ELSE	
	                                     ( case when B.전입일 = '공란' then '' else  B.전입일   END ) 
									  END	 
		 , A.보험사상품코드           = CASE WHEN ISNULL(B.보험사상품코드, '')         = '' THEN A.보험사상품코드     
		                              ELSE	
	                                     ( case when B.보험사상품코드 = '공란' then '' else  B.보험사상품코드   END ) 
									  END	 
		 , A.환산P_1차년도       = CASE WHEN ISNULL(B.환산보험료, 0)    = 0  OR B.환산보험료= 0     THEN A.환산P_1차년도  
								      ELSE	
	                                     ( case when CONVERT(VARCHAR(10),B.환산보험료) = '공란' then 0 else  B.환산보험료   END ) 
									  END
		 , A.환산P_2차년도       = CASE WHEN ISNULL(B.이차년환산, 0)    = 0  OR B.이차년환산= 0     THEN A.환산P_2차년도  
								      ELSE	
	                                     ( case when CONVERT(VARCHAR(10),B.이차년환산) = '공란' then 0 else  B.이차년환산   END ) 
									  END
		 , A.환산P_3차년도       = CASE WHEN ISNULL(B.삼차년환산, 0)    = 0  OR B.삼차년환산= 0     THEN A.환산P_3차년도  
								      ELSE	
	                                     ( case when CONVERT(VARCHAR(10),B.삼차년환산) = '공란' then 0 else  B.삼차년환산   END ) 
									  END
    FROM	계약마스터 A
    INNER JOIN #업로드데이터 B(NOLOCK) 
	ON		A.보험사코드 = B.보험사코드 
	AND		A.증권번호   = B.증권번호 
	AND		B.업로드번호 = @업로드번호
	AND		B.작업일자   = @작업일자

	------- 계약반영여부 UPDATE ----------
	UPDATE A
	SET	   A.계약반영여부 = 'Y'
	FROM   계약_항목별업로드 A
	INNER JOIN
		   #업로드데이터 B
	ON	   A.업로드번호 = B.업로드번호
	AND	   A.작업일자	= B.작업일자
	AND	   A.증권번호   = B.증권번호
	AND	   A.보험사코드 = B.보험사코드

	UPDATE A
	SET	   A.계약반영여부 = 'N'
	FROM   계약_항목별업로드 A
	WHERE  A.업로드번호 = @업로드번호
	AND	   A.작업일자	= @작업일자
	AND    A.계약반영여부 IS NULL  

	DROP TABLE #업로드데이터
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
