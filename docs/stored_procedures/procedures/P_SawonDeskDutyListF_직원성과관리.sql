-- =============================================
-- Author:		김정기
-- Create date: 2019.01.28
-- Description:	내근자관리_직원성과관리TAB


-- =============================================
CREATE PROCEDURE [dbo].[P_SawonDeskDutyListF_직원성과관리] 
	@구분			VARCHAR(1)	= ''
	,@사원코드		VARCHAR(10) = ''
	, @평가년도		VARCHAR(4)	= ''
	, @상반기		VARCHAR(10)	= ''
	, @하반기		VARCHAR(10)	= ''
	, @등록사원코드	VARCHAR(10) = ''
	, @수정사원코드 VARCHAR(10) = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @구분 = 'S'
	BEGIN
		SELECT	A.사원코드
				, B.사원명
				, B.본부명
				, B.지점명
				, B.입사일자
				, B.연차
				, B.직군코드
				, B.직책코드 AS 직책코드
				, B.직책 AS 직책명
				--, (SELECT 재직상태 FROM 사원_내근상세정보V WHERE 사원코드 = A.사원코드) AS 내근재직상태
				, C.형태
				, A.평가년도
				, A.상반기
				, A.하반기
		FROM	사원_내근_성과관리 AS A
		INNER JOIN
				사원마스터V AS B
		ON		A.사원코드 = B.사원코드
		LEFT OUTER JOIN
				사원_내근상세정보V AS C
		ON		A.사원코드 = C.사원코드
		WHERE	A.사원코드 = @사원코드
		ORDER BY 평가년도 DESC
	END

	IF @구분 = 'I'
	BEGIN

		UPDATE	A
		SET		상반기		= @상반기
				, 하반기		= @하반기
				, 수정사원코드	= @수정사원코드
				, 수정일자		= GETDATE()
		FROM	사원_내근_성과관리 AS A
		WHERE	사원코드 = @사원코드
		AND		평가년도 = @평가년도

		IF @@ROWCOUNT <= 0
		BEGIN
			
			IF EXISTS ( SELECT	'X' 
						FROM	사원_내근_성과관리 AS A
						WHERE	사원코드 = @사원코드
						AND		평가년도 = @평가년도
			)BEGIN
				RAISERROR('이미 등록 된 평가기간이 있습니다.',16, 1, '', '', '')
				RETURN;
			END

			INSERT INTO 사원_내근_성과관리(
				사원코드, 평가년도, 상반기, 하반기, 등록사원코드, 수정사원코드
			)
			VALUES(
				@사원코드, @평가년도, @상반기, @하반기, @등록사원코드, @수정사원코드
			)
		END
	END

	IF @구분 = 'D'
	BEGIN
		DELETE	A
		FROM	사원_내근_성과관리 AS A
		WHERE	사원코드 = @사원코드
		AND		평가년도 = @평가년도
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
