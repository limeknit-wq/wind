-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.19
-- Description:	고액다건 수수료지급 현황 - 조회

-- TAMS USP_RiskContractPremiumePayReport_Sel01 인용

-- EXEC P_LargeAmountPayList_고액다건수수료지급현황 '0000000001','','20161101','20161123','0','99'
-- =============================================
CREATE PROCEDURE [dbo].[P_LargeAmountPayList_고액다건수수료지급현황]
@점포코드		AS VARCHAR(10)
, @보험사코드	AS VARCHAR(10)
, @시작일자		AS VARCHAR(8)
, @종료일자		AS VARCHAR(8)
, @시작회차		AS VARCHAR(8)
, @종료회차		AS VARCHAR(8)

AS
BEGIN
	
	SET NOCOUNT ON;

	--신계약 접수/정산
	SELECT	OC.모집_본부명
	,		OC.모집_지사명
	,		OC.모집_지점명
--모집인
	,		NR.모집인사원코드
	,		OC.모집_사원명			AS 모집인사원명
	,		MH.직책코드				AS 모집_직책

--수수료지급FP정보
 	,		PO.본부명			AS FP_본부명
 	,		PO.지사명			AS FP_지사명
 	,		PO.지점명			AS FP_지점명
 
 	,		PP.NO_EMP			AS FP_사원코드
 	,		PP.NM_KORNAME		AS FP_사원명
 	,		PP.ACCYYMM			AS FP_업적년월
 	,		PP.PAYYYMM			AS FP_지급일자
 	,		PP.PAY_CHARGE		AS FP_수수료
--	
	,		HD.특별위촉여부		
	
	,		OC.보험사명
	,		NR.증권번호
	,		NR.계약자명
	,		NR.계약일자
	,		OC.최종납입월도
	,		OC.최종납입회차
	,		OC.도래회차
	,		OC.납입주기 -- PAIDMETHOD
	,		OC.수금방법
	,       OC.계약상태
	
	,		NR.원보험료 --INSURANCEFEE 보험료_합계보험료
	,		NR.월납P
	,		OC.총환산P--CONVERTP 환산초회P(수정P)
	,		FLOOR(CASE WHEN NR.월납P = 0 THEN 0 ELSE FLOOR(OC.총환산P / NR.월납P * 100) END) AS 점유율
	
	--,		NR.주피보험자
	,		NR.상품명
	--,		NR.보종코드
	,		OC.접수상태

	,		CASE 
			WHEN	(LEFT(OC.보험사코드, 4) = 'ISR1' AND (
														OC.보종코드 IN ('생연','생저') AND NR.원보험료 >= 500000
													OR	OC.보종코드 IN ('생종','생보') AND NR.원보험료 >= 300000
														))
				OR	(LEFT(OC.보험사코드, 4) = 'ISR2' AND (
														OC.보종코드 = '손보' AND NR.원보험료 >= 2000000
													OR	OC.보종코드 IN ('손보','손연','손저') AND NR.원보험료 >= 5000000	--2013.12.06	보장성20만원↑ &  연금50만원, 저축50만원↑
														))
			THEN '고액'
			ELSE ''
			END					AS 고액계약

	,		CASE WHEN ISNULL(MC.CONTRACT_CNT, 0) >= 15 THEN '다건' ELSE '' END	AS 다건계약
	

	--수금인
	,		OC.수금_지점명
	,		OC.수금사원코드
	,		OC.수금_사원명
	,		SH.직책코드				AS 수금_직책

	

	FROM	계약_장기신계약업로드					NR
			LEFT OUTER JOIN 계약마스터V				OC  ON  NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
			LEFT OUTER JOIN 사원마스터				MH	ON	NR.모집인사원코드 = MH.사원코드		--모집인 소속
			LEFT OUTER JOIN 사원_상세1				HD	ON	NR.모집인사원코드 = HD.사원코드		--모집인 소속
			INNER JOIN F_ORG_TopDown(@점포코드)		CD  ON  OC.모집_점포코드 = CD.점포코드				-- 모집인 기준
			LEFT OUTER JOIN	사원마스터				SH	ON  OC.수금사원코드 = SH.사원코드
			LEFT OUTER JOIN	(--다건
							SELECT	모집인사원코드
							,		COUNT(DISTINCT 증권번호)	AS CONTRACT_CNT
							FROM	계약_장기신계약업로드
							WHERE	계약일자 BETWEEN @시작일자 AND @종료일자
							GROUP BY 모집인사원코드
							HAVING COUNT(DISTINCT 증권번호) >= 15
							)	MC	ON NR.모집인사원코드 = MC.모집인사원코드

			LEFT OUTER JOIN	(--모집수수료
							SELECT	PD.NO_EMP
							,		PD.NM_KORNAME
							,		PD.CD_BRANCH
							,		PD.ISRCORPCD
							,		PD.CONTACTNO

							,		ACCYYMM		= MAX(PD.ACCYYMM)
							,		PAYYYMM		= SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CAST(MAX(PD.ACCYYMM) + '01' AS DATETIME)), 112), 1, 6)
							,		PAY_CHARGE	= SUM(PD.PAY_CHARGE)
				
							FROM	FAV5_PREMIUM_EACHDATA_RESULT		PD 
							WHERE	PD.ACCITEMCODE = 'F0101'
							AND		PD.YN_TARGET = 'T'
							AND		PD.PAIDTIMES = 1
							GROUP BY PD.NO_EMP, PD.NM_KORNAME, PD.CD_BRANCH, PD.ISRCORPCD, PD.CONTACTNO
							)			PP	ON	NR.모집인사원코드 = PP.NO_EMP AND NR.보험사코드 = PP.ISRCORPCD AND NR.증권번호 = PP.CONTACTNO

			LEFT OUTER JOIN 점포마스터V PO  ON  PP.CD_BRANCH = PO.점포코드

	WHERE	1=1
	AND		NR.계약일자 BETWEEN @시작일자 AND @종료일자
	--AND		AC.YN_USE = 'T'
	----영업중인 점포만 보이게 2012.11.14	박종규 차장님
	--AND		AC.YN_LEASEDISPLAY = 'T'
	--AND		AC.CD_COMPANY NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')

	--AND		ISNULL(OC.BOJONG_CODE, '없음') IN ('없음','생종','생보','생연','생저','생단','손보','손연','손저','일시','기타')
	--AND		(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE NR.RECEIVE_STS END)
	--	=	(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE @RECEIVE_STS END) 

	AND		OC.납입주기 = '월납'

	AND		(
			CASE WHEN @보험사코드 = '' OR @보험사코드 = '%'
			THEN '1'
			ELSE 
					CASE WHEN @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
					THEN LEFT(NR.보험사코드, 4)
					ELSE NR.보험사코드
					END
			END
			)
		=	(
			CASE WHEN @보험사코드 = '' OR @보험사코드 = '%'
			THEN '1'
			ELSE 
					CASE WHEN @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
					THEN LEFT(@보험사코드, 4)
					ELSE @보험사코드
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
			BETWEEN @시작회차 AND @종료회차
			
	--
	AND		(--01. 고액계약
			CASE 
			WHEN	(LEFT(OC.보험사코드, 4) = 'ISR1' AND (
														OC.보종코드 IN ('생연','생저') AND OC.총환산P >= 500000
													OR	OC.보종코드 IN ('생종','생보') AND OC.총환산P >= 300000
														))
				OR	(LEFT(OC.보험사코드, 4) = 'ISR2' AND (
														OC.보종코드 = '손보' AND OC.총환산P >= 2000000
													OR	OC.보종코드 IN ('손보','손연','손저') AND OC.총환산P >= 5000000	--2013.12.06	보장성20만원↑ &  연금50만원, 저축50만원↑
														))
			THEN '1'
			ELSE '1'
			END
		=	CASE 
			WHEN	(LEFT(OC.보험사코드, 4) = 'ISR1' AND (
														OC.보종코드 IN ('생연','생저') AND OC.총환산P >= 500000
													OR	OC.보종코드 IN ('생종','생보') AND OC.총환산P >= 300000
														))
				OR	(LEFT(OC.보험사코드, 4) = 'ISR2' AND (
														OC.보종코드 = '손보' AND OC.총환산P >= 2000000
													OR	OC.보종코드 IN ('손보','손연','손저') AND OC.총환산P >= 5000000	--2013.12.06	보장성20만원↑ &  연금50만원, 저축50만원↑
														))
			THEN '1'
			ELSE '0'
			END
			--10. 다건
			OR		ISNULL(MC.CONTRACT_CNT, 0) >= 15
			)


END

