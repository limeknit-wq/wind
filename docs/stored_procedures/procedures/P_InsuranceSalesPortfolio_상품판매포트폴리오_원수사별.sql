-- =============================================
-- Author:		S.H.J
-- Create date: 2016.12.23
-- Description:	상품판매포트폴리오 원수사별 조회

-- exec P_InsuranceSalesPortfolio_상품판매포트폴리오_원수사별 '0000000001','','','20161101','20161131'
-- =============================================
CREATE PROCEDURE [dbo].[P_InsuranceSalesPortfolio_상품판매포트폴리오_원수사별]
@점포코드		AS VARCHAR(10)
, @실적기준		AS VARCHAR(10)
, @사원코드		AS VARCHAR(10)
, @시작일자		AS VARCHAR(8)
, @종료일자		AS VARCHAR(8)

AS
BEGIN

	SET NOCOUNT ON;

	/**************************************************************************************************************************************************************************************
	 1.생보사
	**************************************************************************************************************************************************************************************/
	SELECT	'ISR100'								AS ISRCORPCD
	,		'생보사'								AS ISRCORPNM
	
	,		AA.ISR1_1_CNT							AS CNT1
	,		AA.ISR1_1								AS AMT1
	,		CASE WHEN ISNULL(AA.ISR1_T, 0) = 0
			THEN 0
			ELSE AA.ISR1_1 / AA.ISR1_T * 100
			END										AS RAT1
			
	,		AA.ISR1_2_CNT							AS CNT2
	,		AA.ISR1_2								AS AMT2
	,		CASE WHEN ISNULL(AA.ISR1_T, 0) = 0
			THEN 0
			ELSE AA.ISR1_2 / AA.ISR1_T * 100
			END										AS RAT2
			
	,		AA.ISR1_3_CNT							AS CNT3
	,		AA.ISR1_3								AS AMT3
	,		CASE WHEN ISNULL(AA.ISR1_T, 0) = 0
			THEN 0
			ELSE AA.ISR1_3 / AA.ISR1_T * 100
			END										AS RAT3
			
	,		AA.ISR1_4_CNT							AS CNT4
	,		AA.ISR1_4								AS AMT4
	,		CASE WHEN ISNULL(AA.ISR1_T, 0) = 0
			THEN 0
			ELSE AA.ISR1_4 / AA.ISR1_T * 100
			END										AS RAT4
			
	,		AA.ISR1_5_CNT							AS CNT5
	,		AA.ISR1_5								AS AMT5
	,		CASE WHEN ISNULL(AA.ISR1_T, 0) = 0
			THEN 0
			ELSE AA.ISR1_5 / AA.ISR1_T * 100
			END										AS RAT5
	
	,		AA.ISR1_T_CNT							AS CNT_TOTAL
	,		AA.ISR1_T								AS AMT_TOTAL
	,		100										AS NO_SORT
	FROM	(
			SELECT	ISNULL(SUM(CASE WHEN OC.보종코드 in ('생종','생실') AND OC.납입주기 = '월납' THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)		AS ISR1_1
			,		ISNULL(SUM(CASE WHEN OC.보종코드 in ('생종','생실') AND OC.납입주기 = '월납' THEN 1 ELSE 0 END), 0)																				AS ISR1_1_CNT
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '생보' AND OC.납입주기 = '월납' THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)		AS ISR1_2
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '생보' AND OC.납입주기 = '월납' THEN 1 ELSE 0 END), 0)																				AS ISR1_2_CNT
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '생연' AND OC.납입주기 = '월납' THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)		AS ISR1_3
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '생연' AND OC.납입주기 = '월납' THEN 1 ELSE 0 END), 0)																				AS ISR1_3_CNT
			,		ISNULL(SUM(CASE WHEN OC.보종코드 in ('생저','생금') AND OC.납입주기 = '월납' THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)		AS ISR1_4
			,		ISNULL(SUM(CASE WHEN OC.보종코드 in ('생저','생금') AND OC.납입주기 = '월납' THEN 1 ELSE 0 END), 0)																				AS ISR1_4_CNT
			,		ISNULL(SUM(CASE WHEN OC.보종코드 NOT IN ('생종','생보','생연','생저','생실','생금') AND OC.납입주기 = '월납'
																							THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)		AS ISR1_5
			,		ISNULL(SUM(CASE WHEN OC.보종코드 NOT IN ('생종','생보','생연','생저','생실','생금') AND OC.납입주기 = '월납'
																							THEN 1 ELSE 0 END), 0)																				AS ISR1_5_CNT
			,		ISNULL(SUM(CASE WHEN OC.납입주기 = '월납'								THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)		AS ISR1_T
			,		ISNULL(SUM(CASE WHEN OC.납입주기 = '월납'								THEN 1 ELSE 0 END), 0)																				AS ISR1_T_CNT

			FROM	계약_장기신계약업로드						NR WITH(NOLOCK)--계약_장기신계약업로드				NR
					LEFT OUTER JOIN 계약마스터v					OC WITH(NOLOCK) ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호 --계약마스터
					--LEFT OUTER JOIN 사원마스터					HU WITH(NOLOCK) ON	NR.모집인사원코드 = HU.사원코드 -- 사원마스터
					INNER JOIN F_ORG_TopDown_현시점(@점포코드)	BR				ON	OC.모집_점포코드 = BR.점포코드
 
					INNER JOIN	(
								SELECT	CASE WHEN U1.NO_EMP IS NULL THEN J1.사원코드 ELSE U1.NO_EMP END						AS NO_EMP
								,		CASE WHEN U1.NO_EMP IS NULL THEN J1.YN_LEASEDISPLAY ELSE U1.YN_LEASEDISPLAY END		AS YN_LEASEDISPLAY
								FROM	(
										--재적인(최소 한개의 미해촉된 FP코드 등록된 사원)
										SELECT	JC.사원코드
										,		MAX(CASE 
													WHEN LEFT(BR.과거조직코드, 3) = 'A90'
													THEN 'F'
													ELSE BR.점포영업유무
													END)							AS YN_LEASEDISPLAY		--영업중인 점포만 보이게 2012.11.14	박종규 차장님
										FROM	(
												SELECT	A.사원코드

												,		SUM(CASE WHEN A.보험사코드 = 'ISR101' THEN 1 ELSE 0 END)			AS C101
												,		SUM(CASE WHEN A.보험사코드 = 'ISR102' THEN 1 ELSE 0 END)			AS C102
												,		SUM(CASE WHEN A.보험사코드 = 'ISR103' THEN 1 ELSE 0 END)			AS C103
												,		SUM(CASE WHEN A.보험사코드 = 'ISR104' THEN 1 ELSE 0 END)			AS C104
												,		SUM(CASE WHEN A.보험사코드 = 'ISR105' THEN 1 ELSE 0 END)			AS C105
												,		SUM(CASE WHEN A.보험사코드 = 'ISR106' THEN 1 ELSE 0 END)			AS C106
												,		SUM(CASE WHEN A.보험사코드 = 'ISR107' THEN 1 ELSE 0 END)			AS C107
												,		SUM(CASE WHEN A.보험사코드 = 'ISR108' THEN 1 ELSE 0 END)			AS C108
												,		SUM(CASE WHEN A.보험사코드 = 'ISR109' THEN 1 ELSE 0 END)			AS C109
												,		SUM(CASE WHEN A.보험사코드 = 'ISR110' THEN 1 ELSE 0 END)			AS C110
												,		SUM(CASE WHEN A.보험사코드 = 'ISR111' THEN 1 ELSE 0 END)			AS C111
												,		SUM(CASE WHEN A.보험사코드 = 'ISR112' THEN 1 ELSE 0 END)			AS C112
												,		SUM(CASE WHEN A.보험사코드 = 'ISR113' THEN 1 ELSE 0 END)			AS C113
												,		SUM(CASE WHEN A.보험사코드 = 'ISR114' THEN 1 ELSE 0 END)			AS C114
												,		SUM(CASE WHEN A.보험사코드 = 'ISR115' THEN 1 ELSE 0 END)			AS C115
												,		SUM(CASE WHEN A.보험사코드 = 'ISR116' THEN 1 ELSE 0 END)			AS C116
												
												,		SUM(CASE WHEN A.보험사코드 = 'ISR201' THEN 1 ELSE 0 END)			AS C201
												,		SUM(CASE WHEN A.보험사코드 = 'ISR202' THEN 1 ELSE 0 END)			AS C202
												,		SUM(CASE WHEN A.보험사코드 = 'ISR203' THEN 1 ELSE 0 END)			AS C203
												,		SUM(CASE WHEN A.보험사코드 = 'ISR204' THEN 1 ELSE 0 END)			AS C204
												,		SUM(CASE WHEN A.보험사코드 = 'ISR205' THEN 1 ELSE 0 END)			AS C205
												,		SUM(CASE WHEN A.보험사코드 = 'ISR206' THEN 1 ELSE 0 END)			AS C206
												,		SUM(CASE WHEN A.보험사코드 = 'ISR207' THEN 1 ELSE 0 END)			AS C207
												,		SUM(CASE WHEN A.보험사코드 = 'ISR208' THEN 1 ELSE 0 END)			AS C208
												,		SUM(CASE WHEN A.보험사코드 = 'ISR209' THEN 1 ELSE 0 END)			AS C209
												,		SUM(CASE WHEN A.보험사코드 = 'ISR210' THEN 1 ELSE 0 END)			AS C210
												,		SUM(CASE WHEN A.보험사코드 = 'ISR211' THEN 1 ELSE 0 END)			AS C211

												FROM	사원_사용인코드					A WITH(NOLOCK)	-- IS_JOINCODE
														LEFT OUTER JOIN 사원마스터	B WITH(NOLOCK)	ON	A.사원코드 = B.사원코드
												WHERE	A.정산점포코드 = '0000000010'
												AND		ISNULL(A.위촉일자, '') <> ''
												AND		(A.해촉일자 IS NULL OR A.해촉일자 = '')
												AND		ISNULL(A.위촉일자, '19000101') <= @종료일자
												AND		ISNULL(B.퇴직여부, 'F') = 'F'
												AND		ISNULL(B.점포코드, '') <> ''
												GROUP BY A.사원코드
												)								JC
												LEFT OUTER JOIN 사원마스터		HU	 WITH(NOLOCK) ON	JC.사원코드 = HU.사원코드
												LEFT OUTER JOIN 점포마스터		BR	 WITH(NOLOCK) ON	HU.점포코드 = BR.점포코드
												--LEFT OUTER JOIN IS_ACCCOMPANY	AC	ON	BR.CD_DEPT = AC.CD_DEPT
										WHERE	(
												JC.C101 + JC.C102 + JC.C103 + JC.C104 + JC.C105 + JC.C106 + JC.C107 + JC.C108 + JC.C109 + JC.C110 + JC.C111 + JC.C112 + JC.C113 + JC.C114 + JC.C115 + JC.C116
											+	JC.C201 + JC.C202 + JC.C203 + JC.C204 + JC.C205 + JC.C206 + JC.C207 + JC.C208 + JC.C209 + JC.C210 + JC.C211
												)
											 >	0
										AND		HU.사원코드 IS NOT NULL
										AND		BR.과거점포코드 NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
										AND		BR.점포코드 IS NOT NULL
										GROUP BY JC.사원코드
										)	J1
										FULL JOIN	(
													--2012.10.31	OH.J.S
													--당시 소속으로
													SELECT	NR.모집인사원코드					AS NO_EMP
													,		MAX(CASE 
																WHEN LEFT(BR.점포코드, 3) = 'A90'
																THEN 'F'
																ELSE BR.점포영업유무
																END)					AS YN_LEASEDISPLAY		--영업중인 점포만 보이게 2012.11.14	박종규 차장님
													FROM	계약_장기신계약업로드				NR	WITH (NOLOCK)
															LEFT OUTER JOIN 계약마스터V			OC	 WITH (NOLOCK) ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
															LEFT OUTER JOIN 점포마스터			BR	WITH(NOLOCK) ON	OC.모집_점포코드 = BR.점포코드
														--	LEFT OUTER JOIN IS_ACCCOMPANY		AC	ON	BR.CD_DEPT = AC.CD_DEPT
													WHERE	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
														=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END

													AND		NR.계약일자 BETWEEN @시작일자 AND @종료일자

													AND		(CASE WHEN @실적기준 = '' OR @실적기준 = '%' THEN '1' ELSE NR.접수상태 END)
														=	(CASE WHEN @실적기준 = '' OR @실적기준 = '%' THEN '1' ELSE @실적기준 END) 
													GROUP BY NR.모집인사원코드
													)	U1	ON	J1.사원코드 = U1.NO_EMP
								)	JU	ON	NR.모집인사원코드 = JU.NO_EMP
			WHERE	JU.YN_LEASEDISPLAY = 'T'
			AND		LEFT(NR.보험사코드, 4) = 'ISR1'
			--AND		OC.보종코드 IN ('없음','생종','생보','생연','생저','생단','손보','손연','손저','일시','기타')
			

			AND		(CASE WHEN @실적기준 = '' OR @실적기준 = '%' THEN '1' ELSE NR.접수상태 END)
				=	(CASE WHEN @실적기준 = '' OR @실적기준 = '%' THEN '1' ELSE @실적기준 END) 

			AND		(CASE WHEN @사원코드 = '' OR @사원코드 = '%' THEN '1' ELSE NR.모집인사원코드 END ) 
				=	(CASE WHEN @사원코드 = '' OR @사원코드 = '%' THEN '1' ELSE @사원코드 END ) 

			AND		NR.계약일자 BETWEEN @시작일자 AND @종료일자
			) AA

	UNION ALL	

	SELECT	AA.보험사코드							AS ISRCORPCD
	,		AA.ISRCORPNM							AS ISRCORPNM

	,		AA.ISR1_1_CNT							AS CNT1
	,		AA.ISR1_1								AS AMT1
	,		CASE WHEN ISNULL(AA.ISR1_T, 0) = 0
			THEN 0
			ELSE AA.ISR1_1 / AA.ISR1_T * 100
			END										AS RAT1
			
	,		AA.ISR1_2_CNT							AS CNT2
	,		AA.ISR1_2								AS AMT2
	,		CASE WHEN ISNULL(AA.ISR1_T, 0) = 0
			THEN 0
			ELSE AA.ISR1_2 / AA.ISR1_T * 100
			END										AS RAT2
			
	,		AA.ISR1_3_CNT							AS CNT3
	,		AA.ISR1_3								AS AMT3
	,		CASE WHEN ISNULL(AA.ISR1_T, 0) = 0
			THEN 0
			ELSE AA.ISR1_3 / AA.ISR1_T * 100
			END										AS RAT3
			
	,		AA.ISR1_4_CNT							AS CNT4
	,		AA.ISR1_4								AS AMT4
	,		CASE WHEN ISNULL(AA.ISR1_T, 0) = 0
			THEN 0
			ELSE AA.ISR1_4 / AA.ISR1_T * 100
			END										AS RAT4
			
	,		AA.ISR1_5_CNT							AS CNT5
	,		AA.ISR1_5								AS AMT5
	,		CASE WHEN ISNULL(AA.ISR1_T, 0) = 0
			THEN 0
			ELSE AA.ISR1_5 / AA.ISR1_T * 100
			END										AS RAT5
	
	,		AA.ISR1_T_CNT							AS CNT_TOTAL
	,		AA.ISR1_T								AS AMT_TOTAL
	,		AA.NO_SORT								AS NO_SORT
	FROM	(
			SELECT	NR.보험사코드
			,		S1.NM_CODE		AS ISRCORPNM

			,		ISNULL(SUM(CASE WHEN OC.보종코드 in ('생종','생실') AND OC.납입주기 = '월납' THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)		AS ISR1_1
			,		ISNULL(SUM(CASE WHEN OC.보종코드 in ('생종','생실') AND OC.납입주기 = '월납' THEN 1 ELSE 0 END), 0)																				AS ISR1_1_CNT
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '생보' AND OC.납입주기 = '월납' THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)		AS ISR1_2
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '생보' AND OC.납입주기 = '월납' THEN 1 ELSE 0 END), 0)																				AS ISR1_2_CNT
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '생연' AND OC.납입주기 = '월납' THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)		AS ISR1_3
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '생연' AND OC.납입주기 = '월납' THEN 1 ELSE 0 END), 0)																				AS ISR1_3_CNT
			,		ISNULL(SUM(CASE WHEN OC.보종코드 in ('생저','생금') AND OC.납입주기 = '월납' THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)		AS ISR1_4
			,		ISNULL(SUM(CASE WHEN OC.보종코드 in ('생저','생금') AND OC.납입주기 = '월납' THEN 1 ELSE 0 END), 0)																				AS ISR1_4_CNT
			,		ISNULL(SUM(CASE WHEN OC.보종코드 NOT IN ('생종','생보','생연','생저','생실','생금') AND OC.납입주기 = '월납'
																							THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)		AS ISR1_5
			,		ISNULL(SUM(CASE WHEN OC.보종코드 NOT IN ('생종','생보','생연','생저','생실','생금') AND OC.납입주기 = '월납'
																							THEN 1 ELSE 0 END), 0)																				AS ISR1_5_CNT
			,		ISNULL(SUM(CASE WHEN OC.납입주기 = '월납'								THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)		AS ISR1_T
			,		ISNULL(SUM(CASE WHEN OC.납입주기 = '월납'								THEN 1 ELSE 0 END), 0)																				AS ISR1_T_CNT

			,		S1.NO_SORT
			FROM	계약_장기신계약업로드						NR WITH (NOLOCK)
					LEFT OUTER JOIN 계약마스터V					OC WITH (NOLOCK)	ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
					--LEFT OUTER JOIN 사원마스터					HU WITH (NOLOCK)	ON	NR.모집인사원코드 = HU.사원코드
					INNER JOIN F_ORG_TopDown_현시점(@점포코드)	BR					ON	OC.모집_점포코드 = BR.점포코드
					LEFT OUTER JOIN SY_HRCODE					S1	 WITH(NOLOCK) ON	S1.CL_CODE = 'IS01' AND NR.보험사코드 = S1.CD_CODE

					INNER JOIN	(
								SELECT	CASE WHEN U1.NO_EMP IS NULL THEN J1.사원코드 ELSE U1.NO_EMP END						AS NO_EMP
								,		CASE WHEN U1.NO_EMP IS NULL THEN J1.YN_LEASEDISPLAY ELSE U1.YN_LEASEDISPLAY END		AS YN_LEASEDISPLAY
								FROM	(
										--재적인(최소 한개의 미해촉된 FP코드 등록된 사원)
										SELECT	JC.사원코드
										,		MAX(CASE 
													WHEN LEFT(BR.과거점포코드, 3) = 'A90'
													THEN 'F'
													ELSE BR.점포영업유무
													END)							AS YN_LEASEDISPLAY		--영업중인 점포만 보이게 2012.11.14	박종규 차장님
										FROM	(
												SELECT	A.사원코드

												,		SUM(CASE WHEN A.보험사코드 = 'ISR101' THEN 1 ELSE 0 END)			AS C101
												,		SUM(CASE WHEN A.보험사코드 = 'ISR102' THEN 1 ELSE 0 END)			AS C102
												,		SUM(CASE WHEN A.보험사코드 = 'ISR103' THEN 1 ELSE 0 END)			AS C103
												,		SUM(CASE WHEN A.보험사코드 = 'ISR104' THEN 1 ELSE 0 END)			AS C104
												,		SUM(CASE WHEN A.보험사코드 = 'ISR105' THEN 1 ELSE 0 END)			AS C105
												,		SUM(CASE WHEN A.보험사코드 = 'ISR106' THEN 1 ELSE 0 END)			AS C106
												,		SUM(CASE WHEN A.보험사코드 = 'ISR107' THEN 1 ELSE 0 END)			AS C107
												,		SUM(CASE WHEN A.보험사코드 = 'ISR108' THEN 1 ELSE 0 END)			AS C108
												,		SUM(CASE WHEN A.보험사코드 = 'ISR109' THEN 1 ELSE 0 END)			AS C109
												,		SUM(CASE WHEN A.보험사코드 = 'ISR110' THEN 1 ELSE 0 END)			AS C110
												,		SUM(CASE WHEN A.보험사코드 = 'ISR111' THEN 1 ELSE 0 END)			AS C111
												,		SUM(CASE WHEN A.보험사코드 = 'ISR112' THEN 1 ELSE 0 END)			AS C112
												,		SUM(CASE WHEN A.보험사코드 = 'ISR113' THEN 1 ELSE 0 END)			AS C113
												,		SUM(CASE WHEN A.보험사코드 = 'ISR114' THEN 1 ELSE 0 END)			AS C114
												,		SUM(CASE WHEN A.보험사코드 = 'ISR115' THEN 1 ELSE 0 END)			AS C115
												,		SUM(CASE WHEN A.보험사코드 = 'ISR116' THEN 1 ELSE 0 END)			AS C116
												
												,		SUM(CASE WHEN A.보험사코드 = 'ISR201' THEN 1 ELSE 0 END)			AS C201
												,		SUM(CASE WHEN A.보험사코드 = 'ISR202' THEN 1 ELSE 0 END)			AS C202
												,		SUM(CASE WHEN A.보험사코드 = 'ISR203' THEN 1 ELSE 0 END)			AS C203
												,		SUM(CASE WHEN A.보험사코드 = 'ISR204' THEN 1 ELSE 0 END)			AS C204
												,		SUM(CASE WHEN A.보험사코드 = 'ISR205' THEN 1 ELSE 0 END)			AS C205
												,		SUM(CASE WHEN A.보험사코드 = 'ISR206' THEN 1 ELSE 0 END)			AS C206
												,		SUM(CASE WHEN A.보험사코드 = 'ISR207' THEN 1 ELSE 0 END)			AS C207
												,		SUM(CASE WHEN A.보험사코드 = 'ISR208' THEN 1 ELSE 0 END)			AS C208
												,		SUM(CASE WHEN A.보험사코드 = 'ISR209' THEN 1 ELSE 0 END)			AS C209
												,		SUM(CASE WHEN A.보험사코드 = 'ISR210' THEN 1 ELSE 0 END)			AS C210
												,		SUM(CASE WHEN A.보험사코드 = 'ISR211' THEN 1 ELSE 0 END)			AS C211

												FROM	사원_사용인코드					A WITH(NOLOCK)
														LEFT OUTER JOIN 사원마스터	B WITH(NOLOCK)	ON	A.사원코드 = B.사원코드
												WHERE	1=1
												AND		A.정산점포코드 = '0000000010'
												AND		ISNULL(A.위촉일자, '') <> ''
												AND		(A.해촉일자 IS NULL OR A.해촉일자 = '')
												AND		ISNULL(A.위촉일자, '19000101') <= @종료일자
												AND		ISNULL(B.퇴직여부, 'F') = 'F'
												AND		ISNULL(B.점포코드, '') <> ''
												GROUP BY A.사원코드
												)								JC
												LEFT OUTER JOIN 사원마스터		HU	 WITH(NOLOCK) ON	JC.사원코드 = HU.사원코드
												LEFT OUTER JOIN 점포마스터		BR WITH(NOLOCK) 	ON	HU.점포코드 = BR.점포코드
												--LEFT OUTER JOIN IS_ACCCOMPANY	AC	ON	BR.점포코드 = AC.CD_DEPT
										WHERE	1=1
										AND		(
												JC.C101 + JC.C102 + JC.C103 + JC.C104 + JC.C105 + JC.C106 + JC.C107 + JC.C108 + JC.C109 + JC.C110 + JC.C111 + JC.C112 + JC.C113 + JC.C114 + JC.C115 + JC.C116
											+	JC.C201 + JC.C202 + JC.C203 + JC.C204 + JC.C205 + JC.C206 + JC.C207 + JC.C208 + JC.C209 + JC.C210 + JC.C211
												)
											 >	0
										AND		HU.사원코드 IS NOT NULL
										AND		BR.과거조직코드 NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
										AND		BR.점포코드 IS NOT NULL
										GROUP BY JC.사원코드
										)	J1
										FULL JOIN	(
													--2012.10.31	OH.J.S
													--당시 소속으로
													SELECT	NR.모집인사원코드					AS NO_EMP
													,		MAX(CASE 
																WHEN LEFT(BR.점포코드, 3) = 'A90'
																THEN 'F'
																ELSE BR.점포영업유무
																END)					AS YN_LEASEDISPLAY		--영업중인 점포만 보이게 2012.11.14	박종규 차장님
													FROM	계약_장기신계약업로드				NR	WITH (NOLOCK)
															LEFT OUTER JOIN 계약마스터V			OC	 WITH (NOLOCK) ON NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
															LEFT OUTER JOIN 점포마스터			BR	WITH(NOLOCK) ON	OC.모집_점포코드 = BR.점포코드
															--LEFT OUTER JOIN IS_ACCCOMPANY		AC	ON	BR.CD_DEPT = AC.CD_DEPT
													WHERE	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
														=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END

													AND		NR.계약일자 BETWEEN @시작일자 AND @종료일자

													AND		(CASE WHEN @실적기준 = '' OR @실적기준 = '%' THEN '1' ELSE NR.접수상태 END)
														=	(CASE WHEN @실적기준 = '' OR @실적기준 = '%' THEN '1' ELSE @실적기준 END) 
													GROUP BY NR.모집인사원코드
													)	U1	ON	J1.사원코드 = U1.NO_EMP
								)	JU	ON	NR.모집인사원코드 = JU.NO_EMP
			WHERE	JU.YN_LEASEDISPLAY = 'T'
			AND		LEFT(NR.보험사코드, 4) = 'ISR1'
			--AND		OC.보종코드 IN ('없음','생종','생보','생연','생저','생단','손보','손연','손저','일시','기타')
			

			AND		(CASE WHEN @실적기준 = '' OR @실적기준 = '%' THEN '1' ELSE NR.접수상태 END)
				=	(CASE WHEN @실적기준 = '' OR @실적기준 = '%' THEN '1' ELSE @실적기준 END) 

			AND		(CASE WHEN @사원코드 = '' OR @사원코드 = '%' THEN '1' ELSE NR.모집인사원코드 END ) 
				=	(CASE WHEN @사원코드 = '' OR @사원코드 = '%' THEN '1' ELSE @사원코드 END ) 

			AND		NR.계약일자 BETWEEN @시작일자 AND @종료일자

			GROUP BY NR.보험사코드, S1.NM_CODE, S1.NO_SORT
			) AA
	ORDER BY NO_SORT
	;


	/**************************************************************************************************************************************************************************************
	 1.손보사
	**************************************************************************************************************************************************************************************/
	SELECT	'ISR200'								AS ISRCORPCD
	,		'손보사'								AS ISRCORPNM
	
	,		AA.ISR2_1_CNT							AS CNT1
	,		AA.ISR2_1								AS AMT1
	,		CASE WHEN ISNULL(AA.ISR2_T, 0) = 0
			THEN 0
			ELSE AA.ISR2_1 / AA.ISR2_T * 100
			END										AS RAT1
			
	,		AA.ISR2_2_CNT							AS CNT2
	,		AA.ISR2_2								AS AMT2
	,		CASE WHEN ISNULL(AA.ISR2_T, 0) = 0
			THEN 0
			ELSE AA.ISR2_2 / AA.ISR2_T * 100
			END										AS RAT2
			
	,		AA.ISR2_3_CNT							AS CNT3
	,		AA.ISR2_3								AS AMT3
	,		CASE WHEN ISNULL(AA.ISR2_T, 0) = 0
			THEN 0
			ELSE AA.ISR2_3 / AA.ISR2_T * 100
			END										AS RAT3
			
	,		AA.ISR2_4_CNT							AS CNT4
	,		AA.ISR2_4								AS AMT4
	,		CASE WHEN ISNULL(AA.ISR2_T, 0) = 0
			THEN 0
			ELSE AA.ISR2_4 / AA.ISR2_T * 100
			END										AS RAT4
			
	,		AA.ISR2_5_CNT							AS CNT5
	,		AA.ISR2_5								AS AMT5
	,		CASE WHEN ISNULL(AA.ISR2_T, 0) = 0
			THEN 0
			ELSE AA.ISR2_5 / AA.ISR2_T * 100
			END										AS RAT5
	
	,		AA.ISR2_T_CNT							AS CNT_TOTAL
	,		AA.ISR2_T								AS AMT_TOTAL
	,		200										AS NO_SORT
	FROM	(
			SELECT	ISNULL(SUM(CASE WHEN OC.보종코드 = '손보' AND OC.납입주기 = '월납' THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)			AS ISR2_1
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '손보' AND OC.납입주기 = '월납' THEN 1 ELSE 0 END), 0)																		AS ISR2_1_CNT
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '손연' AND OC.납입주기 = '월납' THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)			AS ISR2_2
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '손연' AND OC.납입주기 = '월납' THEN 1 ELSE 0 END), 0)																		AS ISR2_2_CNT
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '손저' AND OC.납입주기 = '월납' THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)			AS ISR2_3
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '손저' AND OC.납입주기 = '월납' THEN 1 ELSE 0 END), 0)																		AS ISR2_3_CNT
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '일반' AND OC.납입주기 = '월납' THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)			AS ISR2_4
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '일반' AND OC.납입주기 = '월납' THEN 1 ELSE 0 END), 0)																		AS ISR2_4_CNT
			,		ISNULL(SUM(CASE WHEN OC.보종코드 NOT IN ('손보','손연','손저','일반') AND OC.납입주기 = '월납'
																							THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)	AS ISR2_5
			,		ISNULL(SUM(CASE WHEN OC.보종코드 NOT IN ('손보','손연','손저','일반') AND OC.납입주기 = '월납'
																							THEN 1 ELSE 0 END), 0)																	AS ISR2_5_CNT
			,		ISNULL(SUM(CASE WHEN OC.납입주기 = '월납'								THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)	AS ISR2_T
			,		ISNULL(SUM(CASE WHEN OC.납입주기 = '월납'								THEN 1 ELSE 0 END), 0)																	AS ISR2_T_CNT

			FROM	계약_장기신계약업로드						NR WITH(NOLOCK)--계약_장기신계약업로드				NR
					LEFT OUTER JOIN 계약마스터v					OC WITH(NOLOCK) ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호 --계약마스터
					--LEFT OUTER JOIN 사원마스터					HU WITH(NOLOCK) ON	NR.모집인사원코드 = HU.사원코드 -- 사원마스터
					INNER JOIN F_ORG_TopDown_현시점(@점포코드)	BR				ON	OC.모집_점포코드 = BR.점포코드
 
					INNER JOIN	(
								SELECT	CASE WHEN U1.NO_EMP IS NULL THEN J1.사원코드 ELSE U1.NO_EMP END						AS NO_EMP
								,		CASE WHEN U1.NO_EMP IS NULL THEN J1.YN_LEASEDISPLAY ELSE U1.YN_LEASEDISPLAY END		AS YN_LEASEDISPLAY
								FROM	(
										--재적인(최소 한개의 미해촉된 FP코드 등록된 사원)
										SELECT	JC.사원코드
										,		MAX(CASE 
													WHEN LEFT(BR.과거조직코드, 3) = 'A90'
													THEN 'F'
													ELSE BR.점포영업유무
													END)							AS YN_LEASEDISPLAY		--영업중인 점포만 보이게 2012.11.14	박종규 차장님
										FROM	(
												SELECT	A.사원코드

												,		SUM(CASE WHEN A.보험사코드 = 'ISR101' THEN 1 ELSE 0 END)			AS C101
												,		SUM(CASE WHEN A.보험사코드 = 'ISR102' THEN 1 ELSE 0 END)			AS C102
												,		SUM(CASE WHEN A.보험사코드 = 'ISR103' THEN 1 ELSE 0 END)			AS C103
												,		SUM(CASE WHEN A.보험사코드 = 'ISR104' THEN 1 ELSE 0 END)			AS C104
												,		SUM(CASE WHEN A.보험사코드 = 'ISR105' THEN 1 ELSE 0 END)			AS C105
												,		SUM(CASE WHEN A.보험사코드 = 'ISR106' THEN 1 ELSE 0 END)			AS C106
												,		SUM(CASE WHEN A.보험사코드 = 'ISR107' THEN 1 ELSE 0 END)			AS C107
												,		SUM(CASE WHEN A.보험사코드 = 'ISR108' THEN 1 ELSE 0 END)			AS C108
												,		SUM(CASE WHEN A.보험사코드 = 'ISR109' THEN 1 ELSE 0 END)			AS C109
												,		SUM(CASE WHEN A.보험사코드 = 'ISR110' THEN 1 ELSE 0 END)			AS C110
												,		SUM(CASE WHEN A.보험사코드 = 'ISR111' THEN 1 ELSE 0 END)			AS C111
												,		SUM(CASE WHEN A.보험사코드 = 'ISR112' THEN 1 ELSE 0 END)			AS C112
												,		SUM(CASE WHEN A.보험사코드 = 'ISR113' THEN 1 ELSE 0 END)			AS C113
												,		SUM(CASE WHEN A.보험사코드 = 'ISR114' THEN 1 ELSE 0 END)			AS C114
												,		SUM(CASE WHEN A.보험사코드 = 'ISR115' THEN 1 ELSE 0 END)			AS C115
												,		SUM(CASE WHEN A.보험사코드 = 'ISR116' THEN 1 ELSE 0 END)			AS C116
												
												,		SUM(CASE WHEN A.보험사코드 = 'ISR201' THEN 1 ELSE 0 END)			AS C201
												,		SUM(CASE WHEN A.보험사코드 = 'ISR202' THEN 1 ELSE 0 END)			AS C202
												,		SUM(CASE WHEN A.보험사코드 = 'ISR203' THEN 1 ELSE 0 END)			AS C203
												,		SUM(CASE WHEN A.보험사코드 = 'ISR204' THEN 1 ELSE 0 END)			AS C204
												,		SUM(CASE WHEN A.보험사코드 = 'ISR205' THEN 1 ELSE 0 END)			AS C205
												,		SUM(CASE WHEN A.보험사코드 = 'ISR206' THEN 1 ELSE 0 END)			AS C206
												,		SUM(CASE WHEN A.보험사코드 = 'ISR207' THEN 1 ELSE 0 END)			AS C207
												,		SUM(CASE WHEN A.보험사코드 = 'ISR208' THEN 1 ELSE 0 END)			AS C208
												,		SUM(CASE WHEN A.보험사코드 = 'ISR209' THEN 1 ELSE 0 END)			AS C209
												,		SUM(CASE WHEN A.보험사코드 = 'ISR210' THEN 1 ELSE 0 END)			AS C210
												,		SUM(CASE WHEN A.보험사코드 = 'ISR211' THEN 1 ELSE 0 END)			AS C211

												FROM	사원_사용인코드					A	-- IS_JOINCODE
														LEFT OUTER JOIN 사원마스터	B	ON	A.사원코드 = B.사원코드
												WHERE	A.정산점포코드 = '0000000010'
												AND		ISNULL(A.위촉일자, '') <> ''
												AND		(A.해촉일자 IS NULL OR A.해촉일자 = '')
												AND		ISNULL(A.위촉일자, '19000101') <= @종료일자
												AND		ISNULL(B.퇴직여부, 'F') = 'F'
												AND		ISNULL(B.점포코드, '') <> ''
												GROUP BY A.사원코드
												)								JC
												LEFT OUTER JOIN 사원마스터		HU	ON	JC.사원코드 = HU.사원코드
												LEFT OUTER JOIN 점포마스터		BR	ON	HU.점포코드 = BR.점포코드
												--LEFT OUTER JOIN IS_ACCCOMPANY	AC	ON	BR.CD_DEPT = AC.CD_DEPT
										WHERE	(
												JC.C101 + JC.C102 + JC.C103 + JC.C104 + JC.C105 + JC.C106 + JC.C107 + JC.C108 + JC.C109 + JC.C110 + JC.C111 + JC.C112 + JC.C113 + JC.C114 + JC.C115 + JC.C116
											+	JC.C201 + JC.C202 + JC.C203 + JC.C204 + JC.C205 + JC.C206 + JC.C207 + JC.C208 + JC.C209 + JC.C210 + JC.C211
												)
											 >	0
										AND		HU.사원코드 IS NOT NULL
										AND		BR.과거점포코드 NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
										AND		BR.점포코드 IS NOT NULL
										GROUP BY JC.사원코드
										)	J1
										FULL JOIN	(
													--2012.10.31	OH.J.S
													--당시 소속으로
													SELECT	NR.모집인사원코드					AS NO_EMP
													,		MAX(CASE 
																WHEN LEFT(BR.점포코드, 3) = 'A90'
																THEN 'F'
																ELSE BR.점포영업유무
																END)					AS YN_LEASEDISPLAY		--영업중인 점포만 보이게 2012.11.14	박종규 차장님
													FROM	계약_장기신계약업로드				NR	WITH (NOLOCK)
															LEFT OUTER JOIN 계약마스터V			OC	WITH (NOLOCK) ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
															LEFT OUTER JOIN 점포마스터			BR	ON	OC.모집_점포코드 = BR.점포코드
														--	LEFT OUTER JOIN IS_ACCCOMPANY		AC	ON	BR.CD_DEPT = AC.CD_DEPT
													WHERE	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
														=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END

													AND		NR.계약일자 BETWEEN @시작일자 AND @종료일자

													AND		(CASE WHEN @실적기준 = '' OR @실적기준 = '%' THEN '1' ELSE NR.접수상태 END)
														=	(CASE WHEN @실적기준 = '' OR @실적기준 = '%' THEN '1' ELSE @실적기준 END) 
													GROUP BY NR.모집인사원코드
													)	U1	ON	J1.사원코드 = U1.NO_EMP
								)	JU	ON	NR.모집인사원코드 = JU.NO_EMP
			WHERE	JU.YN_LEASEDISPLAY = 'T'
			AND		LEFT(NR.보험사코드, 4) = 'ISR2'
			--AND		OC.보종코드 IN ('없음','생종','생보','생연','생저','생단','손보','손연','손저','일시','기타')
			

			AND		(CASE WHEN @실적기준 = '' OR @실적기준 = '%' THEN '1' ELSE NR.접수상태 END)
				=	(CASE WHEN @실적기준 = '' OR @실적기준 = '%' THEN '1' ELSE @실적기준 END) 

			AND		(CASE WHEN @사원코드 = '' OR @사원코드 = '%' THEN '1' ELSE NR.모집인사원코드 END ) 
				=	(CASE WHEN @사원코드 = '' OR @사원코드 = '%' THEN '1' ELSE @사원코드 END ) 

			AND		NR.계약일자 BETWEEN @시작일자 AND @종료일자

			) AA

	UNION ALL	

	SELECT	AA.보험사코드							AS ISRCORPCD
	,		AA.ISRCORPNM							AS ISRCORPNM

	,		AA.ISR2_1_CNT							AS CNT1
	,		AA.ISR2_1								AS AMT1
	,		CASE WHEN ISNULL(AA.ISR2_T, 0) = 0
			THEN 0
			ELSE AA.ISR2_1 / AA.ISR2_T * 100
			END										AS RAT1
			
	,		AA.ISR2_2_CNT							AS CNT2
	,		AA.ISR2_2								AS AMT2
	,		CASE WHEN ISNULL(AA.ISR2_T, 0) = 0
			THEN 0
			ELSE AA.ISR2_2 / AA.ISR2_T * 100
			END										AS RAT2
			
	,		AA.ISR2_3_CNT							AS CNT3
	,		AA.ISR2_3								AS AMT3
	,		CASE WHEN ISNULL(AA.ISR2_T, 0) = 0
			THEN 0
			ELSE AA.ISR2_3 / AA.ISR2_T * 100
			END										AS RAT3
			
	,		AA.ISR2_4_CNT							AS CNT4
	,		AA.ISR2_4								AS AMT4
	,		CASE WHEN ISNULL(AA.ISR2_T, 0) = 0
			THEN 0
			ELSE AA.ISR2_4 / AA.ISR2_T * 100
			END										AS RAT4
			
	,		AA.ISR2_5_CNT							AS CNT5
	,		AA.ISR2_5								AS AMT5
	,		CASE WHEN ISNULL(AA.ISR2_T, 0) = 0
			THEN 0
			ELSE AA.ISR2_5 / AA.ISR2_T * 100
			END										AS RAT5
	
	,		AA.ISR2_T_CNT							AS CNT_TOTAL
	,		AA.ISR2_T								AS AMT_TOTAL
	,		AA.NO_SORT								AS NO_SORT
	FROM	(
			SELECT	NR.보험사코드
			,		S1.NM_CODE		AS ISRCORPNM

			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '손보' AND OC.납입주기 = '월납' THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)		AS ISR2_1
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '손보' AND OC.납입주기 = '월납' THEN 1 ELSE 0 END), 0)																		AS ISR2_1_CNT
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '손연' AND OC.납입주기 = '월납' THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)		AS ISR2_2
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '손연' AND OC.납입주기 = '월납' THEN 1 ELSE 0 END), 0)																		AS ISR2_2_CNT
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '손저' AND OC.납입주기 = '월납' THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)		AS ISR2_3
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '손저' AND OC.납입주기 = '월납' THEN 1 ELSE 0 END), 0)																		AS ISR2_3_CNT
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '일반' AND OC.납입주기 = '월납' THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)		AS ISR2_4
			,		ISNULL(SUM(CASE WHEN OC.보종코드 = '일반' AND OC.납입주기 = '월납' THEN 1 ELSE 0 END), 0)																		AS ISR2_4_CNT
			,		ISNULL(SUM(CASE WHEN OC.보종코드 NOT IN ('손보','손연','손저','일반') AND OC.납입주기 = '월납'
																							THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)	AS ISR2_5
			,		ISNULL(SUM(CASE WHEN OC.보종코드 NOT IN ('손보','손연','손저','일반') AND OC.납입주기 = '월납'
																							THEN 1 ELSE 0 END), 0)																	AS ISR2_5_CNT
			,		ISNULL(SUM(CASE WHEN OC.납입주기 = '월납'								THEN CASE WHEN @실적기준 = '정산' THEN NR.정산_월납P ELSE NR.월납P END ELSE 0 END), 0)	AS ISR2_T
			,		ISNULL(SUM(CASE WHEN OC.납입주기 = '월납'								THEN 1 ELSE 0 END), 0)																	AS ISR2_T_CNT

			,		S1.NO_SORT
			FROM	계약_장기신계약업로드						NR WITH (NOLOCK)
					LEFT OUTER JOIN 계약마스터V					OC WITH (NOLOCK)	ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
					--LEFT OUTER JOIN 사원마스터					HU WITH (NOLOCK)	ON	NR.모집인사원코드 = HU.사원코드
					INNER JOIN F_ORG_TopDown_현시점(@점포코드)	BR					ON	OC.모집_점포코드 = BR.점포코드
					LEFT OUTER JOIN SY_HRCODE					S1	ON	S1.CL_CODE = 'IS01' AND NR.보험사코드 = S1.CD_CODE

					INNER JOIN	(
								SELECT	CASE WHEN U1.NO_EMP IS NULL THEN J1.사원코드 ELSE U1.NO_EMP END						AS NO_EMP
								,		CASE WHEN U1.NO_EMP IS NULL THEN J1.YN_LEASEDISPLAY ELSE U1.YN_LEASEDISPLAY END		AS YN_LEASEDISPLAY
								FROM	(
										--재적인(최소 한개의 미해촉된 FP코드 등록된 사원)
										SELECT	JC.사원코드
										,		MAX(CASE 
													WHEN LEFT(BR.과거점포코드, 3) = 'A90'
													THEN 'F'
													ELSE BR.점포영업유무
													END)							AS YN_LEASEDISPLAY		--영업중인 점포만 보이게 2012.11.14	박종규 차장님
										FROM	(
												SELECT	A.사원코드

												,		SUM(CASE WHEN A.보험사코드 = 'ISR101' THEN 1 ELSE 0 END)			AS C101
												,		SUM(CASE WHEN A.보험사코드 = 'ISR102' THEN 1 ELSE 0 END)			AS C102
												,		SUM(CASE WHEN A.보험사코드 = 'ISR103' THEN 1 ELSE 0 END)			AS C103
												,		SUM(CASE WHEN A.보험사코드 = 'ISR104' THEN 1 ELSE 0 END)			AS C104
												,		SUM(CASE WHEN A.보험사코드 = 'ISR105' THEN 1 ELSE 0 END)			AS C105
												,		SUM(CASE WHEN A.보험사코드 = 'ISR106' THEN 1 ELSE 0 END)			AS C106
												,		SUM(CASE WHEN A.보험사코드 = 'ISR107' THEN 1 ELSE 0 END)			AS C107
												,		SUM(CASE WHEN A.보험사코드 = 'ISR108' THEN 1 ELSE 0 END)			AS C108
												,		SUM(CASE WHEN A.보험사코드 = 'ISR109' THEN 1 ELSE 0 END)			AS C109
												,		SUM(CASE WHEN A.보험사코드 = 'ISR110' THEN 1 ELSE 0 END)			AS C110
												,		SUM(CASE WHEN A.보험사코드 = 'ISR111' THEN 1 ELSE 0 END)			AS C111
												,		SUM(CASE WHEN A.보험사코드 = 'ISR112' THEN 1 ELSE 0 END)			AS C112
												,		SUM(CASE WHEN A.보험사코드 = 'ISR113' THEN 1 ELSE 0 END)			AS C113
												,		SUM(CASE WHEN A.보험사코드 = 'ISR114' THEN 1 ELSE 0 END)			AS C114
												,		SUM(CASE WHEN A.보험사코드 = 'ISR115' THEN 1 ELSE 0 END)			AS C115
												,		SUM(CASE WHEN A.보험사코드 = 'ISR116' THEN 1 ELSE 0 END)			AS C116
												
												,		SUM(CASE WHEN A.보험사코드 = 'ISR201' THEN 1 ELSE 0 END)			AS C201
												,		SUM(CASE WHEN A.보험사코드 = 'ISR202' THEN 1 ELSE 0 END)			AS C202
												,		SUM(CASE WHEN A.보험사코드 = 'ISR203' THEN 1 ELSE 0 END)			AS C203
												,		SUM(CASE WHEN A.보험사코드 = 'ISR204' THEN 1 ELSE 0 END)			AS C204
												,		SUM(CASE WHEN A.보험사코드 = 'ISR205' THEN 1 ELSE 0 END)			AS C205
												,		SUM(CASE WHEN A.보험사코드 = 'ISR206' THEN 1 ELSE 0 END)			AS C206
												,		SUM(CASE WHEN A.보험사코드 = 'ISR207' THEN 1 ELSE 0 END)			AS C207
												,		SUM(CASE WHEN A.보험사코드 = 'ISR208' THEN 1 ELSE 0 END)			AS C208
												,		SUM(CASE WHEN A.보험사코드 = 'ISR209' THEN 1 ELSE 0 END)			AS C209
												,		SUM(CASE WHEN A.보험사코드 = 'ISR210' THEN 1 ELSE 0 END)			AS C210
												,		SUM(CASE WHEN A.보험사코드 = 'ISR211' THEN 1 ELSE 0 END)			AS C211

												FROM	사원_사용인코드					A
														LEFT OUTER JOIN 사원마스터	B	ON	A.사원코드 = B.사원코드
												WHERE	1=1
												AND		A.정산점포코드 = '0000000010'
												AND		ISNULL(A.위촉일자, '') <> ''
												AND		(A.해촉일자 IS NULL OR A.해촉일자 = '')
												AND		ISNULL(A.위촉일자, '19000101') <= @종료일자
												AND		ISNULL(B.퇴직여부, 'F') = 'F'
												AND		ISNULL(B.점포코드, '') <> ''
												GROUP BY A.사원코드
												)								JC
												LEFT OUTER JOIN 사원마스터		HU	ON	JC.사원코드 = HU.사원코드
												LEFT OUTER JOIN 점포마스터		BR	ON	HU.점포코드 = BR.점포코드
												--LEFT OUTER JOIN IS_ACCCOMPANY	AC	ON	BR.점포코드 = AC.CD_DEPT
										WHERE	1=1
										AND		(
												JC.C101 + JC.C102 + JC.C103 + JC.C104 + JC.C105 + JC.C106 + JC.C107 + JC.C108 + JC.C109 + JC.C110 + JC.C111 + JC.C112 + JC.C113 + JC.C114 + JC.C115 + JC.C116
											+	JC.C201 + JC.C202 + JC.C203 + JC.C204 + JC.C205 + JC.C206 + JC.C207 + JC.C208 + JC.C209 + JC.C210 + JC.C211
												)
											 >	0
										AND		HU.사원코드 IS NOT NULL
										AND		BR.과거조직코드 NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
										AND		BR.점포코드 IS NOT NULL
										GROUP BY JC.사원코드
										)	J1
										FULL JOIN	(
													--2012.10.31	OH.J.S
													--당시 소속으로
													SELECT	NR.모집인사원코드					AS NO_EMP
													,		MAX(CASE 
																WHEN LEFT(BR.점포코드, 3) = 'A90'
																THEN 'F'
																ELSE BR.점포영업유무
																END)					AS YN_LEASEDISPLAY		--영업중인 점포만 보이게 2012.11.14	박종규 차장님
													FROM	계약_장기신계약업로드				NR	WITH (NOLOCK)
															LEFT OUTER JOIN 계약마스터V			OC	WITH (NOLOCK) ON NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
															LEFT OUTER JOIN 점포마스터			BR	ON	OC.모집_점포코드 = BR.점포코드
															--LEFT OUTER JOIN IS_ACCCOMPANY		AC	ON	BR.CD_DEPT = AC.CD_DEPT
													WHERE	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
														=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END

													AND		NR.계약일자 BETWEEN @시작일자 AND @종료일자

													AND		(CASE WHEN @실적기준 = '' OR @실적기준 = '%' THEN '1' ELSE NR.접수상태 END)
														=	(CASE WHEN @실적기준 = '' OR @실적기준 = '%' THEN '1' ELSE @실적기준 END) 
													GROUP BY NR.모집인사원코드
													)	U1	ON	J1.사원코드 = U1.NO_EMP
								)	JU	ON	NR.모집인사원코드 = JU.NO_EMP
			WHERE	JU.YN_LEASEDISPLAY = 'T'
			AND		LEFT(NR.보험사코드, 4) = 'ISR2'
			--AND		OC.보종코드 IN ('없음','생종','생보','생연','생저','생단','손보','손연','손저','일시','기타')
			

			AND		(CASE WHEN @실적기준 = '' OR @실적기준 = '%' THEN '1' ELSE NR.접수상태 END)
				=	(CASE WHEN @실적기준 = '' OR @실적기준 = '%' THEN '1' ELSE @실적기준 END) 

			AND		(CASE WHEN @사원코드 = '' OR @사원코드 = '%' THEN '1' ELSE NR.모집인사원코드 END ) 
				=	(CASE WHEN @사원코드 = '' OR @사원코드 = '%' THEN '1' ELSE @사원코드 END ) 

			AND		NR.계약일자 BETWEEN @시작일자 AND @종료일자

			GROUP BY NR.보험사코드, S1.NM_CODE, S1.NO_SORT
			) AA
	ORDER BY NO_SORT
	;

END

