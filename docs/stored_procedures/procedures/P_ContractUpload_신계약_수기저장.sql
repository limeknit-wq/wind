







-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.08.14
-- Description: 신계약 데이터 수기저장

-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_신계약_수기저장]
@구분					AS VARCHAR(1)
, @계약일자				AS VARCHAR(8)
, @보험사코드			AS VARCHAR(10)
, @증권번호				AS VARCHAR(50)
, @보험사구분			AS VARCHAR(10)
, @모집사원코드			AS VARCHAR(10)
, @상품명				AS VARCHAR(200)
, @보종코드				AS VARCHAR(10)
, @본인계약여부			AS VARCHAR(1)
, @보험사1차년환산		AS NUMERIC(18, 0)
, @납입방법				AS VARCHAR(10)
, @모집자구분			AS VARCHAR(2)
, @쉐어율				AS NUMERIC(5, 2)	-- 10,20,30...100 까지로서 10단위로 입력해야하며, [보험사코드,증권번호,사원코드]가 KEY로 5명 초과로 INSERT 할 수 없다.
, @합계보험료			AS NUMERIC(18, 0)
, @MIP					AS NUMERIC(18, 0)
, @MC					AS NUMERIC(18, 0)
, @조정율				AS NUMERIC(10, 4)
, @등록사원코드			AS VARCHAR(10)
, @수정사원코드			AS VARCHAR(10)


AS

DECLARE @ERR_MSG            as varchar(300)

BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN

	IF @구분 = 'I'
	BEGIN
		--수기등록 데이터 존재시(단, CS대상자가 1~5명까지 해당해야한다.)
		IF (
			SELECT 
				--입력되어있는 cs대상자 카운트가 4명까지인 경우. 1명 insert 처리 가능하다. 
				CASE WHEN COUNT(*) <= 4 AND COUNT(*) > 0 THEN 'T' ELSE 'F' END
			FROM 계약_수기입력계약
			WHERE 보험사코드	= @보험사코드
			  AND 증권번호		= @증권번호
		) = 'T'
		BEGIN
			--쉐어율 100 초과인 경우
			IF @쉐어율 > 100 
			BEGIN
				set @ERR_MSG = 'CS비율이 100 초과하여 등록하실 수 없습니다. 입력항목(CS비율)을 확인바랍니다.'
				Raiserror(@ERR_MSG,16, -1, '', '', '')
				return -1 
			END

			--쉐어율 10 단위가 아닌 경우 제어(10,20...100 으로 10단위가 규칙이다.)
			ELSE IF @쉐어율 % 10 <> 0
			BEGIN
				set @ERR_MSG = 'CS비율이 10의 배수로 입력되지 않았습니다. 입력항목(CS비율)을 확인바랍니다.'
				Raiserror(@ERR_MSG,16, -1, '', '', '')
				return -1 
			END

			--쉐어율 0 이하인 경우 제어.
			ELSE IF @쉐어율 <= 0
			BEGIN
				set @ERR_MSG = 'CS비율이 0 이하로 입력 될 수 없습니다. 입력항목(CS비율)을 확인바랍니다.'
				Raiserror(@ERR_MSG,16, -1, '', '', '')
				return -1 
			END

			--수기등록 데이터 존재하면서 쉐어율 5명sum이 100초과안하는 경우 체크.
			IF  (
				SELECT 
					CASE
						WHEN @쉐어율 < 0 THEN 'F'  
						WHEN ISNULL(SUM(쉐어율),0) + @쉐어율 > 100 OR ISNULL(SUM(쉐어율),0) + @쉐어율 < 0 THEN 'F' 
						WHEN ISNULL(SUM(쉐어율),0) + @쉐어율 <= 100 AND @쉐어율 > 0 THEN 'T' 
					END
				FROM 계약_수기입력계약
				WHERE 보험사코드	= @보험사코드
				  AND 증권번호		= @증권번호
				GROUP BY 보험사코드, 증권번호
			) = 'T'
			BEGIN
			INSERT INTO 계약_수기입력계약(
					계약일자		, 보험사코드	, 증권번호		, 보험사구분		, 모집사원코드
					, 상품명		, 보종코드		, 본인계약여부	, 보험사1차년환산	, 납입방법		
					, 모집자구분	, 쉐어율		, 합계보험료	, MIP				, MC				
					, 조정율		, 등록사원코드	, 등록일자		
			) VALUES (
					@계약일자		, @보험사코드	, @증권번호		, @보험사구분		, @모집사원코드
					, @상품명		, @보종코드		, @본인계약여부	, @보험사1차년환산	, @납입방법		
					, @모집자구분	, @쉐어율		, @합계보험료	, @MIP				, @MC				
					, @조정율		, @등록사원코드	, GETDATE()		
			)
			END
			--수기등록 데이터 존재하면서 쉐어율 5명sum이 100초과하는 경우 체크.
			ELSE
			BEGIN
				set @ERR_MSG = 'CS비율이 100 초과하여 등록하실 수 없습니다.'
				Raiserror(@ERR_MSG,16, -1, '', '', '')
				return -1 
			END
		END

		--등록된 CS비율 대상자 5명 이상인 경우 등록제한.
		ELSE IF (
			SELECT 
				CASE WHEN COUNT(*) >= 5 THEN 'T' ELSE 'F' END
			FROM 계약_수기입력계약
			WHERE 보험사코드	= @보험사코드
			  AND 증권번호		= @증권번호
		) = 'T'
		BEGIN
			set @ERR_MSG = 'CS비율 대상자가 5명을 초과하여 등록하실 수 없습니다.'
			Raiserror(@ERR_MSG,16, -1, '', '', '')
			return -1 
		END

		--신규 수기등록
		ELSE
		BEGIN
			--쉐어율 100 초과인 경우
			IF @쉐어율 > 100 
			BEGIN
				set @ERR_MSG = 'CS비율이 100 초과하여 등록하실 수 없습니다. 입력항목(CS비율)을 확인바랍니다.'
				Raiserror(@ERR_MSG,16, -1, '', '', '')
				return -1 
			END

			--쉐어율 10 단위가 아닌 경우 제어(10,20...100 으로 10단위가 규칙이다.)
			ELSE IF @쉐어율 % 10 <> 0
			BEGIN
				set @ERR_MSG = 'CS비율이 10의 배수로 입력되지 않았습니다. 입력항목(CS비율)을 확인바랍니다.'
				Raiserror(@ERR_MSG,16, -1, '', '', '')
				return -1 
			END

			--쉐어율 0 이하인 경우 제어.
			ELSE IF @쉐어율 <= 0
			BEGIN
				set @ERR_MSG = 'CS비율이 0 이하로 입력 될 수 없습니다. 입력항목(CS비율)을 확인바랍니다.'
				Raiserror(@ERR_MSG,16, -1, '', '', '')
				return -1 
			END

			ELSE
			BEGIN
			INSERT INTO 계약_수기입력계약(
					계약일자		, 보험사코드	, 증권번호		, 보험사구분		, 모집사원코드
					, 상품명		, 보종코드		, 본인계약여부	, 보험사1차년환산	, 납입방법		
					, 모집자구분	, 쉐어율		, 합계보험료	, MIP				, MC				
					, 조정율		, 등록사원코드	, 등록일자		
			) VALUES (
					@계약일자		, @보험사코드	, @증권번호		, @보험사구분		, @모집사원코드
					, @상품명		, @보종코드		, @본인계약여부	, @보험사1차년환산	, @납입방법		
					, @모집자구분	, @쉐어율		, @합계보험료	, @MIP				, @MC				
					, @조정율		, @등록사원코드	, GETDATE()		
			)
			END
		END
	END

	IF @구분 = 'U'
	BEGIN
		--쉐어율 100 초과인 경우
		IF @쉐어율 > 100 
		BEGIN
			set @ERR_MSG = '입력한 CS비율이 100 초과하여 수정하실 수 없습니다. 입력항목(CS비율)을 확인바랍니다.'
			Raiserror(@ERR_MSG,16, -1, '', '', '')
			return -1 
		END

		--쉐어율 10 단위가 아닌 경우 제어(10,20...100 으로 10단위가 규칙이다.)
		ELSE IF @쉐어율 % 10 <> 0
		BEGIN
			set @ERR_MSG = '입력한 CS비율이 10의 배수로 입력되지 않았습니다. 입력항목(CS비율)을 확인바랍니다.'
			Raiserror(@ERR_MSG,16, -1, '', '', '')
			return -1 
		END

		--쉐어율 0 이하인 경우 제어.
		ELSE IF @쉐어율 <= 0
		BEGIN
			set @ERR_MSG = '입력한 CS비율이 0 이하로 입력 될 수 없습니다. 입력항목(CS비율)을 확인바랍니다.'
			Raiserror(@ERR_MSG,16, -1, '', '', '')
			return -1 
		END

		--쉐어율 5명이하의 SUM 100이하인 경우.
		--IF  (
		--		SELECT
		--			CASE
		--				WHEN @쉐어율 < 0 THEN 'F'  
		--				WHEN ISNULL(SUM(쉐어율),0) + @쉐어율 > 100 OR ISNULL(SUM(쉐어율),0) + @쉐어율 < 0 THEN 'F' 
		--				WHEN ISNULL(SUM(쉐어율),0) + @쉐어율 <= 100 AND @쉐어율 > 0 THEN 'T' 
		--			END AS 쉐어율TF
		--		FROM
		--		(
		--		SELECT 
		--			모집사원코드, 보험사코드, 증권번호, ISNULL(SUM(쉐어율),0) AS 쉐어율
		--		FROM 계약_수기입력계약
		--		WHERE 보험사코드	= @보험사코드
		--		  AND 증권번호		= @증권번호
		--		GROUP BY 보험사코드, 증권번호, 모집사원코드
		--		)A
		--		WHERE 모집사원코드 <> @모집사원코드	--수정하기전 해당 수정될 ROW의 CS비율 값은 제외하고 SUM 진행.
		--		GROUP BY 보험사코드, 증권번호
		--	) = 'T'

		--쉐어율 미입력인 경우 제어.
		IF(ISNULL(@쉐어율,0) = 0)
		BEGIN
			set @ERR_MSG = 'CS비율을 입력 후 저장해주세요.'
			Raiserror(@ERR_MSG,16, -1, '', '', '')
			return -1 
		END

		BEGIN

		--수기등록 수정
		UPDATE A 
		SET 상품명 = @상품명
			, 보종코드 = @보종코드
			, 조정율 = @조정율
			, 본인계약여부 = @본인계약여부
			, 보험사1차년환산 = @보험사1차년환산
			, 납입방법 = @납입방법
			, 쉐어율 = @쉐어율
			, 합계보험료 = @합계보험료
			, MIP = @MIP
			, MC = @MC
			, 수정사원코드 = @수정사원코드
			, 수정일자 = GETDATE()
		FROM 계약_수기입력계약 A
		WHERE 계약일자 = @계약일자
		  AND 보험사코드 = @보험사코드
		  AND 증권번호 = @증권번호
		  AND 모집사원코드 = @모집사원코드

		END

		--쉐어율 5명이하의 SUM 100이하인 경우가 아닌경우
		--ELSE
		--BEGIN
		--	set @ERR_MSG = 'CS비율이 100 초과하여 수정하실 수 없습니다.'
		--	Raiserror(@ERR_MSG,16, -1, '', '', '')
		--	return -1 
		--END
	END

	IF @구분 = 'D'
	BEGIN
		DELETE FROM 계약_수기입력계약
		WHERE 계약일자 = @계약일자
		  AND 보험사코드 = @보험사코드
		  AND 증권번호 = @증권번호
		  AND 모집사원코드 = @모집사원코드
	END

	END
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

