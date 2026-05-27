-- =============================================
-- Author:		김정기
-- Create date: 2019.04.10
-- Description:	BCM수금이관_승인여부_저장

-- =============================================
CREATE PROCEDURE [dbo].[P_BcmCollectEscalation_BCM수금이관_승인여부_저장]	
	 @구분							VARCHAR (1)	= 'I'						
	, @이관일련번호					INT			= 0							
	, @해촉사원코드					VARCHAR(10)	= ''						
	, @해촉예정일					VARCHAR(8)	= ''						
	, @이관요청_CM사원코드			VARCHAR(10)	= ''						
	, @이관요청_일자				VARCHAR(8)	= ''						
	, @이관요청_MP승인여부			VARCHAR(1)	= ''						
	, @이관요청_MP승인사원코드		VARCHAR(10)	= ''						
	, @이관요청_MP승인일자			VARCHAR(8)	= ''						
	, @이관요청_EP승인여부			VARCHAR(1)	= ''						
	, @이관요청_EP승인사원코드		VARCHAR(10)	= ''						
	, @이관요청_EP승인일자			VARCHAR(8)	= ''						
	, @이관요청_본사승인여부		VARCHAR(1)	= ''						
	, @이관요청_본사승인사원코드	VARCHAR(10)	= ''						
	, @이관요청_본사승인일자		VARCHAR(8)	= ''						
	, @등록사원코드					VARCHAR(10)	= ''						
	, @수정사원코드					VARCHAR(10)	= ''						
AS
BEGIN

	SET NOCOUNT ON;
	
	DECLARE
		@DT_이관일련번호	INT			= 0
		,@DT_보험사코드		VARCHAR(10) = ''
		,@DT_증권번호		VARCHAR(50) = ''
		,@현재일자			VARCHAR(8)	= ''
		,@조직권한코드		VARCHAR(10) = ''
		,@직책코드			VARCHAR(10) = ''
	
	SET @현재일자 = CONVERT(VARCHAR(8), GETDATE(),112);

	SELECT @조직권한코드 = 조직권한코드 FROM 사원마스터V WHERE 사원코드 = @등록사원코드
	SELECT @직책코드	 = 직책코드_new FROM 사원마스터V WHERE 사원코드 = @등록사원코드

	IF @구분 = 'U'
	BEGIN
	
		IF @조직권한코드 = '00' AND @직책코드 IN('00001', '00005', '00008') --본사 승인제어조건 (해촉예정일 -1영업일기준) 00001임원,00005팀장,00008팀원
		BEGIN
			
			IF	@현재일자 > DBO.[F_공휴일제외_날자함수](@해촉예정일, -1, 'N')
			BEGIN
				RAISERROR('해촉예정일이 지나 승인이 불가합니다. 삭제후 재입력 바랍니다.1',16, 1, '', '', '')
				RETURN;
			END
		
		END ELSE --MP 승인제어조건 (해촉예정일 -1영업일기준)
		BEGIN
			
			IF	@현재일자 > DBO.[F_공휴일제외_날자함수](@해촉예정일, -3, 'N')
			BEGIN
				RAISERROR('해촉예정일이 지나 승인이 불가합니다. 삭제후 재입력 바랍니다.2',16, 1, '', '', '')
				RETURN;
			END
		
		END

		IF @이관요청_MP승인여부 = 'Y' AND @이관요청_본사승인여부 = 'N'
		BEGIN
			UPDATE	A
			SET		이관요청_MP승인여부			= 'Y'
					, 이관요청_MP승인사원코드	= @등록사원코드
					, 이관요청_MP승인일자		= @현재일자
			FROM	사원_블루계약_이관관리 AS A
			WHERE	이관일련번호	= @이관일련번호
			AND		해촉사원코드	= @해촉사원코드
			AND		해촉예정일		= @해촉예정일
		END ELSE
		IF @이관요청_MP승인여부 = 'Y' AND @이관요청_본사승인여부 = 'Y'
		BEGIN
			--최종승인
			UPDATE	A
			SET		이관요청_본사승인여부		= 'Y'
					, 이관요청_본사승인사원코드	= @등록사원코드
					, 이관요청_본사승인일자		= @현재일자
					, 수정사원코드 = @등록사원코드
					, 수정일자	 = GETDATE()
			FROM	사원_블루계약_이관관리 AS A
			WHERE	이관일련번호	= @이관일련번호
			AND		해촉사원코드	= @해촉사원코드
			AND		해촉예정일		= @해촉예정일

			--최종승인후 계약마스터 QFP대상자 - > 수금사원코드 UPDATE
			UPDATE	A
			SET		A.수금사원코드	 = C.이관요청_QFP사원코드
					, A.수정사원코드 = @등록사원코드
					, A.수정일자	 = GETDATE()
			FROM	계약마스터 AS A
			LEFT OUTER JOIN
					사원_블루계약_이관관리 AS B
			ON		A.수금사원코드 = B.해촉사원코드
			LEFT OUTER JOIN
					사원_블루계약_이관관리_상세 AS C
			ON		B.이관일련번호	= C.이관일련번호
			AND		B.해촉사원코드	= C.해촉사원코드
			AND		A.증권번호 = C.증권번호
			AND		A.보험사코드 = C.보험사코드
			WHERE	B.이관일련번호	= @이관일련번호
			AND		B.해촉사원코드	= @해촉사원코드
			AND		B.해촉예정일	= @해촉예정일

			--최종승인후 수수료공유자 QFP대상자 - > 수금사원코드 UPDATE
			UPDATE	A
			SET		A.수금사원코드   = C.이관요청_QFP사원코드
					, A.수정자		 = @등록사원코드
					, A.수정일자	 = GETDATE()
			FROM	수수료공유자 AS A
			LEFT OUTER JOIN
					사원_블루계약_이관관리 AS B
			ON		A.수금사원코드 = B.해촉사원코드
			LEFT OUTER JOIN
					사원_블루계약_이관관리_상세 AS C
			ON		B.이관일련번호	= C.이관일련번호
			AND		B.해촉사원코드	= C.해촉사원코드
			AND		A.증권번호 = C.증권번호
			AND		A.보험사코드 = C.보험사코드
			WHERE	B.이관일련번호	= @이관일련번호
			AND		B.해촉사원코드	= @해촉사원코드
			AND		B.해촉예정일	= @해촉예정일

		END

	END -- END OF IF @구분 : 'U'

	IF @구분 = 'I'
	BEGIN
		IF EXISTS ( SELECT	'X' 
					FROM	사원_블루계약_이관관리
					WHERE	해촉사원코드 = @해촉사원코드
					AND		해촉예정일	 = @해촉예정일
		)BEGIN
			RAISERROR('해촉예정일이 동일한 사원이 있습니다.',16, 1, '', '', '')
			RETURN;
		END

		INSERT INTO 사원_블루계약_이관관리(
			해촉사원코드, 해촉예정일, 이관요청_CM사원코드, 이관요청_일자, 이관요청_MP승인여부, 이관요청_MP승인사원코드, 이관요청_MP승인일자
			, 이관요청_EP승인여부, 이관요청_EP승인사원코드, 이관요청_EP승인일자, 이관요청_본사승인여부, 이관요청_본사승인사원코드, 이관요청_본사승인일자
			, 등록사원코드, 수정사원코드
		)
		VALUES(
			@해촉사원코드, @해촉예정일, @이관요청_CM사원코드, @이관요청_일자, @이관요청_MP승인여부, @이관요청_MP승인사원코드, @이관요청_MP승인일자
			, @이관요청_EP승인여부, @이관요청_EP승인사원코드, @이관요청_EP승인일자, @이관요청_본사승인여부, @이관요청_본사승인사원코드, @이관요청_본사승인일자
			, @등록사원코드, @수정사원코드
		)

		--SELECT @DT_이관일련번호 = SCOPE_IDENTITY();
		--
		--SELECT	B.보험사코드
		--		,C.증권번호
		--INTO	#TMP
		--FROM	사원_블루계약_이관관리 AS A
		--INNER JOIN 
		--		사원_사용인코드 AS B 
		--ON		A.해촉사원코드 = B.사원코드
		--INNER JOIN
		--		계약마스터 AS C 
		--ON		A.해촉사원코드 = C.수금사원코드
		--AND		B.보험사코드 = C.보험사코드
		--INNER JOIN
		--		계약상태이력 AS H (NOLOCK)
		--ON		C.보험사코드 = H.보험사코드
		--AND		C.증권번호 = H.증권번호
		--AND		CONVERT(VARCHAR(8), GETDATE(), 112) BETWEEN H.시작일자 AND H.종료일자
		--AND		H.시작일자 < H.종료일자
		--AND		H.계약상태 IN ('C01','C07') -- 정상, 실효
		--LEFT OUTER JOIN
		--		sy_hrcode AS D 
		--ON		B.보험사코드 = D.CD_CODE 
		--AND		CL_CODE = 'IS01'
		--WHERE	A.이관일련번호 = @DT_이관일련번호
		--AND		C.증권번호 IS NOT NULL
		--ORDER BY D.NO_SORT
		--
		--INSERT INTO 사원_블루계약_이관관리_상세(
		--	이관일련번호, 해촉사원코드, 보험사코드, 증권번호, 이관요청_QFP사원코드, 이관요청_QFP사용인코드, 등록사원코드, 수정사원코드
		--)
		--SELECT	@DT_이관일련번호, @해촉사원코드, 보험사코드, 증권번호,'' ,'',@등록사원코드, @수정사원코드
		--FROM	#TMP 
		
	END -- END OF IF @구분 : 'I'

	IF @구분 = 'D'
	BEGIN

		IF EXISTS ( SELECT	'X' 
					FROM	사원_블루계약_이관관리 AS A
					WHERE	이관일련번호 = @이관일련번호
					AND		해촉사원코드 = @해촉사원코드
					AND		해촉예정일   = @해촉예정일
					AND		(이관요청_MP승인여부 = 'Y' OR 이관요청_EP승인여부 = 'Y' OR 이관요청_본사승인여부 = 'Y')
		)BEGIN
			RAISERROR('승인 된 사원은 삭제불가능합니다.',16, 1, '', '', '')
			RETURN;
		END

		DELETE	A
		FROM	사원_블루계약_이관관리 AS A
		WHERE	이관일련번호 = @이관일련번호
		AND		해촉사원코드 = @해촉사원코드
		AND		해촉예정일	 = @해촉예정일

		DELETE	A
		FROM	사원_블루계약_이관관리_상세 AS A
		WHERE	이관일련번호 = @이관일련번호
		AND		해촉사원코드 = @해촉사원코드
    END

END
