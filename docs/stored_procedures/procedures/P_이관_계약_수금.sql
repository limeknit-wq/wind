-- =============================================
-- Author:		오종민
-- Create date: 2019.03.12
-- Description:	

-- EXEC P_이관_계약_수금 ''
-- =============================================
CREATE PROCEDURE [dbo].[P_이관_계약_수금](
	@작업일자 VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	-- TRUNCATE TABLE 계약_수금업로드;
	 delete  계약_수금업로드 where 업적년월 >= '201901'
	
    -- TRUNCATE TABLE 계약_수금마스터;
	 delete from 계약_수금마스터 where 업적년월 >= '201901'

	-- 1. 수금업로드 INSERT
	-- 1) 기초 데이터 INSERT
	INSERT INTO 계약_수금업로드(업적년월, 보험사코드, 증권번호, 납입회차 , 수금반영일자
			,관리인사번, 관리인사용인, 모집인사번, 모집인사용인, 수금인사번, 수금인사용인
			,계약일자, 계약자명, 계약자연락처, 보험료, 입금보험료, 납입방법
			,최종월도, 최종입금일, 이체일자, 계약반영여부, 마감아이디
			,등록사원코드, 등록일자, 수정사원코드, 수정일자)
	SELECT	(CASE	WHEN ISDATE(A.CollectDate) = 1
					THEN
						CONVERT(VARCHAR(6), A.CollectDate, 112)
					ELSE
						CONVERT(VARCHAR(6), DATEADD(mm, A.PaymentTime - 1, CONVERT(DATE, B.계약일자)), 112)
					END) AS 업적년월
			,B.보험사코드
			,B.증권번호
			,A.PaymentTime AS 납입회차
			, REPLACE(CONVERT(VARCHAR(6), A.CollectDate, 112), '-', '')
			,B.관리사원코드 AS 관리인사번
			,B.관리인사용인코드 AS 관리인사용인
			,B.모집사원코드 AS 모집인사번
			,B.모집사용인코드 AS 모집인사용인
			,B.수금사원코드 AS 수금인사번
			,B.수금사용인코드 AS 수금인사용인
			,B.계약일자
			,B.계약자명
			,B.계약자전화번호 AS 계약자연락처
			,A.Premium AS 보험료
			,A.Premium AS 입금보험료
			,B.납입주기 AS 납입방법
			,(CASE	WHEN ISNULL(A.CollectMonth, '') NOT IN ('', '1900-01')
					THEN
						REPLACE(A.CollectMonth, '-', '')
					ELSE
						CASE	WHEN CONVERT(VARCHAR(8), A.CollectDate, 112) NOT IN ('', '19000101')
								THEN
									LEFT(REPLACE(CONVERT(VARCHAR(8), A.CollectDate, 112), '-', ''), 6)
								ELSE
									CONVERT(VARCHAR(6), DATEADD(mm, A.PaymentTime - 1, CONVERT(DATE, B.계약일자)), 112)
								END
					END) AS 최종월도
			,REPLACE(CONVERT(VARCHAR(8), A.CollectDate, 112), '-', '') AS 최종입금일
			,(CASE WHEN CONVERT(INT, B.이체일자) < 10 THEN '0' ELSE '' END) + CONVERT(VARCHAR, CONVERT(INT, B.이체일자)) AS 이체일자
			,'Y'
			,A.ClosingID AS 마감아이디
			,A.WriteUserID AS 등록사원코드
			,A.WriteDate AS 등록일자
			,(CASE WHEN ISNULL(ModifyUserID, '') = '' THEN WriteUserID ELSE ModifyUserID END) AS 수정사원코드
			,(CASE WHEN ISNULL(ModifyDate, '') = '' THEN WriteDate ELSE ModifyDate END) AS 수정일자
	 FROM	Met_JEO..FP_Contract_Deposit AS A
	INNER JOIN
			계약마스터 AS B
	ON		A.ContractID = B.계약아이디
	WHERE	A.PaymentTime IS NOT NULL
	   and  CONVERT(VARCHAR(6), A.CollectDate, 112) >= '201901'


	-- 2) 최종입금일 조정 UPDATE
	UPDATE	A
	SET		최종입금일 = (CASE	WHEN 최종입금일 NOT IN ('', '19000101')
								THEN
									최종입금일
								ELSE
									(CASE	WHEN ISDATE(최종월도 + 이체일자) = 1
											THEN
												최종월도 + 이체일자
											ELSE
												CONVERT(VARCHAR(8), DATEADD(DAY, -1, DATEADD(MONTH, 1, 최종월도 + '01')), 112)
											END)
								END)
	FROM	계약_수금업로드 AS A

	-- 3) 등록사원코드, 수정사원코드 UPDATE
	UPDATE	A
	SET		등록사원코드 = ISNULL((SELECT 사원코드 FROM 사원마스터 WHERE 사원아이디 = A.등록사원코드), '')
			,수정사원코드 = ISNULL((SELECT 사원코드 FROM 사원마스터 WHERE 사원아이디 = A.수정사원코드), '')
	FROM	계약_수금업로드 AS A

	-- 2. 수금마스터 INSERT
	-- 1) 기초 데이터 INSERT
	INSERT INTO 계약_수금마스터(업적년월,보험사코드,증권번호,납입회차,수금반영일자
			,관리인사번,관리인사용인,모집인사번,모집인사용인,수금인사번,수금인사용인
			,계약일자,계약자명,계약자연락처,보험료,입금보험료,납입방법,최종월도,최종입금일,이체일자
			,최종반영처리구분,마감아이디,등록사원코드,등록일자,수정사원코드,수정일자)
	SELECT	업적년월
			,보험사코드
			,증권번호
			,납입회차
			,수금반영일자
			,관리인사번
			,관리인사용인
			,모집인사번
			,모집인사용인
			,수금인사번
			,수금인사용인
			,계약일자
			,계약자명
			,계약자연락처
			,보험료
			,입금보험료
			,납입방법
			,최종월도
			,최종입금일
			,이체일자
			,'A01' AS 최종반영처리구분
			,마감아이디
			,등록사원코드
			,등록일자
			,수정사원코드
			,수정일자
	FROM	계약_수금업로드 AS A
	WHERE	ISNULL(입금보험료, 0) <> 0
	AND		일련번호 = (
							SELECT	MAX(일련번호)
							FROM	계약_수금업로드
							WHERE	업적년월 = A.업적년월
							AND		보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
							AND		납입회차 = A.납입회차
						)

	-- 2) 계약마스터에 최종월도, 최종입금일자 UPDATE
	UPDATE	A
	SET		최종납입월도 = B.최종납입월도
			,최종납입일 = B.최종입금일
			,최종납입회차 = B.최종납입회차
	FROM	계약마스터 AS A
	INNER JOIN
			(
				SELECT	보험사코드, 증권번호, MAX(최종월도) AS 최종납입월도, MAX(납입회차) AS 최종납입회차, MAX(최종입금일) AS 최종입금일
				FROM	계약_수금마스터 AS A
				WHERE	입금보험료 > 0
				AND		납입회차 = (
										SELECT	MAX(납입회차)
										FROM	계약_수금마스터
										WHERE	보험사코드 = A.보험사코드
										AND		증권번호 = A.증권번호
										AND		최종월도 = A.최종월도
									)
				GROUP BY 보험사코드, 증권번호
			) AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
