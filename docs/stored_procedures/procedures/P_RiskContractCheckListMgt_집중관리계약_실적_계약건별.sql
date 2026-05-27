-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.27
-- Description:	집중관리계약(실적기준) - 계약건별

-- EXEC [P_RiskContractCheckListMgt_집중관리계약_실적_계약건별] '0000000001','','20161001','20161031','0','99','F','F','F','F','F','F','F','F','F','F','f'

-- k-tams.. USP_RiskContractCheckListMgt_Sel01_보고용 '','19900101','20140530'   ,'0','99'   ,'T','F','F','F','F','F','F','F','F','T'
-- =============================================
CREATE PROCEDURE [dbo].[P_RiskContractCheckListMgt_집중관리계약_실적_계약건별]
@점포코드				AS  NVARCHAR(10)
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
,@RISK_GB11				AS	NVARCHAR(1)
,@RISK_GB12				AS	NVARCHAR(1)

AS
BEGIN
/*****************************************************************************************
*  2012.12.03	OH.J.S
*
*  점포별 위험계약현황(접수기준) 
*   01. 고액계약						: 생명보험 : 연금저축성 50만원이상/종신보장성 30만원이상
										: 손해보험 : 보장성 20만원이상
*	02. 점포관리자계약					: 모집인이 본부장,지사(점)장,지사(점)총무 코드로 입력된 계약
*	03. 동일중복계약					: (동일)계약일자=회사(원수사)=계약자 그룹화 2건 이상
*	04. FP본인계약						: 모집인이 계약자명=피보험자명=fp본인

*	05. 계약관리자≠ 수금인 ≠ 모집인

*	06. 계약관리자≠점포관리자계약		: (모집인이 본부장,지사(점)장,지사(점)총무 코드로 입력된 계약)

*	07. 마감3일전고위험계약				: 월마감 3일전 입금 계약건 중 중복계약, FP본인계약 조건 적용

*	08. 계약관리자≠FP계약				: (모집인이 FP팀장, FP 코드로 입력된 계약) 중 계약관리자와 다른 계약

*	09. 특별위촉자						: 특별위촉자 계약

*	11. 다액계약						: ① 생보계약 : 월납대비 환산성성적 점유율 5↑ 
										  ② 손보계약 : 월납대비 수정율 점유율 2↑
*****************************************************************************************/
	SET NOCOUNT ON;

	/****************************************************************************************************************************************************************************
	 1. 기본자료
	*****************************************************************************************************************************************************************************/

    --신계약 접수/정산
	SELECT	MH.본부명			AS 모집_본부명
	,		MH.지사명			AS 모집_지사명
	,		MH.지점명			AS 모집_지점명

	,		NR.모집인사원코드	AS 모집_사원코드
	,		MH.사원명	  	AS 모집_사원명
	,		MH.직책				AS 모집_직책
	
	,		SH.지점명			AS 수금_지점명
	,		SH.사원코드			AS 수금_사원코드
	,		SH.사원명			AS 수금_사원명 
	,		SH.직책				AS 수금_직책
	
	,		OH.지점명			AS 관리자_지점명
	,		OH.사원코드			AS 관리자_사원코드
	,		OH.사원명			AS 관리자_사원명 
	,		OH.직책				AS 관리자_직책
	
	,		'' 특별위촉여부
	
	,		S1.NM_CODE			AS 보험사명
	,		NR.증권번호
	,		NR.계약자명
	,		NR.계약일자
	,		OC.최종납입월도
	,		OC.최종납입회차
	,		OC.도래회차
	,		OC.납입주기
	,		OC.수금방법
	,       OC.계약상태
	
	,		NR.원보험료
	,		NR.월납P --MONNAPAMT
	,		NR.환산P_1차년도 --CONVERTP

	,		FLOOR(CASE WHEN NR.월납P = 0 THEN 0 ELSE FLOOR(NR.환산P_1차년도 / NR.월납P * 100) END) AS 점유율
	
	,		NR.주피보험자 --INSURANTNM
	,		NR.상품명
	,		S2.NM_CODE			AS 보종명
	,		S3.NM_CODE			AS 접수상태

	,		1					AS DATACOUNT
	,		S1.NO_SORT			AS SORT_ISR

	INTO	#TEMP_기본자료

	FROM	계약_장기신계약업로드				NR	WITH(NOLOCK)--IS_NEWRECEIPTION_DATA				NR	WITH(INDEX=IX_IS_NEWRECEIPTION_DATA2)
			--LEFT OUTER JOIN IS_ACCCOMPANY		AC	ON	NR.CD_COMPANY = AC.CD_COMPANY
			LEFT OUTER JOIN 계약마스터			OC	WITH(NOLOCK) ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
			
			LEFT OUTER JOIN 사원마스터V			MH	WITH(NOLOCK) ON NR.모집인사원코드 = MH.사원코드			--모집인 소속
			--LEFT OUTER JOIN 사원_상세1			HD	ON	NR.모집인사원코드 = HD.사원코드			--모집인 소속 
			
			LEFT OUTER JOIN 사원마스터V			SH	WITH(NOLOCK) ON	OC.수금사원코드 = SH.사원코드			--수금인 소속 
			
			LEFT OUTER JOIN 사원마스터V			OH	WITH(NOLOCK) ON	OC.관리사원코드 = OH.사원코드		--계약관리자 소속 
			
			LEFT OUTER JOIN SY_HRCODE			S1	ON	S1.CL_CODE = 'IS01' AND NR.보험사코드 = S1.CD_CODE
			LEFT OUTER JOIN SY_HRCODE			S2	ON	S2.CL_CODE = 'IS22' AND OC.보종코드 = S2.CD_CODE
			LEFT OUTER JOIN	SY_HRCODE			S3	ON	S3.CL_CODE = 'IS88' AND	OC.접수상태 = S3.CD_CODE
			
			LEFT OUTER JOIN (--동일중건
							SELECT	모집인사원코드
							,		보험사코드
							,		계약자명
							,		계약일자
							,		COUNT(*)	AS CONTRACT_CNT
							FROM	계약_장기신계약업로드 WITH(NOLOCK)	--WITH(INDEX=IX_IS_NEWRECEIPTION_DATA2)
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

							FROM	계약마스터 A WITH(NOLOCK)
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
												) B
										ON	A.보험사코드 = B.보험사코드 AND A.증권번호 = B.증권번호
							WHERE	1=1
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

			INNER JOIN F_ORG_TopDown_현시점(@점포코드) CD ON MH.점포코드 = CD.점포코드
	WHERE NR.계약일자 BETWEEN @CONTACTDT_S AND @CONTACTDT_E
 
	--AND		AC.YN_USE = 'T'
	----영업중인 점포만 보이게 2012.11.14	박종규 차장님
	--AND		AC.YN_LEASEDISPLAY = 'T'
	--AND		AC.CD_COMPANY NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')

	--AND		ISNULL(OC.BOJONG_CODE, '없음') IN ('없음','생종','생보','생연','생저','생단','손보','손연','손저','일시','기타')
	--AND		(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE NR.RECEIVE_STS END)
	--	=	(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE @RECEIVE_STS END) 

	AND		OC.납입주기 = '월납'

	--AND		MO.CD_DEPT IN ('A218000','A218001','A218002','A604011','A614000','A614001','A614002','A614003','A403000','A403001','A403002','A403003','A403004','A711000','A711001','A711002','A701002','A709000','A709001','A316000','A316001')
	--AND		MH.지점 IN ('0000000176','0000000409','0000000410','0000000197','0000000355','0000000128','0000000573','0000000574','0000000575','0000000576','0000000652','0000000060','0000000780','0000000781','0000000782','0000000810','0000000081','0000000716','0000000078','0000000728','0000000729')
						-- 지사 포함되어있음....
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
	AND		CASE WHEN ISDATE(OC.최종납입월도) = 1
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
					WHEN NR.모집인사원명 = NR.계약자명 AND NR.모집인사원명 = NR.주피보험자
					THEN '1'
					ELSE '1'
					END
			END
		=	CASE WHEN @RISK_GB04 = 'F' THEN '1'
			ELSE
					CASE
					WHEN NR.모집인사원명 = NR.계약자명 AND NR.모집인사원명 = NR.주피보험자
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
	/*AND		CASE WHEN @RISK_GB09 = 'F' THEN '1'
			ELSE HD.특별위촉여부
			END
		=	CASE WHEN @RISK_GB09 = 'F' THEN '1'
			ELSE 'T'
			END
			*/
	--10. 다액계약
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
	--12. 종신30만↑
	AND		CASE WHEN @RISK_GB12 = 'F' THEN '1'
			ELSE
					CASE 
					WHEN	(LEFT(OC.보험사코드, 4) = 'ISR1' AND (
																OC.보종코드 IN ('생종','생보') AND NR.원보험료 >= 300000
																))
					THEN '1'
					ELSE '1'
					END
			END
		=	CASE WHEN @RISK_GB12 = 'F' THEN '1'
			ELSE
					CASE 
					WHEN	(LEFT(OC.보험사코드, 4) = 'ISR1' AND (
																OC.보종코드 IN ('생종','생보') AND NR.원보험료 >= 300000
																))
					THEN '1'
					ELSE '0'
					END
			END
	


	/****************************************************************************************************************************************************************************
	 2. 최종결과
	*****************************************************************************************************************************************************************************/


	SELECT	*
	FROM	#TEMP_기본자료
	ORDER BY SORT_ISR DESC
 

END

