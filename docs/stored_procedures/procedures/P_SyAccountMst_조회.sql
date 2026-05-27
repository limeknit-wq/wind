CREATE PROC [dbo].[P_SyAccountMst_조회]
/*========================================================*/
-- 작성일	:	2009.08.17
-- 작성자	:	OH.J.S
-- 설명		:	계좌정보관리 화면의 리스트 조회
-- 변경이력	:	

-- SELECT * from 점포_계좌마스터
/*========================================================*/
 @CD_COMPANY		AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
Set NOCOUNT on

	SELECT	A.ACCOUNTNUM
	,		A.BANKNM
	,		A.DEPOSITOR
	,		A.OPENDT
	,		A.CLOSEDT
	,		A.BIGO
	,		A.YN_USE

	FROM	점포_계좌마스터 as A  
	;
                                                           
END

