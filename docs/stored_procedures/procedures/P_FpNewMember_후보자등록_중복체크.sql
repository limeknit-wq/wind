-- =============================================
-- Author:		김정기
-- Create date: 2019.10.14
-- Description:	후보자등록_중복체크

-- exec P_FpNewMember_후보자등록_중복체크 'P','010','0000','9999',''

-- exec P_FpNewMember_후보자등록_중복체크 'P','010','2222','4512',''

-- exec P_FpNewMember_후보자등록_중복체크 'E','','','',undefined

-- exec P_FpNewMember_후보자등록_중복체크 'E','','','','d@d'

-- =============================================
CREATE PROCEDURE [dbo].[P_FpNewMember_후보자등록_중복체크]
	@구분			VARCHAR(10) = ''
	,@휴대폰1		VARCHAR(4) = ''
	,@휴대폰2		VARCHAR(4) = ''
	,@휴대폰3		VARCHAR(4) = ''
	,@이메일		VARCHAR(100) = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
		@MSG	VARCHAR(500) = ''

	/*******************************************************************************
	****************************1. 휴대폰 체크**************************************
	********************************************************************************/
	IF @구분 = 'P' -- Phone
	BEGIN
		
		SELECT   MAX(휴대폰1+휴대폰2+휴대폰3) AS 휴대폰
				,CASE WHEN COUNT('*') > 0 THEN 'Y' ELSE 'N' END AS 휴대폰중복유무
		FROM 	사원마스터 (NOLOCK)
		WHERE	휴대폰1+휴대폰2+휴대폰3 = (@휴대폰1+@휴대폰2+@휴대폰3)
		AND		(재직구분 = '100' OR 재직구분 = '001')

	END

	/*******************************************************************************
	****************************2. 이메일 체크**************************************
	********************************************************************************/
	IF @구분 = 'E' -- E-Mail
	BEGIN
		
		SELECT   MAX(이메일) AS 이메일
				,CASE WHEN COUNT('*') > 0 THEN 'Y' ELSE 'N' END AS 이메일중복유무
		FROM 	사원마스터 (NOLOCK)
		WHERE	이메일 = @이메일
		

	END	
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
