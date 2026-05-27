-- =============================================
-- Author:		박지영
-- Create date: 2019.12.20
-- Description:	보험사민원_저장

-- select * from 리스크_보험사VOC민원
-- =============================================

CREATE PROCEDURE [dbo].[P_VOCHistoryPgm_VOC보험사민원_저장]
	 @MOD					VARCHAR(2)		= ''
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

	IF @MOD = 'U'
	BEGIN 
		--수정
		UPDATE	리스크_보험사VOC민원

		SET		 접수일				= @접수일
				,민원구분			= @민원구분
				,민원유형_대분류	= @민원유형_대분류
				,민원유형_소분류	= @민원유형_소분류
				,민원유형_상세사유	= @민원유형_상세사유
				,민원인				= @민원인
				,요청내용			= @요청내용
				,관련사원코드		= @관련사원코드
				,처리결과			= @처리결과
				,종결일자			= @종결일자
				,보험사코드			= @보험사코드
				,증권번호			= @증권번호
				,비매칭사유			= @비매칭사유

				,수정사원코드		= @등록수정사번
				,수정일자			= GETDATE()
		WHERE	접수번호			= @접수번호
	END

	ELSE IF @MOD = 'I'
	BEGIN
		--등록
		IF (isnull(@증권번호,'') = '' ) BEGIN  -- 증권번호 없이 insert
			
			INSERT INTO 리스크_보험사VOC민원 
				( 접수일 ,민원구분 ,민원유형_대분류 ,민원유형_소분류
				 ,민원유형_상세사유 ,민원인 ,요청내용
				 ,관련사원코드 ,처리결과 ,종결일자 ,보험사코드
				 ,증권번호 ,등록사원코드 ,등록일자 
				) VALUES (
				 @접수일 ,@민원구분 ,@민원유형_대분류 ,@민원유형_소분류
				,@민원유형_상세사유 ,@민원인 ,@요청내용
				,@관련사원코드 ,@처리결과 ,@종결일자 ,@보험사코드
				,@증권번호 ,@등록수정사번 ,GETDATE()
				)
		END

		ELSE BEGIN   --증권번호 있음 insert

			DECLARE	@증번관련_사원코드	VARCHAR(10)
			,		@매칭여부			VARCHAR(2)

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
			IF  @매칭여부 <> 'N' AND NOT EXISTS (SELECT 'x' from 사원마스터(nolock) where 사원코드 = @증번관련_사원코드) BEGIN 
				SET @매칭여부 = 'N'
				SET @비매칭사유 = '관련임직원'
			END

			-- 매칭처리
			IF @매칭여부 <> 'N' BEGIN
				SET @매칭여부 = 'Y'
			END

			INSERT INTO 리스크_보험사VOC민원
						(
						  접수일
						, 민원구분
						, 민원유형_대분류
						, 민원유형_소분류
						, 민원유형_상세사유
						, 민원인
						, 요청내용
						, 관련사원코드
						, 처리결과
						, 종결일자
						, 보험사코드
						, 증권번호
						, 매칭여부
						, 비매칭사유
						, 등록사원코드
						, 등록일자
						)
			VALUES		(
						  @접수일
						, @민원구분
						, @민원유형_대분류
						, @민원유형_소분류
						, @민원유형_상세사유
						, @민원인
						, @요청내용
						, CASE WHEN ISNULL(@관련사원코드,'') = '' THEN @증번관련_사원코드 ELSE @관련사원코드 END 
						--, (select 모집사원코드 from 계약마스터v(nolock) where 증권번호 = @증권번호 and 보험사코드 = @보험사코드) --모집인의 사원코드 넣기
						, @처리결과
						, @종결일자
						, @보험사코드
						, @증권번호
						, @매칭여부
						, @비매칭사유
						, @등록수정사번
						, GETDATE()
						)
		END 
	END 

	ELSE IF @MOD = 'D' 
	BEGIN
		DELETE FROM 리스크_보험사VOC민원
		WHERE		접수번호		= @접수번호
	END
		
END