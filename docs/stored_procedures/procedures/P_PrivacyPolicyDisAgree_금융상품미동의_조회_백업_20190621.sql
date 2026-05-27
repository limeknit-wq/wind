
-- =============================================
-- Author:		김진영
-- Create date: 2019.04.10
-- Description:	개인정보활용동의화면
-- SELECT * FROM 계약_개인정보동의서
-- SELECT * FROM 계약_개인정보동의_증권번호v
-- EXEC P_PrivacyPolicyDisAgree_금융상품미동의_조회 '0000000001','','20190501','20190522', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_PrivacyPolicyDisAgree_금융상품미동의_조회_백업_20190621]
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

	select	M.수금_사원코드 AS 사원코드
	,		M.수금_사원명 AS 사원명
	,		M.수금_본부명 AS 본부명
	,		M.수금_지점명 AS 지점명
	,		M.증권번호
	,		M.보험사명 AS 보험사
	,		M.보험사코드
	,		ISNULL(SA.보험계약관리동의, 'B') AS 보험계약관리동의
	,		ISNULL(SA.금융상품소개동의, 'B') AS 금융상품소개동의
	,		M.계약자명
	,		M.주피보험자명 AS 피보험자명
	,		M.주피보험자주민번호
	,		M.계약자주민번호
	,		M.주피보험자구분
	,		M.계약자구분
	,		B.고객명
	,		B.고객ID
	,		M.계약일자
	,		C.순서3
	,       case when GG.증권번호 is not null then '확인' else '' end 상품비교
	from 계약마스터_보유계약V M (nolock)
	
	inner join F_ORG_TopDown(@점포코드) as C on M.수금_직상점포 = C.점포코드
	LEFT OUTER JOIN 계약_개인정보동의_증권번호 SA ON M.증권번호 = SA.증권번호
	--LEFT OUTER JOIN (SELECT 고객ID,MAX(등록일자) 최근등록일자 FROM 계약_개인정보동의_증권번호 GROUP BY 고객ID) A ON A.최근등록일자 = SA.등록일자
	LEFT OUTER JOIN 계약_개인정보동의서 B ON B.고객ID = SA.고객ID
	left outer join ( select distinct StockNumber as 증권번호 from FP_Genexon_StockNumber_V) as GG on M.증권번호 = GG.증권번호 

	WHERE M.수금_사원코드 LIKE @사원코드 + '%'
	AND	M.계약일자 BETWEEN @조회시작일 AND @조회종료일
	
	AND ((
			CASE
				WHEN @동의여부 = '' THEN ISNULL(SA.보험계약관리동의,'B')
				ELSE 'N'
			END
	) <> 'Y'
	OR (
			CASE
				WHEN @동의여부 = '' THEN ISNULL(SA.금융상품소개동의,'B')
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

	ORDER BY B.고객명 DESC, C.순서3
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END

