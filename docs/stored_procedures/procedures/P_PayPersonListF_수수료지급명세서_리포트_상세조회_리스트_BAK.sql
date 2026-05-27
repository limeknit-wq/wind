
-- =============================================
-- Author:		김정기
-- Create date: 2019.05.18
-- Description:	급여명세서(조직) 리포트 상세조회

-- exec P_PayPersonListF_수수료지급명세서_리포트_상세조회_리스트 '000064','201901','ISR112','MT00005',''
-- exec P_PayPersonListF_수수료지급명세서_리포트_상세조회_리스트 N'000064',N'201903',N'ISR121',N'',N'Persistency Incentive'
-- exec P_PayPersonListF_수수료지급명세서_리포트_상세조회_리스트 N'000988',N'201904',N'ISR101','MT00010',N''
-- exec P_PayPersonListF_수수료지급명세서_리포트_상세조회_리스트 N'000988',N'201904',N'ISR101','MT00011',N''

-- =============================================
Create PROCEDURE [dbo].[P_PayPersonListF_수수료지급명세서_리포트_상세조회_리스트_BAK] 
	@사원코드		VARCHAR(10)	 = ''
	,@지급년월		VARCHAR(6)	 = ''
	,@보험사코드	VARCHAR(10)	 = ''
	,@수수료코드	VARCHAR(10)	 = ''
	,@수수료명		VARCHAR(100) = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
		@현재년월			VARCHAR(6) = ''
		,@현재년			VARCHAR(4) = ''
		,@현재월			VARCHAR(2) = ''
		,@전년월			VARCHAR(6) = ''
		,@전전년월			VARCHAR(6) = ''
		,@응당6유지율합계	FLOAT = 0
		,@확정25유지율합계	FLOAT = 0
	
	SET @현재년월 = @지급년월
	SET @전년월	  = CONVERT(VARCHAR(6),DATEADD(MM ,-1,@지급년월+'01'),112)
	SET @전전년월 = CONVERT(VARCHAR(6),DATEADD(MM ,-2,@지급년월+'01'),112)

	SET @수수료명 = REPLACE(@수수료명,' ','')

	-- select distinct 수수료코드,수수료명 from Pay_지급수수료_수수료합계 where 수수료코드 <> '' order by 수수료코드

	IF @수수료코드 =  'MT00001' -- Commission
	BEGIN
		SELECT	ROW_NUMBER() OVER(ORDER BY A.지급년월, A.사원코드) AS No
				, A.지급년월
				, B.본부명
				, B.지점명
				, B.팀명
				, A.사원코드
				, B.사원명
				, B.권한명 AS 직급
				, C.보험사명
				, A.증권번호
				, C.계약일자
				, C.계약자명 AS 계약자
				, C.납입주기 AS 납방
				, C.납기코드 AS 납기
				, A.회차
				, G.업적년월 AS 납입월분
				, A.계약상태 AS 납입상태
				, E.NM_CODE AS 상품구분
				, C.상품명
				, C.실보험료 AS 보험료
				, F.MC_1차년도 AS MC
				, (F.MC_1차년도 * (A.쉐어율 * 0.01)) AS 쉐어MC --- 쉐어중 계산 어떻게 할껀지
				, A.쉐어율 AS 쉐어비율
				, D.NM_CODE AS 수수료항목 
				, A.지급율*100 AS 지급율
				, A.유지지급율 AS 가감율
				, A.지급액
		FROM	PAY_지급수수료_증권번호별항목 AS A
		INNER JOIN
				사원마스터V AS B
		ON		A.사원코드 = B.사원코드
		INNER JOIN
				계약마스터V AS C
		ON		A.보험사코드 = C.보험사코드
		AND		A.증권번호 = C.증권번호
		LEFT OUTER JOIN
				SY_HRCODE AS D
		ON		A.수수료코드 = D.CD_CODE
		AND		D.CL_CODE = 'IS900'
		LEFT OUTER JOIN
				SY_HRCODE AS E
		ON		C.보종코드 = E.CD_CODE
		AND		E.CL_CODE = 'RM002'
		LEFT OUTER JOIN 
				계약상태이력 AS F
		ON		A.증권번호 = F.증권번호 
		AND		A.보험사코드 = F.보험사코드
		--AND		@지급년월+'01' BETWEEN F.시작일자 AND F.종료일자
		AND		F.회차 = 1 
		AND		F.계약상태 = 'C01'  --'정상'
		LEFT OUTER JOIN 
				계약_수금마스터 AS G
		ON		A.보험사코드 = G.보험사코드
		AND		A.증권번호 = G.증권번호
		AND		A.회차 = G.납입회차
		WHERE	A.사원코드	 = @사원코드
		AND		A.지급년월	 = @지급년월
		
	END

	IF @수수료코드 =  'MT00005' -- Mentoring Bonus
	BEGIN
	
		SELECT	ROW_NUMBER() OVER(ORDER BY A.지급년월, A.사원코드) AS No
				,A.지급년월, A.기여자사원코드 AS 사원코드, B.사원명, ISNULL(C.성적이월NMC,0) AS NMC
				, ROUND(A.지급율, 2, 1) AS 지급율
				, A.지급액
		FROM	PAY_지급수수료_인명별항목 AS A
		INNER JOIN
				사원마스터V AS B 
		ON		A.기여자사원코드 = B.사원코드
		INNER JOIN
				계약_유지율_보험사별 AS C
		ON		C.산출년월 = @전년월 
		AND		A.기여자사원코드 = C.사원코드 
		AND		C.보험사코드 = @보험사코드
		WHERE	A.사원코드	 = @사원코드
		AND		A.수수료코드 = @수수료코드
		AND		A.지급년월	 = @지급년월

	END

	IF @수수료코드 =  'MT00007' -- FP추천수당
	BEGIN
	
		SELECT	ROW_NUMBER() OVER(ORDER BY A.위촉일자 DESC, A.사원코드) AS No
				, @지급년월 AS 지급년월
				, 사원코드
				, 사원명
				, ISNULL(위촉일자,'') AS 위촉일자
				, ISNULL(해촉일자,'') AS 해촉일자
		FROM	사원마스터V AS A
		WHERE	A.도입자사원코드	= @사원코드
		AND		(LEFT(A.위촉일자,6)	= @지급년월 OR LEFT(A.해촉일자,6) = @지급년월)
		AND		A.재직구분 IN ('001','002')

	END

	IF @수수료코드 =  'MT00009' -- MP Override
	BEGIN

		--	exec P_PayPersonListF_수수료지급명세서_리포트_상세조회_리스트 N'000013',N'201902',N'ISR112','MT00009',N''

		SELECT	ROW_NUMBER() OVER(ORDER BY B.지급년월, B.사원코드) AS No
				, B.기여자사원코드 AS 사원코드
				, SM.사원명
				, B.지급년월
				, B.보험사코드
				, B.수수료명
				, case when D.직책코드 = '00025' then 10 else 15 end AS 지급율
				--, LEFT(CONVERT(VARCHAR,(B.지급율 * 100)),7) AS 지급율
				--, ROUND(B.지급율,2,1)*100 AS 지급율
				, CONVERT(FLOAT,0) AS 모집MC
				, CONVERT(FLOAT,0) AS 부활MC
				, CONVERT(FLOAT,0) AS 환수MC
				, CONVERT(FLOAT,0) AS NMC
		INTO	#TMP_결과3 -- drop table #TMP_결과
		FROM	Pay_지급수수료_수수료합계 AS A
		INNER JOIN		Pay_지급수수료_인명별항목 AS B ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드 AND A.보험사코드 = B.보험사코드 AND A.수수료명 = B.수수료명 
		--LEFT OUTER JOIN	계약_유지율_보험사별 AS C ON A.지급년월 = CONVERT(VARCHAR(6),DATEADD(MM,-1,C.산출년월),112) AND A.보험사코드 = C.보험사코드 AND B.기여자사원코드 = C.사원코드
		INNER JOIN		사원마스터 AS SM ON  B.기여자사원코드 = SM.사원코드
		LEFT OUTER JOIN		사원점포변경이력 AS D ON B.기여자사원코드 = D.사원코드
		                                     AND (CONVERT(VARCHAR(6),DATEADD(MM, -1, @지급년월+'01'),112) BETWEEN LEFT(D.시작년월,6) AND LEFT(D.종료년월,6))  --※ 업적년월 기준임
		--									 --AND D.직책코드 IN ('00021','00022')
		WHERE	A.지급년월 = @지급년월
		AND		A.사원코드 = @사원코드
		AND		B.보험사코드 = @보험사코드
		AND		A.수수료코드 = @수수료코드

		UPDATE	A
		SET		A.모집MC	= B.모집MC 
				,A.부활MC	= B.부활MC 
				--,A.환수MC	= B.전월환수MC+C.전전월환수MC
				--,A.NMC		= B.모집MC+B.부활MC+(B.전월환수MC+C.전전월환수MC)
		FROM	#TMP_결과3 AS A
		LEFT OUTER JOIN	--전월
				(
					SELECT	B.산출년월, B.사원코드
							,SUM(CASE WHEN B.보험사코드 = 'ISR112' THEN B.MC ELSE 0 END) AS 모집MC
							,SUM(CASE WHEN B.보험사코드 = 'ISR112' THEN B.부활성적 ELSE 0 END) AS 부활MC
							,SUM(B.마감후청약철회성적) AS 전월환수MC
					FROM	계약_유지율_보험사별 AS B
					INNER JOIN
							#TMP_결과3 AS C
					ON		B.사원코드 = C.사원코드
					AND		B.산출년월 = CONVERT(VARCHAR(6),DATEADD(MM,-1,C.지급년월+'01'),112)
					AND		B.보험사코드 = C.보험사코드
					GROUP BY B.산출년월, B.사원코드
				) AS B ON A.사원코드 = B.사원코드
		--LEFT OUTER JOIN	--전전월
		--		(
		--			SELECT	B.산출년월, B.사원코드
		--					,SUM(환수성적) AS 전전월환수MC
		--			FROM	계약_유지율_보험사별 AS B
		--			INNER JOIN
		--					#TMP_결과3 AS C
		--			ON		B.사원코드 = C.사원코드
		--			AND		B.산출년월 = CONVERT(VARCHAR(6),DATEADD(MM,-2,C.지급년월+'01'),112)
		--			AND		B.보험사코드 = C.보험사코드
		--			GROUP BY B.산출년월, B.사원코드
		--		) AS C ON A.사원코드 = C.사원코드



		select * From #TMP_결과3
		
	END

	IF @수수료코드 =  'MT00010' -- MP Override(생보)
	BEGIN

		SELECT	ROW_NUMBER() OVER(ORDER BY C.지급년월, C.FP코드) AS No
				,C.지급년월
				, C.FP코드 AS 사원코드, SM.사원명
				,(CASE WHEN ISNULL(E.계약일자,'') <> '' THEN E.계약일자 ELSE C.계약일자 END) AS 계약일자
				,(CASE WHEN ISNULL(E.계약자명,'') <> '' THEN E.계약자명 ELSE C.계약자명 END) AS 계약자
				,SY.NM_CODE AS 보험사명
				,C.원수사계약정보 AS 계약상태
				,C.증권번호
				,(CASE WHEN ISNULL(E.증권번호,'') <> '' THEN E.상품명 ELSE C.상품명 END) AS 상품명
				,A.수수료명 AS 수수료종류
				--,(CASE WHEN C.공유율 = 0 THEN 0 ELSE (D.보험사지급액 * (C.공유율/100.0)) END) AS 지급액 --지급액 다르게나옴... 계산 다시봐야함
				,CONVERT(INT,0) AS 지급액
				,(CASE WHEN ISNULL(E.증권번호,'') = '' THEN '이관' ELSE '' END) AS 이관구분
				,C.증번ID
				,C.보험사코드
				,C.공유율
		INTO	#TMP_결과
		FROM	Pay_지급수수료_수수료합계 AS A
		INNER JOIN Pay_지급수수료_인명별항목 AS B ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드 AND A.보험사코드 = B.보험사코드 AND A.수수료명 = B.수수료명 
		INNER JOIN PAY_증권번호별수수료 AS C ON B.지급년월 = C.지급년월 AND B.기여자사원코드 = C.FP코드 AND B.보험사코드 = C.보험사코드
		--INNER JOIN PAY_수입수수료_수수료항목 AS D ON C.증번ID = D.증번ID AND C.지급년월 = D.지급년월 AND C.보험사코드 = D.보험사코드 AND D.회차 = 1 AND D.수수료명 = '계약유지커미션' --매회첫회분 1회차에 수수료명이 계약유지커미션
		LEFT OUTER JOIN 계약마스터 AS E ON  REPLACE(C.증권번호,'-','') = REPLACE(E.증권번호,'-','')  AND  C.보험사코드 = E.보험사코드  
		LEFT OUTER JOIN SY_HRCODE AS SY ON  A.보험사코드 = SY.CD_CODE  AND SY.CL_CODE = 'IS01'
		INNER JOIN		사원마스터 AS SM ON  B.기여자사원코드 = SM.사원코드
		WHERE	A.지급년월	 = @지급년월
		AND		A.사원코드	 = @사원코드
		AND		B.보험사코드 = @보험사코드
		AND		A.수수료코드 = @수수료코드

		UPDATE	A
		SET		지급액 = CASE WHEN A.공유율 = 0 THEN 0 ELSE (AA.보험사지급액 / A.공유율) END
		FROM	#TMP_결과 AS A -- drop table #TMP_결과
		INNER JOIN
			(	SELECT	D.증권번호
						,D.보험사코드
						,SUM(보험사지급액) AS 보험사지급액
				FROM	PAY_수입수수료_수수료항목 AS D 
				INNER JOIN
						#TMP_결과 AS A
				ON		A.증권번호 = D.증권번호
				AND		A.보험사코드 = D.보험사코드 
				AND		D.회차 = 1 
				AND		D.수수료명 = '계약유지커미션'
				GROUP BY D.증권번호, D.보험사코드
			) AS AA ON AA.증권번호 = A.증권번호


		SELECT * FROM #TMP_결과


	END

	IF @수수료코드 =  'MT00011' -- MP Override(손보)
	BEGIN

		SELECT	ROW_NUMBER() OVER(ORDER BY C.지급년월, C.FP코드) AS No
				,C.지급년월
				, C.FP코드 AS 사원코드, SM.사원명
				,(CASE WHEN ISNULL(E.계약일자,'') <> '' THEN E.계약일자 ELSE C.계약일자 END) AS 계약일자
				,(CASE WHEN ISNULL(E.계약자명,'') <> '' THEN E.계약자명 ELSE C.계약자명 END) AS 계약자
				,SY.NM_CODE AS 보험사명
				,C.원수사계약정보 AS 계약상태
				,C.증권번호
				,(CASE WHEN ISNULL(E.증권번호,'') <> '' THEN E.상품명 ELSE C.상품명 END) AS 상품명
				,A.수수료명 AS 수수료종류
				,(CASE WHEN C.공유율 = 0 THEN 0 ELSE (D.실지급액 * (C.공유율/100.0)) END) AS 지급액
				,(CASE WHEN ISNULL(E.증권번호,'') = '' THEN '이관' ELSE '' END) AS 이관구분
		FROM	Pay_지급수수료_수수료합계 AS A
		INNER JOIN		Pay_지급수수료_인명별항목 AS B ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드 AND A.보험사코드 = B.보험사코드 AND A.수수료명 = B.수수료명 
		INNER JOIN		PAY_증권번호별수수료 AS C ON B.지급년월 = C.지급년월 AND B.기여자사원코드 = C.FP코드 AND B.보험사코드 = C.보험사코드
		INNER JOIN		PAY_수입수수료_수수료항목 AS D ON C.증번ID = D.증번ID AND C.지급년월 = D.지급년월 AND C.보험사코드 = D.보험사코드                                   
		LEFT OUTER JOIN 계약마스터 AS E ON  REPLACE(C.증권번호,'-','') = REPLACE(E.증권번호,'-','')  AND  C.보험사코드 = E.보험사코드  
		LEFT OUTER JOIN SY_HRCODE AS SY ON  A.보험사코드 = SY.CD_CODE  AND SY.CL_CODE = 'IS01'
		INNER JOIN		사원마스터 AS SM ON  B.기여자사원코드 = SM.사원코드
		WHERE	A.지급년월 = @지급년월
		AND		A.사원코드 = @사원코드
		AND		B.보험사코드 = @보험사코드
		AND		A.수수료코드 = @수수료코드

	END

	IF @수수료코드 =  'MT00014' -- 타생보M.B
	BEGIN

		SELECT	ROW_NUMBER() OVER(ORDER BY A.지급년월, A.사원코드) AS No
				,A.지급년월, A.기여자사원코드 AS 사원코드, B.사원명
				,(CASE WHEN C.보험사코드 <> 'ISR112' THEN C.NMC ELSE 0 END) AS 신인NC
				, A.지급율
				, A.지급액 --신인NC아직 보류 찾아야함
		FROM	Pay_지급수수료_인명별항목 AS A
		INNER JOIN
				사원마스터V AS B 
		ON		A.기여자사원코드 = B.사원코드
		INNER JOIN
				계약_유지율_보험사별 AS C
		ON		C.산출년월 = @전년월 
		AND		A.기여자사원코드 = C.사원코드 
		AND		C.보험사코드	 = @보험사코드
		WHERE	A.사원코드 = @사원코드
		AND		A.수수료코드	 = @수수료코드
		AND		A.지급년월		 = @지급년월
		AND		A.보험사코드	 = @보험사코드

		
		--	select * from Pay_지급수수료_인명별항목 where 지급년월 = '201904' AND 기여자사원코드 = '001707' AND 수수료코드 = 'MT00014'
		--	select * from 계약_유지율_보험사별 where 산출년월 = '201904'  AND 보험사코드 = 'ISR101' AND 사원코드 = '001707'
		--	exec P_PayPersonListF_수수료지급명세서_리포트_상세조회_리스트 N'001707',N'201904',N'ISR101',N'MT00014',N'타생보M.B'

	END

	IF ISNULL(@수수료코드,'') = ''
	BEGIN

		IF @수수료명 = '시책'
		BEGIN

			SELECT	ROW_NUMBER() OVER(ORDER BY A.지급년월, A.사원코드) AS No
					, 지급년월
					, 보험사코드
					, 보험사명
					, 시책구분
					, 시책내역 AS 시상내역
					, 시책금액 AS 시상금
			FROM	PAY_지급수수료_예외처리_시책상세 AS A
			WHERE	A.지급년월 = @지급년월
			AND		A.사원코드 = @사원코드	
			AND		보험사코드 = @보험사코드

		END ELSE -- 손해보험사
		BEGIN

			--SELECT	ROW_NUMBER() OVER(ORDER BY A.지급년월, A.FP코드) AS No
			--		,A.지급년월
			--		, A.FP코드 AS 사원코드, SM.사원명
			--		,(CASE WHEN ISNULL(C.계약일자,'') <> '' THEN A.계약일자 ELSE C.계약일자 END) AS 계약일자
			--		,(CASE WHEN ISNULL(C.계약자명,'') <> '' THEN A.계약자명 ELSE C.계약자명 END) AS 계약자
			--		,SY.NM_CODE AS 보험사명
			--		,A.원수사계약정보 AS 계약상태
			--		,A.증권번호
			--		,(CASE WHEN ISNULL(C.증권번호,'') <> '' THEN A.상품명 ELSE C.상품명 END) AS 상품명
			--		,B.수수료명 AS 수수료종류
			--		,(CASE WHEN A.공유율 = 0 THEN 0 ELSE (B.실지급액 * (A.공유율/100.0)) END) AS 지급액
			--		,(CASE WHEN ISNULL(C.증권번호,'') = '' THEN '이관' ELSE '' END) AS 이관구분
			--INTO	#TMP_결과2
			--FROM	PAY_증권번호별수수료 AS A
			--INNER JOIN PAY_수입수수료_수수료항목 AS B ON A.증번ID = B.증번ID AND A.지급년월 = B.지급년월 AND A.보험사코드 = B.보험사코드                                   
			--LEFT OUTER JOIN 계약마스터 AS C ON  REPLACE(A.증권번호,'-','') = REPLACE(C.증권번호,'-','')  AND  A.보험사코드 = C.보험사코드  
			--LEFT OUTER JOIN SY_HRCODE AS SY ON  A.보험사코드 = SY.CD_CODE  AND SY.CL_CODE = 'IS01'
			--INNER JOIN 사원마스터 AS SM ON  A.FP코드 = SM.사원코드
			--WHERE	A.지급년월 = @지급년월
			--AND		A.FP코드 = @사원코드
			--AND		A.보험사코드 = @보험사코드
			--AND		REPLACE(B.수수료명,' ','') = @수수료명 --공백제거
			--
			--SELECT * FROM #TMP_결과2 WHERE 지급액 <> 0

			SELECT	ROW_NUMBER() OVER(ORDER BY A.지급년월, A.FP코드) AS No
					,A.지급년월
					, A.FP코드 AS 사원코드, SM.사원명
					,(CASE WHEN ISNULL(C.계약일자,'') = '' THEN A.계약일자 ELSE C.계약일자 END) AS 계약일자
					,(CASE WHEN ISNULL(C.계약자명,'') = '' THEN A.계약자명 ELSE C.계약자명 END) AS 계약자
					,SY.NM_CODE AS 보험사명
					,A.원수사계약정보 AS 계약상태
					,A.증권번호
					,(CASE WHEN ISNULL(C.상품명,'') = '' THEN A.상품명 ELSE C.상품명 END) AS 상품명
					,B.수수료명 AS 수수료종류
					,(CASE WHEN A.공유율 = 0 THEN 0 ELSE (B.실지급액 * (A.공유율/100.0)) END) AS 지급액
					,(CASE WHEN ISNULL(C.증권번호,'') = '' THEN '이관' ELSE '' END) AS 이관구분
			INTO	#TMP_결과2
			FROM	PAY_증권번호별수수료 AS A
			INNER JOIN PAY_수입수수료_수수료항목 AS B ON A.증번ID = B.증번ID AND A.지급년월 = B.지급년월 AND A.보험사코드 = B.보험사코드                                   
			LEFT OUTER JOIN 계약마스터 AS C ON  A.지급년월 = B.지급년월 AND REPLACE(A.증권번호,'-','') = REPLACE(C.증권번호,'-','') AND  A.보험사코드 = C.보험사코드  
			LEFT OUTER JOIN SY_HRCODE AS SY ON  A.보험사코드 = SY.CD_CODE  AND SY.CL_CODE = 'IS01'
			INNER JOIN 사원마스터 AS SM ON  A.FP코드 = SM.사원코드
			WHERE	A.지급년월	 = @지급년월
			AND		A.FP코드	 = @사원코드
			AND		A.보험사코드 = @보험사코드
			AND		REPLACE(B.수수료명,' ','') = @수수료명 --공백제거

			SELECT * FROM #TMP_결과2 WHERE 지급액 <> 0 -- DROP TABLE #TMP_결과
		END
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
