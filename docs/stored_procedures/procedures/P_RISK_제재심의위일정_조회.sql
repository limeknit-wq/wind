-- =============================================
-- Author:		강지영
-- Create date: 2022.02.28
-- Description:	<Description,,>

-- EXEC SP_TABLESPEC 'RISK_제재심의위일정'
-- EXEC SP_TABLESPEC 'RISK_제재심의대상자'

-- =============================================
CREATE PROCEDURE [dbo].[P_RISK_제재심의위일정_조회]
 @작업구분			AS VARCHAR(10)	= '' -- 일정/대상
,@조직				AS VARCHAR(10)	= ''
,@관련임직원		AS VARCHAR(10)	= ''
,@기준년월			AS VARCHAR(6)	= ''
,@등록일			AS VARCHAR(8)	= ''
,@기준년도			AS VARCHAR(4)	= ''
,@심의회차			AS VARCHAR(2)	= ''
,@선정사유			AS VARCHAR(2)	= ''
,@진행상태_등록		AS VARCHAR(2)	= ''
,@진행상태_소명		AS VARCHAR(2)	= ''
,@진행상태_검토		AS VARCHAR(2)	= ''
,@진행상태_확정		AS VARCHAR(2)	= ''
,@결과제재명_주의	AS VARCHAR(2)	= ''
,@결과제재명_경고	AS VARCHAR(2)	= ''
,@결과제재명_정지	AS VARCHAR(2)	= ''
,@결과제재명_해촉	AS VARCHAR(2)	= ''
,@결과제재명_과태료	AS VARCHAR(2)	= ''
,@심의위일련번호	AS INT

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @작업구분 = '일정'
	BEGIN
		SELECT	  심의위일련번호
				, 기준년도
				, 심의회차
				, 심위개최일
				, 기준년월
				, 소명시작일
				, 소명종료일
				, 제재통보일
				, 제재시행일
				, 비고
				, 등록사원코드
				, CONVERT(VARCHAR(120),등록일자,120) AS 등록일자
				, 수정사원코드
				, CONVERT(VARCHAR(120),수정일자,120) AS 수정일자
		FROM	RISK_제재심의위일정 (NOLOCK)
		WHERE	기준년도 = @기준년도
		AND		심의회차 LIKE @심의회차 + '%'
		AND		기준년월 = @기준년월
	END
    
	IF @작업구분 = '대상'
	BEGIN
		SELECT    a.심의위일련번호
				, b.심의회차
				, a.대상자일련번호
				, c.사업단명
				, c.본부명
				, c.지점명
				, a.대상사원코드
				, c.사원명
				, c.입사일자
				, c.퇴직일자
				, c.재직구분명
				, a.진행상태
				, a.대상등록일
				, a.선정사유
				, a.해당제제명
				, a.과태료부과
				, a.유효제재이력
				, a.소명서파일명
				, a.소명서파일경로
				, a.결과제재명
				, a.수령확인
				, a.상벌사항등록
				, a.지점의견
				, a.사업단의견
				, a.비고
				, a.등록사원코드
				,CONVERT(VARCHAR(120),a.등록일자,120) AS 등록일자
				, a.수정사원코드
				, CONVERT(VARCHAR(120),a.수정일자,120) AS 수정일자
		FROM	RISK_제재심의대상자 a (NOLOCK)
		INNER JOIN 
				RISK_제재심의위일정 b (NOLOCK)
		on		a.심의위일련번호 = b.심의위일련번호 
		INNER JOIN
				사원마스터V c (NOLOCK)
		on		a.대상사원코드 = c.사원코드
		WHERE	a.심의위일련번호 = @심의위일련번호


	
	END


END
