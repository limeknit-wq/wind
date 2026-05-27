-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.27
-- Description:	주력상품리스트등록 조회

-- EXEC P_MainInsuranceProductsPgm_원수사별주력상품등록_조회 'D','1100000002','','T','738'
-- =============================================
CREATE PROCEDURE [dbo].[P_MainInsuranceProductsPgm_원수사별주력상품등록_조회]
@MOD				AS NVARCHAR(1)
, @상품분류코드		AS NVARCHAR(10)
, @상품명			AS NVARCHAR(100)

, @파일조회여부		AS NVARCHAR(1)
, @파일증가번호		AS NVARCHAR(MAX)


AS
BEGIN
	 
	SET NOCOUNT ON;


	IF @MOD = 'F'
	BEGIN
		
		SELECT	 상품분류코드
				, 상품분류명
		FROM	BO_주력상품리스트

		WHERE	트리레벨 <> '4'

	END

 
	ELSE IF @MOD = 'L'
	BEGIN
		SELECT	상품분류코드
		,		상품분류명
		,		상위분류코드
		,		표시순서
		,		트리레벨
		,		폴더구분
		,		상품특징
		,		(CASE WHEN 사용유무 = 'T' THEN 1 ELSE 0 END) AS 사용유무

		FROM	BO_주력상품리스트
		
		WHERE	상품분류코드 LIKE @상품분류코드 +'%'
		AND		상품분류명 LIKE '%'+@상품명 +'%'
		

		ORDER BY 표시순서 

		IF @파일조회여부 = 'T'
		BEGIN
			SELECT	0				AS CHK 
			,		파일증가번호	AS SEQ
			,		상품분류코드	AS BOARD_ID
			,		상품분류코드	AS IDX
			,		첨부파일명		AS [FILE_NAME]
			,		첨부파일사이즈	AS FILE_SIZE
		
			FROM	BO_주력상품리스트_첨부파일
			WHERE	상품분류코드 = @상품분류코드
		END
	END
	
	ELSE IF @MOD = 'D' -- 파일 다운로드
	BEGIN
		SELECT	 
		  		파일증가번호	AS SEQ
		,		첨부파일명		AS [FILE_NAME]
		,		첨부파일내용	AS BINFILE

		FROM	BO_주력상품리스트_첨부파일

		WHERE	상품분류코드	= @상품분류코드
		AND		파일증가번호	IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@파일증가번호,','))
	END



END


