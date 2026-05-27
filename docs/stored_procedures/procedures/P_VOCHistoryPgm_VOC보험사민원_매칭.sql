-- =============================================
-- Author:		김진영
-- Create date: 2019.12.20
-- Description:	보험사민원_저장

-- select * from 리스크_보험사VOC민원
-- =============================================

CREATE PROCEDURE [dbo].[P_VOCHistoryPgm_VOC보험사민원_매칭]
	 @매칭구분				VARCHAR(20)		= ''
	,@접수번호				INT				= ''
	,@접수일				VARCHAR(8)		= ''	
	,@민원구분				VARCHAR(10)		= ''
	,@민원유형_대분류		VARCHAR(10)		= ''
	,@민원유형_소분류		VARCHAR(10)		= ''
	,@민원유형_상세사유		VARCHAR(100)	= ''
	,@민원인				VARCHAR(50)		= ''
	,@요청내용				VARCHAR(100)	= ''
	,@관련사원코드			VARCHAR(10)		= ''
	,@처리결과				VARCHAR(10)		= ''
	,@종결일자				VARCHAR(8)		= ''
	,@보험사코드			VARCHAR(10)		= ''
	,@증권번호				VARCHAR(50)		= ''
	,@비매칭사유			VARCHAR(30)		= ''

	,@등록수정사번			VARCHAR(10) = ''

AS
BEGIN
	SET NOCOUNT ON;

	IF @매칭구분 = '매칭'
	BEGIN 
		DECLARE	@증번관련_사원코드	VARCHAR(10)
		,		@매칭여부			VARCHAR(2)
		,		@MSG				VARCHAR(max)
		--증권번호가 메가넷 계약데이터와 매칭되지 않을 경우
		IF NOT EXISTS (SELECT 'x' from 계약마스터(nolock) where 증권번호 = @증권번호 and 보험사코드 = @보험사코드) BEGIN 
		SET @매칭여부 = 'N'
		SET @비매칭사유 = '증권번호'

		END 
		ELSE BEGIN 
			-- 증번 있으면 관련임직원 넣어주기
			SELECT @증번관련_사원코드 = (CASE WHEN ISNULL(모집사원코드,'') ='' THEN 수금사원코드 ELSE 모집사원코드 END) 
										from 계약마스터v(nolock) where 증권번호 = @증권번호 and 보험사코드 = @보험사코드
		END
			
		--관련임직원이 확인되지 않을 경우(1순위 모집인, 2순위 수금인)
		IF  @매칭여부 <> 'N' AND NOT EXISTS (SELECT 'x' from 사원마스터(nolock) where 사원코드 = @증번관련_사원코드) AND ISNULL(@관련사원코드, '') ='' BEGIN 
			SET @매칭여부 = 'N'
			SET @비매칭사유 = '관련임직원'
		END

		-- 매칭처리
		IF @매칭여부 <> 'N' BEGIN
			SET @매칭여부 = 'Y'
		END


		IF @매칭여부 <> 'Y' BEGIN
			IF @비매칭사유 = '증권번호' BEGIN
				SET @MSG = '민원인 '+ @민원인+ '님 데이터의 증권번호 계약정보를 찾지 못해 매칭 불가합니다.'
			END
			
			IF @비매칭사유 = '관련임직원' BEGIN
				SET @MSG = '민원인 '+ @민원인+ '님 데이터의 관련임직원을 찾을 수 없어 매칭 불가합니다. 수기 등록해주세요.'
			END

			RAISERROR(@MSG,16,1);
			RETURN;
		END

		

		--수정
		UPDATE	리스크_보험사VOC민원

		SET		 접수일				= @접수일
				,민원구분			= @민원구분
				,민원유형_대분류	= @민원유형_대분류
				,민원유형_소분류	= @민원유형_소분류
				,민원유형_상세사유	= @민원유형_상세사유
				,민원인				= @민원인
				,요청내용			= @요청내용
				,관련사원코드		= CASE WHEN ISNULL(@관련사원코드,'') = '' THEN @증번관련_사원코드 ELSE @관련사원코드 END 
				,처리결과			= @처리결과
				,종결일자			= @종결일자
				,보험사코드			= @보험사코드
				,증권번호			= @증권번호
				,비매칭사유			= @비매칭사유
				,매칭여부			= @매칭여부

				,수정사원코드		= @등록수정사번
				,수정일자			= GETDATE()
		WHERE	접수번호			= @접수번호
	END

	IF @매칭구분 = '비매칭'
	BEGIN 
		--수정
		UPDATE	리스크_보험사VOC민원

		SET		비매칭사유			= '비매칭확정'

				,수정사원코드		= @등록수정사번
				,수정일자			= GETDATE()
		WHERE	접수번호			= @접수번호
	END

		
END