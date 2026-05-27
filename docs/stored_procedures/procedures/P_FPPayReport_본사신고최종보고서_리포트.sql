-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.02
-- Description:	본사신고최종보고서 리포트

-- EXEC P_FPPayReport_본사신고최종보고서_리포트 'T','201702','219460'
-- 

-- =============================================
CREATE PROCEDURE [dbo].[P_FPPayReport_본사신고최종보고서_리포트]
@MOD			AS VARCHAR(1)			-- 상세보기여부
,@Arg1			AS VARCHAR(6)			-- 업적년월
,@Arg2			AS VARCHAR(max)		-- 사번


AS
BEGIN
	 
	SET NOCOUNT ON;

	DECLARE @n수수료업적월 AS VARCHAR(6)

	SET @n수수료업적월 = CONVERT(NVARCHAR(6), DATEADD(MM,   1, CONVERT(DATETIME, @Arg1 + '01')), 112);


	/*------------------------------------------------------*/
	-- 본문
	/*------------------------------------------------------*/
	SELECT	A.NO_EMP						AS 사번
			,'<![CDATA['+B.지점명+']]>'		AS 지점명
			,'<![CDATA['+b.사원명+']]>'		AS 사원명

	FROM	FAV5_PREMIUM_PERSON_TOTAL	A(nolock)
			INNER JOIN 사원마스터V		B(nolock) ON A.NO_EMP = B.사원코드

	WHERE	A.NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))

	GROUP BY A.NO_EMP,B.지점명,b.사원명
	order by b.사원명 
	;
 
	/*------------------------------------------------------*/
	-- 총소득
	/*------------------------------------------------------*/
	
	SELECT	'<![CDATA['+substring(@n수수료업적월,1,4)+'년 '+substring(@n수수료업적월,5,6)+'월 수수료명세서'+']]>'	AS 타이틀
	,		PT.ACCYYMM									AS 업적년월
	,		'<![CDATA['+HU.지점명+']]>'					AS 지점명--2016.04.06 현소속으로 변경 
	,		PT.NO_EMP									AS 사번
	,		'<![CDATA['+HU.사원명+']]>'					AS 사원명		
	
	--,		PT.PAY_TOTAL		--산출수수료 = 지급 - 환수 + 부활
	--,		PT.ADD_TOTAL		--수수료가감 세전
	
	,		ISNULL(C1.PAY_AMOUNT, 0)					AS 총지급계
	,		ISNULL(C2.RTN_AMOUNT, 0)					AS 공제계
	
	,		PT.ASSESSMENT								AS 과세표준액--정산수수료(과세표준) = 산출수수료 - 수수료가감 세전
	,		PT.TAX_AMOUNT								AS 세금--원천세(3.3%)
	,		PT.FREE_TOTAL								AS 비과세계--기타가감 세후
	,		PT.FORWARD_AMOUNT							AS 당월미환수이월
	,		PT.REALPAY_AMOUNT							AS 실지급액

	,		ISNULL(ltrim(rtrim(c.계좌번호)), '')						AS 계좌번호
	,		'<![CDATA['+ISNULL(S1.NM_CODE, '')+']]>'	AS 은행
	,		'<![CDATA['+ISNULL(c.예금주, '')+']]>'		AS 예금주
	
	 
	
	FROM	FAV5_PREMIUM_PERSON_TOTAL		PT(nolock)
			LEFT OUTER JOIN 사원마스터V		HU(nolock)	ON	PT.NO_EMP = HU.사원코드 
			
			left outer join 사원_계좌정보	c (nolock)  on  PT.NO_EMP = c.사원코드 and c.계좌구분 = '01' 
			LEFT OUTER JOIN SY_HRCODE		S1(nolock)	ON	S1.CL_CODE = 'IS46' AND c.은행코드 = S1.CD_CODE

			LEFT OUTER JOIN	(
							SELECT	ACCYYMM
							,		NO_EMP
							,		ISNULL(SUM(PAY_AMOUNT), 0) AS PAY_AMOUNT
							FROM	FAV5_PREMIUM_ACCITEM_RESULT(nolock)
							WHERE	ACCYYMM = @Arg1
							AND		NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
							AND		TAX_YN = 'T'
							AND		DDT_YN = 'F'
							GROUP BY ACCYYMM, NO_EMP
							)				C1	ON	PT.ACCYYMM = C1.ACCYYMM AND PT.NO_EMP = C1.NO_EMP
			LEFT OUTER JOIN	(
							SELECT	ACCYYMM
							,		NO_EMP
							,		ISNULL(SUM(PAY_AMOUNT), 0) AS RTN_AMOUNT
							FROM	FAV5_PREMIUM_ACCITEM_RESULT(nolock)
							WHERE	ACCYYMM = @Arg1
							AND		NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
							AND		TAX_YN = 'T'
							AND		DDT_YN = 'T'
							GROUP BY ACCYYMM, NO_EMP
							)				C2	ON	PT.ACCYYMM = C2.ACCYYMM AND PT.NO_EMP = C2.NO_EMP
							
	WHERE	PT.ACCYYMM = @Arg1
	AND		PT.NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
	-- 20170313 s 지사에서 가나다순 정렬을 원함

	ORDER BY HU.사원명
	;

	
	/*------------------------------------------------------*/
	-- 생손보 업적 모집
	/*------------------------------------------------------*/
	--SELECT	B.NM_CODE						AS ISR_NAME
	--,		COUNT(A.ISRCORPCD)				AS REC_COUNT
	--,		ISNULL(SUM(A.MON_PREMIUM), 0)	AS MON_PREMIUM
	--,		ISNULL(SUM(A.K_PREMIUM), 0)		AS K_PREMIUM
	--FROM	FAV5_PREMIUM_EACHDATA_RESULT	A	WITH(NOLOCK INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)
	--		LEFT OUTER JOIN SY_HRCODE		B	ON	B.CL_CODE = 'IS01' AND A.ISRCORPCD = B.CD_CODE

	--WHERE	A.ACCYYMM = @Arg1
	--AND		A.NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
	--AND		A.ACCITEMCODE = 'F0101'
	--AND		A.YN_TARGET = 'T'
	--GROUP BY A.ISRCORPCD, B.NM_CODE, B.NO_SORT
	--ORDER BY B.NO_SORT
	--;
	--2015.04.01 강성욱 차장

	SELECT	A.NO_EMP						AS 사번
	,		'<![CDATA['+A.ISR_NAME+']]>'						AS 보험사
	,		ISNULL(SUM(A.REC_COUNT), 0)		AS 건수
	,		ISNULL(SUM(A.MON_PREMIUM), 0)	AS 보험료
	,		ISNULL(SUM(A.K_PREMIUM), 0)		AS K성적
	FROM	(
			SELECT	CASE WHEN A.ACCITEMCODE = 'F0403'
					THEN '자동차'
					ELSE B.NM_CODE
					END								AS ISR_NAME
			,		COUNT(A.ISRCORPCD)				AS REC_COUNT
			,		ISNULL(SUM(A.MON_PREMIUM), 0)	AS MON_PREMIUM
			,		ISNULL(SUM(A.K_PREMIUM), 0)		AS K_PREMIUM
			,		CASE WHEN A.ACCITEMCODE = 'F0403'
					THEN 999
					ELSE B.NO_SORT
					END								AS NO_SORT
			,		A.NO_EMP						

			FROM	FAV5_PREMIUM_EACHDATA_RESULT	A	WITH(NOLOCK INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)
					LEFT OUTER JOIN SY_HRCODE		B(nolock)	ON	B.CL_CODE = 'IS01' AND A.ISRCORPCD = B.CD_CODE

			WHERE	A.ACCYYMM = @Arg1
			AND		A.ACCITEMCODE IN ('F0101','F0403')
			AND		A.NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
			
			AND		A.YN_TARGET = 'T'
			GROUP BY A.ACCITEMCODE, A.ISRCORPCD, B.NM_CODE, B.NO_SORT, A.NO_EMP
			)	A
	GROUP BY A.NO_EMP,A.ISR_NAME, A.NO_SORT
	ORDER BY A.NO_SORT
	;

	/*------------------------------------------------------*/
	-- 생손보 업적 유지
	/*------------------------------------------------------*/
	
	SELECT	A.NO_EMP						AS 사번
	,		'<![CDATA['+B.NM_CODE+']]>'						AS 보험사
	,		COUNT(A.ISRCORPCD)				AS 건수
	,		ISNULL(SUM(A.MON_PREMIUM), 0)	AS 보험료
	,		ISNULL(SUM(A.K_PREMIUM), 0)		AS K성적
	FROM	FAV5_PREMIUM_EACHDATA_RESULT	A	WITH(NOLOCK INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)
			LEFT OUTER JOIN SY_HRCODE		B(nolock)	ON	B.CL_CODE = 'IS01' AND A.ISRCORPCD = B.CD_CODE

	WHERE	A.ACCYYMM = @Arg1
	AND		A.ACCITEMCODE IN ('F0102','F0103')
	AND		A.NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
	
	AND		A.PAY_CHARGE <> 0
	AND		A.YN_TARGET = 'T'
	GROUP BY A.NO_EMP, A.ISRCORPCD, B.NM_CODE, B.NO_SORT
	ORDER BY B.NO_SORT

	/*------------------------------------------------------*/
	-- 생손보 환수/부활(장기부활, 수작업건별부활, 장기환수, 수작업건별환수, 생보성과환수, 손보성과환수, 일반/화재환수, 생손보성과환수, 팀장OR 환수, 표준FP수수료환수, 자동차환수)
	/*------------------------------------------------------*/
	
	IF EXISTS ( SELECT	'1'

			FROM	FAV5_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)
			WHERE	ACCYYMM = @Arg1
			AND		ACCITEMCODE IN ('F2001','F2002','F3001','F3002','F3003','F3004','F3005','F3006','F3007','F3008','F3009','F3010','F3011','F3012','F3013','F3014','F3015','F3016')
			AND		NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
			AND		YN_TARGET = 'T' )
			BEGIN
				SELECT	A.NO_EMP					AS 사번
				,		'<![CDATA['+B.NM_CODE+']]>'					AS 보험사
				,		COUNT(A.ISRCORPCD)			AS 건수
				,		SUM(A.MON_PREMIUM)			AS 보험료
				,		A.GUBUN						AS 구분
				FROM	(
						SELECT	ISRCORPCD
						,		MON_PREMIUM
						,		CASE
								WHEN ACCITEMCODE IN ('F3001','F3002','F3003','F3004','F3005','F3006','F3007','F3008','F3009','F3010','F3011','F3012','F3013','F3014','F3015','F3016') THEN '환수'
								WHEN ACCITEMCODE IN ('F2001','F2002') THEN '부활'
								ELSE ''
								END						AS GUBUN
						,		NO_EMP

						FROM	FAV5_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)
						WHERE	ACCYYMM = @Arg1
						AND		ACCITEMCODE IN ('F2001','F2002','F3001','F3002','F3003','F3004','F3005','F3006','F3007','F3008','F3009','F3010','F3011','F3012','F3013','F3014','F3015','F3016')
						AND		NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
						
						AND		YN_TARGET = 'T'
						)								A
						LEFT OUTER JOIN SY_HRCODE(nolock)		B	ON	B.CL_CODE = 'IS01' AND A.ISRCORPCD = B.CD_CODE

				GROUP BY A.NO_EMP, A.ISRCORPCD, A.GUBUN, B.NM_CODE, B.NO_SORT
				ORDER BY B.NO_SORT

			END
			ELSE
			BEGIN
				SELECT	@Arg2					AS 사번
				,		'<![CDATA[ ]]>'		AS 보험사
				,		0					AS 건수
				,		0					AS 보험료
				,		''					AS 구분
				
			END	



	/*------------------------------------------------------*/
	-- 지급 수당 내역
	/*------------------------------------------------------*/
	
	SELECT	A.NO_EMP						AS 사번
	,		'<![CDATA['+A.ACCITEMNAME+']]>'	AS 항목명
	,		A.TAX_AMOUNT					AS 과세수당
	,		A.NAX_AMOUNT					AS 비과세수당
	FROM	(
			--생보모집
			SELECT	'F0101_1'				AS ACCITEMCODE
			,		'생보모집수수료'		AS ACCITEMNAME
			,		SUM( PAY_CHARGE)		AS TAX_AMOUNT
			,		0						AS NAX_AMOUNT	
			,		NO_EMP	
			FROM	FAV5_PREMIUM_EACHDATA_RESULT(nolock)	--WITH(NOLOCK INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)
			WHERE	ACCYYMM = @Arg1
			AND		ACCITEMCODE = 'F0101'
			AND		NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
			
			AND		LEFT(ISRCORPCD, 4) = 'ISR1'
			AND		YN_TARGET = 'T'
			GROUP BY ACCYYMM, NO_EMP

			UNION ALL
			--손보모집
			SELECT	'F0101_2'				AS ACCITEMCODE
			,		'손보모집수수료'		AS ACCITEMNAME
			,		SUM( PAY_CHARGE)		AS TAX_AMOUNT
			,		0						AS NAX_AMOUNT
			,		NO_EMP		
			FROM	FAV5_PREMIUM_EACHDATA_RESULT(nolock)	--WITH(NOLOCK INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)
			WHERE	ACCYYMM = @Arg1
			AND		ACCITEMCODE = 'F0101'
			AND		NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
			
			AND		LEFT(ISRCORPCD, 4) = 'ISR2'
			AND		YN_TARGET = 'T'
			GROUP BY ACCYYMM, NO_EMP

			UNION ALL
			--생보성과건별
			SELECT	'F0104_1'				AS ACCITEMCODE
			,		'생보성과(건별)'		AS ACCITEMNAME
			,		SUM( PAY_CHARGE)		AS TAX_AMOUNT
			,		0						AS NAX_AMOUNT	
			,		NO_EMP	
			FROM	FAV5_PREMIUM_EACHDATA_RESULT(nolock) --	WITH(NOLOCK INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)
			WHERE	ACCYYMM = @Arg1
			AND		ACCITEMCODE = 'F0104'
			AND		NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
			
			AND		LEFT(ISRCORPCD, 4) = 'ISR1'
			AND		YN_TARGET = 'T'
			GROUP BY ACCYYMM, NO_EMP

			UNION ALL
			--손보성과건별
			SELECT	'F0104_2'				AS ACCITEMCODE
			,		'손보성과(건별)'		AS ACCITEMNAME
			,		SUM( PAY_CHARGE)		AS TAX_AMOUNT
			,		0						AS NAX_AMOUNT	
			,		NO_EMP	
			FROM	FAV5_PREMIUM_EACHDATA_RESULT(nolock) --	WITH(NOLOCK INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)
			WHERE	ACCYYMM = @Arg1
			AND		ACCITEMCODE = 'F0104'
			AND		NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
			
			AND		LEFT(ISRCORPCD, 4) = 'ISR2'
			AND		YN_TARGET = 'T'
			GROUP BY ACCYYMM, NO_EMP

			UNION ALL
			--모집(신계약)수수료,유지수수료,유지수수료(수작업),부활수수료,부활수수료(수작업) 제외한 나머지 수수료
			SELECT	ACCITEMCODE
			,		ACCITEMNAME
			,		CASE WHEN TAX_YN = 'T'
					THEN PAY_AMOUNT
					ELSE 0
					END						AS TAX_AMOUNT
			,		CASE WHEN TAX_YN = 'F'
					THEN PAY_AMOUNT
					ELSE 0
					END						AS NAX_AMOUNT
			,		NO_EMP
			FROM	FAV5_PREMIUM_ACCITEM_RESULT(nolock)
			WHERE	ACCYYMM = @Arg1
			AND		ACCITEMCODE NOT IN ('F0101','F0102','F0103','F0104','F2001','F2002')
			AND		NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
			
			AND		DDT_YN = 'F'

			

			UNION ALL
			--유지수수료 + 유지수수료(수작업)
			SELECT	'F0102'					AS ACCITEMCODE
			,		'유지수수료'			AS ACCITEMNAME
			,		ISNULL(SUM(	CASE WHEN TAX_YN = 'T'
								THEN PAY_AMOUNT
								ELSE 0
								END), 0)	AS TAX_AMOUNT
			,		ISNULL(SUM(	CASE WHEN TAX_YN = 'F'
								THEN PAY_AMOUNT
								ELSE 0
								END), 0)	AS NAX_AMOUNT
			,		NO_EMP
			FROM	FAV5_PREMIUM_ACCITEM_RESULT(nolock)
			WHERE	ACCYYMM = @Arg1
			AND		ACCITEMCODE IN ('F0102','F0103')
			AND		NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
			
			AND		DDT_YN = 'F'
			GROUP BY NO_EMP
			

			UNION ALL
			--부활수수료 + 부활수수료(수작업)
			SELECT	'F2001'					AS ACCITEMCODE
			,		'부활수수료'			AS ACCITEMNAME
			,		ISNULL(SUM(	CASE WHEN TAX_YN = 'T'
								THEN PAY_AMOUNT
								ELSE 0
								END), 0)	AS TAX_AMOUNT
			,		ISNULL(SUM(	CASE WHEN TAX_YN = 'F'
								THEN PAY_AMOUNT
								ELSE 0
								END), 0)	AS NAX_AMOUNT
			,		NO_EMP
			FROM	FAV5_PREMIUM_ACCITEM_RESULT(nolock)
			WHERE	ACCYYMM = @Arg1
			AND		ACCITEMCODE IN ('F2001','F2002')
			AND		NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
			
			AND		DDT_YN = 'F'
			GROUP BY NO_EMP
			) A
	WHERE	A.TAX_AMOUNT <> 0
	OR		A.NAX_AMOUNT <> 0
	ORDER BY A.ACCITEMCODE

	
	
	/*------------------------------------------------------*/
	-- 공제 내역
	/*------------------------------------------------------*/
	SELECT	NO_EMP							AS 사번
	,		'<![CDATA['+ACCITEMNAME+']]>'						AS 항목명
	,		CASE WHEN TAX_YN = 'T'
			THEN PAY_AMOUNT
			ELSE 0
			END								AS 과세금액
	,		CASE WHEN TAX_YN = 'F'
			THEN PAY_AMOUNT
			ELSE 0
			END								AS 비과세금액
	FROM	FAV5_PREMIUM_ACCITEM_RESULT(nolock)
	WHERE	ACCYYMM = @Arg1
	AND		NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
	
	AND		DDT_YN = 'T'
	ORDER BY ACCITEMCODE


	/*------------------------------------------------------*/
	-- 건별 리스트
	/*------------------------------------------------------*/

	--SELECT	ROW_NUMBER()OVER
	--		(ORDER BY ER.CONTRACT_GB, S2.NO_SORT, ER.PAIDTIMES)		
	--													AS ROW_NUM
	--,		CASE WHEN LEFT(ER.ACCITEMCODE, 2) = 'F3'
	--		THEN '환수'
	--		ELSE S1.NM_CODE
	--		END											AS CONTRACT_GB

	--,		S2.NM_CODE									AS ISR_NAME
	--,		OC.CONTACTORNM								AS CONTACTORNM
	
	--,		ER.CONTACTNO								AS CONTACTNO
	--,		ER.PAIDTIMES								AS PAIDTIMES
	--,		SUBSTRING(ER.DT_CONTRACT,1,4) + '.'
	--	+	SUBSTRING(ER.DT_CONTRACT,5,2) + '.'
	--	+	SUBSTRING(ER.DT_CONTRACT,7,2)				AS DT_CONTRACT
	
	--,		ER.MON_PREMIUM									AS MON_PREMIUM
	--,		ER.K_PREMIUM									AS K_PREMIUM
	--,		ER.PAY_CHARGE									AS PAY_CHARGE
	--,		CASE WHEN ISNULL(AR.ISRCORPCD, '') = ''
	--		THEN 0	--ISNULL(UP.OR_PREMIUM, 0)
	--		ELSE FLOOR(ER.K_PREMIUM * AR.PAY_RATE)
	--		END												AS OR_PREMIUM
	--FROM	FAV5_PREMIUM_EACHDATA_RESULT		ER	WITH(NOLOCK INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)
	--		LEFT OUTER JOIN IS_ORIGINCONTACT	OC	ON	ER.ISRCORPCD = OC.ISRCORPCD AND ER.CONTACTNO = OC.CONTACTNO
	--		LEFT OUTER JOIN SY_HRCODE			S1	ON	S1.CL_CODE = 'IS74' AND ER.CONTRACT_GB = S1.CD_CODE
	--		LEFT OUTER JOIN SY_HRCODE			S2	ON	S2.CL_CODE = 'IS01' AND ER.ISRCORPCD = S2.CD_CODE
	--		LEFT OUTER JOIN	(
	--						SELECT	1							AS PAIDTIMES
	--						,		CASE ACCITEMCODE 
	--						--2013.11.05	OH.J.S
	--						--생손보 성과 수수료만(같이 표현 어려움)
	--								--WHEN 'F0201' THEN 'ISR1'
	--								--WHEN 'F0202' THEN 'ISR2'
	--								WHEN 'F0204' THEN 'ISR'
	--								END							AS ISRCORPCD
	--						,		MAX(PAY_RATE)				AS PAY_RATE
	--						FROM	FAV5_PREMIUM_ACCITEM_RESULT
	--						WHERE	ACCYYMM = @Arg1
	--						AND		NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
	--						AND		ACCITEMCODE IN ('F0201','F0202','F0204')
	--						GROUP BY ACCITEMCODE
	--						)					AR	ON	LEFT(ER.ISRCORPCD, 3) = AR.ISRCORPCD AND ER.PAIDTIMES = AR.PAIDTIMES
	--		--LEFT OUTER JOIN	(--추가성과지급
	--		--				SELECT	CONTACTNO					AS CONTACTNO
	--		--				,		1							AS PAIDTIMES
	--		--				,		ISNULL(
	--		--						CASE ISNULL(OPER_FIELD1, '')
	--		--						WHEN '+' THEN
	--		--										CASE ISNULL(OPER_FIELD2, '')
	--		--										WHEN '+' THEN (ISNULL(K_PREMIUM, 0) + ISNULL(OPER_VALUE1, 0)) + ISNULL(OPER_VALUE2, 0)
	--		--										WHEN '-' THEN (ISNULL(K_PREMIUM, 0) + ISNULL(OPER_VALUE1, 0)) - ISNULL(OPER_VALUE2, 0)
	--		--										WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) + ISNULL(OPER_VALUE1, 0)) * ISNULL(OPER_VALUE2, 0))
	--		--										WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) + ISNULL(OPER_VALUE1, 0)) / ISNULL(OPER_VALUE2, 0))
	--		--										ELSE ISNULL(K_PREMIUM, 0) + ISNULL(OPER_VALUE1, 0)
	--		--										END
	--		--						WHEN '-' THEN
	--		--										CASE ISNULL(OPER_FIELD2, '')
	--		--										WHEN '+' THEN (ISNULL(K_PREMIUM, 0) - ISNULL(OPER_VALUE1, 0)) + ISNULL(OPER_VALUE2, 0)
	--		--										WHEN '-' THEN (ISNULL(K_PREMIUM, 0) - ISNULL(OPER_VALUE1, 0)) - ISNULL(OPER_VALUE2, 0)
	--		--										WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) - ISNULL(OPER_VALUE1, 0)) * ISNULL(OPER_VALUE2, 0))
	--		--										WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) - ISNULL(OPER_VALUE1, 0)) / ISNULL(OPER_VALUE2, 0))
	--		--										ELSE ISNULL(K_PREMIUM, 0) - ISNULL(OPER_VALUE1, 0)
	--		--										END
	--		--						WHEN 'X' THEN
	--		--										CASE ISNULL(OPER_FIELD2, '')
	--		--										WHEN '+' THEN (FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(OPER_VALUE1, 0))) + ISNULL(OPER_VALUE2, 0)
	--		--										WHEN '-' THEN (FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(OPER_VALUE1, 0))) - ISNULL(OPER_VALUE2, 0)
	--		--										WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) * ISNULL(OPER_VALUE1, 0)) * ISNULL(OPER_VALUE2, 0))
	--		--										WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) * ISNULL(OPER_VALUE1, 0)) / ISNULL(OPER_VALUE2, 0))
	--		--										ELSE FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(OPER_VALUE1, 0))
	--		--										END
	--		--						WHEN '/' THEN
	--		--										CASE ISNULL(OPER_FIELD2, '')
	--		--										WHEN '+' THEN (FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(OPER_VALUE1, 0))) + ISNULL(OPER_VALUE2, 0)
	--		--										WHEN '-' THEN (FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(OPER_VALUE1, 0))) - ISNULL(OPER_VALUE2, 0)
	--		--										WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) / ISNULL(OPER_VALUE1, 0)) * ISNULL(OPER_VALUE2, 0))
	--		--										WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) / ISNULL(OPER_VALUE1, 0)) / ISNULL(OPER_VALUE2, 0))
	--		--										ELSE FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(OPER_VALUE1, 0))
	--		--										END
	--		--						ELSE ISNULL(K_PREMIUM, 0)
	--		--						END, 0)					AS OR_PREMIUM

	--		--				FROM	FAV5_USERDEFINE_PAYAPPLY_RATE
	--		--				)					UP	ON	ER.CONTACTNO = UP.CONTACTNO AND ER.PAIDTIMES = UP.PAIDTIMES
	--WHERE	ER.ACCYYMM = @Arg1
	--AND		ER.NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
	--AND		ER.YN_TARGET = 'T'
	--ORDER BY ER.CONTRACT_GB, S2.NO_SORT, ER.PAIDTIMES
	--;

	--2014.01.29
	IF @MOD = 'T'
	BEGIN
		SELECT	AA.NO_EMP											AS 사번
		,		ROW_NUMBER()OVER
				--(ORDER BY AA.CONTRACT_GB, AA.NO_SORT, AA.PAIDTIMES)		
				(ORDER BY AA.LONGSHORT_GB, AA.NO_SORT, AA.PAIDTIMES)		
																	AS [NO]
		,		'<![CDATA['+AA.CONTRACT_GB+']]>'					AS 구분
		,		'<![CDATA['+AA.ISR_NAME+']]>'						AS 보험사
		,		'<![CDATA['+AA.CONTACTORNM+']]>'					AS 계약자
		
		,		'<![CDATA['+AA.CONTACTNO+']]>'						AS 증권번호
		,		AA.PAIDTIMES										AS 회차
		,		MAX(AA.최종월도)									AS 최종월도
		,		'<![CDATA['+AA.DT_CONTRACT+']]>'					AS 계약일
		
		,		MAX(AA.MON_PREMIUM)									AS 보험료
		,		MAX(AA.K_PREMIUM) 									AS K성적
		,		SUM(AA.PAY_CHARGE) 									AS 모집유지
		,		SUM(AA.OR_PREMIUM) 									AS 성과수수료

		FROM	(
				SELECT	ER.NO_EMP			
				,		ER.LONGSHORT_GB
				--2015.04.01 강성욱 차장
				,		CASE 
						WHEN	LEFT(ER.ACCITEMCODE, 2) = 'F3'
						THEN	CASE WHEN ER.ACCITEMCODE IN ('F3013','F3014','F3016')
								THEN '환수(자)'
								ELSE '환수'
								END
						--2015.09.04
						WHEN	LEFT(ER.ACCITEMCODE, 2) = 'F2'
						THEN	'부활'
						ELSE
								CASE WHEN LEFT(ER.ACCITEMCODE, 3) = 'F04'
								THEN S1.NM_CODE + '(자)'
								ELSE S1.NM_CODE
								END
						END											AS CONTRACT_GB
				,		ER.ACCITEMCODE

				,		S2.NM_CODE									AS ISR_NAME
				,		CASE WHEN LEFT(ER.ACCITEMCODE, 3) = 'F04' OR ER.ACCITEMCODE IN ('F3013','F3014','F3016')
						THEN	CASE WHEN ISNULL(CC.피보험자, '') = ''
								THEN ISNULL(CC.계약자, '')
								ELSE ISNULL(CC.피보험자, '')
								END
						ELSE ISNULL(OC.계약자명, '')
						END											AS CONTACTORNM
		
				,		CASE WHEN LEFT(ER.ACCITEMCODE, 3) = 'F04' OR ER.ACCITEMCODE IN ('F3013','F3014','F3016')
						THEN ER.CONTACTNO + '(' + CC.차량번호 + ')'
						ELSE ER.CONTACTNO
						END											AS CONTACTNO
				,		ER.PAIDTIMES								AS PAIDTIMES
				,		SUBSTRING(ER.DT_CONTRACT,1,4) + '.'
					+	SUBSTRING(ER.DT_CONTRACT,5,2) + '.'
					+	SUBSTRING(ER.DT_CONTRACT,7,2)				AS DT_CONTRACT

				,		OC.최종납입월도								AS 최종월도
		
				,		ER.MON_PREMIUM								AS MON_PREMIUM
				,		ER.K_PREMIUM								AS K_PREMIUM
				--,		CASE
				--		WHEN ER.ACCITEMCODE IN ('F0101','F0102','F0103','F0105','F0301','F0401','F0402','F0403','F2001','F2002','F3001','F3002','F3005','F3013','F3014','F3015','F3016')
				--		THEN ER.PAY_CHARGE
				--		ELSE 0
				--		END											AS PAY_CHARGE
				--2014.12.30
				,		CASE
						--WHEN ER.ACCITEMCODE IN ('F0201','F0202','F0204','F0208')
						--2015.02.24 이승열 (성과건별 추가)
						WHEN ER.ACCITEMCODE IN ('F0201','F0202','F0204','F0208','F0104')
						THEN 0
						ELSE ER.PAY_CHARGE
						END											AS PAY_CHARGE
				--,		CASE
				--		WHEN ER.ACCITEMCODE IN ('F0101','F0102','F0103','F0105','F0301','F0401','F0402','F0403','F2001','F2002','F3001','F3002','F3005','F3013','F3014','F3015','F3016')
				--		THEN 0
				--		ELSE ER.PAY_CHARGE
				--		END
				--	+	CASE WHEN ISNULL(AR.ISRCORPCD, '') = ''
				--		THEN 0	--ISNULL(UP.OR_PREMIUM, 0)
				--		ELSE FLOOR(ER.K_PREMIUM * AR.PAY_RATE)
				--		END											AS OR_PREMIUM
				--2014.12.30
				,		CASE
						--WHEN ER.ACCITEMCODE IN ('F0201','F0202','F0204','F0208')
						--2015.02.24 이승열 (성과건별 추가)
						WHEN ER.ACCITEMCODE IN ('F0201','F0202','F0204','F0208','F0104')
						THEN ER.PAY_CHARGE
						ELSE 0
						END
					+	CASE WHEN ISNULL(AR.ISRCORPCD, '') = ''
						THEN 0	--ISNULL(UP.OR_PREMIUM, 0)
						ELSE FLOOR(ER.K_PREMIUM * AR.PAY_RATE)
						END											AS OR_PREMIUM

				,		S2.NO_SORT

				FROM	FAV5_PREMIUM_EACHDATA_RESULT			ER	WITH(NOLOCK INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)
					 
						-- select * from 계약마스터_자동차 
						-- EXEC P_FPPayReport_본사신고최종보고서_리포트 'L','201510','210500'
						LEFT OUTER JOIN 계약마스터				OC	WITH(NOLOCK)	ON	ER.ISRCORPCD = OC.보험사코드 AND ER.CONTACTNO = OC.증권번호
						LEFT OUTER JOIN 계약마스터_자동차		CC	WITH(NOLOCK)	ON	REPLACE(ER.ISRCORPCD, 'CAR', 'ISR') = REPLACE(CC.보험사코드, 'CAR', 'ISR') AND ER.CONTACTNO = CC.증권번호
						LEFT OUTER JOIN SY_HRCODE				S1	WITH(NOLOCK)	ON	S1.CL_CODE = 'IS74' AND ER.CONTRACT_GB = S1.CD_CODE
						LEFT OUTER JOIN SY_HRCODE				S2	WITH(NOLOCK)	ON	S2.CL_CODE = 'IS01' AND ER.ISRCORPCD = S2.CD_CODE
						LEFT OUTER JOIN	(
										SELECT	1							AS PAIDTIMES
										,		CASE ACCITEMCODE 
										--2013.11.05	OH.J.S
										--생손보 성과 수수료만(같이 표현 어려움)
												--WHEN 'F0201' THEN 'ISR1'
												--WHEN 'F0202' THEN 'ISR2'
												WHEN 'F0204' THEN 'ISR'
												END							AS ISRCORPCD
										,		MAX(PAY_RATE)				AS PAY_RATE
										FROM	FAV5_PREMIUM_ACCITEM_RESULT	WITH(NOLOCK)	
										WHERE	ACCYYMM = @Arg1
										AND		NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
										--AND		ACCITEMCODE IN ('F0201','F0202','F0204','F0208')
										--2015.04.21
										AND		ACCITEMCODE IN ('F0201','F0202','F0204','F0208','F0104')
										GROUP BY ACCITEMCODE
										)					AR	ON	LEFT(ER.ISRCORPCD, 3) = AR.ISRCORPCD AND ER.PAIDTIMES = AR.PAIDTIMES
				WHERE	ER.ACCYYMM = @Arg1
				AND		ER.NO_EMP IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@Arg2,','))
	
				AND		ER.YN_TARGET = 'T'
				)	AA
 
		GROUP BY AA.NO_EMP, AA.LONGSHORT_GB, AA.CONTRACT_GB, AA.ISR_NAME, AA.CONTACTORNM, AA.CONTACTNO, AA.PAIDTIMES, AA.DT_CONTRACT, AA.NO_SORT
		--2015.04.01 강성욱 차장
		--ORDER BY AA.LONGSHORT_GB, AA.CONTRACT_GB, AA.NO_SORT, AA.PAIDTIMES
		ORDER BY AA.LONGSHORT_GB, AA.NO_SORT, AA.PAIDTIMES
	END

END

