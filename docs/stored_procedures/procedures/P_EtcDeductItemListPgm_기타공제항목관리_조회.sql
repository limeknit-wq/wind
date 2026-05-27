-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.17
-- Description:	기타공제 항목관리
-- SELECT * FROM 지사공제_기타공제_항목관리
-- EXEC P_EtcDeductItemListPgm_기타공제항목관리_조회 'M','',''
-- EXEC P_EtcDeductItemListPgm_기타공제항목관리_조회 'L','A',''
-- EXEC P_EtcDeductItemListPgm_기타공제항목관리_조회 'DT','A','A001'
-- =============================================
CREATE PROCEDURE [dbo].[P_EtcDeductItemListPgm_기타공제항목관리_조회]
@MOD			AS NVARCHAR(2)
, @대분류코드	AS NVARCHAR(10)
, @항목코드		AS NVARCHAR(10)

AS
BEGIN

	SET NOCOUNT ON;

	IF @MOD = 'M' -- 공제 대분류
		SELECT	일련번호, 공제_대분류코드, 공제_항목코드, 공제_상세코드, 공제구분, 공제항목명
				, (CASE WHEN 사용여부 = 'T' THEN 1 ELSE 0 END) AS 사용여부
				, 순서
		
		FROM	지사공제_기타공제_항목관리
		
		WHERE	공제_항목코드 = '*'
		
		ORDER BY 순서
		
	ELSE IF @MOD = 'L' -- 공제 항목
		SELECT	일련번호, 공제_대분류코드, 공제_항목코드, 공제_상세코드, 공제구분, 공제항목명
				, (CASE WHEN 사용여부 = 'T' THEN 1 ELSE 0 END) AS 사용여부
				, (CASE WHEN 업체직접신청 = 'T' THEN 1 ELSE 0 END) AS 업체직접신청
				, 순서
				, 내용, 비고
		
		FROM	지사공제_기타공제_항목관리 
		
		WHERE	공제_대분류코드 = @대분류코드
		AND		공제_항목코드 <> '*'
		AND		공제_상세코드 = '*'
			
		
		ORDER BY 순서

	ELSE -- 상세 항목
		SELECT	일련번호, 공제_대분류코드, 공제_항목코드, 공제_상세코드, 공제구분, 공제항목명
				, (CASE WHEN 사용여부 = 'T' THEN 1 ELSE 0 END) AS 사용여부
				, (CASE WHEN 업체직접신청 = 'T' THEN 1 ELSE 0 END) AS 업체직접신청
				, 단가, 배송비, 최소수량, 최소금액
				, 내용, 비고
				, 순서
		
		FROM	지사공제_기타공제_항목관리 
		
		WHERE	공제_대분류코드	= @대분류코드
		AND		공제_항목코드	<> '*' 
		AND		공제_항목코드	= @항목코드
		AND		공제_상세코드	<> '*'
		
		ORDER BY 순서


END

