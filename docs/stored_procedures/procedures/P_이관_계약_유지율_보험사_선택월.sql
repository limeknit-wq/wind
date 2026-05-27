-- =============================================
-- Author:		오종민
-- Create date: 2019.03.05
-- Description:	계약_유지율_보험사별 데이터 생성

-- EXEC P_이관_계약_유지율_보험사_선택월 '201905,'20190508'
-- =============================================
CREATE PROCEDURE [dbo].[P_이관_계약_유지율_보험사_선택월](
     @산출년월 VARCHAR(6) = ''
	,@작업일자 VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DELETE FROM 계약_유지율_보험사별     WHERE 산출년월 = @산출년월;
	DELETE FROM 계약_유지율_보험사항목별 WHERE 산출년월 = @산출년월;

	-- 2~25 신확정 데이터 삭제
	DELETE FROM 계약_유지율_보험사항목별_상세 WHERE 산출년월 = @산출년월;

	-- 계약_유지율_보험사별 DATA CREATE
	INSERT INTO 계약_유지율_보험사별(산출년월, 사원코드, 보험사코드
			,신계약건수, 보험료, 초회환산P, 보험사성적, MC, 본인계약MC, 부활성적, 본인계약부활성적
			,NMC, 본인계약제외NMC, 성적이월NMC, 본인계약NMC, 마감후청약철회성적, 환수성적, 본인계약제외환수성적, 본인계약환수성적
			,자동차, 일반, 응당6모집고, 응당6유지고, 응당6유지율, 확정13모집, 확정13유지, 확정13유지율, 확정25모집, 확정25유지, 확정25유지율
			,모집13, 유지13, 유지율13, 모집25, 유지25, 유지율25, 모집37, 유지37, 유지율37, 모집49, 유지49, 유지율49, 모집61, 유지61, 유지율61)
	SELECT	--CONVERT(VARCHAR(6), CONVERT(DATE, CONVERT(VARCHAR, ApplyYear) + RIGHT('00' + CONVERT(VARCHAR, ApplyMonth), 2) + '01'), 112) AS 업적년월
			CONVERT(VARCHAR(6), DATEADD(MONTH, -1, CONVERT(DATE, CONVERT(VARCHAR, ApplyYear) + RIGHT('00' + CONVERT(VARCHAR, ApplyMonth), 2) + '01')), 112) AS 업적년월
			,EmpNo AS 사원코드
			,B.CD_CODE AS 보험사코드
			,NewCnt AS 신계약건수
			,Premium AS 보험료
			,CMIP AS 초회환산P
			,OriginalScore AS 보험사성적
			,MainScore AS MC
			,MyMainScore AS 본인계약MC
			,RestorationScore AS 부활성적
			,MyRestorationScore AS 본인계약부활성적
			,NetMainScore AS NMC
			,NetMyMainScore AS 본인계약제외NMC
			,ComputationNMC AS 성적이월NMC
			,MyNMC AS 본인계약NMC
			,CloseCancelScore AS 마감후청약철회성적
			,NetNextMainScoreSum AS 환수성적
			,NetNextMyMainScoreSum AS 본인계약제외환수성적
			,NextMyNMC AS 본인계약환수성적
			,Car AS 자동차
			,General AS 일반
			,ISNULL(RecruitAFYCN6, 0) AS 응당6모집고
			,ISNULL(PersistAFYCN6, 0) AS 응당6유지고
			,(CASE WHEN ISNULL(RecruitAFYCN6, 0) = 0 AND ISNULL(PersistAFYCN6, 0) = 0 THEN 100 ELSE PersistRateN6 END) AS 응당6유지율
			,ISNULL(RecruitAFYC13, 0) AS 확정13모집
			,ISNULL(PersistAFYC13, 0) AS 확정13유지
			,(CASE WHEN ISNULL(RecruitAFYC13, 0) = 0 AND ISNULL(PersistAFYC13, 0) = 0 THEN 100 ELSE PersistRate13 END) AS 확정13유지율
			,ISNULL(RecruitAFYC25, 0) AS 확정25모집
			,ISNULL(PersistAFYC25, 0) AS 확정25유지
			,(CASE WHEN ISNULL(RecruitAFYC25, 0) = 0 AND ISNULL(PersistAFYC25, 0) = 0 THEN 100 ELSE PersistRate25 END) AS 확정25유지율
			,ISNULL(Recruit13, 0) AS 모집13
			,ISNULL(Persist13, 0) AS 유지13
			,(CASE WHEN ISNULL(Recruit13, 0) = 0 AND ISNULL(Persist13, 0) = 0 THEN 100 ELSE Rate13 END) AS 유지율13
			,ISNULL(Recruit25, 0) AS 모집25
			,ISNULL(Persist25, 0) AS 유지25
			,(CASE WHEN ISNULL(Recruit25, 0) = 0 AND ISNULL(Persist25, 0) = 0 THEN 100 ELSE Rate25 END) AS 유지율25
			,ISNULL(Recruit37, 0) AS 모집37
			,ISNULL(Persist37, 0) AS 유지37
			,(CASE WHEN ISNULL(Recruit37, 0) = 0 AND ISNULL(Persist37, 0) = 0 THEN 100 ELSE Rate37 END) AS 유지율37
			,ISNULL(Recruit49, 0) AS 모집49
			,ISNULL(Persist49, 0) AS 유지49
			,(CASE WHEN ISNULL(Recruit49, 0) = 0 AND ISNULL(Persist49, 0) = 0 THEN 100 ELSE Rate49 END) AS 유지율49
			,ISNULL(Recruit61, 0) AS 모집61
			,ISNULL(Persist61, 0) AS 유지61
			,(CASE WHEN ISNULL(Recruit61, 0) = 0 AND ISNULL(Persist61, 0) = 0 THEN 100 ELSE Rate61 END) AS 유지율61
	FROM	Met_JEO..FP_Commission_PERSON_InsureSum AS A
	INNER JOIN
			SY_HRCODE AS B
	ON		CONVERT(VARCHAR, A.InsureID) = ISNULL(B.STR_RELATION7, '')
	AND		B.CL_CODE = 'IS01'
	AND    A.ApplyYear = '2019'
	AND    A.ApplyMonth = 6   --수정해야 함 중요

	-- 계약_유지율_보험사항목별 DATA CREATE
	INSERT INTO 계약_유지율_보험사항목별(산출년월, 사원코드, 보험사코드, 유지율구분, 모집고, 유지고, 유지율)
	SELECT	--YearMonth AS 업적년월
			CONVERT(VARCHAR(6), DATEADD(MONTH, -1, YearMonth + '01'), 112) AS 업적년월
			,EmpNo AS 사원코드
			,B.CD_CODE AS 보험사코드
			,Gubun AS 유지율구분
			,Recruit AS 모집고
			,Persist AS 유지고
			,Rate AS 유지율
	FROM	Met_JEO..FP_Commission_PERSON_InsureSumNew AS A
	INNER JOIN
			SY_HRCODE AS B
	ON		CONVERT(VARCHAR, A.InsureID) = ISNULL(B.STR_RELATION7, '')
	AND		B.CL_CODE = 'IS01'
	where   A.YearMonth = '201906'

	-- 2~25 신확정 데이터 이관 (일시납 데이터는 쌓이지 않음)
	INSERT INTO 계약_유지율_보험사항목별_상세(산출년월, 보험사코드, 보험사명, 증권번호, 사원코드
			,상품명, 계약자명, 계약일자, 납입방법코드, 납입방법, 계약상태명
			,최종납입월도, 경과회차, 최종납입회차, 모집고, 유지고
			,등록사원코드, 등록일자, 수정사원코드, 수정일자)
	SELECT	CONVERT(VARCHAR(6), DATEADD(MONTH, -1, CONVERT(DATE, CONVERT(VARCHAR, ApplyYear) + RIGHT('00' + CONVERT(VARCHAR, ApplyMonth), 2) + '01')), 112) AS 업적년월
			,'ISR112' AS 보험사코드
			,'메트라이프생명' AS 보험사명
			,'00' + StockNumber AS 증권번호
			,EmpNo AS 사원코드
			,ProductName AS 상품명
			,Contractor AS 계약자명
			,CONVERT(VARCHAR(8), REPLACE(ContractDate, '-', ''), 112) AS 계약일자
			,'01' AS 납입방법코드
			,'월납' AS 납입방법
			,PaymentStatus AS 계약상태명
			,CONVERT(VARCHAR(6), REPLACE(LastPaymentYM, '-', '') + '01', 112) AS 최종납입월도
			,DATEDIFF(MONTH, ContractDate, CONVERT(VARCHAR(6), DATEADD(MONTH, -1, CONVERT(DATE, CONVERT(VARCHAR, ApplyYear) + RIGHT('00' + CONVERT(VARCHAR, ApplyMonth), 2) + '01')), 112) + '01') AS 경과회차
			,LastPaymentTime AS 최종납입회차
			,RecruitAmount AS 모집고
			,PersistAmount AS 유지고
			,'ADMIN' AS 등록사원코드
			,GETDATE() AS 등록일자
			,'ADMIN' AS 수정사원코드
			,GETDATE() AS 수정일자
	FROM	Met_JEO..FP_Commission_INSURE_StockPersistRateBefore
	WHERE	GUBUN = '신확정'
	AND		ApplyYear = 2019
	and     ApplyMonth = 6
	--AND		ApplyMonth IN (1, 2, 3, 6)
	/*
	UNION ALL
	SELECT	CONVERT(VARCHAR(6), DATEADD(MONTH, -1, CONVERT(DATE, CONVERT(VARCHAR, ApplyYear) + RIGHT('00' + CONVERT(VARCHAR, ApplyMonth), 2) + '01')), 112) AS 업적년월
			,'ISR112' AS 보험사코드
			,'메트라이프생명' AS 보험사명
			,'00' + StockNumber AS 증권번호
			,EmpNo AS 사원코드
			,ProductName AS 상품명
			,Contractor AS 계약자명
			,CONVERT(VARCHAR(8), REPLACE(ContractDate, '-', ''), 112) AS 계약일자
			,'01' AS 납입방법코드
			,'월납' AS 납입방법
			,PaymentStatus AS 계약상태명
			,CONVERT(VARCHAR(6), REPLACE(LastPaymentYM, '-', '') + '01', 112) AS 최종납입월도
			,DATEDIFF(MONTH, ContractDate, CONVERT(VARCHAR(6), DATEADD(MONTH, -1, CONVERT(DATE, CONVERT(VARCHAR, ApplyYear) + RIGHT('00' + CONVERT(VARCHAR, ApplyMonth), 2) + '01')), 112) + '01') AS 경과회차
			,LastPaymentTime AS 최종납입회차
			,RecruitAmount AS 모집고
			,PersistAmount AS 유지고
			,'ADMIN' AS 등록사원코드
			,GETDATE() AS 등록일자
			,'ADMIN' AS 수정사원코드
			,GETDATE() AS 수정일자
	FROM	Met_JEO..FP_Commission_INSURE_StockPersistRateBefore
	WHERE	GUBUN = '신확정'
	AND		ApplyYear = 2018
	AND		ApplyMonth IN (10, 11, 12)
	*/

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
