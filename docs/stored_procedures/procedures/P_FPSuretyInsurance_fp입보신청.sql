-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.01
-- Description:	FP 입보 신청
-- drop PROCEDURE P_FPSuretyInsurance_fp입보신청
-- =============================================
CREATE PROCEDURE [dbo].[P_FPSuretyInsurance_fp입보신청]
@TABINDEX				AS NVARCHAR(1)
,@MOD					AS NVARCHAR(2)
, @신청일자				AS NVARCHAR(8)		
, @사원코드				AS NVARCHAR(10)		
, @일련번호				AS BIGINT			
, @사원명				AS NVARCHAR(30)		
, @소속지점코드			AS NVARCHAR(10)		
, @주민번호				AS NVARCHAR(20)		
, @전화번호				AS NVARCHAR(15)		
, @가입방식				AS NVARCHAR(10)		
, @신용조회동의여부		AS NVARCHAR(1)		
, @신청가입금액			AS NUMERIC(18, 0)		-- 0: 신청금액
, @보험시작일			AS NVARCHAR(8)		
, @보험종료일			AS NVARCHAR(8)		
, @계약시작일			AS NVARCHAR(8)		
, @계약종료일			AS NVARCHAR(8)		
, @입금여부				AS NVARCHAR(1)		
, @입금일자				AS NVARCHAR(8)		
, @입금자명				AS NVARCHAR(50)		
, @보험료				AS NUMERIC(18, 0)	
, @가입가능여부			AS NVARCHAR(1)		
, @불능사유				AS NVARCHAR(50)		
, @타사가입내역			AS NVARCHAR(50)		
, @가입가능금액			AS NUMERIC(18, 0)	
, @가능조건				AS NVARCHAR(50)		
, @심사상태				AS NVARCHAR(10)					-- 처리상태
, @송금상태				AS NVARCHAR(1)
, @송금월				AS NVARCHAR(6)
, @최종청구일자			AS NVARCHAR(8)
, @비고1				AS NVARCHAR(50)		
											
, @사서함번호			AS NVARCHAR(20)		
, @증권번호				AS NVARCHAR(20)		
, @증서번호				AS NVARCHAR(20)		
, @공제금액				AS NUMERIC(18, 0)	
, @공제년월				AS NVARCHAR(6)	

, @갱신일자             as varchar(8) 
, @증액일자				AS NVARCHAR(8)		
, @증액금액				AS NUMERIC(18, 0)
, @감액일자				AS NVARCHAR(8)		
, @감액금액				AS NUMERIC(18, 0)    	
, @가입금액				AS NUMERIC(18, 0)	
, @보험상태				AS NVARCHAR(10)		
, @비고2				AS NVARCHAR(50)	

, @청구여부				AS NVARCHAR(1)	

-- 보증보험청구
, @청구금액				AS NUMERIC(13, 0)
, @지급금액				AS NUMERIC(13, 0)
, @보상완료일			AS NVARCHAR(8)
											
, @NO_REGIST			AS NVARCHAR(10)		
, @인정금액             as numeric(18,0)
, @최초발생년월         varchar(6) = ''
, @미환수금액           numeric(18,0) = 0
, @서울보증한도         numeric(18,0) = 0
, @보증보험동의일자		varchar(8) = ''
, @APP동의일자			varchar(8) = ''
	
AS
BEGIN
	
	SET NOCOUNT ON;
	IF @TABINDEX = '3'	-- 보증보험청구
	BEGIN
		IF @MOD = 'IU'
		BEGIN
			UPDATE	사원_FP입보관리_보증보험청구
			
			SET		  청구금액		= @청구금액
					, 지급금액		= @지급금액
					, 보상완료일	= @보상완료일
					, 비고1			= @비고1		
					, 수정사원코드  = @NO_REGIST
					, 수정일자		= GETDATE()
 			
			WHERE	 사원코드		= @사원코드
			AND		 증권번호		= @증권번호
			AND		 일련번호		= @일련번호
		END

		ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM 사원_FP입보관리_보증보험청구
			WHERE		사원코드		= @사원코드
			AND			증권번호		= @증권번호
			AND			일련번호		= @일련번호
		END
	END


	ELSE	-- 그 외 
	BEGIN
		IF @MOD = 'IU'
			BEGIN
					IF NOT EXISTS	(
										SELECT	1
										FROM	사원_FP입보관리
										WHERE	신청일자 = @신청일자
										AND		사원코드 = @사원코드
										AND		일련번호 = @일련번호	
										)

						INSERT INTO 사원_FP입보관리( 
									 신청일자
									, 사원코드
									, 사원명
									, 소속지점코드
									, 주민번호
									, 전화번호
									, 가입방식
									, 신용조회동의여부
									, 신청가입금액
									, 사서함번호
									, 증권번호
									, 증서번호
									, 보험시작일
									, 보험종료일
									, 계약시작일
									, 계약종료일
									, 입금여부
									, 입금일자
									, 입금자명
									, 보험료
									, 공제금액
									, 공제년월
									, 갱신일자
									, 증액일자
									, 증액금액
									, 가입가능여부
									, 불능사유
									, 타사가입내역
									, 가입가능금액
									, 가능조건
									, 가입금액
									, 심사상태
									, 송금상태
									, 송금월
									, 보험상태
									, 최종청구일자
									, 비고1
									, 비고2
									, 서울보증한도
									, 보증보험동의일자
									, APP동의일자
									, 등록자ID
									, 등록일자
									, 수정자ID
									, 수정일자
							) VALUES ( 
									  @신청일자
									, @사원코드
									, @사원명
									, @소속지점코드
									, @주민번호
									, @전화번호
									, @가입방식
									, @신용조회동의여부
									, @신청가입금액
									, @사서함번호
									, @증권번호
									, @증서번호
									, @보험시작일
									, @보험종료일
									, @계약시작일
									, @계약종료일
									, @입금여부
									, @입금일자
									, @입금자명
									, @보험료
									, 0
									, @공제년월
									, @갱신일자
									, @증액일자
									, 0
									, @가입가능여부
									, @불능사유
									, @타사가입내역
									, @가입가능금액
									, @가능조건
									, @신청가입금액  --@가입금액
									, @심사상태
									, 'F'
									, @송금월
									, @보험상태
									, @최종청구일자
									, @비고1
									, @비고2
									, @서울보증한도
									, @보증보험동의일자
									, @APP동의일자
									, @NO_REGIST
									, GETDATE()
									, @NO_REGIST
									, GETDATE()
							) 

					ELSE
					BEGIN
						UPDATE	사원_FP입보관리
						   SET	  주민번호			= @주민번호	
								, 전화번호			= @전화번호	
								, 가입방식			= @가입방식	
								, 신용조회동의여부	= @신용조회동의여부	
								, 신청가입금액		= @신청가입금액	
								, 사서함번호		= @사서함번호	
								, 증권번호			= @증권번호	
								, 증서번호			= @증서번호	
								, 보험시작일		= @보험시작일	
								, 보험종료일		= @보험종료일	
								, 계약시작일		= @계약시작일	
								, 계약종료일		= @계약종료일	
								, 입금여부			= @입금여부	
								, 입금일자			= @입금일자	
								, 입금자명			= @입금자명	
								, 보험료			= @보험료	
								, 공제금액			= ISNULL(@공제금액,0)		
								, 공제년월			= @공제년월	

								, 갱신일자          = @갱신일자
								, 증액일자			= @증액일자	
								, 증액금액			= ISNULL(@증액금액,0)	
								, 감액일자			= @감액일자	
								, 감액금액			= ISNULL(@감액금액,0)	
								, 가입가능여부		= @가입가능여부	
								, 불능사유			= @불능사유
								, 타사가입내역		= @타사가입내역
								, 가입가능금액		= @가입가능금액
								, 가능조건			= @가능조건
								, 가입금액			= @가입금액
								, 심사상태			= @심사상태
								, 송금상태			= (case when  @송금상태 = 1 then 'T' else 'F' end)
								, 송금월			= @송금월
								, 보험상태			= (CASE WHEN @TABINDEX = '0' and @심사상태 = 'S02' THEN 'IS8701' ELSE @보험상태 END)
								, 최종청구일자		= @최종청구일자
								, 인정금액          = @인정금액
								, 비고1				= @비고1
								, 비고2				= @비고2
								, 서울보증한도      = @서울보증한도
								, 보증보험동의일자  = @보증보험동의일자
								, APP동의일자		= @APP동의일자
								, 수정자ID			= @NO_REGIST
								, 수정일자			= GETDATE()

						 WHERE	신청일자			= @신청일자	
						 AND	사원코드			= @사원코드
						 AND	일련번호			= @일련번호

						 IF @청구여부 = '1'
							--if @@ROWCOUNT > 0
									INSERT INTO	사원_FP입보관리_보증보험청구
												(
												  사원코드
												, 증권번호
												, 청구일자
												, 가입방식
												, 가입금액
												, 사서함번호
												, 보험시작일
												, 보험종료일
												, 계약시작일
												, 계약종료일
												--, 청구금액
												--, 지급금액
												--, 보상완료일
												, 최초발생년월
												, 미환수금액 
												, 등록사원코드
												, 등록일자
												, 수정사원코드
												, 수정일자
												)
									SELECT		@사원코드, @증권번호, @최종청구일자, @가입방식, @가입금액, @사서함번호, @보험시작일,
									            @보험종료일, @계약시작일, @계약종료일,@최초발생년월,@미환수금액, @NO_REGIST, GETDATE(), @NO_REGIST, GETDATE()	
					END

			END

		IF @MOD = 'D'
			BEGIN
				DELETE FROM 사원_FP입보관리
				WHERE		신청일자	= @신청일자
				AND			사원코드	= @사원코드
				AND			일련번호	= @일련번호
			END
	END
END

