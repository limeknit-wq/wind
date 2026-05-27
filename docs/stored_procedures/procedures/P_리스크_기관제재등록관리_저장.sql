
-- =============================================
-- Author:		박지영
-- Create date: 2021.04.26
-- Description:	기관제재등록관리

-- select * from 리스크_기관제재등록관리
-- =============================================
CREATE PROCEDURE [dbo].[P_리스크_기관제재등록관리_저장]
(
   @구분			VARCHAR(1) = ''
 , @일련번호		INT = 0
 , @접수일자		VARCHAR(8) = ''
 , @접수처			VARCHAR(10) = ''
 , @사유분류		VARCHAR(10) = ''
 , @사유상세		VARCHAR(100) = ''
 , @제재구분		VARCHAR(10) = ''
 , @제재상세구분	VARCHAR(100) = ''
 , @사원코드		VARCHAR(10) = ''
 , @비고			VARCHAR(300) = ''
 , @등록사원코드	VARCHAR(10) = ''
)
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF @구분 = 'I'
	BEGIN

		INSERT INTO 리스크_기관제재등록관리 (
			 접수일자, 접수처, 관련사원코드, 사유분류, 사유상세, 제재구분, 제재상세구분
			,등록사원코드
		) VALUES (
			 @접수일자, @접수처, @사원코드, @사유분류, @사유상세, @제재구분, @제재상세구분
			, @등록사원코드
		)
	
	END -- END OF IF : @구분 = 'I'

	IF @구분 = 'U'
	BEGIN

		UPDATE	  A
		SET		  접수처 = @접수처
				 ,관련사원코드 = @사원코드
				 ,사유분류 = @사유분류
				 ,사유상세 = @사유상세
				 ,제재구분 = @제재구분
				 ,제재상세구분 = @제재상세구분
				 ,비고 = @비고
		FROM	 리스크_기관제재등록관리 AS A
		WHERE	 A.일련번호 = @일련번호
		AND		 A.접수일자 = @접수일자
		AND		 A.접수처 = @접수처
	END -- END OF IF : @구분 = 'U'

	IF @구분 = 'D'
	BEGIN
	
		DELETE	 A
		FROM	 리스크_기관제재등록관리 AS A
		WHERE	 A.일련번호 = @일련번호
		AND		 A.접수일자 = @접수일자
		AND		 A.접수처 = @접수처
	
	END -- END OF IF : @구분 = 'D'

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED

END