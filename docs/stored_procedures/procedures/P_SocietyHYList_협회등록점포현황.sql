
CREATE PROC [dbo].[P_SocietyHYList_협회등록점포현황]
/*========================================================*/
-- 작성일   :   2016.05.17
-- 작성자   :   
-- 설명     :   점포현황 조회
-- 변경이력 :
-- EXEC [P_점포현황] '', '', '', '서울'
-- 2020.06.30 손혜진 수정 - 조하나과장 요청: 유자격자수 생손보 구분없이 유자격이면 count
-- 이민희 과장 요청: 조직 사용여부 = 사용, 협회등록여부 = 등록,협회신고일 <> '' ,폐쇄일 = '99991231' 인 경우는 등록 그외 전부 폐쇄
/*========================================================*/
 @점포코드          AS  NVARCHAR(10)
,@협회등록유무      AS  NVARCHAR(10)   
,@점포명			AS	NVARCHAR(50)
AS


-- P_SocietyHYList_협회등록점포현황 '0000000000','T',''
-- SELECT * FROM 점포마스터 WHERE 점포코드 = '0000000708'

BEGIN
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON; 

	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    SELECT  A.사업단명  
	,		A.본부명  
	,       A.지점명  
	--,       A.센터명 
	,		DBO.UFN_GET_NMCODE('IS20',A.지역코드) AS 지역명
	,		A.지역코드
	,		A.평수
	,       A.우편번호
    ,       A.주소
    ,       A.휴대폰
	,       A.전화번호
    ,       A.팩스번호
	,		A.관리책임자
	,		A.책임자생년월일
	,		ISNULL(HU.소속설계사수,0) AS 소속설계사수
	,       ISNULL(HU.유자격여부,0) AS 유자격자수
	,		A.협회신고구분
    ,       A.협회신고일
	,		CASE WHEN isnull(a.협회신고일,'') <> '' and ISNULL(A.협회폐쇄일,'') = '' THEN '99991231' ELSE A.협회폐쇄일 END as 협회폐쇄일
    ,       A.협회지점번호
	,		A.협회등록지점장명
    ,		A.협회등록지점장휴대폰
	,		A.TM영업여부
	,		A.순서3

	,		CASE WHEN ISNULL(A.사용여부,'F') = 'T' AND ISNULL(A.협회등록유무,'F') = 'T' 
					  AND isnull(a.협회신고일,'') <> '' AND ISNULL(A.협회폐쇄일,'') IN ('','99991231')
					  THEN 'T'
				 ELSE 'F'
			END AS 협회등록여부
    INTO	#협회지점현황
	FROM    점포마스터V					A 
	INNER JOIN
			F_ORG_TopDown(@점포코드) FA 
	ON		A.점포코드 = FA.점포코드 and FA.레벨 = 4
    LEFT OUTER JOIN (
                    --점포별유실적
                    SELECT  HU.지점 AS 점포코드
                    ,       SUM(CASE WHEN HU.생보사자격 = '01' or HU.손보사자격 = '01'THEN 1 ELSE 0 END)    AS 유자격여부
					,		COUNT(*) AS 소속설계사수
                    FROM    사원마스터v  HU 
                    WHERE	사원구분 = '001' -- 영업사원
					AND		재직구분 ='001'							  
                    GROUP BY HU.지점
                    ) HU  
	ON				A.점포코드 = HU.점포코드
    WHERE   A.점포코드 not in ('0000000000')
	AND		ISNULL(A.점포명,'') LIKE '%'+@점포명+'%'
	AND		ISNULL(협회등록유무,'') not in ('','N')
    ;

	SELECT	*
	FROM	#협회지점현황
	WHERE	협회등록여부 LIKE @협회등록유무+'%'
	ORDER BY 순서3
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
