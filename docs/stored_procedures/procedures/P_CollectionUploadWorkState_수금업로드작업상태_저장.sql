-- =============================================
-- Author:		S.H.J
-- Create date: 2016.12.26
-- Description:	수금업로드 작업 상태

-- EXEC P_CollectionUploadWorkState_수금업로드작업상태_저장 'B','201610',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'ADMIN'
-- sp_tablespec SY_마감관리_수금업로드_현황
-- =============================================
CREATE PROCEDURE [dbo].[P_CollectionUploadWorkState_수금업로드작업상태_저장]
@MOD				AS VARCHAR(10)
, @업적년월			AS NVARCHAR(6)
, @보험사코드		AS NVARCHAR(10)
, @담당자			AS NVARCHAR(50)
, @작업일자_10		AS NVARCHAR(2)
, @작업일자_20		AS NVARCHAR(2)
, @작업일자_25		AS NVARCHAR(2)
, @작업일자_최종	AS NVARCHAR(2)
, @마감여부			AS NVARCHAR(1)
, @지사오픈여부	AS NVARCHAR(1)
, @비고				AS NVARCHAR(500)
, @내용				AS NVARCHAR(MAX)
, @등록사원코드	AS VARCHAR(10)


AS
DECLARE @업적전월  AS VARCHAR(6)

BEGIN

	SET NOCOUNT ON;

	IF @MOD = 'I'
	BEGIN
		INSERT INTO SY_마감관리_수금업로드_현황
						( 업적년월
						, 보험사코드
						, 담당자
						, 작업일자_10
						, 작업일자_20
						, 작업일자_25
						, 작업일자_최종
						, 마감여부
						, 지사오픈여부
						, 비고
						, 등록사원코드
						, 등록일자
						, 수정사원코드
						, 수정일자
						)
		VALUES		( @업적년월
						, @보험사코드
						, @담당자
						, @작업일자_10
						, @작업일자_20
						, @작업일자_25
						, @작업일자_최종
						, @마감여부
						, @지사오픈여부
						, @비고
						, @등록사원코드
						, GETDATE()
						, @등록사원코드
						, GETDATE()
						)

	END
	
	ELSE IF @MOD = 'U'
	BEGIN
		UPDATE	SY_마감관리_수금업로드_현황

		SET		담당자			= @담당자
		,		작업일자_10		= @작업일자_10
		,		작업일자_20		= @작업일자_20
		,		작업일자_25		= @작업일자_25
		,		작업일자_최종	= @작업일자_최종
		,		비고			= @비고
		,		수정사원코드	= @등록사원코드
		,		수정일자		= GETDATE()
		WHERE	업적년월		= @업적년월
		AND		보험사코드		= @보험사코드

	END

	ELSE IF @MOD = 'D'
	BEGIN
		DELETE FROM	SY_마감관리_수금업로드_현황
		WHERE	업적년월		= @업적년월
		AND		보험사코드	= @보험사코드

	END
	
	ELSE IF @MOD = 'N'
	BEGIN
	
		IF NOT EXISTS ( SELECT	1
						FROM	SY_마감관리_수금업로드_유의사항
						WHERE	업적년월	= @업적년월 )
		BEGIN
			INSERT INTO SY_마감관리_수금업로드_유의사항
						( 업적년월
						, 내용
						, 등록사원코드
						, 등록일자
						, 수정사원코드
						, 수정일자
						)
			VALUES		( @업적년월
						, @내용
						, @등록사원코드
						, GETDATE()
						, @등록사원코드
						, GETDATE()
						)
		END
		ELSE
		BEGIN
			UPDATE	SY_마감관리_수금업로드_유의사항

			SET		내용			= @내용
			,			수정사원코드	= @등록사원코드
			,			수정일자		= GETDATE()

			WHERE	업적년월		= @업적년월
		END
	END

	ELSE IF @MOD = 'B' -- 조회된 데이터가 없을시 자동생성
	BEGIN
		
		IF CONVERT(INT,@업적년월) > CONVERT(INT,'201611') BEGIN  SET @업적전월 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -1, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6); END
		ELSE BEGIN SET @업적전월 = '201611' END

		INSERT INTO SY_마감관리_수금업로드_현황
					( 업적년월
					, 보험사코드
					, 담당자
					, 등록사원코드
					, 등록일자
					, 수정사원코드
					, 수정일자
					)
		SELECT		@업적년월
		,			A.CD_CODE
		,			B.담당자
		,			@등록사원코드
		,			GETDATE()
		,			@등록사원코드
		,			GETDATE()		

		FROM		SY_HRCODE	A
					INNER JOIN (SELECT	보험사코드, 담당자
								FROM	SY_마감관리_수금업로드_현황 
								WHERE	업적년월 = @업적전월  
								) B ON A.CL_CODE	= 'IS01' AND A.CD_CODE <> '*' AND A.CD_CODE = B.보험사코드

		WHERE		A.YN_USE	= 'T'


		/*INSERT INTO SY_마감관리_수금업로드_현황
					( 업적년월
					, 보험사코드
					, 담당자
					, 등록사원코드
					, 등록일자
					, 수정사원코드
					, 수정일자
					)
		SELECT		@업적년월
		,			보험사코드
		,			담당자
		,			'ADMIN'
		,			GETDATE()
		,			'ADMIN'
		,			GETDATE()		

		FROM		SY_마감관리_수금업로드_현황
		
		INSERT INTO SY_마감관리_수금업로드_현황
					( 업적년월
					, 보험사코드
					, 등록사원코드
					, 등록일자
					, 수정사원코드
					, 수정일자
					)
		SELECT		'201611'
		,			CD_CODE
		,			'ADMIN'
		,			GETDATE()
		,			'ADMIN'
		,			GETDATE()

		FROM		SY_HRCODE
		WHERE		CL_CODE = 'IS01'
		AND			CD_CODE <> '*'
		AND			YN_USE = 'T'
		*/
		
	END
	
	
	
END

