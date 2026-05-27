
/***************************************************************
-- 작성일	:	2016.08.23
-- 작성자	:	BSPARK
-- 설명		:	지사수수료 총괄내역 시점별 레포트 - 조회 (1.지사계, 2.회사계)

-- 변경이력	:	
-- 참고사항	: 

-- 순서

***************************************************************/

CREATE PROCEDURE [dbo].[P_DivisionPremiumAccountResult_지사수수료내역총괄조회_통합]
 @업적년월			AS	NVARCHAR(6)
,@점포코드			AS	NVARCHAR(10)
,@구분				AS  NVARCHAR(10)
AS  

SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON  

DECLARE 
   @점포레벨	AS	NVARCHAR(10) = '0'

BEGIN

	 --####################################################################################
	 --IF EXISTS(	SELECT	'1'
	--			FROM	SY_마감관리_지사수수료_정산마감
	--			WHERE	업적년월 = @업적년월
	--			AND		수수료정산_지사오픈 = 'F'
	--			AND		업적년월 > '201612'
	 --)
	 --BEGIN
	--			RAISERROR('수수료 원장 업로드가 마감되지 않았습니다. 조회 할 수 없습니다.', 16, -1);
	--			RETURN;
	 --END
	 --####################################################################################

    SELECT @점포레벨 = 점포레벨 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = @점포코드;
  
	IF @구분 = '지사'
		BEGIN
			EXEC [P_DivisionPremiumAccountResult_지사수수료내역총괄조회_지사계] @업적년월, @점포코드, @점포레벨;
		END
	ELSE IF @구분 = '회사'
		BEGIN
			EXEC [P_DivisionPremiumAccountResult_지사수수료내역총괄조회_회사계] @업적년월, @점포코드
		END

END
