-- =============================================
-- Author:		김정기
-- Create date: 2019.01.28
-- Description:	내근자관리_계약직관리TAB


-- select * from 사원_내근_계약직관리
--exec P_SawonDeskDutyListF_계약직관리 'I','170401','20190101','20190131','20181201','','admin','admin'

--exec P_SawonDeskDutyListF_계약직관리 'S','001043'
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonDeskDutyListF_계약직관리] 
	@구분			VARCHAR(1) = ''
	,@사원코드		VARCHAR(10) = ''
	, @계약시작일	VARCHAR(8)	= ''
	, @계약종료일	VARCHAR(8)	= ''
	, @계약일자		VARCHAR(8)	= ''
	, @형태			VARCHAR(2)	= ''
	, @직책코드		VARCHAR(10)	= ''
	, @등록사원코드	VARCHAR(10)	= ''
	, @수정사원코드 VARCHAR(10) = ''
AS
BEGIN
	
	SET NOCOUNT ON;



	IF @구분 = 'S'
	BEGIN
		SELECT	A.사원코드
				, B.사원명
				, B.본부명
				, B.지점명
				, B.입사일자
				, B.연차
				, B.직군코드
				, A.직책코드 AS 직책코드
				, B.직책 AS 직책명
				--, (SELECT 형태 FROM 사원_내근상세정보V WHERE 사원코드 = A.사원코드) AS 내근재직상태
				, A.형태
				, A.계약시작일
				, A.계약종료일
				, A.계약일자
		FROM	사원_내근_계약직관리 AS A (NOLOCK)
		INNER JOIN
				사원마스터V AS B (NOLOCK)
		ON		A.사원코드 = B.사원코드
		LEFT OUTER JOIN
				사원_내근상세정보V AS C (NOLOCK)
		ON		A.사원코드 = C.사원코드
		WHERE	A.사원코드 = @사원코드
		ORDER BY 계약종료일 DESC
	END

	IF @구분 = 'I'
	BEGIN
		
		IF @계약시작일 > @계약종료일
		BEGIN
			RAISERROR('계약시작일이 계약종료일보다 작을수 없습니다...',16, 1, '', '', '')
			RETURN;
		END

		UPDATE	A
		SET		계약일자		= @계약일자
				, 직책코드		= @직책코드
				, 수정사원코드	= @수정사원코드
				, 수정일자		= GETDATE()
		FROM	사원_내근_계약직관리 AS A (NOLOCK)
		WHERE	사원코드 = @사원코드
		AND		계약시작일 = @계약시작일
		AND		계약종료일 = @계약종료일

		IF @@ROWCOUNT <= 0
		BEGIN

			IF EXISTS ( SELECT	'X' 
				FROM	사원_내근_계약직관리
				WHERE	사원코드 = @사원코드
				AND		계약시작일 = @계약시작일
				AND		계약종료일 = @계약종료일
			)BEGIN
				RAISERROR('이미 등록 된 계약기간입니다...',16, 1, '', '', '')
				RETURN;
			END

			INSERT INTO 사원_내근_계약직관리(
				사원코드, 계약시작일, 계약종료일, 계약일자, 형태, 직책코드, 등록사원코드, 수정사원코드
			)
			VALUES(
				@사원코드, @계약시작일, @계약종료일, @계약일자, @형태, @직책코드, @등록사원코드, @수정사원코드
			)
		END
	END

	IF @구분 = 'D'
	BEGIN
		DELETE	A
		FROM	사원_내근_계약직관리 AS A (NOLOCK)
		WHERE	사원코드 = @사원코드
		AND		계약시작일 = @계약시작일
		AND		계약종료일 = @계약종료일
	END
END
