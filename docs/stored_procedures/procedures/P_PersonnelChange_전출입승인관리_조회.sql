-- =============================================
-- Author:		김진영
-- Create date: 2019.10.22
-- Description:	산재보험 신청관리 - 조회
-- exec P_WCInsuranceS_산재보험신청관리_조회 '0000000000', '20191001', '20191023','','','02'
-- SELECT * FROM 사원_전출입관리
-- SELECT* FROM 사원_산재보험관리
-- =============================================
CREATE PROCEDURE [dbo].[P_PersonnelChange_전출입승인관리_조회]
	@구분			VARCHAR(2) =''
,	@점포코드		VARCHAR(10) =''
,	@조회시작일		VARCHAR(8) = ''
,	@조회종료일		VARCHAR(8) = ''
,	@사원코드		VARCHAR(10) =''
,	@진행상태		VARCHAR(2) =''
,	@소속기준		VARCHAR(2) ='A'
AS
BEGIN
	
	SET NOCOUNT ON;

	IF @구분 = 'P1'
	BEGIN
		SELECT	 0 AS CHK
		,		A.사원코드
		,		A.신청일자
		,		A.이동구분
		,		A.진행상태
		,		A.신청구분
		,		CASE WHEN ISNULL(A.본사승인일자,'')<>'' THEN A.본사승인일자
				ELSE A.사업단승인일자
				END AS 승인일자
		,		A.사업단승인일자
		,		A.본사승인일자
		,		'' AS 승인자사번
		,		B.사업단명 AS 변경전_채널명, B.본부명 AS 변경전_본부명, B.지점명 AS 변경전_지사명
		,		B.직급명_new AS 직급
		,		B.사원명
		,		B.위촉일자
		,		A.재직구분
		,		A.직상점포코드_현재
		,		A.직상점포코드_이동
		,		2 AS 보유계약건
		,		B.직책 AS 직책
		,		A.수금이관여부
		,		C.사업단명 AS 변경후_채널명
		,		C.본부명 AS 변경후_본부명
		,		C.지점명 AS 변경후_지점명
		,		C.센터명 AS 변경후_센터명
		,		C.팀명 AS 변경후_팀명
		,		A.변경사유
		,		B.사원구분 -- 001 영업사원 / 002 임직원
		,		A.첨부파일명
		,		A.첨부파일경로
		,		B.퇴직일자
		,		CASE WHEN EXISTS (
									SELECT 'x' FROM 계약마스터 
									WHERE	계약상태 = 'C01'
									AND		(수금사원코드 = A.사원코드
									OR		모집사원코드 = A.사원코드
									OR		관리사원코드 = A.사원코드)
								)
				THEN 'Y'
				ELSE 'N'
				END AS 계약유무


		FROM    dbo.사원_전출입관리 A (NOLOCK)
		INNER JOIN 
                사원마스터V B (NOLOCK)
        ON      A.사원코드 = B.사원코드
		LEFT OUTER JOIN 점포마스터V C ON A.직상점포코드_이동 = C.점포코드
		
		INNER JOIN
		        F_ORG_TopDown(@점포코드) AS T
		ON      (CASE	WHEN @소속기준 = 'A' THEN C.점포코드
						WHEN @소속기준 = 'B' THEN B.점포코드
						ELSE C.점포코드 END)
				= T.점포코드

		WHERE	A.사원코드 LIKE @사원코드 + '%'
		AND	A.신청일자 BETWEEN @조회시작일 AND @조회종료일
		AND	A.진행상태 LIKE @진행상태 + '%'
	END

	IF @구분 = 'P2'
	BEGIN
		SELECT	 0 AS CHK
		,		A.사원코드
		,		A.신청일자
		,		A.이동구분
		,		A.진행상태
		,		A.신청구분
		,		A.사업단승인일자
		,		A.사업단승인사원코드
		,		D.사원명 AS 사업단승인사원명
		,		B.사업단명 AS 변경전_사업단명, B.본부명 AS 변경전_본부명, B.지점명 AS 변경전_지점명
		,		B.직급명_new AS 직급
		,		B.사원명
		,		B.퇴직일자 
		,		A.재직구분
		,		A.직상점포코드_현재
		,		A.직상점포코드_이동
		,		2 AS 보유계약건
		,		B.직책 AS 직책
		,		A.수금이관여부
		,		C.사업단명 AS 변경후_사업단명
		,		C.본부명 AS 변경후_본부명
		,		C.지점명 AS 변경후_지점명
		,		C.센터명 AS 변경후_센터명
		,		C.팀명 AS 변경후_팀명
		,		A.변경사유
		
		,		B.사원구분 -- 001 영업사원 / 002 임직원
		,		A.첨부파일명
		,		A.첨부파일경로
		,		CASE WHEN EXISTS (
									SELECT 'x' FROM 계약마스터 
									WHERE	계약상태 = 'C01'
									AND		(수금사원코드 = A.사원코드
									OR		모집사원코드 = A.사원코드
									OR		관리사원코드 = A.사원코드)
								)
				THEN 'Y'
				ELSE 'N'
				END AS 계약유무

		FROM    dbo.사원_전출입관리 A (NOLOCK)
		INNER JOIN 
                사원마스터V B (NOLOCK)
        ON      A.사원코드 = B.사원코드
		LEFT OUTER JOIN 
                사원마스터V D (NOLOCK)
        ON      A.사업단승인사원코드 = D.사원코드
		INNER JOIN 점포마스터V C (NOLOCK)
        ON      A.직상점포코드_이동 = C.점포코드
	--	INNER JOIN
	--	        F_ORG_TopDown(@점포코드) AS T
	--	ON      B.직상점포코드 = T.점포코드
		INNER JOIN
		        F_ORG_TopDown(@점포코드) AS T
		ON      (CASE	WHEN @소속기준 = 'A' THEN C.점포코드
						WHEN @소속기준 = 'B' THEN B.점포코드
						ELSE C.점포코드 END)
				= T.점포코드
		WHERE	A.이동구분 = '01'
		AND	A.사원코드 LIKE @사원코드 + '%'
		AND	A.신청일자 BETWEEN @조회시작일 AND @조회종료일
		AND	A.진행상태 LIKE @진행상태 + '%'
	END

	IF @구분 = 'P3'
	BEGIN
		SELECT	 0 AS CHK
		,		A.사원코드
		,		A.신청일자
		,		A.이동구분
		,		A.진행상태
		,		A.신청구분
		,		A.사업단승인일자
		,		A.사업단승인사원코드
		,		D.사원명 AS 사업단승인사원명
		,		A.본사승인일자 
		,		A.본사승인사원코드
		,		E.사원명 aS 본사승인사원명
		,		B.사업단명 AS 변경전_채널명, B.본부명 AS 변경전_본부명, B.지점명 AS 변경전_지사명
		,		B.직급명_new AS 직급
		,		B.사원명
		,		B.퇴직일자 
		,		A.재직구분
		,		A.직상점포코드_현재
		,		A.직상점포코드_이동
		,		2 AS 보유계약건
		,		B.직책 AS 직책
		,		A.수금이관여부
		,		C.사업단명 AS 변경후_채널명
		,		C.본부명 AS 변경후_본부명
		,		C.지점명 AS 변경후_지점명
		,		C.센터명 AS 변경후_센터명
		,		C.팀명 AS 변경후_팀명
		,		A.변경사유
		
		,		B.사원구분 -- 001 영업사원 / 002 임직원
		,		A.첨부파일명
		,		A.첨부파일경로
		,		CASE WHEN EXISTS (
									SELECT 'x' FROM 계약마스터 
									WHERE	계약상태 = 'C01'
									AND		(수금사원코드 = A.사원코드
									OR		모집사원코드 = A.사원코드
									OR		관리사원코드 = A.사원코드)
								)
				THEN 'Y'
				ELSE 'N'
				END AS 계약유무
		FROM    dbo.사원_전출입관리 A (NOLOCK)
		INNER JOIN 사원마스터V B (NOLOCK)
        ON      A.사원코드 = B.사원코드
		LEFT OUTER JOIN 점포마스터V C (NOLOCK) 
        ON      A.직상점포코드_이동 = C.점포코드
		LEFT OUTER JOIN 사원마스터V D (NOLOCK) 
        ON      A.사업단승인사원코드 = D.사원코드
		LEFT OUTER JOIN 사원마스터V E (NOLOCK) 
        ON      A.본사승인사원코드 = E.사원코드
	--	INNER JOIN
	--	        F_ORG_TopDown(@점포코드) AS T
	--	ON      B.직상점포코드 = T.점포코드
		INNER JOIN
		        F_ORG_TopDown(@점포코드) AS T
		ON      (CASE	WHEN @소속기준 = 'A' THEN C.점포코드
						WHEN @소속기준 = 'B' THEN B.점포코드
						ELSE C.점포코드 END)
				= T.점포코드
		WHERE	A.이동구분 = '02'
		AND	A.사원코드 LIKE @사원코드 + '%'
		AND	A.신청일자 BETWEEN @조회시작일 AND @조회종료일
		AND	A.진행상태 LIKE @진행상태 + '%'
	END


END
