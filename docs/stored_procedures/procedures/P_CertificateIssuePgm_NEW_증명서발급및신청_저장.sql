-- =============================================
-- Author:		김정기
-- Create date: 2019.04.17
-- Description:	증명서발급및신청

-- =============================================
CREATE PROCEDURE [dbo].[P_CertificateIssuePgm_NEW_증명서발급및신청_저장]
	 @구분				VARCHAR (2)		= 'I'	
	, @일련번호			BIGINT			= 0		
	, @증명서종류		NVARCHAR(20)	= ''	
	, @문서번호			NVARCHAR(20)	= ''	
	, @신청일자			NVARCHAR(8)		= ''	
	, @신청자사번		NVARCHAR(10)	= ''	
	, @발급대상사번		NVARCHAR(10)	= ''	
	, @발급대상성명		NVARCHAR(30)	= ''	
	, @발급대상주민번호	NVARCHAR(13)	= ''	
	, @발급대상직책		NVARCHAR(10)	= ''	
	, @발급대상입사일자	NVARCHAR(8)		= ''	
	, @발급대상주소		NVARCHAR(100)	= ''	
	, @발급대상퇴사일자	NVARCHAR(8)		= ''	
	, @발급용도			NVARCHAR(50)	= ''	
	, @발급수신처		NVARCHAR(50)	= ''	
	, @신청및승인상태	NVARCHAR(10)	= ''	
	, @승인_담당사번	NVARCHAR(10)	= ''	
	, @승인일자			NVARCHAR(8)		= ''	
	, @발행여부			NVARCHAR(1)		= ''	
	, @발행일자			NVARCHAR(8)		= ''	
	, @비고				NVARCHAR(50)	= ''	
	, @삭제여부			NVARCHAR(1)		= ''	
	, @삭제자사번		NVARCHAR(10)	= ''
	, @귀속시작년월		NVARCHAR(6)		= ''	
	, @귀속종료년월		NVARCHAR(6)		= ''			
	, @원천징수소득여부	NVARCHAR(1)		= ''
	, @등록사원코드		NVARCHAR(10)	= ''	
	

AS
BEGIN

	SET NOCOUNT ON;
	
	DECLARE 
		@NEW_문서번호		NVARCHAR(20)	= ''
		,@사원구분			VARCHAR(3)		= ''
		,@사업단구분		varchar(3)		= ''
		,@rtnNum			varchar(10)		= ''
		,@년월				varchar(6)		= ''
		,@발급사업단코드	varchar(10)		= ''
		;
	
	set @귀속시작년월 = left(@귀속시작년월,6);
	set @귀속종료년월 = left(@귀속종료년월,6);
	----신규 문서번호 생성
	--SELECT  @NEW_문서번호		= CONVERT(NVARCHAR(8), GETDATE(), 112)
	--                            + DBO.UFN_LPAD('',4-LEN(CAST(ISNULL(MAX(SUBSTRING(문서번호, 9, 4)), '0') AS NUMERIC(10)) + 1),'0')
	--                            + CAST(CAST(ISNULL(MAX(SUBSTRING(문서번호, 9, 4)), '0') AS NUMERIC(10)) + 1 AS NVARCHAR(10))
	--FROM    사원_증명서발급신청
	--WHERE   1=1
	--AND     LEFT(문서번호, 8) = CONVERT(NVARCHAR(8), GETDATE(), 112)

     -- 발급번호.. 사업단별 코드 M00-201503-0001 형태임.  

				  	
	IF @구분 = 'U'
	BEGIN
		
		IF EXISTS ( SELECT	'X' 
					FROM	사원_증명서발급신청
					WHERE	일련번호	= @일련번호
					AND		증명서종류	= @증명서종류
					AND		문서번호	= @문서번호
					AND		신청일자	= @신청일자
					AND		신청및승인상태 = '04'
		)BEGIN
			RAISERROR('승인 된 사원은 수정불가능합니다.',16, 1, '', '', '')
			RETURN;
		END

		UPDATE	A
		SET		발급대상사번		= @발급대상사번
				, 발급대상성명		= @발급대상성명
				, 발급대상주민번호	= @발급대상주민번호
				, 발급대상직책		= @발급대상직책
				, 발급대상입사일자	= @발급대상입사일자
				, 발급대상주소		= @발급대상주소
				, 발급대상퇴사일자	= @발급대상퇴사일자
				, 발급용도			= @발급용도
				, 발급수신처		= @발급수신처
				, 신청및승인상태	= @신청및승인상태
				, 승인_담당사번		= @승인_담당사번
				, 승인일자			= @승인일자
				, 비고				= @비고
				, 귀속시작년월		= @귀속시작년월
				, 귀속종료년월		= @귀속종료년월
				, 수정사원코드		= @등록사원코드
				, 수정일자			= GETDATE()
		FROM	사원_증명서발급신청 AS A
		WHERE	일련번호	= @일련번호
		AND		증명서종류	= @증명서종류
		AND		문서번호	= @문서번호
		AND		신청일자	= @신청일자

		IF @신청및승인상태 = '04'
		BEGIN
			UPDATE	A
			SET		신청및승인상태	= '04'
					, 승인_담당사번	= @등록사원코드
					, 승인일자		= CONVERT(VARCHAR(8),GETDATE(),112)
					, 수정사원코드	= @등록사원코드
					, 수정일자		= GETDATE()
			FROM	사원_증명서발급신청 AS A
			WHERE	일련번호	= @일련번호
			AND		증명서종류	= @증명서종류
			AND		문서번호	= @문서번호
			AND		신청일자	= @신청일자
		END

		--IF @신청및승인상태 = '04' AND @증명서종류 = 'C104'-- 승인시 원천징수영수증
		--BEGIN
		--	UPDATE	A
		--	SET		신청및승인상태	= '04'
		--			, 발행여부		= 'T'
		--			, 발행일자		= CONVERT(VARCHAR(8),GETDATE(),112)
		--			, 승인_담당사번	= @등록사원코드
		--			, 승인일자		= CONVERT(VARCHAR(8),GETDATE(),112)
		--			, 수정사원코드	= @등록사원코드
		--			, 수정일자		= GETDATE()
		--	FROM	사원_증명서발급신청 AS A
		--	WHERE	일련번호	= @일련번호
		--	AND		증명서종류	= @증명서종류
		--	AND		문서번호	= @문서번호
		--	AND		신청일자	= @신청일자
		--END

		IF @신청및승인상태 = '04' AND @증명서종류 = 'C108'-- 승인시 해촉증명서(말소용)
		BEGIN
			UPDATE	A
			SET		발급대상퇴사일자 = CONVERT(VARCHAR(8),GETDATE(),112)
					, 신청및승인상태 = '04'
					, 승인_담당사번	 = @등록사원코드
					, 승인일자		 = CONVERT(VARCHAR(8),GETDATE(),112)
					, 수정사원코드	 = @등록사원코드
					, 수정일자		 = GETDATE()
			FROM	사원_증명서발급신청 AS A
			WHERE	일련번호	= @일련번호
			AND		증명서종류	= @증명서종류
			AND		문서번호	= @문서번호
			AND		신청일자	= @신청일자
		END

	END -- END OF IF @구분 : 'U'

	IF @구분 = 'U2'
	BEGIN
		
		DECLARE @OLD발행여부 VARCHAR(10) = '';

		SELECT	@OLD발행여부 = 발행여부
		FROM	사원_증명서발급신청 AS A
		WHERE	일련번호	= @일련번호
		AND		증명서종류	= @증명서종류
		AND		문서번호	= @문서번호
		AND		신청일자	= @신청일자

		IF ISNULL(@발행여부,'') <> ISNULL(@OLD발행여부,'')
		BEGIN
			UPDATE	A
			SET		발행여부		= @발행여부
					, 발행일자		= CONVERT(VARCHAR(8),GETDATE(),112)
					, 수정사원코드	= @등록사원코드
					, 수정일자		= GETDATE()
			FROM	사원_증명서발급신청 AS A
			WHERE	일련번호	= @일련번호
			AND		증명서종류	= @증명서종류
			AND		문서번호	= @문서번호
			AND		신청일자	= @신청일자
		END

	END


	IF @구분 = 'I'
	BEGIN
		
		--신청시 사원코드넘어와서 SELECT해서 값입력
		SELECT @사원구분 = 사원구분 FROM 사원마스터V WHERE 사원코드 = @발급대상사번
		IF ISNULL(@발급대상주민번호,'') = ''
			SELECT @발급대상주민번호 = 주민번호 FROM 사원마스터V WHERE 사원코드 = @발급대상사번
		IF ISNULL(@발급대상성명,'') = ''
			SELECT @발급대상성명 = 사원명 FROM 사원마스터V WHERE 사원코드 = @발급대상사번
		IF ISNULL(@발급대상직책,'') = ''
			SELECT @발급대상직책 = 직급코드_new FROM 사원마스터V WHERE 사원코드 = @발급대상사번
		IF ISNULL(@발급대상입사일자,'') = ''
			SELECT @발급대상입사일자 = 입사일자 FROM 사원마스터V WHERE 사원코드 = @발급대상사번
		IF ISNULL(@발급대상주소,'') = ''
			SELECT @발급대상주소 = 현주소1+' '+현주소2 FROM 사원마스터V WHERE 사원코드 = @발급대상사번
		IF ISNULL(@발급대상퇴사일자,'') = ''
			SELECT @발급대상퇴사일자 = 퇴직일자 FROM 사원마스터V WHERE 사원코드 = @발급대상사번
		IF ISNULL(@발급대상성명,'') = ''
			SELECT @발급대상성명 = 사원명 FROM 사원마스터V WHERE 사원코드 = @발급대상사번

		set @발행여부 =  ISNULL(@발행여부,'F')
		set @발행일자 =  ISNULL(@발행일자,'')

		IF @증명서종류 = 'C104'
		BEGIN	
			IF EXISTS ( SELECT	'X' 
						FROM	사원_원천징수
						WHERE	귀속년월 BETWEEN @귀속시작년월 AND @귀속종료년월
						AND		사원코드 = @발급대상사번
			)
			BEGIN
				SET @원천징수소득여부 = 'Y'
			END ELSE
			BEGIN
				SET @원천징수소득여부 = 'N'
				SET @신청및승인상태 = '05'
			END
		END

		IF @신청및승인상태 = '04'
		BEGIN
			SET @승인_담당사번	 = @등록사원코드
		    SET @승인일자		 = CONVERT(VARCHAR(8),GETDATE(),112)
		END

		--IF @증명서종류 in ('C105','C101','C103')-- 위촉증명서, 경력증명서, 퇴직증명서 -- 바로승인처리
		--BEGIN
		--	INSERT INTO 사원_증명서발급신청(
		--		증명서종류, 문서번호, 신청일자, 신청자사번, 발급대상사번, 발급대상성명, 발급대상주민번호, 발급대상직책, 발급대상입사일자
		--		, 발급대상주소, 발급대상퇴사일자, 발급용도, 발급수신처, 신청및승인상태, 승인_담당사번, 승인일자, 발행여부, 발행일자, 비고, 삭제여부
		--		, 삭제자사번, 등록사원코드, 등록일자, 수정사원코드, 수정일자
		--	)
		--	VALUES(
		--		@증명서종류, @NEW_문서번호, @신청일자, @신청자사번, @발급대상사번, @발급대상성명, @발급대상주민번호, @발급대상직책, @발급대상입사일자
		--		, @발급대상주소, @발급대상퇴사일자, @발급용도, @발급수신처, '04', @등록사원코드, CONVERT(VARCHAR(8),GETDATE(),112), 'F', '', @비고, 'F'
		--		, @삭제자사번, @등록사원코드, GETDATE(), @등록사원코드, GETDATE()
		--	)
		--END ELSE
		--BEGIN
			
			SELECT	@발급사업단코드 = 사업단
			FROM	사원마스터V
			WHERE	사원코드 = @발급대상사번

			SELECT @년월 = LEFT(CONVERT(VARCHAR(8),GETDATE(),112),6);

			SELECT	@사업단구분 = ISNULL(사업단구분코드,'M99') 
			FROM	점포마스터 (nolock)
			WHERE	점포코드 = @발급사업단코드

			
			exec P_사원별증명서발급_채번 @사업단구분,@년월,@rtnNum output  			
			SELECT @NEW_문서번호 =  @사업단구분+'-'+@년월+'-'+ REPLICATE('0', 4 - LEN(@rtnNum)) + @rtnNum		

			INSERT INTO 사원_증명서발급신청(
				증명서종류, 문서번호, 신청일자, 신청자사번, 발급대상사번, 발급대상성명, 발급대상주민번호, 발급대상직책, 발급대상입사일자
				, 발급대상주소, 발급대상퇴사일자, 발급용도, 발급수신처, 신청및승인상태, 승인_담당사번, 승인일자, 발행여부, 발행일자, 비고, 삭제여부
				, 삭제자사번, 귀속시작년월, 귀속종료년월, 원천징수소득여부, 등록사원코드, 등록일자
			)
			VALUES(
				@증명서종류, @NEW_문서번호, @신청일자, @신청자사번, @발급대상사번, @발급대상성명, @발급대상주민번호, @발급대상직책, @발급대상입사일자
				, @발급대상주소, @발급대상퇴사일자, @발급용도, @발급수신처, @신청및승인상태, @승인_담당사번, @승인일자, @발행여부, @발행일자, @비고, 'F'
				, @삭제자사번, @귀속시작년월, @귀속종료년월, @원천징수소득여부, @등록사원코드, GETDATE()
			)
		--END
		
	END -- END OF IF @구분 : 'I'

	IF @구분 = 'D'
	BEGIN

		--IF EXISTS ( SELECT	'X' 
		--			FROM	사원_증명서발급신청
		--			WHERE	일련번호	= @일련번호
		--			AND		증명서종류	= @증명서종류
		--			AND		문서번호	= @문서번호
		--			AND		신청일자	= @신청일자
		--			AND		신청및승인상태 = '04'
		--)BEGIN
		--	RAISERROR('승인 된 사원은 삭제불가능합니다.',16, 1, '', '', '')
		--	RETURN;
		--END

		UPDATE	A
		SET		삭제여부		= 'T'
				,삭제자사번		= @등록사원코드
				,수정사원코드   = @등록사원코드
				,수정일자		= GETDATE()
		FROM	사원_증명서발급신청 AS A
		WHERE	일련번호	= @일련번호
		AND		증명서종류	= @증명서종류
		AND		문서번호	= @문서번호
		AND		신청일자	= @신청일자
    END

END

