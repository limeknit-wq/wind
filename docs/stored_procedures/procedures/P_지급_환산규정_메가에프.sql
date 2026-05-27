
--  구 vfc -> 신 vfc 이관 2021.03.08 완료
CREATE PROCEDURE [dbo].[P_지급_환산규정_메가에프](
	 @구분		 VARCHAR(1) = 'I' 
	,@SEQ		 INT	= 0
	,@사업단		 VARCHAR(10) = ''
	,@본부		 VARCHAR(10) = ''
	,@지점		 VARCHAR(10) = ''
	,@보험사코드 VARCHAR(20) = ''
	,@보험사구분 VARCHAR(10) = ''
	,@상품구분	 VARCHAR(20) = ''
	,@납입시작	 INT = 0
	,@납입종료	 INT = 0
	,@납입주기	 VARCHAR(20) = ''
	,@상품코드	 VARCHAR(20) = ''
	,@상품명	 VARCHAR(100) = ''
	,@지급기준	 VARCHAR(10) = ''
	,@시작일자	 VARCHAR(8) = ''
	,@종료일자	 VARCHAR(8) = ''
	,@조정율	 VARCHAR(13) = ''
	,@조정율2	 VARCHAR(13) = ''
	,@조정율3	 VARCHAR(13) = ''
	,@종료구분	 VARCHAR(1) = 'N'
	,@등록자	 VARCHAR(15) = ''
 )
 AS
 BEGIN

	SET NOCOUNT ON

	DECLARE
		 @n조정율	FLOAT
		,@n조정율2	FLOAT
		,@n조정율3	FLOAT
		,@nMsg		VARCHAR(100)

	IF @구분 = 'I'    
    BEGIN
		BEGIN TRY
			IF @조정율 = ''		SET @n조정율  = 0		ELSE  SET @n조정율	= CONVERT(FLOAT,@조정율)
			IF @조정율2 = ''	SET @n조정율2 = 0		ELSE  SET @n조정율2	= CONVERT(FLOAT,@조정율2)
			IF @조정율3 = ''	SET @n조정율3 = 0		ELSE  SET @n조정율3	= CONVERT(FLOAT,@조정율3)
		END TRY
		BEGIN CATCH
		    SELECT @nMsg  = '조정율 등록에 실패 하였습니다.'
			RAISERROR(@nMsg,16, 1, '', '', '')
			RETURN
		END CATCH

		SELECT @보험사구분 = CASE WHEN STR_RELATION2 = 'L' THEN '생보'
								  WHEN STR_RELATION2 = 'N' THEN '손보'
								  ELSE ''
							 END
		FROM	SY_HRCODE (NOLOCK)
		WHERE	CL_CODE = 'IS01'
		AND		CD_CODE = @보험사코드

	 UPDATE A 
	    SET  본부		= @사업단
			,지사		= @본부
			,지점		= @지점
			,보험사코드	= @보험사코드
			,보험사구분	= @보험사구분
			,상품구분	= @상품구분
			,납입시작	= @납입시작
			,납입종료	= @납입종료
			,납입주기	= @납입주기
			,상품코드	= @상품코드
			,상품명		= @상품명
			,지급기준	= @지급기준
			,시작일자	= @시작일자
			,종료일자	= @종료일자
			,조정율		= @조정율
			,조정율2	= @조정율2
			,조정율3	= @조정율3
			,종료구분	= @종료구분
			,등록자		= @등록자      
       FROM 지급_환산규정 A
      WHERE SEQ = @SEQ
     
      IF @@ROWCOUNT = 0 
	     INSERT INTO 지급_환산규정(본부,지사,지점,보험사코드,보험사구분,상품구분,납입시작,납입종료,납입주기,상품코드,상품명,지급기준
								  ,시작일자,종료일자,조정율,조정율2,조정율3,종료구분,등록자)
	     VALUES(@사업단,@본부,@지점,@보험사코드,@보험사구분,@상품구분,@납입시작,@납입종료,@납입주기,@상품코드,@상품명,@지급기준
				,@시작일자,@종료일자,@n조정율,@n조정율2,@n조정율3,@종료구분,@등록자)
    END -- END OF IF : I

	IF @구분 = 'D'
		DELETE 	지급_환산규정 WHERE SEQ = @SEQ	

END

-- SELECT * FROM 지급_환산규정 본부 지사 지점
