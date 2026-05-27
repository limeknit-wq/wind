

 --  구 vfc -> 신 vfc 이관 2021.03.08 완료
CREATE PROCEDURE [dbo].[P_지급_관리자규정_메가에프]
     @구분				VARCHAR(1)  = 'I' 
    ,@SEQ				INT			= 0		
	,@시작일자			VARCHAR(8)	= ''
	,@종료일자			VARCHAR(8)	= ''
	,@사업단				VARCHAR(10)	= ''
	,@본부				VARCHAR(10)	= ''
	,@지점				VARCHAR(10)	= ''
	,@수수료명			VARCHAR(50)	= ''
	,@보험사코드		VARCHAR(15)	= ''
	,@보험사구분		VARCHAR(15)	= ''
	,@상품구분			VARCHAR(15)	= ''
	,@지급구분			VARCHAR(20)	= ''
	,@시작구간			VARCHAR(20)	= ''
	,@종료구간			VARCHAR(20)	= ''
	,@수수료율			VARCHAR(20)	= ''
	,@추가수수료율		VARCHAR(20)	= ''
	,@본인계약포함여부	VARCHAR(1)	= ''
	,@등록자			VARCHAR(15)	= ''
 AS	
BEGIN

	SET NOCOUNT ON

	DECLARE
		 @n시작구간 INT
		,@n종료구간 INT
		,@n수수료율 FLOAT
		,@n추가수수료율 FLOAT
		,@nMsg VARCHAR(100)

	IF @구분 = 'I'
	BEGIN

		SET @본인계약포함여부 = CASE WHEN @본인계약포함여부 = 'Y' THEN 'Y' ELSE '' END

		BEGIN TRY
			IF @n시작구간 = ''		SET @n시작구간 = 0	   ELSE  SET @n시작구간		= CONVERT(int,@시작구간)
			IF @n종료구간 = ''		SET @n종료구간 = 0	   ELSE  SET @n종료구간		= CONVERT(int,@종료구간)
			IF @n수수료율 = ''		SET @n수수료율 = 0	   ELSE  SET @n수수료율		= CONVERT(float,@수수료율)
			IF @n추가수수료율 = ''  SET @n추가수수료율 = 0 ELSE  SET @n추가수수료율	= CONVERT(float,@추가수수료율)
		END TRY
		BEGIN CATCH
		    SELECT @nMsg  = '관리자 수수료규정 등록에 실패 하였습니다.'
			RAISERROR(@nMsg,16, 1, '', '', '')
			RETURN
		END CATCH

		UPDATE	 A 
		SET		 본부			  = @사업단
				,지사			  = @본부
				,지점			  = @지점
				,수수료명		  = @수수료명
				,보험사코드		  = @보험사코드
				,보험사구분		  = @보험사구분
				,시작일자		  = @시작일자
				,종료일자		  = @종료일자
				,상품구분		  = @상품구분
				,시작구간		  = @n시작구간
				,종료구간		  = @n종료구간
				,지급구분		  = @지급구분
				,수수료율		  = @n수수료율
				,추가수수료율	  = @n추가수수료율
				,본인계약포함여부 = @본인계약포함여부
				,수정자			  = @등록자	
				,수정일자		  = GETDATE()
		FROM	지급_관리자규정_메가에프 A
		WHERE	SEQ = @SEQ

		IF @@ROWCOUNT = 0 
			INSERT INTO 지급_관리자규정_메가에프 (본부 ,지사 ,지점 ,수수료명 ,시작일자 ,종료일자 ,상품구분 ,보험사코드 ,보험사구분
						,시작구간 ,종료구간 ,지급구분 ,수수료율 ,추가수수료율 ,본인계약포함여부 ,등록자
			) VALUES (@사업단,@본부,@지점,@수수료명,@시작일자,@종료일자,@상품구분 ,@보험사코드 ,@보험사구분
						,@n시작구간,@n종료구간,@지급구분,@n수수료율,@n추가수수료율,@본인계약포함여부,@등록자)
	END		 
	
	IF @구분 = 'D'
    DELETE 지급_관리자규정_메가에프 WHERE SEQ = @SEQ		  	 

END
