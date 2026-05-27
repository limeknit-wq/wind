-- =============================================
-- Author:		김진영
-- Create date: 2020.01.03
-- Description:	후보자등록  - 승인처리
-- SELECT * FROM 사원_전출입관리 WHERE 일련번호 =18
-- 	P_FpNewMember_입사신청서_승인 17,'20200103','M431752','02','','A',NULL,NULL,NULL,'admin','Y','test','20200110',NULL,NULL,'Y','Y','N','N','Y'
-- =============================================
CREATE PROCEDURE [dbo].[P_PersonnelChange_전출입승인관리_승인]
	@신청구분			varchar(2)		= ''    -- 재직구분 (영업사원 / 임직원)
	, @직상점포코드		varchar(10)		= ''    -- 상위조직코드
	, @사업단승인일자	varchar(8)		= ''    -- 개편년월.
	, @본사승인일자		varchar(8)		= ''    -- 개편년월.
	, @개편사유			varchar(50)		= ''    -- 개편사유.
	, @등록수정사번		varchar(10)		= ''	-- 변경사원
	, @이동구분			varchar(2) 		= ''	-- 이동구분
	, @신청일자			varchar(8) 		= ''
	, @사원코드			varchar(10)		= ''
	, @진행상태			varchar(2) 		= ''
AS
BEGIN
	
	SET NOCOUNT ON;

	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	DECLARE   
	@MSG	VARCHAR(500)
	
	
	if @진행상태 = '02' -- 사업단 승인시
	BEGIN

		
		UPDATE	A
		SET		A.진행상태				= '02'
				,A.이동구분				= @이동구분
				,A.사업단승인사원코드	= @등록수정사번
				,A.사업단승인일자		= @사업단승인일자
				,수정사원코드			= @등록수정사번
				,수정일자				= GETDATE()
		FROM	사원_전출입관리 (NOLOCK) AS A
		WHERE	신청일자 = @신청일자
		AND		사원코드 = @사원코드
		
		DECLARE @개편년월 VARCHAR(6)
		SELECT @개편년월 = LEFT(@사업단승인일자,6)

	--	IF @신청구분 = '01' -- 영업사원
	--	BEGIN
	--		EXEC P_사원점포변경이력
	--		'P'					-- @GBN
	--		, @사원코드    
	--		, @직상점포코드
	--		, @개편년월
	--		, @등록수정사번		-- @변경사원    
	--		, '전출입신청'		-- @개편사유   
	--	END

--		IF @신청구분 = '02'
--		BEGIN
--			
--	
--		END

	END --ELSE -- 보류등

	
	if @진행상태 = '03' -- 본사승인시
	BEGIN
		UPDATE	A
		SET		A.진행상태				= '03'
				,A.이동구분				= @이동구분
				,A.본사승인사원코드		= @등록수정사번
				,A.본사승인일자			= @본사승인일자
				,수정사원코드			= @등록수정사번
				,수정일자				= GETDATE()
		FROM	사원_전출입관리 (NOLOCK) AS A
		WHERE	신청일자 = @신청일자
		AND		사원코드 = @사원코드
		
		SELECT @개편년월 = LEFT(@본사승인일자,6)

	END
END
