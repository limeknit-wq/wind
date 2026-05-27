-- =============================================
-- Author:		김정기
-- Create date: 2019.01.22
-- Description:	<Description,,>

-- select * From 사원_내근상세정보V where 사원코드 = '1806012'
-- exec P_ContSawonMag_조회 'T',N'201801',N'201901',N'201801',N'201901',N'',N'',N''
-- exec P_ContSawonMag_조회 'F',N'201801',N'201901',N'201801',N'201901',N'',N'',N''
-- exec P_ContSawonMag_조회 'F',N'201801',N'201901',N'201801',N'201901',N'',N'',N''


-- =============================================
CREATE PROCEDURE [dbo].[P_ContSawonMag_저장]
	@구분								VARCHAR(1)		= 'I'
	, @사원코드							VARCHAR(10)		= ''
	, @계약기간1_시작일					VARCHAR(8)		= ''
	, @계약기간1_종료일					VARCHAR(8)		= ''
	, @계약기간1_재계약일				VARCHAR(8)		= ''
	, @계약기간2_시작일					VARCHAR(8)		= ''
	, @계약기간2_종료일					VARCHAR(8)		= ''
	, @계약기간2_재계약일				VARCHAR(8)		= ''
	, @계약기간3_시작일					VARCHAR(8)		= ''
	, @계약기간3_종료일					VARCHAR(8)		= ''
	, @계약기간3_재계약일				VARCHAR(8)		= ''
	, @등록사원코드						VARCHAR(10)		= ''
	, @수정사원코드						VARCHAR(10)		= ''
AS
BEGIN

	SET NOCOUNT ON;

	IF @구분 = 'i'
	BEGIN
		UPDATE	A
		SET		A.계약기간1_시작일					= @계약기간1_시작일
				, A.계약기간1_종료일				= @계약기간1_종료일
				, A.계약기간1_재계약일				= @계약기간1_재계약일
				, A.계약기간2_시작일				= @계약기간2_시작일
				, A.계약기간2_종료일				= @계약기간2_종료일
				, A.계약기간2_재계약일				= @계약기간2_재계약일
				, A.계약기간3_시작일				= @계약기간3_시작일
				, A.계약기간3_종료일				= @계약기간3_종료일
				, A.계약기간3_재계약일				= @계약기간3_재계약일
				, A.수정사원코드					= @수정사원코드
				, A.수정일자						= GETDATE()
		FROM	사원_내근상세정보 AS A
		WHERE	사원코드 = @사원코드
	END

	IF @구분 = 'D'
	BEGIN
		DELETE	A
		FROM	사원_내근상세정보 AS A
		WHERE	사원코드 = @사원코드
	END -- END OF IF @구분 : 'd'
END
