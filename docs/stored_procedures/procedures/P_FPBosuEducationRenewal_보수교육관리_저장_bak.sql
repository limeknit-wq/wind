 
/*========================================================*/
-- 작성일	:	2016.06.02
-- 작성자	:	
-- 설명		:	FP보수교육 갱신 - 저장
-- 변경내용	:	
-- EXEC P_FPBosuEducationRenewal_저장 '210239', '20090715', '20090715', '20190715', '20200115', 'F', 'T', '20110715', '20120115', 'F', 'F', 'ADMIN'
/*========================================================*/
CREATE PROCEDURE [dbo].[P_FPBosuEducationRenewal_보수교육관리_저장]
	@구분					NVARCHAR(2) = '',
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

		DECLARE @오늘 NVARCHAR(8)	=	SUBSTRING(CONVERT(VARCHAR(8),GETDATE(), 112), 1, 8 )
   
		set @생보보수전교육이수여부		= (case when isnull(@생보보수전교육이수여부,0) = 0 then 'F' else 'T' end)
		set @생보보수교육이수여부		= (case when isnull(@생보보수교육이수여부,0) = 0 then 'F' else 'T' end)
		
		set @손보보수전교육이수여부		= (case when isnull(@손보보수전교육이수여부,0) = 0 then 'F' else 'T' end)
		set @손보보수교육이수여부		= (case when isnull(@손보보수교육이수여부,0) = 0 then 'F' else 'T' end)

		BEGIN TRAN
		--보수교육이력(생보)
        IF ISDATE(@생보보수교육시작일자) = 1 AND ISDATE(@생보보수교육종료일자) = 1
			BEGIN
				IF @생보보수전교육이수여부 = 'F' AND @생보보수교육이수여부 = 'T'
					BEGIN
						IF @오늘 >= @생보보수교육시작일자
							BEGIN
								UPDATE  사원_보수교육이력
								SET     보수교육이수여부	= @생보보수교육이수여부

								,       수정사원코드	= @등록사원코드
								,       수정일자		= GETDATE()

								WHERE   사원코드 = @사원코드
								AND     보수교육구분 = 'ED0101'
								AND     보수교육시작일 = @생보보수교육시작일자
								AND     보수교육종료일 = @생보보수교육종료일자
								;

				
								--신규 보수교육 기간 등록
								--2년씩 증가
								IF NOT EXISTS   (
														SELECT  1
														FROM    사원_보수교육이력
														WHERE   사원코드 = @사원코드
														AND		보수교육구분 = 'ED0101'
														AND     보수교육시작일 = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @생보보수교육시작일자), 112), 1, 8 )
														AND     보수교육종료일 = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @생보보수교육종료일자), 112), 1, 8 )
														)
										BEGIN
											INSERT INTO 사원_보수교육이력
														(   사원코드
														,   보수교육구분
														,   보수교육시작일
														,   보수교육종료일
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
				IF @손보보수전교육이수여부 = 'F' AND @손보보수교육이수여부 = 'T'
				BEGIN
					IF @오늘 >= @손보보수교육시작일자
						BEGIN
							UPDATE  사원_보수교육이력
							SET     보수교육이수여부      = @손보보수교육이수여부

							,       수정사원코드   = @등록사원코드
							,       수정일자   = GETDATE()

							WHERE   사원코드 = @사원코드
							AND     보수교육구분 = 'ED0102'
							AND     보수교육시작일 = @손보보수교육시작일자
							AND     보수교육종료일 = @손보보수교육종료일자
							;

				
							--신규 보수교육 기간 등록
							--2년씩 증가
							IF NOT EXISTS   (
												SELECT  1
												FROM    사원_보수교육이력
												WHERE   사원코드 = @사원코드
												AND     보수교육구분 = 'ED0102'
												AND     보수교육시작일 = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @손보보수교육시작일자), 112), 1, 8 )
												AND     보수교육종료일 = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @손보보수교육종료일자), 112), 1, 8 )
												)
								BEGIN
									INSERT INTO 사원_보수교육이력
												(   사원코드
												,   보수교육구분
												,   보수교육시작일
												,   보수교육종료일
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

		IF @@ERROR > 0 
			ROLLBACK TRAN 
		ELSE 
			COMMIT TRAN

END
