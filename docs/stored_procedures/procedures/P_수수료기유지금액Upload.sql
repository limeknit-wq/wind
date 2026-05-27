
 -- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:		김종진
-- Create date: 2015.05.13
-- Description:	 기 유지수수료 지급액 엑셀 업로드
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료기유지금액Upload](
	 @구분	VARCHAR(1) = 'I'-- I=insert, D=delete
	,@마감월 varchar(8) = ''
	,@등록자  varchar(15) = ''
	,@수금사원코드 varchar(15)  = ''
	,@보험사코드 varchar(20) = ''
    ,@증권번호 varchar(50) = ''
	,@계약일자 varchar(8) = ''
	,@상품명 varchar(100) = ''
	,@보험료  varchar(50) = ''
	,@환산보험료  varchar(50) = ''
	,@지급회차 varchar(10) = ''
	,@지급수수료 varchar(50) = ''
	,@사업단장코드  varchar(15) = ''
	,@지사장코드  varchar(15) = ''
	,@지점장코드  varchar(15) = ''
	,@팀장코드  varchar(15) = ''
	,@사업단장수수료 varchar(50) = ''
	,@지사장수수료 varchar(50) = ''
	,@지점장수수료 varchar(50) = ''
	,@팀장수수료 varchar(50) = ''
	,@SEQ      varchar(50) = ''
	,@계약자명 varchar(100) = ''
	,@상품종류 varchar(100) = ''
)	
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @n사업단 varchar(10) = '';
		
	-- SELECT	@N사업단 = 사업단
    SELECT	@N사업단 = 채널
	FROM	사원점포변경이력 (NOLOCK)
	WHERE	사원코드 = @등록자
	AND		CONVERT(VARCHAR(10),GETDATE(),112) BETWEEN 시작년월 AND 종료년월

	IF @구분 = 'D'
	BEGIN

		--IF EXISTS (SELECT  top 1 'X'
		--		   FROM		수수료상세_사원 (NOLOCK)
		--		   WHERE	본부코드 = @N사업단
		--		   AND		업적년월 = LEFT(@마감월,6)
		--		   )
		--BEGIN
		--	RAISERROR('해당 월은 이미 수수료가 계산되어 삭제가 불가합니다.',16, 1, '', '', '')
		--	RETURN
		--END

		IF @n사업단 = '0000004683' -- 메가에프
		BEGIN
			DELETE x
			FROM   수수료기유지지급액업로드_메가에프 AS x
			WHERE  마감월 =  left(@마감월,6)
		END
		ELSE
		BEGIN
			DELETE x
			FROM   수수료기유지지급액업로드 AS x
			WHERE  마감월 =  left(@마감월,6)
			AND    등록자 = @등록자
		END
	END -- end of IF : D

	IF @구분 = 'I'
	BEGIN
		DECLARE @nMsg VARCHAR(100) 
				,@n증권번호 VARCHAR(50)
				,@n지급회차 INT
				,@n지급수수료  NUMERIC(13,3)
				,@n사업단장수수료 NUMERIC(13,3)
				,@n지사장수수료 NUMERIC(13,3)
				,@n지점장수수료 NUMERIC(13,3)
				,@n팀장수수료 NUMERIC(13,3)
				,@n보험료 NUMERIC(13,3)
				,@n환산보험료 NUMERIC(13,3)

        --사번코드 공백처리
	    IF @사업단장코드  = '0'  SET @사업단장코드  = ''
	    IF @지사장코드    = '0'	 SET @지사장코드    = ''
	    IF @지점장코드    = '0'	 SET @지점장코드    = ''
	    IF @팀장코드      = '0'  SET @팀장코드      = ''
		SET @보험사코드 = ISNULL(@보험사코드,'');

		-- 숫자 데이터 값 정의 ----------------------------------------------------------------------------
		BEGIN TRY
			IF @지급회차 = ''		SET @n지급회차 = 0		    ELSE  SET @n지급회차 = CONVERT(INT,@지급회차)
			IF @지급수수료 = ''		SET @n지급수수료 = 0		ELSE  SET @n지급수수료 = CONVERT(NUMERIC(13,3),@지급수수료)
			IF @사업단장수수료 = ''	SET @n사업단장수수료 = 0	ELSE  SET @n사업단장수수료 = CONVERT(NUMERIC(13,3),@사업단장수수료)
			IF @지사장수수료 = ''	SET @n지사장수수료 = 0	    ELSE  SET @n지사장수수료 = CONVERT(NUMERIC(13,3),@지사장수수료)
			IF @지점장수수료 = ''	SET @n지점장수수료 = 0	    ELSE  SET @n지점장수수료 = CONVERT(NUMERIC(13,3),@지점장수수료)
			IF @팀장수수료 = ''		SET @n팀장수수료 = 0		ELSE  SET @n팀장수수료 = CONVERT(NUMERIC(13,3),@팀장수수료)
			IF @보험료 = ''			SET @n보험료 = 0			ELSE  SET @n보험료 = CONVERT(NUMERIC(13,3),@보험료)
			IF @환산보험료 = ''		SET @n환산보험료 = 0		ELSE  SET @n환산보험료 = CONVERT(NUMERIC(13,3),@환산보험료)
		END TRY
		BEGIN CATCH
		    SELECT @nMsg  = '[증권번호]:'+@증권번호+' 에러가 발생 하였습니다.!';
			Raiserror(@nMsg,16, 1, '', '', '')
			RETURN
		END CATCH

		-- 증권번호 공백값인 경우 강제 부여 ------------------------------------------------------------------------
		IF isnull(@증권번호,'') = ''
		BEGIN
			SET @n증권번호 = LEFT(@마감월,6)+'-'+@SEQ
		END
		ELSE BEGIN
			SET @n증권번호 = @증권번호
		END -- end of if~else

        --보험사명 재설정		
		IF @보험사코드 = '미래에셋'     SET @보험사코드 = '미래에셋생명';
		IF @보험사코드 = '알리안츠생명' SET @보험사코드 = 'ABL생명';
		IF @보험사코드 = '메리츠'       SET @보험사코드 = '메리츠화재';

		 --set @보험사코드 = isnull((SELECT 보험사코드 FROM 보험사코드 WHERE 보험사명 = @보험사코드),@보험사코드)

	    SET @보험사코드 = ISNULL((SELECT CD_CODE 
	                                FROM SY_HRCODE (NOLOCK) 
	                               WHERE LTRIM(RTRIM(NM_CODE)) = @보험사코드 AND CL_CODE = 'IS01' AND CD_CODE <> '*'
							       ),@보험사코드)

		-- Insert --------------------------------------------------------------------------------------
		
		IF @n사업단 = '0000004683' -- 메가에프
		BEGIN
			INSERT INTO 수수료기유지지급액업로드_메가에프( 마감월 ,수금사원코드,보험사코드,증권번호,계약일자,상품명,보험료,환산보험료,지급회차,지급수수료
											  ,사업단장코드,지사장코드,지점장코드	,팀장코드,사업단장수수료,지사장수수료,지점장수수료,팀장수수료, 계약자명, 상품종류, 등록자 )
				SELECT left(@마감월,6) ,@수금사원코드
					  ,@보험사코드
					  ,@n증권번호,replace(@계약일자,'-',''),@상품명,@n보험료,@n환산보험료,@n지급회차,@n지급수수료
					  ,@사업단장코드,@지사장코드,@지점장코드,@팀장코드
					  ,@n사업단장수수료,@n지사장수수료,@n지점장수수료,@n팀장수수료, @계약자명, @상품종류, @등록자
		END
		ELSE 
		BEGIN
			INSERT INTO 수수료기유지지급액업로드( 마감월 ,수금사원코드,보험사코드,증권번호,계약일자,상품명,보험료,환산보험료,지급회차,지급수수료
											  ,사업단장코드,지사장코드,지점장코드	,팀장코드,사업단장수수료,지사장수수료,지점장수수료,팀장수수료, 계약자명, 상품종류, 등록자 )
				SELECT left(@마감월,6) ,@수금사원코드
					  ,@보험사코드
					  ,@n증권번호,replace(@계약일자,'-',''),@상품명,@n보험료,@n환산보험료,@n지급회차,@n지급수수료
					  ,@사업단장코드,@지사장코드,@지점장코드,@팀장코드
					  ,@n사업단장수수료,@n지사장수수료,@n지점장수수료,@n팀장수수료, @계약자명, @상품종류, @등록자
		END
	END -- end of IF : I

END
