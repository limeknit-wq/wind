-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.04
-- Description: 홍보물 코드
-- =============================================
CREATE PROCEDURE [dbo].[P_PR_홍보물_코드]
@GBN			AS	NVARCHAR(10)
,@홍보물구분	AS	NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

    IF @GBN = 'PRgbn' -- 조회 콤보
		BEGIN
			SELECT	공제_대분류코드, 공제_항목코드, 공제_상세코드, 공제항목명, 사용여부 
			FROM	지사공제_기타공제_항목관리 
			WHERE	공제_대분류코드 = 'A' and 공제_항목코드 <> '*' AND 공제_상세코드 = '*' AND 사용여부 = 'T'
			union
				select '','','','- 전체 -',''
			order by 공제_항목코드
		END


	IF @GBN = 'PR'  -- 조회 콤보, 행추가시 그리드 홍보물
		BEGIN
			SELECT	공제_대분류코드, 공제_항목코드, 공제_상세코드, 공제항목명, 사용여부 
			FROM	지사공제_기타공제_항목관리 
			WHERE	공제_대분류코드 = 'A' and 공제_항목코드 <> '*' AND 공제_상세코드 <> '*' AND 사용여부 = 'T'
			and		공제_항목코드 like @홍보물구분+'%'
			union
				select '','','','- 전체 -',''
			order by 공제_항목코드
		END


	IF @GBN = 'i'  -- 조회 콤보, 행추가시 그리드 홍보물
		BEGIN
			SELECT	공제_대분류코드, 공제_항목코드, 공제_상세코드, 공제항목명, 사용여부 
			FROM	지사공제_기타공제_항목관리 
			WHERE	공제_대분류코드 = 'A' and 공제_항목코드 <> '*' AND 공제_상세코드 <> '*' AND 사용여부 = 'T'
		END

	IF @GBN = 'S' -- 조회시 그리드 홍보물
		BEGIN
			SELECT	공제_대분류코드, 공제_항목코드, 공제_상세코드, 공제항목명, 사용여부 
			FROM	지사공제_기타공제_항목관리 
			WHERE	공제_대분류코드 = 'A' and 공제_항목코드 <> '*' AND 공제_상세코드 <> '*'
		END


END

