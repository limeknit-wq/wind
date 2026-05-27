-- Type: SQL_SCALAR_FUNCTION

 -- 신전산 MegaNet 반영 완료

/*********************************************************************
               수수료 지급율 (사원별) 표준

-- 1.생성일자: 2017.05.18 (백성흠)
*********************************************************************/

CREATE FUNCTION [dbo].[f_지급_규정정의_표준_사원]
(
	 @사원코드	 varchar(15)
	,@보험사코드 varchar(10)
	,@보험사구분 varchar(10)
	,@계약일자	 varchar(10)
	,@상품보종	 varchar(10)
	,@본부코드	 varchar(15)
)
RETURNS INT
AS
BEGIN
	DECLARE
	     @NSEQ	        INT = 0
		
	-- 규정 찾기 (시작) --------------------------------------------------------------
	--1.보험사코드,계약일자,보험사구분,상품보종 매칭
	SELECT	@NSEQ = SEQ
	FROM	지급_유지규정_표준_사원 (NOLOCK)
	WHERE	사원코드	= @사원코드	
	AND     본부코드    = @본부코드  --※사원이 본부별로 이동할 수 있으므로 조회 본부코드 반영해야 함
	AND		보험사코드	= @보험사코드
	AND		(@계약일자 BETWEEN 시작일자 AND 종료일자)
	AND		보험사구분	= @보험사구분
	AND		상품보종	= @상품보종   --장기/일반/자동차
	
	--2.계약일자,보험사구분,상품보종 매칭
	IF @NSEQ = 0
	BEGIN	    
		SELECT	@NSEQ = SEQ
		FROM	지급_유지규정_표준_사원 (NOLOCK)
		WHERE	사원코드	= @사원코드		
		AND     본부코드    = @본부코드  --※사원이 본부별로 이동할 수 있으므로 조회 본부코드 반영해야 함
		AND		보험사코드	= ''
		AND		(@계약일자 BETWEEN 시작일자 AND 종료일자)
		AND		보험사구분	= @보험사구분
		AND		상품보종	= @상품보종   --장기/일반/자동차
	END -- ENF OF IF

	--3.계약일자,보험사구분 매칭
	IF @NSEQ = 0
	BEGIN	    
		SELECT	@NSEQ = SEQ
		FROM	지급_유지규정_표준_사원 (NOLOCK)
		WHERE	사원코드	= @사원코드
		AND     본부코드    = @본부코드  --※사원이 본부별로 이동할 수 있으므로 조회 본부코드 반영해야 함		
		AND		보험사코드	= ''
		AND		(@계약일자 BETWEEN 시작일자 AND 종료일자)
		AND		보험사구분	= @보험사구분
		AND		상품보종	= ''          --장기/일반/자동차
	END -- ENF OF IF
	-- 규정 찾기 (끝) --------------------------------------------------------------

	
	GOTO NRESULT;

	-- RETURN THE RESULT OF THE FUNCTION
NRESULT:

	RETURN @NSEQ;

END
