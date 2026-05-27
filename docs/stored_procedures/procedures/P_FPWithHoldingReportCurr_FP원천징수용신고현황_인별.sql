-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.11
-- Description:	FP원천징수용 신고 현황 _인별 조회

-- exec [P_FPWithHoldingReportCurr_FP원천징수용신고현황_인별] '0000000001','201507','201507',''
-- =============================================


CREATE PROCEDURE [dbo].[P_FPWithHoldingReportCurr_FP원천징수용신고현황_인별]
@점포코드		AS NVARCHAR(10)
, @시작년월		AS NVARCHAR(6)
, @종료년월		AS NVARCHAR(6)
, @사원명		AS NVARCHAR(30)

AS
BEGIN
	
	SET NOCOUNT ON;

    set @사원명 = isnull(@사원명,'')

		--신고자료
		SELECT	WH.ACCYYMM
		,		WH.NM_REGISTER	-- 신고점포명
		,		WH.NO_EMP
		,		WH.NM_EMP
		--,		CASE WHEN ISNULL(WH.NO_RES,'') = '' THEN HD.주민번호 ELSE WH.NO_RES END AS NO_RES
		,       HD.주민번호 AS NO_RES
		,       ISNULL(WH.RISKSUF_AMOUNT,0) AS RISKSUF_AMOUNT
		,		ISNULL(WH.TOTALAMT, 0)		AS TOTALAMT

		,		WH.SEQNO
		,		WH.CD_COMPANY	-- 소속사코드
		,		WH.CD_BRANCH	-- 원소속코드
		,		WH.NM_BRANCH	-- 원소속명
		
		
 
		,		ISNULL(HD.퇴직여부, 'Z')	AS 퇴직여부
		,		ISNULL(HD.퇴직일자, '')	AS 퇴직일자
		
		,		HU.직책코드 AS 직책
		,		CASE WHEN SR.사원코드 IS NOT NULL THEN 'O' ELSE 'X' END AS 등록여부
		,		CASE WHEN SS.사원코드 IS NOT NULL THEN 'O' ELSE 'X' END AS 협회최소한번등록여부
		  
		,		ISNULL(WH.FIX_AMOUNT, 0)	AS FIX_AMOUNT
		-- 20170317 s 계산틀림(소숫점 이하는 CEILING 적용) 
        --,       case when ( floor((WH.FIX_AMOUNT * 0.03)/10)*10 > 0 and floor((WH.FIX_AMOUNT * 0.03)/10)*10 < 1000) then 0 else floor((WH.FIX_AMOUNT * 0.03)/10)*10 end 소득세
		--, 	    floor(((WH.FIX_AMOUNT * 0.03)/10)*0.1)*10 as 지방소득세
		,		CASE WHEN FLOOR(WH.FIX_AMOUNT * 0.03 / 10) * 10 >= 1000 THEN FLOOR(WH.FIX_AMOUNT * 0.03 / 10) * 10
					WHEN FLOOR(WH.FIX_AMOUNT * 0.03 / 10) * 10 < 1000 AND FLOOR(WH.FIX_AMOUNT * 0.03 / 10) * 10 > 0 THEN 0 
					ELSE CEILING(WH.FIX_AMOUNT * 0.03 / 10) * 10
				END 																							AS 소득세
		,		FLOOR((CASE WHEN FLOOR(WH.FIX_AMOUNT * 0.03 / 10) * 10 >= 1000 THEN FLOOR(WH.FIX_AMOUNT * 0.03 / 10) * 10
						WHEN FLOOR(WH.FIX_AMOUNT * 0.03 / 10) * 10 < 1000 AND FLOOR(WH.FIX_AMOUNT * 0.03 / 10) * 10 > 0 THEN 0 
						ELSE CEILING(WH.FIX_AMOUNT * 0.03 / 10) * 10
				END) * 0.1 / 10) * 10																			AS 지방소득세
		,		WH.ETC_MEMO
		
		,		ISNULL(DC.DZ_CODE, '')		AS DZ_CODE
		,		1							AS DATACOUNT

		INTO	#TAMP_자료
		FROM	IS_WITHHOLDINGFILE				WH(nolock)	 

				LEFT OUTER JOIN	IS_DZEMPCODE		DC(nolock)	ON	WH.NO_RES = DC.NO_RES
				
				LEFT OUTER JOIN (
								--2016.08.09
								SELECT	주민번호
								,		사원코드
								,		MAX(직책코드)									AS 직책코드
								FROM	사원마스터(nolock)
								GROUP BY 주민번호, 사원코드
								HAVING COUNT(주민번호) = 1
								)								HU	ON WH.NO_EMP = HU.사원코드   -- WH.NO_RES = HU.주민번호 AND WH.NO_EMP = HU.사원코드
				LEFT OUTER JOIN F_FP별협회최종등록말소조회('','','')	SR	ON	SR.살아있는생보 = '1' AND SR.살아있는손보 = '1' AND WH.NO_EMP = SR.사원코드 
				-- 협회 최소 한번 등록된 사원
				LEFT OUTER JOIN	(
								SELECT	사원코드
								,		'T'						AS 등록여부
								FROM	사원_상세2(nolock)
								GROUP BY 사원코드
								)								SS	ON	WH.NO_EMP = SS.사원코드
				LEFT OUTER JOIN 사원마스터(nolock)					HD	ON	WH.NO_EMP = HD.사원코드
				
		WHERE	WH.ACCYYMM BETWEEN @시작년월 AND @종료년월
		AND		WH.NM_EMP	LIKE @사원명 +'%'
		
		-- 임시인덱스생성...
        CREATE NONCLUSTERED INDEX idx_tmp_01 on #TAMP_자료(CD_COMPANY);

		-- 최종결과

		SELECT	CD.본부
		,		CD.본부명
		,		CD.지사					
		,		CD.지사명					
		,		CD.지점명
		,	 	A.*
				
		--신고 소속과 원 소속이 상이여부
		,		CASE WHEN CD.점포코드 = A.CD_BRANCH THEN 'T' ELSE 'F' END	AS 상이여부
		FROM	#TAMP_자료	A
				--INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@종료년월) CD  ON A.CD_COMPANY = CD.점포코드
			    INNER JOIN F_ORG_TopDown(@점포코드) CD  ON A.CD_COMPANY = CD.점포코드				  
				  
		ORDER BY CD.순서3, A.ACCYYMM, A.NM_EMP
END

