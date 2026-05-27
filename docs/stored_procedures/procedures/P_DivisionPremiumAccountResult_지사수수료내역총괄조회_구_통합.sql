
/***************************************************************
-- 작성일	:	2016.08.23
-- 작성자	:	BSPARK
-- 설명		:	지사수수료 총괄내역 시점별 레포트 - 조회 (1.지사계, 2.회사계)

-- 변경이력	:	
-- 참고사항	: 

-- 순서

***************************************************************/

CREATE PROCEDURE [dbo].[P_DivisionPremiumAccountResult_지사수수료내역총괄조회_구_통합]
 @업적년월			AS	NVARCHAR(6)
,@점포코드			AS	NVARCHAR(10)
,@구분				AS  NVARCHAR(10)
AS  

SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON  

BEGIN

	 --####################################################################################
	 IF @업적년월 > '201612'
	 BEGIN
	       RAISERROR('업적년월 [2017.01] 이후 자료는 검색할 수 없습니다.',16,1);
		   RETURN;				
	 END
	 --####################################################################################

 
	IF @구분 = '지사'
		BEGIN
			EXEC [P_DivisionPremiumAccountResult_지사수수료내역총괄조회_구_지사계] @업적년월, @점포코드
		END
	ELSE IF @구분 = '회사'
		BEGIN
			EXEC [P_DivisionPremiumAccountResult_지사수수료내역총괄조회_구_회사계] @업적년월, @점포코드
		END

END
