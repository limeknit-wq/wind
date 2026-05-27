-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.13
-- Description:	보험사 이행보증 저장

-- SELECT * FROM 보험사별_입보_예금질권
-- =============================================
CREATE PROCEDURE [dbo].[P_InsurePerformanceBond_보험사이행보증_저장]
@TABINDEX				AS NVARCHAR(2)		-- 0: 보험사입보총괄 1: 이행보증 2:예금증권 3:보증대체	4:콘도질권
, @MOD					AS NVARCHAR(2)
, @보험사코드			AS NVARCHAR(10)
, @은행코드				AS NVARCHAR(10)
, @질권완료일			AS NVARCHAR(8)
, @일련번호				AS INT
, @계좌번호				AS NVARCHAR(20)
, @통장만기일			AS NVARCHAR(8)
, @상태					AS NVARCHAR(10)
, @금액					AS NUMERIC(18, 0)
, @비고					AS NVARCHAR(1000)

, @영업보증_시작일		AS NVARCHAR(8)
, @영업보증_종료일		AS NVARCHAR(8)
, @영업보증_가입금액	AS NUMERIC(18, 0)
, @영업보증_갱신일		AS NVARCHAR(8)
, @영업보증_보험료		AS NUMERIC(18, 0)
, @이행보증_시작일		AS NVARCHAR(8)
, @이행보증_종료일		AS NVARCHAR(8)
, @이행보증_가입금액	AS NUMERIC(18, 0)
, @이행보증_갱신일		AS NVARCHAR(8)
, @이행보증_보험료		AS NUMERIC(18, 0)
, @이행보증_상태		AS NVARCHAR(20)

, @증권번호				AS NVARCHAR(50)
, @가입일자				AS NVARCHAR(8)
, @상품명				AS NVARCHAR(100)
, @보험료				AS NUMERIC(18, 0)
, @실납입보험료			AS NUMERIC(18, 0)
, @납입횟수				AS INT
, @최종월도				AS NVARCHAR(6)
, @납입방법				AS NVARCHAR(20)
, @최종납입보험료		AS NUMERIC(18, 0)
, @예상해약환급금		AS NUMERIC(18, 0)
, @예상해약환급율		AS NUMERIC(5, 2)
, @만기일				AS NVARCHAR(8)

, @회원번호				AS NVARCHAR(15)
, @콘도명				AS NVARCHAR(50)
, @지역					AS NVARCHAR(8)
, @면적					AS NVARCHAR(15)
, @계약일자				AS NVARCHAR(8)
, @만기일자				AS NVARCHAR(8)
, @입회보증금			AS NUMERIC(18, 0)
, @시설관리유지료		AS NUMERIC(18, 0)
, @질권자_보험사코드	AS NVARCHAR(10)
, @질권설정액			AS NUMERIC(18, 0)

, @등록수정사번			AS NVARCHAR(10)
	
AS
BEGIN
	
	SET NOCOUNT ON;

	IF @TABINDEX = '1' -- 이행보증
	BEGIN
		IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
					SELECT	1
					FROM	보험사별_입보_이행보증
					WHERE	보험사코드			= @보험사코드
					AND		영업보증_시작일		= @영업보증_시작일
				--	AND		영업보증_종료일		= @영업보증_종료일
				)

				INSERT INTO 보험사별_입보_이행보증
							(
							  보험사코드
							, 영업보증_시작일
							, 영업보증_종료일
							, 영업보증_가입금액
							, 영업보증_갱신일
							, 영업보증_보험료
							, 이행보증_시작일
							, 이행보증_종료일
							, 이행보증_가입금액
							, 이행보증_갱신일
							, 이행보증_보험료
							, 이행보증_상태
							, 비고
							, 등록사원코드
							, 등록일자
							, 수정사원코드
							, 수정일자
							)
				VALUES		(
							  @보험사코드
							, @영업보증_시작일
							, @영업보증_종료일
							, @영업보증_가입금액
							, @영업보증_갱신일
							, @영업보증_보험료
							, @이행보증_시작일
							, @이행보증_종료일
							, @이행보증_가입금액
							, @이행보증_갱신일
							, @이행보증_보험료
							, @이행보증_상태
							, @비고
							
							, @등록수정사번
							, GETDATE()
							, @등록수정사번
							, GETDATE()	
							)
			ELSE
				UPDATE	보험사별_입보_이행보증
				
				SET		영업보증_종료일	= @영업보증_종료일
						, 영업보증_가입금액 = @영업보증_가입금액
						, 영업보증_갱신일 = @영업보증_갱신일
						, 영업보증_보험료 = @영업보증_보험료
						, 이행보증_시작일 = @이행보증_시작일
						, 이행보증_종료일 = @이행보증_종료일
						, 이행보증_가입금액 = @이행보증_가입금액
						, 이행보증_갱신일 = @이행보증_갱신일
						, 이행보증_보험료 = @이행보증_보험료
						, 이행보증_상태 = @이행보증_상태
						, 비고 = @비고

						, 수정사원코드	= @등록수정사번
						, 수정일자		= GETDATE()

				WHERE	보험사코드		= @보험사코드
				AND		영업보증_시작일	= @영업보증_시작일
				--AND		영업보증_종료일	= @영업보증_종료일
		END
		
		ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM 보험사별_입보_이행보증
			WHERE		보험사코드		= @보험사코드
			AND			영업보증_시작일	= @영업보증_시작일
			--AND			영업보증_종료일	= @영업보증_종료일
		END
	END



	ELSE IF @TABINDEX = '2'	-- 예금증권
	BEGIN
		IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
					SELECT	1
					FROM	보험사별_입보_예금질권
					WHERE	보험사코드	= @보험사코드
					AND		은행코드	= @은행코드
					AND		질권완료일	= @질권완료일
				)

				INSERT INTO 보험사별_입보_예금질권
							(
							  보험사코드
							, 은행코드
							, 질권완료일
							, 계좌번호
							, 통장만기일
							, 상태
							, 금액
							, 비고
							, 등록사원코드
							, 등록일자
							, 수정사원코드
							, 수정일자
							)
				VALUES		(
							  @보험사코드
							, @은행코드
							, @질권완료일
							, @계좌번호
							, @통장만기일
							, @상태
							, @금액
							, @비고
							
							, @등록수정사번
							, GETDATE()
							, @등록수정사번
							, GETDATE()	
							)
			ELSE
				UPDATE	보험사별_입보_예금질권
				
				SET		  계좌번호		= @계좌번호
						, 통장만기일	= @통장만기일
						, 상태			= @상태
						, 금액			= @금액
						, 비고			= @비고
						, 수정사원코드	= @등록수정사번
						, 수정일자		= GETDATE()

				WHERE	보험사코드		= @보험사코드
				AND		은행코드		= @은행코드
				AND		질권완료일		= @질권완료일
		END
		
		ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM 보험사별_입보_예금질권
			WHERE		보험사코드		= @보험사코드
			AND			은행코드		= @은행코드
			AND			질권완료일		= @질권완료일
		END

	END

	ELSE IF @TABINDEX = '3'	-- 보증대체
	BEGIN
		IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
					SELECT	1
					FROM	보험사별_입보_이행보증대체보험가입
					WHERE	보험사코드	= @보험사코드
					AND		증권번호	= @증권번호
					AND		가입일자	= @가입일자
				)

				INSERT INTO 보험사별_입보_이행보증대체보험가입
							(
							  보험사코드
							, 증권번호
							, 가입일자
							, 상품명
							, 보험료
							, 실납입보험료
							, 납입횟수
							, 최종월도
							, 납입방법
							, 상태
							, 최종납입보험료
							, 예상해약환급금
							, 예상해약환급율
							, 만기일
							, 비고
							, 등록사원코드
							, 등록일자
							, 수정사원코드
							, 수정일자
							)
				VALUES		(
							  @보험사코드
							, @증권번호
							, @가입일자
							, @상품명
							, @보험료
							, @실납입보험료
							, @납입횟수
							, @최종월도
							, @납입방법
							, @상태
							, @최종납입보험료
							, @예상해약환급금
							, @예상해약환급율
							, @만기일
							, @비고
							
							, @등록수정사번
							, GETDATE()
							, @등록수정사번
							, GETDATE()	
							)
			ELSE
				UPDATE	보험사별_입보_이행보증대체보험가입
				
				SET		 상품명				= @상품명
						, 보험료			= @보험료
						, 실납입보험료		= @실납입보험료
						, 납입횟수			= @납입횟수
						, 최종월도			= @최종월도
						, 납입방법			= @납입방법
						, 상태				= @상태
						, 최종납입보험료	= @최종납입보험료
						, 예상해약환급금	= @예상해약환급금
						, 예상해약환급율	= @예상해약환급율
						, 만기일			= @만기일
						, 비고				= @비고

						, 수정사원코드		= @등록수정사번
						, 수정일자			= GETDATE()

				WHERE	보험사코드			= @보험사코드
				AND		증권번호			= @증권번호
				AND		가입일자			= @가입일자
		END
		
		ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM 보험사별_입보_이행보증대체보험가입
			WHERE		보험사코드	= @보험사코드
			AND			증권번호	= @증권번호
			AND			가입일자	= @가입일자
		END

	END

	ELSE IF @TABINDEX = '4'	-- 콘도질권
	BEGIN
		IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
					SELECT	1
					FROM	보험사별_입보_콘도현황
					WHERE	일련번호	= @일련번호
				)

				INSERT INTO 보험사별_입보_콘도현황
							(
							  회원번호
							, 콘도명
							, 지역
							, 면적
							, 계약일자
							, 만기일자
							, 입회보증금
							, 시설관리유지료
							, 질권자_보험사코드
							, 질권설정액
							, 비고
							, 등록사원코드
							, 등록일자
							, 수정사원코드
							, 수정일자
							)
				VALUES		(
							  @회원번호
							, @콘도명
							, @지역
							, @면적
							, @계약일자
							, @만기일자
							, @입회보증금
							, @시설관리유지료
							, @질권자_보험사코드
							, @질권설정액
							, @비고
							
							, @등록수정사번
							, GETDATE()
							, @등록수정사번
							, GETDATE()	
							)
			ELSE
				UPDATE	보험사별_입보_콘도현황
				
				SET		  회원번호			= @회원번호
						, 콘도명			= @콘도명
						, 지역				= @지역
						, 면적				= @면적
						, 계약일자			= @계약일자
						, 만기일자			= @만기일자
						, 입회보증금		= @입회보증금
						, 시설관리유지료	= @시설관리유지료
						, 질권자_보험사코드 = @질권자_보험사코드
						, 질권설정액		= @질권설정액
						, 비고				= @비고

						, 수정사원코드		= @등록수정사번
						, 수정일자			= GETDATE()

				WHERE	일련번호			= @일련번호
		END
		
		ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM 보험사별_입보_콘도현황
			WHERE		일련번호	= @일련번호
		END

	END
   
END

