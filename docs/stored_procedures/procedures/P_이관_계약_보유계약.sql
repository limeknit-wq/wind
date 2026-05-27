-- =============================================
-- Author:		오종민
-- Create date: 2019.03.06
-- Description:	보유계약 데이터 이관

-- EXEC P_이관_계약_보유계약 '20190622'
-- =============================================
CREATE PROCEDURE [dbo].[P_이관_계약_보유계약](
	@작업일자 VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	TRUNCATE TABLE 계약마스터;
	TRUNCATE TABLE 계약마스터_피보험자;
	TRUNCATE TABLE 수수료공유자;
	TRUNCATE TABLE 계약상태이력;

	-- 1. 계약마스터 INSERT
	-- 1) 계약 기초 데이터 INSERT
	-- SELECT * FROM 계약마스터
	INSERT INTO 계약마스터(보험사코드,증권번호,단체증권번호,차량번호,계약일자,수정계약일자,보험개시일자,보험종기일자,계약구분
			,납입주기,납기코드,납입기간종류,보험기간,보험기간종류,연금개시연령,계약상태,계약상태_지사,계약상세상태,반송사유,만기일자,만기일자2,최종납입회차
			,보험가입금액,초회보험료,원보험료,실보험료,월납P,월납환산P
			,보험사환산P_1차년도,보험사환산P_2차년도,보험사환산P_3차년도
			,환산P_1차년도,환산P_2차년도,환산P_3차년도
			,MC_1차년도,MC_2차년도,MC_3차년도,총환산P
			,이체희망일자,이체일자,은행명,계좌번호,예금주,접수상태
			,익월수수료적용여부,선납여부,선납개월수,계약컨셉,마감아이디,본인계약정보,갱신여부,모바일계약여부,조정율,상품별환산율,비고,계약아이디
			,등록사원코드,등록일자,수정사원코드,수정일자)
	SELECT	(SELECT CD_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS01' AND CONVERT(VARCHAR(2), A.InsureID) = ISNULL(STR_RELATION7, '')) AS 보험사코드
			,A.StockNumber AS 증권번호
			,A.AllStockNumber AS 단체증권번호
			,A.CarNumber AS 차량번호
			,CONVERT(VARCHAR(8), A.ContractDate, 112) AS 계약일자
			,CONVERT(VARCHAR(8), A.ReContractDate, 112) AS 수정계약일자
			,CONVERT(VARCHAR(8), A.ContractDate, 112) AS 보험개시일자
			,'' AS 보험종기일자
			,'' AS 계약구분
			,(SELECT CD_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS39' AND CONVERT(VARCHAR, A.PaymentMethodCode) = ISNULL(STR_RELATION7, '') AND ISNULL(A.PaymentMethodCode, '') <> '') AS 납입주기
			,A.PaymentPeriod AS 납기코드
			,A.PaymentPeriodKind AS 납입기간종류 -- IS182
			,A.InsurancePeriod AS 보험기간
			,A.InsurancePeriodKind AS 보험기간종류 -- IS182
			,A.PensionStartYear AS 연금개시연령
			,(CASE	WHEN A.PaymentStatusCode = '4'						THEN 'C02'
					WHEN A.PaymentStatusCode IN ('1', '5', '6', '7')	THEN 'C01'
					ELSE
						(SELECT CD_CODE FROM SY_HRCODE wHERE CL_CODE = 'IS139' AND CONVERT(VARCHAR, A.PaymentStatusCode) = ISNULL(STR_RELATION7, '') AND ISNULL(A.PaymentStatusCode, '') <> '')
					END) AS 계약상태
			,(CASE	WHEN A.PaymentStatusCode = '4'						THEN 'C02'
					WHEN A.PaymentStatusCode IN ('1', '5', '6', '7')	THEN 'C01'
					ELSE
						(SELECT CD_CODE FROM SY_HRCODE wHERE CL_CODE = 'IS139' AND CONVERT(VARCHAR, A.PaymentStatusCode) = ISNULL(STR_RELATION7, '') AND ISNULL(A.PaymentStatusCode, '') <> '')
					END) AS 계약상태_지사
			,(CASE	WHEN A.PaymentStatusCode IN ('1', '5', '6', '7')
					THEN
						(SELECT CD_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS139_C01' AND CONVERT(VARCHAR, A.PaymentStatusCode) = ISNULL(STR_RELATION7, '') AND ISNULL(A.PaymentStatusCode, '') <> '')
					ELSE
						''
					END) AS 계약상세상태
			,A.RejectCode AS 반송사유 -- IS179
			,CONVERT(VARCHAR(8), A.MaturityDate, 112) AS 만기일자
			,CONVERT(VARCHAR(8), A.ExpiiryDate, 112) AS 만기일자2
			,A.PaymentTime AS 최종납입회차 -- 응당회차
			,A.AccessAmout AS 보험가입금액
			,0 AS 초회보험료
			,0 AS 원보험료
			,0 AS 실보험료
			,0 AS 월납P
			,0 AS 월납환산P
			,0 AS 보험사환산P_1차년도
			,0 AS 보험사환산P_2차년도
			,0 AS 보험사환산P_3차년도
			,0 AS 환산P_1차년도
			,0 AS 환산P_2차년도
			,0 AS 환산P_3차년도
			,0 AS MC_1차년도
			,0 AS MC_2차년도
			,0 AS MC_3차년도
			,0 AS 총환산P
			,CONVERT(VARCHAR(8), A.CollectWishDate, 112) AS 이체희망일자
			,A.CollectDay AS 이체일자
			,(SELECT CD_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS46' AND CONVERT(VARCHAR, A.PaymentMeansCode) = ISNULL(STR_RELATION7, '') AND ISNULL(A.PaymentMeansCode, '') <> '') AS 은행명
			,(SELECT 계좌번호 FROM Met_JEO..DP_계약_계좌번호 WHERE 보험사코드 = A.InsureID AND 증권번호 = A.StockNumber) AS 계좌번호
			,A.AccountName AS 예금주
			,'접수' AS 접수상태
			,A.NextMonthCommApplyYN AS 익월수수료적용여부
			,A.PrePaymentYN AS 선납여부
			,A.PrePaymentMonth AS 선납개월수 -- IS181
			,A.ContractConcept AS 계약컨셉 -- IS180
			,A.ClosingID AS 마감아이디
			,A.SelfContract AS 본인계약정보
			,A.RenewalYN AS 갱신여부
			,A.MobileContract AS 모바일계약여부
			,A.Rate1 AS 조정율
			,A.Rate2 AS 상품별환산율
			,'계약이관' AS 비고
			,A.ContractID AS 계약아이디
			,A.WriteUserID AS 등록사원코드
			,A.WriteDate AS 등록일자
			,(CASE WHEN ISNULL(ModifyUserID, '') = '' THEN WriteUserID ELSE ModifyUserID END) AS 수정사원코드
			,(CASE WHEN ISNULL(ModifyDate, '') = '' THEN WriteDate ELSE ModifyDate END) AS 수정일자
	FROM	Met_JEO..FP_Contract_List AS A

	-- 2) 등록사원코드, 수정사원코드 UPDATE
	UPDATE	A
	SET		등록사원코드 = (SELECT 사원코드 FROM 사원마스터 WHERE 사원아이디 = A.등록사원코드)
			,수정사원코드 = (SELECT 사원코드 FROM 사원마스터 WHERE 사원아이디 = A.수정사원코드)
	FROM	계약마스터 AS A

	-- 2. 보험료 등 금액 UPDATE
	-- 1) MC1차년도 = 보험사1차년환산 x (상품 보종 조정율)
	UPDATE	A
	SET		상품명 = (SELECT ProductName FROM Met_JEO..FP_COM_Product WHERE ProductID = B.상품코드)
			,원보험료 = ISNULL(B.원보험료, 0)
			,실보험료 = ISNULL(B.실보험료, 0)
			,월납P = (CASE	납입주기	WHEN '월납'		THEN B.원보험료
										WHEN '2월납'	THEN FLOOR(B.원보험료 / 2)
										WHEN '3월납'	THEN FLOOR(B.원보험료 / 3)
										WHEN '4월납'	THEN FLOOR(B.원보험료 / 4)
										WHEN '6월납'	THEN FLOOR(B.원보험료 / 6)
										WHEN '8월납'	THEN FLOOR(B.원보험료 / 8)
										WHEN '36회납'	THEN FLOOR(B.원보험료 / 36)
										WHEN '연납'		THEN FLOOR(B.원보험료 / 12)
										WHEN '년납'		THEN FLOOR(B.원보험료 / 12)
										WHEN '일시납'	THEN FLOOR(B.원보험료 / 100)
										ELSE 0 END)
			,월납환산P = ISNULL(B.보험사환산P_1차년도, 0)
			,보험사환산P_1차년도 = ISNULL(B.보험사환산P_1차년도, 0)
			,보험사환산P_2차년도 = ISNULL(B.보험사환산P_2차년도, 0)
			,보험사환산P_3차년도 = ISNULL(B.보험사환산P_3차년도, 0)
			,환산P_1차년도 = ISNULL(B.환산P_1차년도, 0)
			,환산P_2차년도 = ISNULL(B.환산P_2차년도, 0)
			,환산P_3차년도 = ISNULL(B.환산P_3차년도, 0)
			,MC_1차년도 = ISNULL(B.MC_1차년도, 0)
			,MC_2차년도 = ISNULL(B.MC_2차년도, 0)
			,MC_3차년도 = ISNULL(B.MC_3차년도, 0)
	FROM	계약마스터 AS A
	INNER JOIN
			(
				SELECT	ContractID AS 계약아이디
						,ProductID AS 상품코드
						,SUM(BeforePremium) AS 초회보험료
						,SUM(BeforePremium) AS 원보험료
						,SUM(Premium) AS 실보험료
						,SUM(InsureScore1) AS 보험사환산P_1차년도
						,SUM(InsureScore2) AS 보험사환산P_2차년도
						,SUM(InsureScore3) AS 보험사환산P_3차년도
						,SUM(Score1) AS 환산P_1차년도
						,SUM(Score2) AS 환산P_2차년도
						,SUM(Score3) AS 환산P_3차년도
						,SUM(MainScore1) AS MC_1차년도
						,SUM(MainScore2) AS MC_2차년도
						,SUM(MainScore3) AS MC_3차년도
				FROM	Met_JEO..FP_Contract_Score
				GROUP BY ContractID, ProductID
			) AS B
	ON		A.계약아이디 = B.계약아이디

	-- 2) 초회보험료 UPDATE
	UPDATE	A
	SET		초회보험료 = ISNULL(B.초회보험료, 0)
	FROM	계약마스터 AS A
	INNER JOIN
			(
				SELECT	ContractID AS 계약아이디
						,ProductID AS 상품코드
						,BeforePremium AS 초회보험료
				FROM	Met_JEO..FP_Contract_Score
				WHERE	PaymentTime = 1
				AND		PaymentStatusCode = 1
			) AS B
	ON		A.계약아이디 = B.계약아이디


	/*
	
	  insert into Met_JEO..FP_계약_고객정보(계약아이디, 고객아이디, 고객구분, 피보험자구분, 피보험자명, 피보험자주민번호, 외국인구분,ceo명)
	  select contractid 계약아이디, customerid 고객아이디,  customerTypecode 고객구분,  ContractorGubun as 피보험자구분,  
	         Name 피보험자명, RegistrationNumber 피보험자주민번호, ForeignerYN 외국인구분, ceonm ceo명
	    from met_jeo..FP_Contract_Customer a
		where not exists( select 1 from Met_JEO..FP_계약_고객정보 where 계약아이디= a.contractid and 고객아이디 =a.customerid)

		*/
	-- 3. 계약자, 피보험자 UPDATE
	-- 1) 계약자 UPDATE
	UPDATE	A
	SET		계약자구분 = B.피보험자구분
			,계약자명 = B.피보험자명
			,계약자CEO명 = B.CEO명
			,계약자주민번호 = REPLACE(B.피보험자주민번호, '-', '')
			,계약자외국인구분 = B.외국인구분
			,계약자전화번호 = B.피보험자전화번호
			,계약자전화번호2 = B.피보험자전화번호2
			,계약자전화번호3 = B.피보험자전화번호3
			,계약자휴대폰번호 = B.피보험자휴대폰번호
			,계약자휴대폰번호2 = B.피보험자휴대폰번호2
			,계약자휴대폰번호3 = B.피보험자휴대폰번호3
			,계약자이메일 = B.피보험자이메일
			,계약자우편번호 = B.피보험자우편번호
			,계약자주소1 = B.피보험자주소
			,계약자주소2 = B.피보험자상세주소
	FROM	계약마스터 AS A
	INNER JOIN
			(
				SELECT	피보험자구분, 피보험자명, CEO명, 피보험자주민번호, 외국인구분
						,dbo.[FN_SPLIT_VAL](피보험자전화번호, '-', 0) AS 피보험자전화번호
						,dbo.[FN_SPLIT_VAL](피보험자전화번호, '-', 1) AS 피보험자전화번호2
						,dbo.[FN_SPLIT_VAL](피보험자전화번호, '-', 2) AS 피보험자전화번호3
						,dbo.[FN_SPLIT_VAL](피보험자휴대폰번호, '-', 0) AS 피보험자휴대폰번호
						,dbo.[FN_SPLIT_VAL](피보험자휴대폰번호, '-', 1) AS 피보험자휴대폰번호2
						,dbo.[FN_SPLIT_VAL](피보험자휴대폰번호, '-', 2) AS 피보험자휴대폰번호3
						,피보험자이메일, 피보험자우편번호, 피보험자주소, 피보험자상세주소
						,계약아이디
				FROM	Met_JEO..FP_계약_고객정보 AS A
				WHERE	고객아이디 = (
										SELECT	MAX(고객아이디) AS 고객아이디
										FROM	Met_JEO..FP_계약_고객정보 AS B
										WHERE	계약아이디 = A.계약아이디
										AND		B.고객구분 = '1'
									)
			) AS B
	ON		A.계약아이디 = B.계약아이디

	-- 2) 계약자주민번호 자릿수에 따라 법인으로 UPDATE
	UPDATE	A
	SET		계약자구분 = '2'
	FROM	계약마스터 AS A
	WHERE	LEN(계약자주민번호) IN (8, 9, 10)

	-- 3) 피보험자 UPDATE
	UPDATE	A
	SET		주피보험자구분 = B.피보험자구분
			,주피보험자명 = B.피보험자명
			,주피보험자CEO명 = B.CEO명
			,주피보험자주민번호 = REPLACE(B.피보험자주민번호, '-', '')
			,주피보험자외국인구분 = B.외국인구분
			,주피보험자전화번호 = B.피보험자전화번호
			,주피보험자전화번호2 = B.피보험자전화번호2
			,주피보험자전화번호3 = B.피보험자전화번호3
			,주피보험자휴대폰번호 = B.피보험자휴대폰번호
			,주피보험자휴대폰번호2 = B.피보험자휴대폰번호2
			,주피보험자휴대폰번호3 = B.피보험자휴대폰번호3
			,주피보험자이메일 = B.피보험자이메일
			,주피보험자우편번호 = B.피보험자우편번호
			,주피보험자주소 = B.피보험자주소
			,주피보험자상세주소 = B.피보험자상세주소
	FROM	계약마스터 AS A
	INNER JOIN
			(
				SELECT	피보험자구분, 피보험자명, CEO명, 피보험자주민번호, 외국인구분
						,dbo.[FN_SPLIT_VAL](피보험자전화번호, '-', 0) AS 피보험자전화번호
						,dbo.[FN_SPLIT_VAL](피보험자전화번호, '-', 1) AS 피보험자전화번호2
						,dbo.[FN_SPLIT_VAL](피보험자전화번호, '-', 2) AS 피보험자전화번호3
						,dbo.[FN_SPLIT_VAL](피보험자휴대폰번호, '-', 0) AS 피보험자휴대폰번호
						,dbo.[FN_SPLIT_VAL](피보험자휴대폰번호, '-', 1) AS 피보험자휴대폰번호2
						,dbo.[FN_SPLIT_VAL](피보험자휴대폰번호, '-', 2) AS 피보험자휴대폰번호3
						,피보험자이메일, 피보험자우편번호, 피보험자주소, 피보험자상세주소
						,계약아이디
				FROM	Met_JEO..FP_계약_고객정보 AS A
				WHERE	고객아이디 = (
										SELECT	MAX(고객아이디) AS 고객아이디
										FROM	Met_JEO..FP_계약_고객정보 AS B
										WHERE	계약아이디 = A.계약아이디
										AND		B.고객구분 = '2'
									)
			) AS B
	ON		A.계약아이디 = B.계약아이디

	-- 4) 주피보험자주민번호 자릿수에 따라 법인으로 UPDATE
	UPDATE	A
	SET		주피보험자구분 = '2'
	FROM	계약마스터 AS A
	WHERE	LEN(주피보험자주민번호) IN (8, 9, 10)

	-- 4. 피보험자 데이터 INSERT
	INSERT INTO 계약마스터_피보험자(보험사코드, 증권번호, 고객구분, 피보험자구분, 피보험자명, 피보험자주민번호, 외국인구분
			,피보험자전화번호, 피보험자전화번호2, 피보험자전화번호3
			,피보험자휴대폰번호, 피보험자휴대폰번호2, 피보험자휴대폰번호3
			,피보험자이메일, 피보험자우편번호, 피보험자주소, 피보험자상세주소
			,CEO명, 메모, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
	SELECT	B.보험사코드
			,B.증권번호
			,A.고객구분
			,(CASE	WHEN A.피보험자구분 = ''
					THEN
						'1'
					ELSE
						(CASE	WHEN 피보험자구분 = 0 OR LEN(피보험자주민번호) IN (8, 9, 10)
								THEN
									'2'
								ELSE
									피보험자구분
								END)
					END) AS 피보험자구분
			,A.피보험자명
			,REPLACE(A.피보험자주민번호, '-', '') AS 피보험자주민번호
			,A.외국인구분
			,dbo.[FN_SPLIT_VAL](A.피보험자전화번호, '-', 0) AS 피보험자전화번호
			,dbo.[FN_SPLIT_VAL](A.피보험자전화번호, '-', 1) AS 피보험자전화번호2
			,dbo.[FN_SPLIT_VAL](A.피보험자전화번호, '-', 2) AS 피보험자전화번호3
			,dbo.[FN_SPLIT_VAL](A.피보험자휴대폰번호, '-', 0) AS 피보험자휴대폰번호
			,dbo.[FN_SPLIT_VAL](A.피보험자휴대폰번호, '-', 1) AS 피보험자휴대폰번호
			,dbo.[FN_SPLIT_VAL](A.피보험자휴대폰번호, '-', 2) AS 피보험자휴대폰번호
			,A.피보험자이메일
			,A.피보험자우편번호
			,A.피보험자주소
			,A.피보험자상세주소
			,A.CEO명
			,'계약이관' AS 메모
			,B.등록사원코드
			,B.등록일자
			,B.수정사원코드
			,B.수정일자
	FROM	Met_JEO..FP_계약_고객정보 AS A
	INNER JOIN
			계약마스터 AS B
	ON		A.계약아이디 = B.계약아이디

	-- 5. 모집, 수금사원정보 UPDATE
	-- 1) 사원코드 UPDATE
	UPDATE	A
	SET		모집사원코드 = (SELECT 사원코드 FROM 사원마스터 WHERE 사원아이디 = B.RecruitID)
			,수금사원코드 = (SELECT 사원코드 FROM 사원마스터 WHERE 사원아이디 = B.CollectID)
	FROM	계약마스터 AS A
	INNER JOIN
			Met_JEO..FP_Contract_Share AS B
	ON		A.계약아이디 = B.ContractID
	AND		B.MainYN = '1'

	-- 2) 사용인코드 UPDATE
	UPDATE	A
	SET		모집사용인코드 = (SELECT top 1 사용인코드 FROM 사원_사용인코드 WHERE 사원코드 = A.모집사원코드 AND 보험사코드 = A.보험사코드)
			,수금사용인코드 = (SELECT top 1 사용인코드 FROM 사원_사용인코드 WHERE 사원코드 = A.수금사원코드 AND 보험사코드 = A.보험사코드)
	FROM	계약마스터 AS A

	-- 3) 모집자 정보를 관리자 정보와 동일하게 UPDATE
	UPDATE	A
	SET		관리사원코드 = 모집사원코드
			,관리인사용인코드 = 모집사용인코드
	FROM	계약마스터 AS A

	-- 6. 수수료 공유자 정보 INSERT
	-- 1) 공유 정보 INSERT
	-- SELECT * FROM 수수료공유자
	INSERT INTO 수수료공유자(보험사코드, 증권번호, 사원코드, 수금사원코드, 공유구분, 공유율, 모집자구분, 비고
			,등록자, 시스템일자, 수정자, 수정일자)
	SELECT	B.보험사코드
			,B.증권번호
			,(SELECT 사원코드 FROM 사원마스터 WHERE 사원아이디 = A.RecruitID) AS 사원코드
			,(SELECT 사원코드 FROM 사원마스터 WHERE 사원아이디 = A.CollectID) AS 수금사원코드
			,ShareGubunCode AS 공유구분
			,A.ShareRate AS 공유율
			,A.MainYN AS 모집자구분
			,'계약이관' AS 비고
			,A.WriteUserID AS 등록사원코드
			,A.WriteDate AS 등록일자
			,(CASE WHEN ISNULL(A.ModifyUserID, '') = '' THEN A.WriteUserID ELSE A.ModifyUserID END) AS 수정사원코드
			,(CASE WHEN ISNULL(A.ModifyDate, '') = '' THEN A.WriteDate ELSE A.ModifyDate END) AS 수정일자
	FROM	Met_JEO..FP_Contract_Share AS A
	INNER JOIN
			계약마스터 AS B
	ON		A.ContractID = B.계약아이디

	-- 2) 등록사원코드, 수정사원코드 UPDATE
	UPDATE	A
	SET		등록자 = (SELECT 사원코드 FROM 사원마스터 WHERE 사원아이디 = A.등록자)
			,수정자 = (SELECT 사원코드 FROM 사원마스터 WHERE 사원아이디 = A.수정자)
	FROM	수수료공유자 AS A

	-- 7. 계약상태이력 INSERT
	-- 1) 이력 INSERT
	-- SELECT * FROM 계약상태이력
	INSERT INTO 계약상태이력(보험사코드, 증권번호, 시작일자, 종료일자, 상품코드, 회차, 계약상태, 계약상세상태
			,납입보험료, 실납입보험료, 보험사환산P_1차년도, 보험사환산P_2차년도, 보험사환산P_3차년도
			,환산P_1차년도, 환산P_2차년도, 환산P_3차년도, MC_1차년도, MC_2차년도, MC_3차년도
			,비고, 마감아이디, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
	SELECT	B.보험사코드
			,B.증권번호
			,CONVERT(VARCHAR(8), A.WriteDate, 112) AS 시작일자
			,(CASE	WHEN A.ScoreID = (SELECT MAX(ScoreID) FROM Met_JEO..FP_Contract_SCORE WHERE ContractID = A.ContractID)
					THEN
						'99991231'
					ELSE
						(SELECT TOP 1 CONVERT(VARCHAR(8), DATEADD(DAY, -1, WriteDate), 112) FROM Met_JEO..FP_Contract_SCORE WHERE ContractID = A.ContractID AND ScoreID > A.ScoreID ORDER BY ScoreID ASC)
					END) AS 종료일자
			,A.ProductID AS 상품코드
			,A.PaymentTime AS 회차
			,(CASE	WHEN A.PaymentStatusCode = '4'						THEN 'C02'
					WHEN A.PaymentStatusCode IN ('1', '5', '6', '7')	THEN 'C01'
					ELSE
						(SELECT CD_CODE FROM SY_HRCODE wHERE CL_CODE = 'IS139' AND CONVERT(VARCHAR, A.PaymentStatusCode) = ISNULL(STR_RELATION7, '') AND ISNULL(A.PaymentStatusCode, '') <> '')
					END) AS 계약상태
			,(CASE	WHEN A.PaymentStatusCode IN ('1', '5', '6', '7')
					THEN
						(SELECT CD_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS139_C01' AND CONVERT(VARCHAR, A.PaymentStatusCode) = ISNULL(STR_RELATION7, '') AND ISNULL(A.PaymentStatusCode, '') <> '')
					ELSE
						''
					END) AS 계약상세상태
			,A.BeforePremium AS 납입보험료
			,A.Premium AS 실납입보험료
			,A.InsureScore1 AS 보험사환산P_1차년도
			,A.InsureScore2 AS 보험사환산P_2차년도
			,A.InsureScore3 AS 보험사환산P_3차년도
			,A.Score1 AS 환산P_1차년도
			,A.Score2 AS 환산P_2차년도
			,A.Score3 AS 환산P_3차년도
			,A.MainScore1 AS MC_1차년도
			,A.MainScore2 AS MC_2차년도
			,A.MainScore3 AS MC_3차년도
			,'계약이관' AS 비고
			,A.ClosingID AS 마감아이디
			,A.WriteUserID AS 등록사원코드
			,A.WriteDate AS 등록일자
			,(CASE WHEN ISNULL(A.ModifyUserID, '') = '' THEN A.WriteUserID ELSE A.ModifyUserID END) AS 수정사원코드
			,(CASE WHEN ISNULL(A.ModifyDate, '') = '' THEN A.WriteDate ELSE A.ModifyDate END) AS 수정일자
	FROM	Met_JEO..FP_Contract_SCORE AS A
	INNER JOIN
			계약마스터 AS B
	ON		A.ContractID = B.계약아이디

	-- 2) 등록사원코드, 수정사원코드 UPDATE
	UPDATE	A
	SET		등록사원코드 = (SELECT 사원코드 FROM 사원마스터 WHERE 사원아이디 = A.등록사원코드)
			,수정사원코드 = (SELECT 사원코드 FROM 사원마스터 WHERE 사원아이디 = A.수정사원코드)
	FROM	계약상태이력 AS A

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
