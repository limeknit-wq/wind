-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.26
-- Description:	집중관리계약(순위속보) 

-- EXEC P_RiskContractCheckListRank_집중관리계약_순위속보 'JS','','20161001','20161031','0','99','F','F','F','F','F','F','F','F','F','F','F','A' -- 보험료
-- EXEC P_RiskContractCheckListRank_집중관리계약_순위속보 'JJ','','20161001','20161031','0','99','F','F','F','F','F','F','F','F','F','F','F','B' -- 건수
-- =============================================
CREATE PROCEDURE [dbo].[P_RiskContractCheckListRank_집중관리계약_순위속보] 
@TABGBN					AS  NVARCHAR(10)
,@ISRCORPCD				AS	NVARCHAR(10)
,@CONTACTDT_S			AS	NVARCHAR(8)
,@CONTACTDT_E			AS	NVARCHAR(8)

,@S_DELAY				AS  SMALLINT		-- 연체시작
,@E_DELAY				AS  SMALLINT		-- 연체종료

,@RISK_GB01				AS	NVARCHAR(1)
,@RISK_GB02				AS	NVARCHAR(1)
,@RISK_GB03				AS	NVARCHAR(1)
,@RISK_GB04				AS	NVARCHAR(1)
,@RISK_GB05				AS	NVARCHAR(1)
,@RISK_GB06				AS	NVARCHAR(1)
,@RISK_GB07				AS	NVARCHAR(1)
,@RISK_GB08				AS	NVARCHAR(1)
,@RISK_GB09				AS	NVARCHAR(1)
,@RISK_GB10				AS	NVARCHAR(1)
,@RISK_GB11				AS	NVARCHAR(1)

,@SORT					AS	NVARCHAR(1) 
AS
BEGIN
 
	SET NOCOUNT ON;
	
	/****************************************************************************************************************************************************************************
	 1. 기본자료
	*****************************************************************************************************************************************************************************/
	
	--신계약 접수/정산
		SELECT	MH.지점		--AS CD_BRANCH_M
		,		NR.증권번호

		,		NR.원보험료
		,		NR.월납P
		,		NR.환산P_1차년도 --CONVERTP
		,		MC.CONTRACT_CNT

		,		1					AS REC_CNT
		,		S1.NO_SORT			AS SORT_ISR

		INTO	#TEMP_기본자료

		FROM	계약_장기신계약업로드				NR	--WITH(INDEX=IX_IS_NEWRECEIPTION_DATA2)
				LEFT OUTER JOIN 계약마스터			OC	ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
			
				LEFT OUTER JOIN 사원마스터			MH	ON	NR.모집인사원코드 = MH.사원코드			--모집인 소속
				LEFT OUTER JOIN 사원_상세1			HD	ON	NR.모집인사원코드 = HD.사원코드			 
				--LEFT OUTER JOIN OG_DEPT				MO	ON	NR.CD_BRANCH_M = MO.CD_DEPT		--모집인 소속지점
			--	LEFT OUTER JOIN OG_DEPT				MD	ON	MO.CD_DIVISION = MD.CD_DEPT			--모집인 소속지사
				--LEFT OUTER JOIN OG_DEPT				MG	ON	MD.CD_DIVISION = MG.CD_DEPT		--모집인 소속본부
			
				LEFT OUTER JOIN 사원마스터			SH	ON	OC.수금사원코드 = SH.사원코드			--수금인 소속
				--LEFT OUTER JOIN OG_DEPT				SO	ON	SH.CD_DEPT = SO.CD_DEPT
			
				LEFT OUTER JOIN 사원마스터			OH	ON	OC.관리사원코드 = OH.사원코드		--계약관리자 소속
			--	LEFT OUTER JOIN OG_DEPT				OO	ON	OH.CD_DEPT = OO.CD_DEPT
			
				LEFT OUTER JOIN SY_HRCODE			S1	ON	S1.CL_CODE = 'IS01' AND NR.보험사코드 = S1.CD_CODE
				--LEFT OUTER JOIN SY_HRCODE			S2	ON	S2.CL_CODE = 'IS22' AND OC.보종코드 = S2.CD_CODE
				--LEFT OUTER JOIN	SY_HRCODE			S3	ON	S3.CL_CODE = 'IS88' AND	OC.접수상태 = S3.CD_CODE
			
			--	LEFT OUTER JOIN SY_HRCODE			J1	ON	J1.CL_CODE = 'IS10' AND MH.CD_JOBRES = J1.CD_CODE
			--	LEFT OUTER JOIN SY_HRCODE			J2	ON	J2.CL_CODE = 'IS10' AND SH.CD_JOBRES = J2.CD_CODE
			--	LEFT OUTER JOIN SY_HRCODE			J3	ON	J3.CL_CODE = 'IS10' AND OH.CD_JOBRES = J3.CD_CODE
			
				LEFT OUTER JOIN (--동일중복건
								SELECT	모집인사원코드
								,		보험사코드
								,		계약자명
								,		계약일자
								,		COUNT(*)	AS CONTRACT_CNT
								FROM	계약_장기신계약업로드	--WITH(INDEX=IX_IS_NEWRECEIPTION_DATA2)
								WHERE	계약일자 BETWEEN @CONTACTDT_S AND @CONTACTDT_E
								AND		(
										CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%'
										THEN '1'
										ELSE 
												CASE WHEN @ISRCORPCD = 'ISR100' OR @ISRCORPCD = 'ISR200'
												THEN LEFT(보험사코드, 4)
												ELSE 보험사코드
												END
										END
										)
									=	(
										CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%'
										THEN '1'
										ELSE 
												CASE WHEN @ISRCORPCD = 'ISR100' OR @ISRCORPCD = 'ISR200'
												THEN LEFT(@ISRCORPCD, 4)
												ELSE @ISRCORPCD
												END
										END
										)
								GROUP BY 모집인사원코드, 보험사코드, 계약자명, 계약일자
								HAVING COUNT(*) > 1
								)	DP	ON	NR.모집인사원코드 = DP.모집인사원코드 AND NR.보험사코드 = DP.보험사코드
									AND	NR.계약자명 = DP.계약자명 AND NR.계약일자 = DP.계약일자

				LEFT OUTER JOIN	(--말일 및 3일전 날짜
								SELECT	A.보험사코드
								,		A.증권번호
								,		CASE 
										WHEN DATEPART(DW, CONVERT(NVARCHAR, DATEADD(DAY, -2, B.CONTACTDT_E) , 112)) = '1'
										THEN CONVERT(NVARCHAR, DATEADD(DAY, -4, B.CONTACTDT_E) , 112)
										WHEN DATEPART(DW, CONVERT(NVARCHAR, DATEADD(DAY, -2, B.CONTACTDT_E) , 112)) = '7'
										THEN CONVERT(NVARCHAR, DATEADD(DAY, -3, B.CONTACTDT_E) , 112)
										ELSE CONVERT(NVARCHAR, DATEADD(DAY, -2, B.CONTACTDT_E) , 112)
										END CONTACTDT_S
								,		B.CONTACTDT_E

								FROM	계약마스터 A
										INNER JOIN (
													SELECT	보험사코드
													,		증권번호
													,		CASE
															WHEN DATEPART(DW, CONVERT(NVARCHAR, DATEADD(DAY, -1, DATEADD(MONTH, 1, DATENAME(YEAR, 계약일자) + DATENAME(MONTH, 계약일자)+'01')) , 112)) = '1'
															THEN CONVERT(NVARCHAR, DATEADD(DAY, -3, DATEADD(MONTH, 1, DATENAME(YEAR, 계약일자) + DATENAME(MONTH, 계약일자)+'01')) , 112)
															WHEN DATEPART(DW, CONVERT(NVARCHAR, DATEADD(DAY, -1, DATEADD(MONTH, 1, DATENAME(YEAR, 계약일자) + DATENAME(MONTH, 계약일자)+'01')) , 112)) = '7'
															THEN CONVERT(NVARCHAR, DATEADD(DAY, -2, DATEADD(MONTH, 1, DATENAME(YEAR, 계약일자) + DATENAME(MONTH, 계약일자)+'01')) , 112)
															ELSE CONVERT(NVARCHAR, DATEADD(DAY, -1, DATEADD(MONTH, 1, DATENAME(YEAR, 계약일자) + DATENAME(MONTH, 계약일자)+'01')) , 112)
															END CONTACTDT_E
													FROM	계약마스터
													WHERE	계약일자 BETWEEN @CONTACTDT_S AND @CONTACTDT_E
													AND		(
															CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%'
															THEN '1'
															ELSE 
																	CASE WHEN @ISRCORPCD = 'ISR100' OR @ISRCORPCD = 'ISR200'
																	THEN LEFT(보험사코드, 4)
																	ELSE 보험사코드
																	END
															END
															)
														=	(
															CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%'
															THEN '1'
															ELSE 
																	CASE WHEN @ISRCORPCD = 'ISR100' OR @ISRCORPCD = 'ISR200'
																	THEN LEFT(@ISRCORPCD, 4)
																	ELSE @ISRCORPCD
																	END
															END
															)
													) B
											ON A.보험사코드 = B.보험사코드 AND A.증권번호 = B.증권번호
								WHERE	A.계약일자 BETWEEN @CONTACTDT_S AND @CONTACTDT_E
								AND		(
										CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%'
										THEN '1'
										ELSE 
												CASE WHEN @ISRCORPCD = 'ISR100' OR @ISRCORPCD = 'ISR200'
												THEN LEFT(A.보험사코드, 4)
												ELSE A.보험사코드
												END
										END
										)
									=	(
										CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%'
										THEN '1'
										ELSE 
												CASE WHEN @ISRCORPCD = 'ISR100' OR @ISRCORPCD = 'ISR200'
												THEN LEFT(@ISRCORPCD, 4)
												ELSE @ISRCORPCD
												END
										END
										)
								)	M3	ON OC.보험사코드 = M3.보험사코드 AND OC.증권번호 = M3.증권번호

				LEFT OUTER JOIN (
								SELECT	모집인사원코드
								,		COUNT(DISTINCT 증권번호)	AS CONTRACT_CNT
								FROM	계약_장기신계약업로드
								WHERE	계약일자 BETWEEN @CONTACTDT_S AND @CONTACTDT_E
								GROUP BY 모집인사원코드
								HAVING COUNT(DISTINCT 증권번호) >= 15
								)	MC	ON NR.모집인사원코드 = MC.모집인사원코드
		WHERE	NR.계약일자 BETWEEN @CONTACTDT_S AND @CONTACTDT_E
		--AND		AC.YN_USE = 'T'
		----영업중인 점포만 보이게 2012.11.14	박종규 차장님
		--AND		AC.YN_LEASEDISPLAY = 'T'
		--AND		AC.CD_COMPANY NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')

		--AND		ISNULL(OC.BOJONG_CODE, '없음') IN ('없음','생종','생보','생연','생저','생단','손보','손연','손저','일시','기타')
		--AND		(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE NR.RECEIVE_STS END)
		--	=	(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE @RECEIVE_STS END) 
		AND		NR.접수상태 = '접수'

		AND		OC.납입주기 = '월납'

		AND		(
				CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%'
				THEN '1'
				ELSE 
						CASE WHEN @ISRCORPCD = 'ISR100' OR @ISRCORPCD = 'ISR200'
						THEN LEFT(NR.보험사코드, 4)
						ELSE NR.보험사코드
						END
				END
				)
			=	(
				CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%'
				THEN '1'
				ELSE 
						CASE WHEN @ISRCORPCD = 'ISR100' OR @ISRCORPCD = 'ISR200'
						THEN LEFT(@ISRCORPCD, 4)
						ELSE @ISRCORPCD
						END
				END
				)
		-- 연체
		AND		CASE WHEN ISDATE(OC.최종납입월도+'01') = 1
				THEN
						CASE WHEN DATEDIFF(MONTH, CONVERT(DATETIME, OC.최종납입월도+'01', 120), GETDATE()) < 0
						THEN 0
						ELSE DATEDIFF(MONTH, CONVERT(DATETIME, OC.최종납입월도+'01', 120), GETDATE())
						END
				ELSE
						DATEDIFF(MONTH, CONVERT(DATETIME, OC.계약일자, 120), GETDATE())
				END
				BETWEEN @S_DELAY AND @E_DELAY
			
		--01. 고액계약
		AND		CASE WHEN @RISK_GB01 = 'F' THEN '1'
				ELSE
						CASE 
						WHEN	(LEFT(OC.보험사코드, 4) = 'ISR1' AND (
																	OC.보종코드 IN ('생연','생저') AND NR.원보험료 >= 500000
																OR	OC.보종코드 IN ('생종','생보') AND NR.원보험료 >= 300000
																	))
							OR	(LEFT(OC.보험사코드, 4) = 'ISR2' AND (
																	OC.보종코드 = '손보' AND NR.원보험료 >= 2000000
																OR	OC.보종코드 IN ('손보','손연','손저') AND NR.원보험료 >= 5000000	--2013.12.06	보장성20만원↑ &  연금50만원, 저축50만원↑
																	))
						THEN '1'
						ELSE '1'
						END
				END
			=	CASE WHEN @RISK_GB01 = 'F' THEN '1'
				ELSE
						CASE 
						WHEN	(LEFT(OC.보험사코드, 4) = 'ISR1' AND (
																	OC.보종코드 IN ('생연','생저') AND NR.원보험료 >= 500000
																OR	OC.보종코드 IN ('생종','생보') AND NR.원보험료 >= 300000
																	))
							OR	(LEFT(OC.보험사코드, 4) = 'ISR2' AND (
																	OC.보종코드 = '손보' AND NR.원보험료 >= 2000000
																OR	OC.보종코드 IN ('손보','손연','손저') AND NR.원보험료 >= 5000000	--2013.12.06	보장성20만원↑ &  연금50만원, 저축50만원↑
																	))
						THEN '1'
						ELSE '0'
						END
				END
		--02. 점포관리자계약
		AND		CASE WHEN @RISK_GB02 = 'F' THEN '1'
				ELSE
						CASE
						WHEN MH.직책코드 IN ('B00','B01','C00','C01','C02','E00','E01','E02')
						THEN '1'
						ELSE '1'
						END
				END
			=	CASE WHEN @RISK_GB02 = 'F' THEN '1'
				ELSE
						CASE
						WHEN MH.직책코드 IN ('B00','B01','C00','C01','C02','E00','E01','E02')
						THEN '1'
						ELSE '0'
						END
				END
		--03. 동일중복계약
		AND		CASE WHEN @RISK_GB03 = 'F' THEN '1'
				ELSE
						CASE
						WHEN DP.CONTRACT_CNT > 1
						THEN '1'
						ELSE '1'
						END
				END
			=	CASE WHEN @RISK_GB03 = 'F' THEN '1'
				ELSE
						CASE
						WHEN DP.CONTRACT_CNT > 1
						THEN '1'
						ELSE '0'
						END
				END
		--04. FP본인계약(모집인 기준)
		AND		CASE WHEN @RISK_GB04 = 'F' THEN '1'
				ELSE
						CASE
						--WHEN NR.NM_KORNAME_M = NR.CONTACTORNM AND NR.NM_KORNAME_M = NR.INSURANTNM
						--2015.06.11
						WHEN NR.모집인사원명 = NR.계약자명 AND (NR.모집인사원명 = NR.계약자명 OR NR.모집인사원명 = NR.주피보험자)
						THEN '1'
						ELSE '1'
						END
				END  
			=	CASE WHEN @RISK_GB04 = 'F' THEN '1'
				ELSE
						CASE
						--WHEN NR.NM_KORNAME_M = NR.CONTACTORNM AND NR.NM_KORNAME_M = NR.INSURANTNM
						--2015.06.11
						WHEN NR.모집인사원명 = NR.계약자명 AND (NR.모집인사원명 = NR.계약자명 OR NR.모집인사원명 = NR.주피보험자)
						THEN '1'
						ELSE '0'
						END
				END
		--05. 계약관리자≠ 수금인 ≠ 모집인
		AND		CASE WHEN @RISK_GB05 = 'F' THEN '1'
				ELSE
						CASE
						WHEN (NR.모집인사원코드 != SH.사원코드 OR NR.모집인사원코드 != OH.사원코드 OR SH.사원코드 != OH.사원코드)
						THEN '1'
						ELSE '1'
						END
				END
			=	CASE WHEN @RISK_GB05 = 'F' THEN '1'
				ELSE
						CASE
						WHEN (NR.모집인사원코드 != SH.사원코드 OR NR.모집인사원코드 != OH.사원코드 OR SH.사원코드 != OH.사원코드)
						THEN '1'
						ELSE '0'
						END
				END
		--06. 계약관리자≠점포관리자계약
		AND		CASE WHEN @RISK_GB06 = 'F' THEN '1'
				ELSE
						CASE
						WHEN MH.직책코드 IN ('B00','B01','C00','C01','C02','E00','E01','E02') AND NR.모집인사원코드 != OH.사원코드
						THEN '1'
						ELSE '1'
						END
				END
			=	CASE WHEN @RISK_GB06 = 'F' THEN '1'
				ELSE
						CASE
						WHEN MH.직책코드 IN ('B00','B01','C00','C01','C02','E00','E01','E02') AND NR.모집인사원코드 != OH.사원코드
						THEN '1'
						ELSE '0'
						END
				END
		--07. 마감3일전고위험계약
		AND		CASE WHEN @RISK_GB07 = 'F' THEN '1'
				ELSE
						CASE
						WHEN NR.계약일자 BETWEEN M3.CONTACTDT_S AND M3.CONTACTDT_E
						THEN '1'
						ELSE '1'
						END
				END
			=	CASE WHEN @RISK_GB07 = 'F' THEN '1'
				ELSE
						CASE
						WHEN NR.계약일자 BETWEEN M3.CONTACTDT_S AND M3.CONTACTDT_E
						THEN '1'
						ELSE '0'
						END
				END
		--08. 계약관리자≠FP계약
		AND		CASE WHEN @RISK_GB08 = 'F' THEN '1'
				ELSE
						CASE
						WHEN MH.직책코드 IN ('F00','F01') AND NR.모집인사원코드 != OH.사원코드
						THEN '1'
						ELSE '1'
						END
				END
			=	CASE WHEN @RISK_GB08 = 'F' THEN '1'
				ELSE
						CASE
						WHEN MH.직책코드 IN ('F00','F01') AND NR.모집인사원코드 != OH.사원코드
						THEN '1'
						ELSE '0'
						END
				END
		--09. 특별위촉자
		AND		CASE WHEN @RISK_GB09 = 'F' THEN '1'
				ELSE HD.특별위촉여부
				END
			=	CASE WHEN @RISK_GB09 = 'F' THEN '1'
				ELSE 'T'
				END
		--10. 동일모집인다건계약
		AND		CASE WHEN @RISK_GB10 = 'F' THEN 1
				ELSE	ISNULL(MC.CONTRACT_CNT, 0)
				END
			>=	CASE WHEN @RISK_GB10 = 'F' THEN 1
				ELSE	15
				END
		--11. 다액계약
		AND		CASE WHEN @RISK_GB11 = 'F' THEN '1'
				ELSE
						CASE 
						WHEN	(LEFT(NR.보험사코드, 4) = 'ISR1' AND CASE WHEN NR.월납P = 0 THEN 0 ELSE FLOOR(NR.환산P_1차년도 / NR.월납P * 100) END >= 500)
							OR	(LEFT(NR.보험사코드, 4) = 'ISR2' AND CASE WHEN NR.월납P = 0 THEN 0 ELSE FLOOR(NR.환산P_1차년도 / NR.월납P * 100) END >= 200)
						THEN '1'
						ELSE '0'
						END
				END
			=	CASE WHEN @RISK_GB11 = 'F' THEN '1'
				ELSE	'1'
				END



	/****************************************************************************************************************************************************************************
	 2. 최종결과
	*****************************************************************************************************************************************************************************/



	IF @TABGBN = 'JS' -- 지사별
	BEGIN
		IF @SORT = 'A'
		BEGIN
			SELECT	TOP 30
					ROW_NUMBER()OVER (ORDER BY SUM(RD.월납P) DESC)	AS NO_RANK
			,		BR.본부명										 
			,		BR.지사명										 
			,		ISNULL(SUM(RD.원보험료), 0)							AS 보험료
			,		ISNULL(SUM(RD.월납P), 0)							AS 월납P
			,		ISNULL(SUM(RD.환산P_1차년도), 0)					AS 환산P

			,		ISNULL(SUM(RD.REC_CNT), 0)							AS 건수

			,		CASE 
					WHEN ROW_NUMBER()OVER (ORDER BY SUM(RD.월납P) DESC) BETWEEN 1  AND 10 THEN '1'
					WHEN ROW_NUMBER()OVER (ORDER BY SUM(RD.월납P) DESC) BETWEEN 11 AND 20 THEN '2'
					WHEN ROW_NUMBER()OVER (ORDER BY SUM(RD.월납P) DESC) BETWEEN 21 AND 30 THEN '3'
					END													AS GLEVEL
			FROM	#TEMP_기본자료			RD
					LEFT OUTER JOIN 점포마스터V		BR	ON	RD.지점 = BR.점포코드
					 
			GROUP BY BR.본부명, BR.지사명
		END

		ELSE IF @SORT = 'B'
		BEGIN
			SELECT	TOP 30
					ROW_NUMBER()OVER (ORDER BY SUM(RD.REC_CNT) DESC)	AS NO_RANK
			,		BR.본부명										 
			,		BR.지사명											 
			,		ISNULL(SUM(RD.원보험료), 0)						AS 보험료
			,		ISNULL(SUM(RD.월납P), 0)						AS 월납P
			,		ISNULL(SUM(RD.환산P_1차년도), 0)				AS 환산P

			,		ISNULL(SUM(RD.REC_CNT), 0)						AS 건수

			,		CASE 
					WHEN ROW_NUMBER()OVER (ORDER BY SUM(RD.REC_CNT) DESC) BETWEEN 1  AND 10 THEN '1'
					WHEN ROW_NUMBER()OVER (ORDER BY SUM(RD.REC_CNT) DESC) BETWEEN 11 AND 20 THEN '2'
					WHEN ROW_NUMBER()OVER (ORDER BY SUM(RD.REC_CNT) DESC) BETWEEN 21 AND 30 THEN '3'
					END													AS GLEVEL
			FROM	#TEMP_기본자료			RD
					LEFT OUTER JOIN 점포마스터V		BR	ON	RD.지점 = BR.점포코드
		 
			GROUP BY BR.본부명, BR.지사명
		END
	END

	ELSE IF @TABGBN = 'JJ' -- 지점별
	BEGIN
		IF @SORT = 'A'
		BEGIN
			SELECT	TOP 30
					ROW_NUMBER()OVER (ORDER BY SUM(RD.월납P) DESC)	AS NO_RANK
			,		BR.본부명											 
			,		BR.지사명											 
			,		BR.지점명											 
			,		ISNULL(SUM(RD.원보험료), 0)						AS 보험료
			,		ISNULL(SUM(RD.월납P), 0)						AS 월납P
			,		ISNULL(SUM(RD.환산P_1차년도), 0)				AS 환산P

			,		ISNULL(SUM(RD.REC_CNT), 0)						AS 건수

			,		CASE 
					WHEN ROW_NUMBER()OVER (ORDER BY SUM(RD.월납P) DESC) BETWEEN 1  AND 10 THEN '1'
					WHEN ROW_NUMBER()OVER (ORDER BY SUM(RD.월납P) DESC) BETWEEN 11 AND 20 THEN '2'
					WHEN ROW_NUMBER()OVER (ORDER BY SUM(RD.월납P) DESC) BETWEEN 21 AND 30 THEN '3'
					END													AS GLEVEL
			FROM	#TEMP_기본자료			RD
					LEFT OUTER JOIN 점포마스터V		BR	ON	RD.지점 = BR.점포코드
					 
			GROUP BY BR.본부명, BR.지사명, BR.지점명	
		END

		ELSE IF @SORT = 'B'
		BEGIN
			SELECT	TOP 30
					ROW_NUMBER()OVER (ORDER BY SUM(RD.REC_CNT) DESC)	AS NO_RANK
			,		BR.본부명											 
			,		BR.지사명	
			,		BR.지점명										 
			,		ISNULL(SUM(RD.원보험료), 0)						AS 보험료
			,		ISNULL(SUM(RD.월납P), 0)						AS 월납P
			,		ISNULL(SUM(RD.환산P_1차년도), 0)				AS 환산P

			,		ISNULL(SUM(RD.REC_CNT), 0)						AS 건수

			,		CASE 
					WHEN ROW_NUMBER()OVER (ORDER BY SUM(RD.REC_CNT) DESC) BETWEEN 1  AND 10 THEN '1'
					WHEN ROW_NUMBER()OVER (ORDER BY SUM(RD.REC_CNT) DESC) BETWEEN 11 AND 20 THEN '2'
					WHEN ROW_NUMBER()OVER (ORDER BY SUM(RD.REC_CNT) DESC) BETWEEN 21 AND 30 THEN '3'
					END													AS GLEVEL
			FROM	#TEMP_기본자료			RD
					LEFT OUTER JOIN 점포마스터V		BR	ON	RD.지점 = BR.점포코드
		 
			GROUP BY BR.본부명, BR.지사명, BR.지점명	
		END
	END

END

