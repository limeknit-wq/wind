-- =============================================
-- Author:		오종민
-- Create date: 2016.09.29
-- Description:	계약마스터_피보험자 조회 및 처리

-- select * from 계약마스터_피보험자
-- exec P_ContractReg_p01_계약마스터_피보험자 's', 'ISR112', '0012116190'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractReg_p01_계약마스터_피보험자](
	@구분					VARCHAR(2)		= ''
	,@보험사코드			VARCHAR(10)		= ''
	,@증권번호				VARCHAR(20)		= ''
	,@일련번호				NUMERIC(18, 0)	= 0
	,@고객구분				VARCHAR(50)		= ''
	,@피보험자구분			VARCHAR(1)		= ''
	,@피보험자명			VARCHAR(80)		= ''
	,@피보험자주민번호		VARCHAR(15)		= ''
	,@외국인구분			VARCHAR(1)		= ''
	,@피보험자전화번호		VARCHAR(20)		= ''
	,@피보험자전화번호2		VARCHAR(20)		= ''
	,@피보험자전화번호3		VARCHAR(20)		= ''
	,@피보험자휴대폰번호	VARCHAR(20)		= ''
	,@피보험자휴대폰번호2	VARCHAR(20)		= ''
	,@피보험자휴대폰번호3	VARCHAR(20)		= ''
	,@피보험자이메일		VARCHAR(50)		= ''
	,@피보험자우편번호		VARCHAR(6)		= ''
	,@피보험자주소			VARCHAR(100)	= ''
	,@피보험자상세주소		VARCHAR(100)	= ''
	,@CEO명					VARCHAR(200)	= ''
	,@메모					VARCHAR(500)	= ''
	,@피보험자생년월일		VARCHAR(8)		= ''
	,@등록사원코드			VARCHAR(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SET	@피보험자주민번호 = REPLACE(@피보험자주민번호, '-', '')

	IF @구분 = 's'
	BEGIN
		SELECT	보험사코드, 증권번호, 일련번호, 고객구분, 피보험자구분, 피보험자명, 피보험자주민번호, 외국인구분
				,피보험자전화번호, 피보험자전화번호2, 피보험자전화번호3
				,피보험자휴대폰번호, 피보험자휴대폰번호2, 피보험자휴대폰번호3
				,피보험자이메일, 피보험자우편번호, 피보험자주소, 피보험자상세주소, CEO명, 메모, 피보험자생년월일
		FROM	계약마스터_피보험자 (NOLOCK)
		WHERE	고객구분 NOT IN ('1', '2') -- 계약자, 피보험자 제외
		AND		보험사코드 = @보험사코드
		AND		증권번호 = @증권번호
	END -- end of if @구분 : 's'

	IF @구분 = 'i'
	BEGIN
		UPDATE	A
		SET		고객구분				= (CASE WHEN ISNULL(@고객구분, '') = '' THEN 고객구분 ELSE @고객구분 END)
				,피보험자구분			= (CASE WHEN ISNULL(@피보험자구분, '') = '' THEN 피보험자구분 ELSE @피보험자구분 END)
				,피보험자명				= (CASE WHEN ISNULL(@피보험자명, '') = '' THEN 피보험자명 ELSE @피보험자명 END)
				,피보험자주민번호		= (CASE WHEN ISNULL(@피보험자주민번호, '') = '' THEN 피보험자주민번호 ELSE @피보험자주민번호 END)
				,외국인구분				= (CASE WHEN ISNULL(@외국인구분, '') = '' THEN 외국인구분 ELSE @외국인구분 END)
				,피보험자전화번호		= (CASE WHEN ISNULL(@피보험자전화번호, '') = '' THEN 피보험자전화번호 ELSE @피보험자전화번호 END)
				,피보험자전화번호2		= (CASE WHEN ISNULL(@피보험자전화번호2, '') = '' THEN 피보험자전화번호2 ELSE @피보험자전화번호2 END)
				,피보험자전화번호3		= (CASE WHEN ISNULL(@피보험자전화번호3, '') = '' THEN 피보험자전화번호3 ELSE @피보험자전화번호3 END)
				,피보험자휴대폰번호		= (CASE WHEN ISNULL(@피보험자휴대폰번호, '') = '' THEN 피보험자휴대폰번호 ELSE @피보험자휴대폰번호 END)
				,피보험자휴대폰번호2	= (CASE WHEN ISNULL(@피보험자휴대폰번호2, '') = '' THEN 피보험자휴대폰번호2 ELSE @피보험자휴대폰번호2 END)
				,피보험자휴대폰번호3	= (CASE WHEN ISNULL(@피보험자휴대폰번호3, '') = '' THEN 피보험자휴대폰번호3 ELSE @피보험자휴대폰번호3 END)
				,피보험자이메일			= (CASE WHEN ISNULL(@피보험자이메일, '') = '' THEN 피보험자이메일 ELSE @피보험자이메일 END)
				,피보험자우편번호		= (CASE WHEN ISNULL(@피보험자우편번호, '') = '' THEN 피보험자우편번호 ELSE @피보험자우편번호 END)
				,피보험자주소			= (CASE WHEN ISNULL(@피보험자주소, '') = '' THEN 피보험자주소 ELSE @피보험자주소 END)
				,피보험자상세주소		= (CASE WHEN ISNULL(@피보험자상세주소, '') = '' THEN 피보험자상세주소 ELSE @피보험자상세주소 END)
				,CEO명					= (CASE WHEN ISNULL(@CEO명, '') = '' THEN CEO명 ELSE @CEO명 END)
				,메모					= (CASE WHEN ISNULL(@메모, '') = '' THEN 메모 ELSE @메모 END)
				,피보험자생년월일		= (CASE WHEN ISNULL(@피보험자생년월일, '') = '' THEN 피보험자생년월일 ELSE @피보험자생년월일 END)
				,수정사원코드			= @등록사원코드
				,수정일자				= GETDATE()
		FROM	계약마스터_피보험자 AS A
		WHERE	보험사코드 = @보험사코드
		AND		증권번호 = @증권번호
		AND		일련번호 = @일련번호

		IF @@ROWCOUNT = 0
		BEGIN
			INSERT INTO 계약마스터_피보험자(보험사코드, 증권번호, 고객구분, 피보험자구분, 피보험자명, 피보험자주민번호, 외국인구분
					,피보험자전화번호, 피보험자전화번호2, 피보험자전화번호3
					,피보험자휴대폰번호, 피보험자휴대폰번호2, 피보험자휴대폰번호3
					,피보험자이메일, 피보험자우편번호, 피보험자주소, 피보험자상세주소, CEO명
					,메모, 피보험자생년월일, 등록사원코드, 수정사원코드)
			VALUES (@보험사코드, @증권번호, @고객구분, @피보험자구분, @피보험자명, @피보험자주민번호, @외국인구분
					,@피보험자전화번호, @피보험자전화번호2, @피보험자전화번호3
					,@피보험자휴대폰번호, @피보험자휴대폰번호2, @피보험자휴대폰번호3
					,@피보험자이메일, @피보험자우편번호, @피보험자주소, @피보험자상세주소, @CEO명
					,@메모, @피보험자생년월일, @등록사원코드, @등록사원코드)
		END
	END -- end of if @구분 : 'i'

	IF @구분 = 'd'
	BEGIN
		DELETE	A
		FROM	계약마스터_피보험자 AS A
		WHERE	보험사코드 = @보험사코드
		AND		증권번호 = @증권번호
		AND		일련번호 = @일련번호
	END -- end of if @구분 : 'd'
END