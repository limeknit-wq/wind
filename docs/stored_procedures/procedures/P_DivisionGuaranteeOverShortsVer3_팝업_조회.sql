

CREATE PROC [dbo].[P_DivisionGuaranteeOverShortsVer3_팝업_조회]
/*========================================================*/
-- 작성일	:	2016.06.23
-- 작성자	:	
-- 설명		:	지사입보현황 Ver3 팝업 산하지점상세 - 조회
-- 변경이력	:	
-- EXEC [dbo].[P_DivisionGuaranteeOverShortsVer3_팝업_조회] '201603','0000000225'
-- SELECT * FROM OG_DEPT
/*========================================================*/
 @업적년월			AS	NVARCHAR(6)
,@점포코드				AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	--산하지점
	SELECT	GR.업적년월
	,		BR.점포명			--AS NM_COMPANY

	--,		GR.YN_BONJUM
	,		GR.점포구분
	,		GR.점포장
	,		CASE WHEN ISNULL(GR.지사장확약서, '') = ''
			THEN 'F'
			ELSE GR.지사장확약서
			END					AS 지사장확약서
	,		GR.설립승인일
	,		GR.영업월

	,		GR.확정액3분의1
	,		GR.산출액3분의1
	,		GR.입보총액
	,		GR.입보율 * 100	AS 입보율
	,		GR.과부족3분의1

	-- 
	,		GR.전월수수료 + GR.전전월수수료 + GR.전전전월수수료		AS 입보금합계
	,		GR.전월수수료
	,		GR.전전월수수료
	,		GR.전전전월수수료
	,		GR.직3평균수수료
	,		GR.당월예상수수료
	
	,		GR.근저당권
	,		GR.근저당과부족
	,		GR.질권설정
	,		GR.현금예치
	,		GR.회사주식
	
	,		GR.위험충당금
	,		GR.위험충당금환급
	,		GR.위험충당금잔액
	,		GR.직3평균수수료20p

	,		'1'					AS 순서11
	,		BR.순서1			AS 순서22

	FROM	BR_GUARANTEE_SHORTS_BRANCH_VER3	GR		-- select * from BR_GUARANTEE_SHORTS_BRANCH_VER3 where 점포코드 = '0000000236'
			LEFT OUTER JOIN 점포마스터			BR	ON	GR.점포코드 = BR.점포코드
			LEFT OUTER JOIN 점포마스터			DV	ON	BR.직상점포코드 = DV.점포코드

	WHERE	GR.업적년월 = @업적년월
	AND		DV.점포코드 = @점포코드		-- select * from 점포마스터 where 직할점포코드 = '0000000225'

	UNION ALL
	--지사
	SELECT	GR.업적년월
	,		DV.점포명			--AS NM_COMPANY

	,		GR.점포구분
	,		GR.점포장
	,		CASE WHEN ISNULL(GR.지사장확약서, '') = ''
			THEN 'F'
			ELSE GR.지사장확약서
			END					AS 지사장확약서
	,		GR.설립승인일
	,		GR.영업월

	,		GR.확정액3분의1
	,		GR.산출액3분의1
	,		GR.입보총액
	,		GR.입보율 * 100	AS 입보율
	,		GR.과부족3분의1

	-- 
	,		GR.전월수수료 + GR.전전월수수료 + GR.전전전월수수료		AS 입보금합계
	,		GR.전월수수료
	,		GR.전전월수수료
	,		GR.전전전월수수료
	,		GR.직3평균수수료
	,		GR.당월예상수수료
	
	,		GR.근저당권
	,		GR.근저당과부족
	,		GR.질권설정
	,		GR.현금예치
	,		GR.회사주식
	
	,		GR.위험충당금
	,		GR.위험충당금환급
	,		GR.위험충당금잔액
	,		GR.직3평균수수료20p

	,		'2'					AS 순서11
	,		DV.순서1			AS 순서22

	FROM	BR_GUARANTEE_SHORTS_DIVISION_VER3		GR
			LEFT OUTER JOIN 점포마스터				DV	ON	GR.점포코드 = DV.점포코드 -- select * from 점포마스터 where 점포코드 = '0000000225'

	WHERE	GR.업적년월 = @업적년월
	AND		DV.점포코드 = @점포코드

	ORDER BY 순서11, 순서22
	;

/*
	--담보
	SELECT	EG.일련번호
	,		BR.점포명				--AS NM_BRANCH
	,		BR.협회등록지점장명		--AS NM_CHIEF
	,		EG.채무자
	
	,		S1.NM_CODE				AS 담보종류		--담보종류
	,		EG.담보내용
	,		EG.담보액
	,		EG.담보기간
	,		EG.담보시작일
	,		EG.담보종료일
	,		EG.종료예고일
	,		EG.담보종료여부
	,		EG.담보물소유자
	,		S2.NM_CODE				AS 담보유형
	,		EG.담보순위
	,		EG.선순위설정금액

	,		EG.담보목적

	FROM	BR_EFFECTIVE_GUARANTEE	EG		--select * from BR_EFFECTIVE_GUARANTEE
			LEFT OUTER JOIN 점포마스터	BR	ON EG.점포코드 = BR.점포코드
			LEFT OUTER JOIN 점포마스터	DV	ON BR.직상점포코드 = DV.점포코드
			LEFT OUTER JOIN 점포마스터	RG	ON DV.직상점포코드 = RG.점포코드
			
			--LEFT OUTER JOIN IS_ACCCOMPANY	AC	ON	EG.CD_DIVISION = AC.CD_DEPT
			
			LEFT OUTER JOIN SY_HRCODE		S1	ON	S1.CL_CODE = 'IS68' AND EG.유효담보코드 = S1.CD_CODE
			LEFT OUTER JOIN SY_HRCODE		S2	ON	S2.CL_CODE = 'IS115' AND EG.담보유형 = S2.CD_CODE

	WHERE	DV.점포코드 = '0000000210'--@점포코드
	AND		EG.담보목적 = 'Q01'
	AND		ISNULL(EG.담보종료여부, 'F') = 'F'

	ORDER BY BR.순서1
	;
*/

END

