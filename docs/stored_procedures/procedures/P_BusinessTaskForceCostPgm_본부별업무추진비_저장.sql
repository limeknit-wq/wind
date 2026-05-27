-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.04
-- Description:	본사업무추진비 - 저장

-- =============================================
CREATE PROCEDURE [dbo].[P_BusinessTaskForceCostPgm_본부별업무추진비_저장]
@TABINDEX					AS NVARCHAR(1)
,@MOD						AS NVARCHAR(2)
, @일련번호					AS BIGINT
, @업적년월					AS NVARCHAR(8)
, @점포코드					AS NVARCHAR(10)
, @출금일자					AS NVARCHAR(8)
, @총수수료					AS NUMERIC(18, 0)
, @정산기준총수수료율		AS NUMERIC(10, 4)
, @정산기준총수수료			AS NUMERIC(18, 0)
, @공제후_업무추진대상액	AS NUMERIC(18, 0)
, @업무추진비비례_비율		AS NUMERIC(5, 2)
, @업무추진비비례_세전		AS NUMERIC(18, 0)
, @세금						AS NUMERIC(18,0)
, @업무추진비비례_세후		AS NUMERIC(18, 0)
, @업무추진비_기본			AS NUMERIC(18, 0)
, @업무추진비_송금액		AS NUMERIC(18, 0)
, @계좌						AS NVARCHAR(50)
, @은행						AS NVARCHAR(50)
, @예금주					AS NVARCHAR(50)


, @사원코드					AS NVARCHAR(10)
, @기본경비계산여부			AS NVARCHAR(1)

, @등록수정사번				AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	set @공제후_업무추진대상액 = isnull(@공제후_업무추진대상액,0);

    IF @TABINDEX = '0'
	BEGIN
		IF @MOD = 'IU'
		BEGIN

			IF EXISTS	(
						SELECT	1
						FROM	점포_본부별업무추진비
						WHERE	일련번호 = @일련번호
						)
				BEGIN
					UPDATE	점포_본부별업무추진비
					SET		  업적년월				= @업적년월
							, 점포코드				= @점포코드
							, 출금일자				= @출금일자
							, 총수수료				= @총수수료
							, 정산기준총수수료율	= @정산기준총수수료율
							, 정산기준총수수료		= @정산기준총수수료
							, 공제후_업무추진대상액 = @공제후_업무추진대상액
							, 업무추진비비례_비율	= @업무추진비비례_비율
							, 업무추진비비례_세전	= @업무추진비비례_세전
							, 세금					= @세금
							, 업무추진비비례_세후	= @업무추진비비례_세후
							, 업무추진비_기본		= @업무추진비_기본
							, 업무추진비_송금액		= @업무추진비_송금액
							, 계좌					= @계좌
							, 은행					= @은행
							, 예금주				= @예금주

							, 수정사원코드			= @등록수정사번
							, 수정일자				= GETDATE()
					
					WHERE	일련번호 = @일련번호

				END
			ELSE 
				BEGIN
				--신규등록
				INSERT INTO 점포_본부별업무추진비
							( 업적년월
							, 점포코드
							, 출금일자
							, 총수수료
							, 정산기준총수수료율
							, 정산기준총수수료
							, 공제후_업무추진대상액
							, 업무추진비비례_비율
							, 업무추진비비례_세전
							, 세금
							, 업무추진비비례_세후
							, 업무추진비_기본
							, 업무추진비_송금액
							, 계좌
							, 은행
							, 예금주
							, 등록사원코드
							, 등록일자
							, 수정사원코드
							, 수정일자
							)
					VALUES	( @업적년월
							, @점포코드
							, @출금일자
							, @총수수료
							, @정산기준총수수료율 / 100
							, @정산기준총수수료
							, @공제후_업무추진대상액
							, @업무추진비비례_비율 / 100
							, @업무추진비비례_세전
							, @세금
							, @업무추진비비례_세후
							, @업무추진비_기본
							, @업무추진비_송금액
							, @계좌
							, @은행
							, @예금주

							, @등록수정사번
							, GETDATE()
							, @등록수정사번
							, GETDATE()
							)
			
				END
		END

		ELSE IF @MOD = 'D'
			BEGIN
				DELETE FROM 점포_본부별업무추진비
				WHERE		일련번호 = @일련번호
			END
	END

	ELSE IF @TABINDEX = '1'
	BEGIN
		IF @MOD = 'IU'
		BEGIN
			IF EXISTS	(
						SELECT	1
						FROM	점포_본부별업무추진비_계정
						WHERE	일련번호 = @일련번호
						)
				BEGIN
					UPDATE	점포_본부별업무추진비_계정
					SET		  점포코드			= @점포코드
							, 사원코드			= @사원코드
							, 업무추진비_기본	= @업무추진비_기본
							, 계좌				= @계좌
							, 은행				= @은행
							, 예금주			= @예금주
							, 기본경비계산여부	= (case when @기본경비계산여부 = 1 then 'T' else 'F' end) 
							, 수정사원코드		= @등록수정사번
							, 수정일자			= GETDATE()

					WHERE	일련번호			= @일련번호
					;
				END
			ELSE
				BEGIN
					--신규등록
					INSERT INTO 점포_본부별업무추진비_계정
								(	
									  점포코드
									, 사원코드
									, 업무추진비_기본
									, 계좌
									, 은행
									, 예금주
									, 기본경비계산여부

									, 등록사원코드
									, 등록일자
									, 수정사원코드
									, 수정일자
								)
						VALUES	(	  @점포코드
									, @사원코드
									, @업무추진비_기본
									, @계좌
									, @은행
									, @예금주
									, (case when @기본경비계산여부 = 1 then 'T' else 'F' end) 

									, @등록수정사번
									, GETDATE()
									, @등록수정사번
									, GETDATE()
								)
					
				END
		END

		ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM 점포_본부별업무추진비_계정
			WHERE		일련번호 = @일련번호
		END
	END







END

