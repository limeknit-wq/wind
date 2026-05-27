

CREATE PROCEDURE [dbo].[P_OrgCmpPgm_대표이력저장]
/*========================================================*/
-- 작성일	:	2016.05.18
-- 작성자	:	
-- 설명		:	점포 대표이력 저장
-- 변경이력	:	
/*========================================================*/
 @MOD					AS	NVARCHAR(1)		=	'i'
,@점포코드				AS	NVARCHAR(10)	=	''
,@일련번호				AS	BIGINT			=	''
,@근무시작일자			AS	NVARCHAR(8)		=	''
,@근무종료일자			AS	NVARCHAR(8)		=	''
,@이력사항				AS	NVARCHAR(200)	=	''

,@등록사원코드			AS	NVARCHAR(10)	=	''
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON


	IF @MOD IN ('i','u')
	BEGIN
		UPDATE	점포_대표이력
		SET		근무시작일자	= @근무시작일자
		,		근무종료일자	= @근무종료일자
		,		이력사항		= @이력사항

		,		수정사원코드	= @등록사원코드
		,		수정일자		= GETDATE()
		WHERE	일련번호	= @일련번호
		;
	END

	IF @@ROWCOUNT = 0 -- 신규등록 ==============================================================================================================
	BEGIN
		INSERT INTO 점포_대표이력
				(	점포코드

				,	근무시작일자
				,	근무종료일자
				,	이력사항

				,	등록사원코드
				,	등록일자
				,	수정사원코드
				,	수정일자
				)
		VALUES	(	@점포코드

				,	@근무시작일자
				,	@근무종료일자
				,	@이력사항

				,	@등록사원코드
				,	GETDATE()
				,	@등록사원코드
				,	GETDATE()
				)
		;
	END

/*
	ELSE IF @MOD = 'D'
	BEGIN
		DELETE
		FROM	점포_대표이력
		WHERE	일련번호 = @일련번호
		;
	END
*/

END

