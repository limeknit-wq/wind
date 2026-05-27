 
/*========================================================*/
-- 작성일	:	2016.05.04
-- 작성자	:	
-- 설명		:	인사 생손보 보수교육이력 저장 
/*========================================================*/
CREATE PROC [dbo].[P_사원_보수교육이력_저장]
    @MOD					NVARCHAR(1) = '',
	@사원코드				NVARCHAR(10) = '',

	@생보등록일				NVARCHAR(10) = '',
	@손보등록일				NVARCHAR(10) = '',
	
    @생보보수교육시작일자   NVARCHAR(10) = '',
	@생보보수교육종료일자   NVARCHAR(10) = '',
	@생보보수전교육이수여부 NVARCHAR(1) = '',
	@생보보수교육이수여부   NVARCHAR(1) = '',

	@손보보수교육시작일자   NVARCHAR(10) = '',
	@손보보수교육종료일자   NVARCHAR(10) = '',
	@손보보수전교육이수여부 NVARCHAR(1) = '',
	@손보보수교육이수여부   NVARCHAR(1) = '',

	@등록사원코드			NVARCHAR(10) = ''

AS

BEGIN
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
   
    
    IF @MOD = 'I'   -- 신규 처리...
		--보수교육이력(생보)
        IF ISDATE(@생보등록일) = 1
			BEGIN
				IF NOT EXISTS   (
								SELECT  1
								FROM    사원_보수교육이력
								WHERE   사원코드 = @사원코드
								AND     생손보구분 = 'ED0101'
								AND     보수교육시작일자 = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @생보등록일), 112), 1, 8 )
								AND     보수교육종료일자 = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 30, @생보등록일), 112), 1, 8 )
								)
				BEGIN
					INSERT INTO 사원_보수교육이력
								(   사원코드
								,   생손보구분
								,   보수교육시작일자
								,   보수교육종료일자
								,   보수교육이수여부

								,   등록사원코드
								,   등록일자
								,   수정사원코드
								,   수정일자
								)
						VALUES  (   @사원코드
								,   'ED0101'

								,   SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @생보등록일), 112), 1, 8 )
								,   SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 30, @생보등록일), 112), 1, 8 )
								,   'F'

								,   @등록사원코드
								,   GETDATE()
								,   @등록사원코드
								,   GETDATE()
								)
					;
				END
			END

        --보수교육이력(손보)
        IF ISDATE(@손보등록일) = 1
			BEGIN
				IF NOT EXISTS   (
								SELECT  1
								FROM    사원_보수교육이력
								WHERE   사원코드 = @사원코드
								AND     생손보구분 = 'ED0102'
								AND     보수교육시작일자 = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @손보등록일), 112), 1, 8 )
								AND     보수교육종료일자 = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 30, @손보등록일), 112), 1, 8 )
								)
				BEGIN
					INSERT INTO 사원_보수교육이력
								(   사원코드
								,   생손보구분
								,   보수교육시작일자
								,   보수교육종료일자
								,   보수교육이수여부

								,   등록사원코드
								,   등록일자
								,   수정사원코드
								,   수정일자
								)
						VALUES  (   @사원코드
								,   'ED0102'

								,   SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @손보등록일), 112), 1, 8 )
								,   SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 30, @손보등록일), 112), 1, 8 )
								,   'F'

								,   @등록사원코드
								,   GETDATE()
								,   @등록사원코드
								,   GETDATE()
								)
					;
				END
			END
			
	ELSE IF @MOD = 'U'    -- 수정 처리...
		--보수교육이력(생보)
        IF ISDATE(@생보보수교육시작일자) = 1 AND ISDATE(@생보보수교육종료일자) = 1
			BEGIN
				UPDATE  사원_보수교육이력
				SET     보수교육이수여부	= @생보보수교육이수여부

				,       수정사원코드	= @등록사원코드
				,       수정일자		= GETDATE()

				WHERE   사원코드 = @사원코드
				AND     생손보구분 = 'ED0101'
				AND     보수교육시작일자 = @생보보수교육시작일자
				AND     보수교육종료일자 = @생보보수교육종료일자
				;

				IF @생보보수전교육이수여부 = 'F' AND @생보보수교육이수여부 = 'T'
					BEGIN
						--신규 보수교육 기간 등록
						--2년씩 증가
						IF ISDATE(@생보보수교육시작일자) = 1 AND ISDATE(@생보보수교육종료일자) = 1
							BEGIN
								IF NOT EXISTS   (
												SELECT  1
												FROM    사원_보수교육이력
												WHERE   사원코드 = @사원코드
												AND     생손보구분 = 'ED0101'
												AND     보수교육시작일자 = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @생보보수교육시작일자), 112), 1, 8 )
												AND     보수교육종료일자 = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @생보보수교육종료일자), 112), 1, 8 )
												)
								BEGIN
									INSERT INTO 사원_보수교육이력
												(   사원코드
												,   생손보구분
												,   보수교육시작일자
												,   보수교육종료일자
												,   보수교육이수여부

												,   등록사원코드
												,   등록일자
												,   수정사원코드
												,   수정일자
												)
										VALUES  (   @사원코드
												,   'ED0101'

												,   SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @생보보수교육시작일자), 112), 1, 8 )
												,   SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @생보보수교육종료일자), 112), 1, 8 )
												,   'F'

												,   @등록사원코드
												,   GETDATE()
												,   @등록사원코드
												,   GETDATE()
												)
									;
								END
							END
					END
			END
        --보수교육이력(손보)
        IF ISDATE(@손보보수교육시작일자) = 1 AND ISDATE(@손보보수교육종료일자) = 1
			BEGIN
				UPDATE  사원_보수교육이력
				SET     보수교육이수여부      = @손보보수교육이수여부

				,       수정사원코드   = @등록사원코드
				,       수정일자   = GETDATE()

				WHERE   사원코드 = @사원코드
				AND     생손보구분 = 'ED0102'
				AND     보수교육시작일자 = @손보보수교육시작일자
				AND     보수교육종료일자 = @손보보수교육종료일자
				;

				IF @손보보수전교육이수여부 = 'F' AND @손보보수교육이수여부 = 'T'
				BEGIN
					--신규 보수교육 기간 등록
					--2년씩 증가
					IF ISDATE(@손보보수교육시작일자) = 1 AND ISDATE(@손보보수교육종료일자) = 1
					BEGIN
						IF NOT EXISTS   (
										SELECT  1
										FROM    사원_보수교육이력
										WHERE   사원코드 = @사원코드
										AND     생손보구분 = 'ED0102'
										AND     보수교육시작일자 = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @손보보수교육시작일자), 112), 1, 8 )
										AND     보수교육종료일자 = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @손보보수교육종료일자), 112), 1, 8 )
										)
						BEGIN
							INSERT INTO 사원_보수교육이력
										(   사원코드
										,   생손보구분
										,   보수교육시작일자
										,   보수교육종료일자
										,   보수교육이수여부

										,   등록사원코드
										,   등록일자
										,   수정사원코드
										,   수정일자
										)
								VALUES  (   @사원코드
										,   'ED0102'

										,   SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @손보보수교육시작일자), 112), 1, 8 )
										,   SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @손보보수교육종료일자), 112), 1, 8 )
										,   'F'

										,   @등록사원코드
										,   GETDATE()
										,   @등록사원코드
										,   GETDATE()
										)
							;
						END
					END
				END
			END

END
