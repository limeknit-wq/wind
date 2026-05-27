
-- =============================================
-- Author:		김진영
-- Create date: 2019.04.10
-- Description:	개인정보활용동의화면
-- SELECT * FROM 계약_개인정보동의서
-- SELECT * FROM 계약_개인정보동의_증권번호v
-- DELETE FROM 계약_개인정보동의서
-- DELETE FROM 계약_개인정보동의_증권번호
-- EXEC P_PrivacyPolicyDisAgree_금융상품미동의_조회_TEST '0000000001','','20190601','20190622', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_PrivacyPolicyDisAgree_금융상품미동의_조회_TEST]
@점포코드		AS NVARCHAR(10)
, @사원코드		AS NVARCHAR(10)
, @조회시작일	AS NVARCHAR(8)
, @조회종료일	AS NVARCHAR(8)
, @동의여부		AS NVARCHAR(2)
--, @보험사코드	AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

CREATE TABLE #임시(
  사원코드            VARCHAR(10)
 ,증권번호            VARCHAR(50)
 ,보험사명            VARCHAR(50)
 ,보험사코드          VARCHAR(10)
 ,계약자명            VARCHAR(50)
 ,피보험자명          VARCHAR(50)
 ,주피보험자주민번호  VARCHAR(20)
 ,계약자주민번호      VARCHAR(20)
 ,주피보험자구분      VARCHAR(20)
 ,계약자구분          VARCHAR(20)
 ,계약일자            VARCHAR(10)
)

	--drop table #임시
    INSERT #임시(사원코드,증권번호,보험사명,보험사코드,계약자명,피보험자명
	            ,주피보험자주민번호,계약자주민번호,주피보험자구분,계약자구분,계약일자)
	SELECT	SH.사원코드
	       ,A.증권번호
	       ,SY.NM_CODE  AS 보험사명
	       ,A.보험사코드
	       ,A.계약자명
	       ,A.주피보험자명 AS 피보험자명
	       ,A.주피보험자주민번호
	       ,A.계약자주민번호
	       ,A.주피보험자구분
	       ,A.계약자구분
	       ,A.계약일자
	FROM	계약마스터 AS A (NOLOCK)
	        INNER JOIN 수수료공유자 AS SH (NOLOCK)	ON A.증권번호 = SH.증권번호 AND A.보험사코드 = SH.보험사코드
	       -- INNER JOIN 사원마스터  AS SW (NOLOCK)  ON SH.사원코드 = SW.사원코드
	        LEFT OUTER JOIN SY_HRCODE AS SY (NOLOCK) ON SY.CL_CODE='IS01' AND SY.CD_CODE = A.보험사코드 
	WHERE A.계약일자 BETWEEN @조회시작일 AND @조회종료일	
	AND	 SH.사원코드 LIKE @사원코드+'%'
		
    --최종결과
	SELECT A.사원코드,SV.사원명
		   ,SV.본부,SV.지사,SV.지점,SV.팀,SV.본부명,SV.지사명,SV.지점명,SV.팀명
		   ,A.증권번호
	       ,A.보험사명 AS 보험사,A.보험사코드,A.계약자명,A.피보험자명
	       ,A.주피보험자주민번호,A.계약자주민번호,A.주피보험자구분,A.계약자구분,A.계약일자
	       ,ISNULL(SA.보험계약관리동의, 'B') AS 보험계약관리동의
	       ,ISNULL(SA.금융상품소개동의, 'B') AS 금융상품소개동의
	       ,B.고객명
	       ,SA.고객ID
		   ,(CASE WHEN GG.증권번호 IS NOT NULL THEN '확인' ELSE '' END) AS 상품비교
	 FROM #임시 A
	      INNER JOIN 사원마스터V SV ON A.사원코드 = SV.사원코드
	      INNER JOIN F_ORG_TopDown(@점포코드) AS C ON SV.직상점포코드 = C.점포코드
		  LEFT OUTER JOIN 계약_개인정보동의_증권번호 AS SA (NOLOCK) ON A.증권번호 = SA.증권번호 AND A.보험사코드 = SA.보험사
	      LEFT OUTER JOIN 계약_개인정보동의서 AS B (NOLOCK)         ON B.고객ID = SA.고객ID
		  LEFT OUTER JOIN (SELECT DISTINCT StockNumber AS 증권번호 FROM MetGnx..FP_Genexon_StockNumber) AS GG ON A.증권번호 = GG.증권번호
    WHERE ((
			CASE
				WHEN @동의여부 = '' THEN ISNULL(B.보험계약관리동의,'B')
				ELSE 'N'
			END
	       ) <> 'Y'
	     OR (
	     		CASE
	     			WHEN @동의여부 = '' THEN ISNULL(B.금융상품소개동의,'B')
	     			ELSE 'N'
	     		END
	     ) <> 'Y')
	 AND (	
	 		CASE
	 			WHEN @동의여부 = 'A' THEN ISNULL(SA.보험계약관리동의,'B')
	 			WHEN @동의여부 = 'B' THEN ISNULL(SA.금융상품소개동의,'B')
	 			ELSE 'N'
	 		END
	 ) <> 'Y'
	
	AND (
			CASE WHEN @동의여부 = 'C' THEN ISNULL(GG.증권번호,'')
			ELSE ''
			END	
	    ) = '' 
	ORDER BY SV.본부,SV.지사,SV.지점,SV.팀,A.사원코드
    	
	--SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END

