

CREATE PROC [dbo].[P_각레벨점포조회]
/*========================================================*/
-- 작성일	:	2016.09.22
-- 작성자	:	BSPARK
-- 설명		:	
-- 변경이력	:	
/*========================================================*/
  @구분         VARCHAR(6) = ''
AS


SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

BEGIN
	
	IF (@구분 = '' OR @구분 = '2')
		BEGIN
			--레벨2 본부
			SELECT	점포코드
			,		점포명
			FROM	점포마스터 (NOLOCK)
			WHERE	점포레벨 = '2'
			ORDER BY 순서1
			;
		END
	
	IF (@구분 = '' OR @구분 = '4')
		BEGIN
			--레벨4 지사
			SELECT	점포코드
			,		점포명
			FROM	점포마스터 (NOLOCK)
			WHERE	점포레벨 = '4'
			ORDER BY 순서1
			;
		END
	
	IF (@구분 = '' OR @구분 = '5')
		BEGIN
			--레벨5 지점
			SELECT	점포코드
			,		점포명
			FROM	점포마스터 (NOLOCK)
			WHERE	점포레벨 = '5'
			ORDER BY 순서1
			;
		END
	
	IF (@구분 = '' OR @구분 = '6')
		BEGIN
			--레벨6 팀
			SELECT	점포코드
			,		점포명
			FROM	점포마스터 (NOLOCK)
			WHERE	점포레벨 = '6'
			ORDER BY 순서1
			;
		END

END

