-- =============================================
-- Author:		K.J.K
-- Create date: 2019.05.09
-- Description:	인사정보수수료
	
-- =============================================
CREATE PROCEDURE [dbo].[P_지급수수료_인사저장]
	@지급년월			VARCHAR(6)		= ''
	, @사원코드			VARCHAR(10)		= ''
	, @수수료코드		VARCHAR(10)		= ''
	, @예상금액			NUMERIC(18, 0)	= 0
	, @확정금액			NUMERIC(18, 0)	= 0
	, @대상여부			VARCHAR(1)		= ''
	, @마감여부			VARCHAR(1)		= ''
	, @관리자코드		VARCHAR(10)		= ''
	, @관리자승인일자	VARCHAR(8)		= ''
	, @관리자취소일자	VARCHAR(8)		= ''
	, @비고				VARCHAR(100)	= ''
	, @작업구분			VARCHAR(10)		= '' -- 저장,승인,취소
	, @등록사원코드		VARCHAR(10)		= ''	

AS
BEGIN

	SET NOCOUNT ON;
	
	DECLARE
		 @구분         VARCHAR(4)   = ''
		,@MSG          VARCHAR(100) = ''
		,@보험사코드   VARCHAR(10)  = 'ISR112'
		,@수수료명     VARCHAR(200) = ''
		,@수수료정산   VARCHAR(1)   = 'F' -- T/F

	SET @구분 = CASE WHEN @확정금액 >= 0 THEN '지급' ELSE '환수' END
	SET @MSG = '관리자 승인된 사원은 수정불가! '+CHAR(13)+CHAR(10)+'수정시 관리자 승인 취소후 수정바랍니다.'
	SET @수수료명 = (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS900' AND CD_CODE = @수수료코드)

	IF @작업구분 = '저장'
	BEGIN
		--마감했으면 수정불가
		IF EXISTS ( SELECT	'X' 
					FROM	Pay_지급수수료_인사
					WHERE	지급년월 = @지급년월
					AND		사원코드 = @사원코드
					AND		수수료코드 = @수수료코드
					AND		마감여부 = 'Y'
		)BEGIN
			RAISERROR(@MSG, 16, 1, '', '', '')
			RETURN;
		END

		--Pay_지급수수료_인사 데이터없으면 INSERT 있으면 UPDATE
		IF NOT EXISTS ( SELECT	'X' 
						FROM	Pay_지급수수료_인사
						WHERE	지급년월 = @지급년월
						AND		사원코드 = @사원코드
						AND		수수료코드 = @수수료코드
		)BEGIN
			INSERT INTO Pay_지급수수료_인사(
				지급년월, 사원코드, 수수료코드, 예상금액, 확정금액, 대상여부, 마감여부
				, 관리자코드, 관리자승인일자, 관리자취소일자, 비고, 등록자
			)
			VALUES(
				@지급년월, @사원코드, @수수료코드, @예상금액, @확정금액, @대상여부, @마감여부
				, '', @관리자승인일자, @관리자취소일자, @비고, @등록사원코드
			)

		END ELSE
		BEGIN
			UPDATE	A
			SET		확정금액		 = @확정금액
					, 비고			 = @비고
					, 수정자		 = @등록사원코드
					, 수정일자		 = GETDATE()
			FROM	Pay_지급수수료_인사 AS A
			WHERE	지급년월 = @지급년월
			AND		사원코드 = @사원코드
			AND		수수료코드 = @수수료코드

		END
		--Pay_지급수수료_인사 데이터없으면 INSERT 있으면 UPDATE

		--Pay_Pay_지급수수료_수수료합계 데이터없으면 INSERT 있으면 UPDATE
		IF NOT EXISTS ( SELECT	'X' 
						FROM	Pay_지급수수료_수수료합계
						WHERE	지급년월 = @지급년월
						AND		사원코드 = @사원코드
						AND		수수료코드 = @수수료코드
		)BEGIN
			INSERT INTO Pay_지급수수료_수수료합계(
				지급년월, 수수료코드, 사원코드, 보험사코드, 수수료명, 작업구분, 구분, 지급액, 비고, 등록자
			)
			VALUES(
				@지급년월, @수수료코드, @사원코드, @보험사코드, @수수료명, '자동', @구분, @확정금액, @비고, @등록사원코드
			)

		END	ELSE
		BEGIN

			UPDATE	A
			SET		지급년월	 = @지급년월
					, 수수료코드 = @수수료코드
					, 사원코드	 = @사원코드
					, 보험사코드 = @보험사코드
					, 수수료명	 = @수수료명
					, 지급액	 = @확정금액
					, 비고		 = @비고
					, 수정자	 = @등록사원코드
					, 수정일자	 = GETDATE()
			FROM	Pay_지급수수료_수수료합계 AS A
			WHERE	지급년월 = @지급년월
			AND		사원코드 = @사원코드
			AND		수수료코드 = @수수료코드

		END
		--Pay_Pay_지급수수료_수수료합계 데이터없으면 INSERT 있으면 UPDATE

	END -- END OF IF @작업구분 : '저장'

	IF @작업구분 = '승인'
	BEGIN
		UPDATE	A
		SET		마감여부 = 'Y'
				, 관리자코드	 = @등록사원코드
				, 관리자승인일자 = CONVERT(VARCHAR(8),GETDATE(),112)
				, 관리자취소일자 = ''
				, 수정자		 = @등록사원코드
				, 수정일자		 = GETDATE()
		FROM	Pay_지급수수료_인사 AS A
		WHERE	지급년월 = @지급년월
		AND		사원코드 = @사원코드
		AND		수수료코드 = @수수료코드
	END -- END OF IF @작업구분 : '승인'

	IF @작업구분 = '취소'
	BEGIN
		UPDATE	A
		SET		마감여부 = 'N'
				, 관리자코드	 = @등록사원코드
				, 관리자승인일자 = ''
				, 관리자취소일자 = CONVERT(VARCHAR(8),GETDATE(),112)
				, 수정자		 = @등록사원코드
				, 수정일자		 = GETDATE()
		FROM	Pay_지급수수료_인사 AS A
		WHERE	지급년월 = @지급년월
		AND		사원코드 = @사원코드
		AND		수수료코드 = @수수료코드
	END -- END OF IF @작업구분 : '취소'

	/*********************************************************************
	         인사수수료에서 해당 수수료코드 관리자 승인/취소시
			 마감자료에  마감/마감전 처리 (시작)
    -- 2019.07.11 백성흠 추가
	**********************************************************************/	
	IF @작업구분 IN ('승인','취소')
	BEGIN
	     IF (@작업구분 = '승인') SET @수수료정산 = 'T';
	     EXEC P_CloseMasterPgm_P10_PayBonus_현황 'H',@지급년월,@수수료코드,'','',@수수료정산,'',@등록사원코드,'';
	END
	/*********************************************************************
	         인사수수료에서 해당 수수료코드 관리자 승인/취소시
			 마감자료에  마감/마감전 처리 (끝)
	**********************************************************************/
END
