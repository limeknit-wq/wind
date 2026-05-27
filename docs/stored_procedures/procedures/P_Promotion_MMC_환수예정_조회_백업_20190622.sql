






-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-11
-- Description: MMC 환수예정 상세리스트 팝업조회

-- exec P_Promotion_MMC_환수예정_조회 '000064','201904','M'
-- ==================================================
CREATE PROCEDURE [dbo].[P_Promotion_MMC_환수예정_조회_백업_20190622]
@사원코드			AS VARCHAR(10)	= ''
,@업적년월			AS VARCHAR(6)	= ''
,@생보구분			AS VARCHAR(2)	= ''	--M: MET(생보), NM: 타생보

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN
			IF @생보구분 = 'M'	--환수예정MC (MET)
			BEGIN
				SELECT
					@생보구분 AS 생보구분,업적년월,본부,본부명,지점,지점명,보험사코드,보험사명,증권번호,계약자명,사원코드,사원명,MC_1차년도 AS 환수예정MC,계약일자,계약상태,계약상태명,최종납입월도
				FROM	
				(
				  SELECT  
					HU.본부,HU.본부명,HU.지점,HU.지점명,G.보험사코드,HR.NM_CODE AS 보험사명,G.계약자명,SH.사원코드,HU.사원명,CONVERT(VARCHAR(6), C.ConfigTime, 112) 업적년월
					,FLOOR(H.MC_1차년도 * (SH.공유율 / 100))
					  + (
						CASE  WHEN H.계약상태 = 'C02'
						  THEN
						  ISNULL((SELECT FLOOR(MC_1차년도 * (SH.공유율 / 100)) FROM 계약상태이력 WHERE 보험사코드 = H.보험사코드 AND 증권번호 = H.증권번호 AND 회차 = 1 AND 계약상태 = 'C01' AND 계약상세상태 = '001'), 0)
						  ELSE
						  0
						  END) AS MC_1차년도
					  ,G.증권번호
					  ,G.계약일자
					  ,G.수정계약일자
					  ,CONVERT(VARCHAR(4), C.ApplyYear) + (CASE WHEN C.ApplyMonth < 10 THEN '0' + CONVERT(VARCHAR(2), C.ApplyMonth) ELSE CONVERT(VARCHAR(2), C.ApplyMonth) END) AS 마감년월
					  ,CONVERT(VARCHAR(6), C.ConfigTime, 112) AS 마감등록년월
					  ,H.시작일자, H.종료일자, H.회차
					  ,(CASE WHEN H.계약상태 = 'C01' THEN DBO.UFN_GET_NMCODE('IS139_C01', H.계약상세상태) ELSE DBO.UFN_GET_NMCODE('IS139', H.계약상태) END) AS 계약상태명
					  ,H.계약상태, H.계약상세상태,G.최종납입월도
					  --,C.*
				  FROM  계약상태이력 AS H
				  INNER JOIN
					Met_JEO..FP_Contract_Closing AS C
				  ON    H.마감아이디 = C.ClosingID
				  INNER JOIN
					계약마스터 AS G
				  ON    H.보험사코드 = G.보험사코드
				  AND    H.증권번호 = G.증권번호
				  INNER JOIN
					수수료공유자 AS SH
				  ON    G.보험사코드 = SH.보험사코드
				  AND    G.증권번호 = SH.증권번호
				  INNER JOIN
					사원마스터V AS HU
				  ON	SH.사원코드 = HU.사원코드
				  inner join sy_hrcode HR on G.보험사코드 = HR.CD_CODE and HR.cl_code = 'IS01' and HR.yn_use = 'T' and HR.STR_RELATION2 = 'L' -- 생보만. 
				  WHERE  
						 SH.사원코드 = @사원코드
						 --기존 인트라넷에 맞춤. 당월환수금액의 업적년월
				  AND    CONVERT(VARCHAR(6), C.ConfigTime, 112) = LEFT(convert(varchar,dateadd(m,1,convert(date,@업적년월+'01')),112),6)--LEFT(convert(varchar,dateadd(m,-1,convert(date,C.ConfigTime)),112),6) = @업적년월
				  AND    (H.계약상태 IN ('C05', 'C07', 'C08', 'C11') OR H.계약상세상태 = '002')	--'C02' 청약철회는 인트라넷에서 항목이 빠져있어 제외함.
				  AND    H.회차 < 25
				  AND	G.보험사코드 = 'ISR112'	--MET 생보만 가져오기.
			  )A
			  ORDER BY 증권번호
		  END

		  ELSE IF @생보구분 = 'NM'	-- NOT MET (타생보)
			BEGIN
				SELECT
					@생보구분 AS 생보구분,업적년월,본부,본부명,지점,지점명,보험사코드,보험사명,증권번호,계약자명,사원코드,사원명,MC_1차년도 AS 환수예정MC,계약일자,계약상태,계약상태명,최종납입월도
				FROM	
				(
				  SELECT  
					HU.본부,HU.본부명,HU.지점,HU.지점명,G.보험사코드,HR.NM_CODE AS 보험사명,G.계약자명,SH.사원코드,HU.사원명,CONVERT(VARCHAR(6), C.ConfigTime, 112) 업적년월
					,FLOOR(H.MC_1차년도 * (SH.공유율 / 100))
					  + (
						CASE  WHEN H.계약상태 = 'C02'
						  THEN
						  ISNULL((SELECT FLOOR(MC_1차년도 * (SH.공유율 / 100)) FROM 계약상태이력 WHERE 보험사코드 = H.보험사코드 AND 증권번호 = H.증권번호 AND 회차 = 1 AND 계약상태 = 'C01' AND 계약상세상태 = '001'), 0)
						  ELSE
						  0
						  END) AS MC_1차년도
					  ,G.증권번호
					  ,G.계약일자
					  ,G.수정계약일자
					  ,CONVERT(VARCHAR(4), C.ApplyYear) + (CASE WHEN C.ApplyMonth < 10 THEN '0' + CONVERT(VARCHAR(2), C.ApplyMonth) ELSE CONVERT(VARCHAR(2), C.ApplyMonth) END) AS 마감년월
					  ,CONVERT(VARCHAR(6), C.ConfigTime, 112) AS 마감등록년월
					  ,H.시작일자, H.종료일자, H.회차
					  ,(CASE WHEN H.계약상태 = 'C01' THEN DBO.UFN_GET_NMCODE('IS139_C01', H.계약상세상태) ELSE DBO.UFN_GET_NMCODE('IS139', H.계약상태) END) AS 계약상태명
					  ,H.계약상태, H.계약상세상태,G.최종납입월도
					  --,C.*
				  FROM  계약상태이력 AS H
				  INNER JOIN
					Met_JEO..FP_Contract_Closing AS C
				  ON    H.마감아이디 = C.ClosingID
				  INNER JOIN
					계약마스터 AS G
				  ON    H.보험사코드 = G.보험사코드
				  AND    H.증권번호 = G.증권번호
				  INNER JOIN
					수수료공유자 AS SH
				  ON    G.보험사코드 = SH.보험사코드
				  AND    G.증권번호 = SH.증권번호
				  INNER JOIN
					사원마스터V AS HU
				  ON	SH.사원코드 = HU.사원코드
				  inner join sy_hrcode HR on G.보험사코드 = HR.CD_CODE and HR.cl_code = 'IS01' and HR.yn_use = 'T' and HR.STR_RELATION2 = 'L' -- 생보만. 
				  WHERE  
						 SH.사원코드 = @사원코드
						 --기존 인트라넷에 맞춤. 당월환수금액의 업적년월
				  AND    CONVERT(VARCHAR(6), C.ConfigTime, 112) = convert(varchar(6),dateadd(m,1,@업적년월+'01'),112)--LEFT(convert(varchar,dateadd(m,-1,convert(date,C.ConfigTime)),112),6) = @업적년월
				  AND    (H.계약상태 IN ('C05', 'C07', 'C08', 'C11') OR H.계약상세상태 = '002')	--'C02' 청약철회는 인트라넷에서 항목이 빠져있어 제외함.
				  AND    H.회차 < 25
				  AND	 G.보험사코드 <> 'ISR112'	--타생보만 가져오기.
			  )A
			  ORDER BY 증권번호
		  END

		--	select 산출년월, 사원코드,
		--		 (case when 보험사코드 = 'ISR112' then MC ELSE 0 END) AS 모집MC, 
		--		 (case when 보험사코드 = 'ISR112' then 성적이월NMC else 0 end) - (본인계약MC) as MMC_MET,  -- 본인계약 제외..
		--		 (case when 보험사코드 = 'ISR112' then 0 else 성적이월NMC end) as MMC_타생보,
		--		 (환수성적) 환수성적,
		--		 (a.확정13유지율) 유지율
		--	from 계약_유지율_보험사별 a  
		--   inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T' and c.STR_RELATION2 = 'L' -- 생보만. 
		--   where 산출년월 = @업적년월
		--     AND 사원코드 = @사원코드
		--   group by 산출년월, 사원코드 

			--SELECT 
			--	본부			, 본부명	, 지점			, 지점명		, HU.사원코드	, 사원명					,보험사명	
			--	, V.증권번호	, 계약자명	, V.계약상태	, 계약상태명	, 최종납입월도	, V.MC_1차년도 as 모집MC	, 0 환수예정MC 
			--FROM 계약마스터v V
			--INNER JOIN 사원마스터V HU ON HU.사원코드 = V.모집사원코드
			--LEFT OUTER JOIN 계약상태이력 C ON C.보험사코드 = V.보험사코드 AND C.증권번호 = V.증권번호
			--LEFT OUTER JOIN 수수료공유자 S ON V.모집사원코드 = S.사원코드
			--WHERE 모집사원코드 = @사원코드
			--  AND LEFT(계약일자,6)  = @업적년월
			--  AND V.계약상태 IN ('C05','C08','C07')  -- 해지, 해약, 실효
			--ORDER BY 계약일자

			--SELECT 
			--	본부		, 본부명	, 지점		, 지점명		, 사원코드		, 사원명				,보험사명	
			--	, 증권번호	, 계약자명	, 계약상태	, 계약상태명	, 최종납입월도	, MC_1차년도 as 모집MC	, 0 환수예정MC 
			--FROM 계약마스터v V
			--INNER JOIN 사원마스터V HU ON HU.사원코드 = V.모집사원코드
			--WHERE 모집사원코드 = @사원코드
			--  AND LEFT(계약일자,6)  = @업적년월
			--  AND 계약상태 IN ('C05','C08','C07')  -- 해지, 해약, 실효
			--ORDER BY 계약일자
		END

	
    --P_Promotion_MMC_환수예정_조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END



