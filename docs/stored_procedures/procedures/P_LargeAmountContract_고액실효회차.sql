-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.19
-- Description:	고액실효회차 조회

-- TAMS 프로시저 LargeAmountContractReport 인용

-- EXEC P_LargeAmountContract_고액실효회차 '0000000001','','500000','20150601','20150731'
-- =============================================
CREATE PROCEDURE [dbo].[P_LargeAmountContract_고액실효회차]
@점포코드		AS NVARCHAR(10)
, @보험사코드	AS NVARCHAR(10)
, @월납P		AS NVARCHAR(10)
, @시작일자		AS NVARCHAR(8)
, @종료일자		AS NVARCHAR(8)
AS
BEGIN
	
	SET NOCOUNT ON;

	-- 장기/일반 계약
	SELECT	H2.본부명
	,		H2.지사명
	,		H2.지점명
	--,		H2.팀명
	
	,		OC.모집사원코드										
	,		OC.모집_사원명										
	,		H2.직책
	,		(CASE WHEN HD.특별위촉여부 = 'T' THEN 'O' ELSE 'X' END) AS 특별위촉여부

	,		OC.보험사명
	,		OC.상품명

	,		OC.계약자명
	,		OC.증권번호

	,		ISNULL(OC.원보험료, 0)				AS 원보험료
	,		ISNULL(OC.월납P, 0)					AS 월납P
	,		ISNULL(OC.총환산P, 0)				AS 총환산P

	,		OC.계약일자										--보험시작일(계약일)

	,		ISNULL(OC.최종납입월도, '')			AS 최종납입월도		--보유계약의 등록된 최종월도
	,		OC.최종납입회차									--납입회차(납입횟수)

	,		ISNULL(OC.계약상태, '')				AS 계약상태
	,		ISNULL(OC.계약상태_원수사, '')		AS 계약상태_원수사			--계약상태( 계약상태와 수금상태를 동시 보여줄 때 수금상태 오류로 인해 오해 발생)
	,		ISNULL(OC.계약상태_지사, '')		AS 계약상태_지사		--지사입력용 계약상태
			
	FROM	계약마스터V								OC	WITH(NOLOCK)
			LEFT OUTER JOIN 사원마스터V				H2	WITH(NOLOCK)	ON	OC.모집사원코드 = H2.사원코드
			LEFT OUTER JOIN 사원_상세1				HD	WITH(NOLOCK)	ON	H2.사원코드 = HD.사원코드
			INNER JOIN F_ORG_TopDown(@점포코드)		CD  ON H2.지점 = CD.점포코드
			--2013.10.15
			/*
			LEFT OUTER JOIN	(--회차체크용 마지막 최종월도
							--당월 수금이력
							SELECT	ISRCORPCD		=	FN.보험사코드
							,		CONTACTNO		=	FN.증권번호
							,		ACCYYMM			=	MAX(FN.업적년월)
							,		LASTMON			=	MAX(FN.최종월도)
							,		LASTDATE		=	MAX(FN.최종입금일)		--입금일
							FROM	dbo.F_수금리스트(CONVERT(NVARCHAR(6),GETDATE(),112), '', '')	FN
							WHERE	1=1
							AND		FN.계약상태 = CONVERT(NVARCHAR(6),GETDATE(),112)
							GROUP BY FN.보험사코드, FN.증권번호
							)	LM
				ON   OC.보험사코드 = LM.ISRCORPCD AND OC.증권번호 = LM.CONTACTNO
				*/
	WHERE	(CASE WHEN @보험사코드 = '' OR @보험사코드 = '%'	THEN '1'
															ELSE
																	CASE WHEN @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
																	THEN LEFT(OC.보험사코드, 4)
																	ELSE OC.보험사코드
																	END
															END) 
		=	(CASE WHEN @보험사코드 = '' OR @보험사코드 = '%'	THEN '1'
															ELSE
																	CASE WHEN @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
																	THEN LEFT(@보험사코드, 4)
																	ELSE @보험사코드
																	END
															END)

	AND		ISNULL(OC.보종코드, '없음') IN ('없음','생종','생보','생연','생저','생단','손보','손연','손저','손재','일시','기타')

	--계약일자
	AND		OC.계약일자 BETWEEN @시작일자 AND @종료일자
	--월납P	
	AND		OC.월납P >= @월납P

	ORDER BY CD.순서3
		
END

