-- =============================================
-- Author:		오원준
-- Create date: 2020.07.30
-- Description:	<Description,,>
-- =============================================

CREATE PROCEDURE [dbo].[P_계약_항목별업로드_초기화]
	 @업로드번호 INT 
	,@작업일자   VARCHAR(8)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	
	UPDATE A
       SET 계약일자   = B.계약일자
         , 계약자명     = B.계약자  
         , 주피보험자명 = B.피보험자
		 , 상품명     = B.상품명     
		 , 원보험료   = B.납입보험료 
		 , 납입주기   = B.납입방법   
		 , 납기코드   = B.납입기간   
		 , 수금방법   = B.수금방법   
		 , 이체일자   = B.이체일자   
		 , 소멸일자   = B.소멸일자   
		 , 계약자주민번호   = B.생년월일 
		 , 비고       = B.비고 
		 , 최종납입회차 = 최종회차
		 , 최종납입월도 = 최종월도
		 , 최종납입일 = B.최종납입일
		 , 계약이관구분 = B.이관여부
		 , 전출일 = B.전출일
		 , 전입일 = B.전입일
    FROM   계약마스터 A
    INNER JOIN 
		   계약_항목별업로드_백업 B
	ON     A.보험사코드 = B.보험사코드 
	AND	   A.증권번호 = B.증권번호 
	WHERE  B.업로드번호 = @업로드번호
	AND	   B.작업일자 = @작업일자

	UPDATE A
	SET	   A.계약반영여부 = 'N'
	FROM   계약_항목별업로드 A
	WHERE  A.업로드번호 = @업로드번호
	AND	   A.작업일자   = @작업일자
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
