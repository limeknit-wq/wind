

CREATE PROCEDURE [dbo].[P_BranchHaveOfficeMachineMgt_저장]
/*========================================================*/
-- 작성일	:	2016.06.02
-- 작성자	:	
-- 설명		:	전산기기 보유등록 - 저장
-- 변경이력	:	
/*========================================================*/
 @MOD				AS	NVARCHAR(1)		=	'u'
,@지점코드			AS	NVARCHAR(10)
,@보험사코드		AS	NVARCHAR(10)
,@전산기기코드		AS	NVARCHAR(10)
,@일련번호			AS	BIGINT

,@전산기기관리번호	AS	NVARCHAR(20)	=	''
,@설치일자			AS	NVARCHAR(8)		=	''
,@반납일자			AS	NVARCHAR(8)		=	''
,@비고				AS	NVARCHAR(50)	=	''

,@수정사원코드		AS	NVARCHAR(10)
AS 
 
BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	IF @MOD IN ('i','u')
	BEGIN
		UPDATE	점포_전산기기
		SET		전산기기관리번호	= @전산기기관리번호
		,		설치일자			= @설치일자
		,		반납일자			= @반납일자
		,		비고				= @비고
		
		,		수정사원코드		= @수정사원코드
		,		수정일자			= GETDATE()
		WHERE	일련번호			= @일련번호
		;
	END

	IF @@ROWCOUNT = 0 -- 신규등록 ==============================================================================================================
	BEGIN
		INSERT INTO 점포_전산기기
				(	점포코드
				,	보험사코드
				,	전산기기코드

				,	전산기기관리번호
				,	설치일자
				,	반납일자
				,	비고
				
				,	등록사원코드
				,	등록일자
				,	수정사원코드
				,	수정일자
				)
		VALUES	(	@지점코드
				,	@보험사코드
				,	@전산기기코드

				,	@전산기기관리번호
				,	@설치일자
				,	@반납일자
				,	@비고

				,	@수정사원코드
				,	GETDATE()
				,	@수정사원코드
				,	GETDATE()
				)
		;
	END
/*
	ELSE IF  @MOD = 'D' 
	BEGIN
		DELETE
		FROM	OG_OFFICE_MACHINE
		WHERE	SEQNO = @SEQNO
		;
	END
*/

END

