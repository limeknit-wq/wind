-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.27
-- Description:	고객등록_계약정보

-- exec [P_CustomerRegPgm_고객등록_계약정보] '1','215029','', ''
--SELECT 계약자고객번호,계약자명,* FROM 계약마스터 where 관리사원코드 = '215029'
--SELECT * FROM 계약_고객마스터  ORDER BY  수정일자 DESC
-- =============================================
CREATE PROCEDURE [dbo].[P_CustomerRegPgm_고객등록_계약정보]
@TABINDEX				AS NVARCHAR(1) 
, @관리사원코드			AS NVARCHAR(10)
, @고객번호				AS NVARCHAR(10)
, @고객명				AS NVARCHAR(50)

AS
BEGIN

	SET NOCOUNT ON;


	IF @TABINDEX = '0'
	BEGIN
		SELECT  A.접수상태			-- 정산
				, A.보험사코드
				, A.증권번호
				, A.계약일자
				, B.고객번호
				, A.계약자명
				, A.보험가입금액
				, A.원보험료
				, A.월납P
				, A.총환산P
				, A.최종납입월도
				, A.최종납입일
				, A.납입주기
				, A.최종납입회차
				, A.상품명
				, A.계약상태_지사 --정상

		FROM	계약마스터					A		
				INNER JOIN 계약_고객마스터	B on A.모집사원코드 = B.관리사원코드 and A.계약자고객번호 = B.고객번호	
		
		WHERE	B.관리사원코드	= @관리사원코드
		AND		B.고객번호		= @고객번호

		ORDER BY A.계약일자 		
	END

	ELSE IF @TABINDEX = '1'
	BEGIN
		SELECT  A.접수상태			-- 정산
				, A.보험사코드
				, A.증권번호
				, A.계약일자
				, B.고객번호
				, A.계약자명
				, A.보험가입금액
				, A.원보험료
				, A.월납P
				, A.총환산P
				, A.최종납입월도
				, A.최종납입일
				, A.납입주기
				, A.최종납입회차
				, A.상품명
				, A.계약상태_지사 --정상

				, '0'	AS 선택 

		FROM	계약마스터					A		
		--2017.03.09 s 제대로된 미매칭고객을 찾아오기 위해
		--		INNER JOIN 계약_고객마스터	B on A.모집사원코드 = B.관리사원코드 and (A.계약자명 = B.고객명 or A.주피보험자명 = B.고객명)		
		--WHERE	B.관리사원코드	= @관리사원코드
		--AND		B.고객번호		= @고객번호 
				INNER JOIN 계약_고객마스터	B on A.모집사원코드 = B.관리사원코드
		WHERE	B.관리사원코드	= @관리사원코드
		AND     A.계약자명 = @고객명
		AND		ISNULL(A.계약자고객번호, '') = ''

		ORDER BY A.계약일자 		
	END

END

