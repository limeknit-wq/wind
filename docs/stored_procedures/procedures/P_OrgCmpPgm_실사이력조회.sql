

CREATE PROCEDURE [dbo].[P_OrgCmpPgm_실사이력조회]
/*========================================================*/
-- 작성일	:	2016.06.13
-- 작성자	:
-- 설명		:	실사 이력 조회
-- 변경이력	:	
-- EXEC P_OrgCmpPgm_실사이력조회 '0000000012', ''
/*========================================================*/
@MOD					AS  NVARCHAR(20)
,@점포코드				AS	NVARCHAR(10)	=	''
,@주소					AS	NVARCHAR(200)	=	''

AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	IF @MOD = 'OrgCmpPgm_CheckDept'
	BEGIN
		SELECT 
			A.점포코드, 
			A.일련번호, 
			A.점검자, 
			A.기타점검자, 
			A.실사시작일, 
			A.실사종료일, 
			A.점검방법, 
			A.점검내용, 
			A.우편번호, 
			A.주소, 
			A.등록사원코드, 
			A.등록일자, 
			A.수정사원코드, 
			A.수정일자
		FROM 점포_실사이력 A
		INNER JOIN 
		(SELECT 점포코드,점포명
		 FROM F_ORG_TopDown_현시점(@점포코드)  
		 WHERE 회사코드 IS NOT NULL) B
		ON		A.점포코드 = B.점포코드
		AND		(LEN(@주소)=0 OR 주소 LIKE '%'+@주소+'%')
	END

	IF @MOD = 'OrgCmpPgm'
	BEGIN
		SELECT 
			A.점포코드, 
			A.일련번호, 
			A.점검자, 
			A.기타점검자, 
			A.실사시작일, 
			A.실사종료일, 
			A.점검방법, 
			A.점검내용, 
			A.우편번호, 
			A.주소, 
			A.등록사원코드, 
			A.등록일자, 
			A.수정사원코드, 
			A.수정일자
		FROM		점포_실사이력 A
					,점포마스터	B
		WHERE		A.점포코드 = B.점포코드
		AND		A.점포코드 = @점포코드
		AND		(LEN(@주소)=0 OR A.주소 LIKE '%'+@주소+'%')
	END
	
	
END

