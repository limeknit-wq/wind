-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.17
-- Description:	정산 소속 상이자 리스트

-- EXEC P_DepartDifferentEmploye_정산소속상이자리스트 '201609'
-- =============================================
CREATE PROCEDURE [dbo].[P_DepartDifferentEmploye_정산소속상이자리스트]
@업적년월		AS NVARCHAR(6)

AS
BEGIN
	 
	SET NOCOUNT ON;
	
	-- DROP TABLE #TEMP_시점별
	-- DROP TABLE #TEMP_현시점

	SELECT	사원코드,사원명,직책,퇴직여부,재직여부,지사,지사명,지점,지점명,팀,팀명
	INTO	#TEMP_시점별	  
	FROM	사원마스터_시점별V
	WHERE	본부 <> '0000000010'
	AND		(퇴직여부 ='F' or not (퇴직여부='T' and left(퇴직일자,6) = @업적년월))
	AND		@업적년월 BETWEEN LEFT(시작년월,6) AND LEFT(종료년월,6)

	SELECT	사원코드, 사원명, 직책, 퇴직여부,재직여부, 지사, 지사명, 지점, 지점명, 팀, 팀명
	INTO	#TEMP_현시점	        
	FROM	사원마스터V 
	WHERE	본부 <> '0000000010'
	AND		(퇴직여부 ='F' or not (퇴직여부='T' and left(퇴직일자,6) = @업적년월))


	-- 최종결과
	SELECT	(CASE WHEN ISNULL(B.사원코드,'')	= '' THEN A.사원코드 ELSE B.사원코드 END)	AS 사원코드
	,		(CASE WHEN ISNULL(B.사원명,'')		= '' THEN A.사원명   ELSE B.사원명	 END)	AS 사원명
	,		(CASE WHEN ISNULL(B.직책,'')		= '' THEN A.직책	 ELSE B.직책	 END)	AS 직책
	,		(CASE WHEN ISNULL(B.재직여부,'')	= '' THEN A.재직여부 ELSE B.재직여부 END)	AS 재직여부
 
	,		A.지사명	AS 업적년월_지사명
	,		A.지점명 	AS 업적년월_지점명
	,		A.팀명	  	AS 업적년월_팀명

	,		B.지사명	AS 현재_지사명
	,		B.지점명 	AS 현재_지점명
	,		B.팀명	  	AS 현재_팀명
	
	FROM	#TEMP_시점별	A
			FULL OUTER JOIN #TEMP_현시점 B ON A.사원코드 = B.사원코드

	-- 현시점 새로 입사한 사람 불포함
	WHERE	A.지사 <> B.지사
	OR		A.지점 <> B.지점
	--OR		A.팀 <> B.팀

	-- 현시점 새로 입사한 사람 포함
	/*WHERE	ISNULL(A.지사,'') <> ISNULL(B.지사,'')
	OR		ISNULL(A.지점,'') <> ISNULL(B.지점,'')
	OR		ISNULL(A.팀,'') <> ISNULL(B.팀,'')*/

	 
	
END

