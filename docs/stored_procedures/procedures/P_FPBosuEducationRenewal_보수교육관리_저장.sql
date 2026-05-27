 
/*========================================================*/
-- 작성일	:	2020/02/19
-- 작성자	:	김진영
-- 설명		:	FP보수교육 갱신 - 저장
-- 변경내용	:	
-- EXEC P_FPBosuEducationRenewal_보수교육관리_저장 'IU','19770444090001','','2020-04-25 ~ 2020-10-24','','','미이수','해당없음','미이수','미이수','미이수','ADMIN'


-- P_FPBosuEducationRenewal_보수교육관리_저장 N'IU',N'19890444070004',NULL,N'2021-05-10 ~ 2021-11-09',NULL,NULL,N'해당없음',N'해당없음',N'미이수',N'미이수',N'미이수',N'admin'
/*========================================================*/
CREATE PROCEDURE [dbo].[P_FPBosuEducationRenewal_보수교육관리_저장]
	@구분						VARCHAR(2) = ''
	, @협회고유번호				VARCHAR(50) = ''
	, @사원코드					VARCHAR(10) = ''
	, @이수기간					VARCHAR(30) = ''
	, @이수시작일				VARCHAR(8) = ''
	, @이수종료일				VARCHAR(8) = ''
	, @생보_보수교육수료일		VARCHAR(12) = ''
	, @손보_보수교육수료일		VARCHAR(12) = ''
	, @제3보_보수교육수료일		VARCHAR(12) = ''
	, @공통외부_보수교육수료일	VARCHAR(12) = ''
	, @공통내부_보수교육수료일	VARCHAR(12) = ''
	
	, @등록수정사번				VARCHAR(10) = ''

AS

BEGIN

SET NOCOUNT ON;

	IF @구분 = 'IU'
	BEGIN TRY
		
		DECLARE @사원코드_new					VARCHAR(10)
		,		@이수시작일_new					VARCHAR(8)
		,		@이수종료일_new					VARCHAR(8)
		,		@생보_보수교육수료일_new		VARCHAR(8)
		,		@손보_보수교육수료일_new		VARCHAR(8)
		,		@제3보_보수교육수료일_new		VARCHAR(8)
		,		@공통외부_보수교육수료일_new	VARCHAR(8)
		,		@공통내부_보수교육수료일_new	VARCHAR(8)	


		SELECT	@사원코드_new = A.사원코드
		FROM	사원마스터V AS A (NOLOCK)
		WHERE	A.협회고유번호 = @협회고유번호
		AND		A.재직여부 = '재직'

		SELECT	@이수시작일_new = LEFT(REPLACE(@이수기간,'-',''),8)
		,		@이수종료일_new = RIGHT(REPLACE(@이수기간,'-',''),8)
		,		@생보_보수교육수료일_new	 =	CASE WHEN @생보_보수교육수료일 in ('미이수') THEN null 
												ELSE REPLACE(@생보_보수교육수료일, '.','')
												END
		,		@손보_보수교육수료일_new	 =	CASE WHEN @손보_보수교육수료일 in ('미이수') THEN null 
												ELSE REPLACE(@손보_보수교육수료일	, '.','')
												END
		,		@제3보_보수교육수료일_new	 =	CASE WHEN @제3보_보수교육수료일 in ('미이수') THEN null
												ELSE REPLACE(@제3보_보수교육수료일	, '.','')
												END

		,		@공통외부_보수교육수료일_new =	CASE WHEN @공통외부_보수교육수료일 in ('미이수') THEN null
												ELSE REPLACE(@공통외부_보수교육수료일, '.','')
												END 
		,		@공통내부_보수교육수료일_new =	CASE WHEN @공통내부_보수교육수료일 in ('미이수') THEN null
												ELSE REPLACE(@공통내부_보수교육수료일, '.','')
												END 
		
		
		INSERT INTO 사원_보수교육관리_업로드
		(		사원코드
			,	협회고유번호
			,	이수기간
			,	이수시작일
			,	이수종료일

			,	생보_보수교육수료일		
			,	손보_보수교육수료일		
			,	제3보_보수교육수료일	
			,	공통외부_보수교육수료일	
			,	공통내부_보수교육수료일	
			,	반영일자
			,	매칭여부

			,	등록사원코드		
			,	등록일자	
			,	수정사원코드		
			,	수정일자	
		) VALUES (
				
				@사원코드_new
			,	@협회고유번호
			,	@이수기간
			,	@이수시작일_new
			,	@이수종료일_new

			,	@생보_보수교육수료일_new
			,	@손보_보수교육수료일_new
			,	@제3보_보수교육수료일_new
			,	@공통외부_보수교육수료일_new
			,	@공통내부_보수교육수료일_new

			,	CONVERT(VARCHAR(8),GETDATE(),112)
			,	CASE WHEN ISNULL(@사원코드_new,'')='' THEN 'N'  -- 재직중인 M사번이 없는 경우
				ELSE 'Y'
				END

			,	@등록수정사번		
			,	GETDATE()	
			,	@등록수정사번		
			,	GETDATE()					
		)

		IF EXISTS (
					SELECT 'x' FROM 사원_보수교육관리_업로드(nolock)
					WHERE	매칭여부 = 'Y'
					AND		반영일자 = CONVERT(VARCHAR(8),GETDATE(),112)
					AND		협회고유번호 = @협회고유번호
					AND		이수기간 = @이수기간
		)
		BEGIN
			
			IF EXISTS (
					SELECT 'x' FROM 사원_보수교육관리(nolock)
					WHERE	협회고유번호 = @협회고유번호
					AND		이수시작일 = @이수시작일_new
					AND		이수종료일 = @이수종료일_new
					AND		사원코드 = @사원코드_new
			)
			BEGIN
				UPDATE 사원_보수교육관리
				SET	생보_보수교육수료일		= @생보_보수교육수료일_new	
				,	손보_보수교육수료일		= @손보_보수교육수료일_new		
				,	제3보_보수교육수료일	= @제3보_보수교육수료일_new	
				,	공통외부_보수교육수료일	= @공통외부_보수교육수료일_new
				,	공통내부_보수교육수료일	= @공통내부_보수교육수료일_new
				
				,	수정사원코드			= @등록수정사번
				,	수정일자				= GETDATE()
				WHERE	협회고유번호 = @협회고유번호
				AND		이수시작일 = @이수시작일_new
				AND		이수종료일 = @이수종료일_new

			END

			ELSE BEGIN
				
				INSERT INTO 사원_보수교육관리
				(		사원코드
					,	협회고유번호
					,	이수기간
					,	이수시작일
					,	이수종료일
		
					,	생보_보수교육수료일		
					,	손보_보수교육수료일		
					,	제3보_보수교육수료일	
					,	공통외부_보수교육수료일	
					,	공통내부_보수교육수료일	
		
					,	등록사원코드		
					,	등록일자	
					,	수정사원코드		
					,	수정일자	
				)	SELECT	사원코드
					,		협회고유번호
					,		이수기간
					,		이수시작일
					,		이수종료일
		
					,		생보_보수교육수료일		
					,		손보_보수교육수료일		
					,		제3보_보수교육수료일	
					,		공통외부_보수교육수료일	
					,		공통내부_보수교육수료일	
		
					,		등록사원코드		
					,		등록일자	
					,		수정사원코드		
					,		수정일자	
					FROM	사원_보수교육관리_업로드(nolock)
					WHERE	매칭여부 = 'Y'
					AND		반영일자 = CONVERT(VARCHAR(8),GETDATE(),112)
					AND		협회고유번호 = @협회고유번호
					AND		이수기간 = @이수기간



			END
					
			DELETE 사원_보수교육관리_업로드
			WHERE	반영일자 = CONVERT(VARCHAR(8),GETDATE(),112)
			AND		협회고유번호 = @협회고유번호
			AND		이수기간 = @이수기간
			AND		매칭여부 = 'Y'
		END -- IF EXISTS

	END TRY

	BEGIN CATCH
		DECLARE @MSG VARCHAR(2048)
	--	SET @MSG = '협회고유번호 <' + @협회고유번호 + '>에 해당하는 데이터가 이미 존재합니다.'
	--	SET @MSG = ERROR_MESSAGE()
		SET @MSG = '에러가 발생했습니다. 전산실에 문의하세요.'
		RAISERROR(@MSG,16,1)
		IF @@ERROR > 0
		BEGIN
			ROLLBACK TRAN
			-- EXEC P_FPBosuEducationRenewal_보수교육관리_저장 'IU','20150580060016','','2017-05-21 ~ 2017-11-20','','','해당없음','해당없음','해당없음','해당없음','해당없음','ADMIN'
		END
		ELSE 
			COMMIT TRAN

	END CATCH

		 

END
