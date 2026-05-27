-- =============================================
-- Author:		김진영
-- Create date: 2019.10.22
-- Description:	산재보험 신청관리 - 조회
-- exec P_WCInsuranceS_산재보험신청관리_조회 '0000000000', '20200201', '20201212','','','','','02',''
-- SELECT * FROM 사원_후보자_영업사원
-- SELECT* FROM 사원_산재보험관리
-- =============================================
CREATE PROCEDURE [dbo].[P_WCInsuranceS_산재보험신청관리_조회]
	@점포코드		VARCHAR(10) =''
,	@조회시작일		VARCHAR(8) = ''
,	@조회종료일		VARCHAR(8) = ''
,	@일자구분		VARCHAR(8) = ''
,	@사원코드		VARCHAR(10) =''
,	@신청구분		VARCHAR(2) = ''
,	@산재구분		VARCHAR(2) = ''
,	@처리상태		VARCHAR(2) = ''
,	@제목			VARCHAR(100) = ''

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @산재구분 = '01'
	BEGIN

		SELECT	A.사원코드
		,		B.사원명
		,		B.주민번호
	--	,		B.휴대폰1+B.휴대폰2+B.휴대폰3 AS 휴대전화
		,		B.휴대폰1
		,		B.휴대폰2
		,		B.휴대폰3
		,		B.이메일
		,		B.사업단명, B.본부명,  B.지점명, B.센터명,B.팀명
		,		B.현주소우편번호 AS 우편번호, B.현주소1 AS 주소, B.현주소2 AS 주소상세
		,		B.재직구분
		,		B.재직구분명

		,		A.진행상태
		,		A.신청일자
		,		A.신청구분
		,		A.산재구분
		,		A.처리대상월
		,		A.비고

		,		A.기타사유
		,		A.미신청사유
		,		A.보류사유
		,		A.보류신청사유
		,		CASE WHEN ISNULL(A.입직_이직일자,'') = '' THEN B.입사일자
				ELSE A.입직_이직일자
				END AS 입직_이직일자 
		,		A.이직사유
		,		A.직종코드

		,		A.본사승인사원코드
		,		A.본사처리일자
	

		,		A.적용제외
		,		A.팩스발송일자
		,		0 AS CHK

		FROM	사원_산재보험관리 AS A WITH (NOLOCK)
		INNER JOIN	
				사원마스터V AS B WITH (NOLOCK) 
		ON B.사원코드 = A.사원코드
		INNER JOIN
		        F_ORG_TopDown(@점포코드) AS T
		ON      B.직상점포코드 = T.점포코드

		WHERE	A.산재구분 = @산재구분
		
		AND		(CASE	WHEN @일자구분 = '01' THEN A.입직_이직일자 
						WHEN @일자구분 = '02' THEN A.본사처리일자
						WHEN @일자구분 = '03' THEN A.신청일자
				END)
		BETWEEN ISNULL(@조회시작일,'18000101') AND ISNULL(@조회종료일,'99991231')
--		AND		A.신청일자 BETWEEN @조회시작일 AND @조회종료일
		AND		(
					CASE WHEN	ISNULL(@신청구분,'') = '' 
					THEN		1
					ELSE		A.신청구분
					END
				) = (
					CASE WHEN	ISNULL(@신청구분,'') = '' 
					THEN		1
					ELSE		@신청구분
					END
				)
					
		AND		A.사원코드 LIKE @사원코드 + '%'	
		AND		A.진행상태 LIKE @처리상태 + '%'

		UNION	

		SELECT	A.사원코드
		,		B.사원명
		,		B.주민번호
		,		B.휴대폰1
		,		B.휴대폰2
		,		B.휴대폰3
		,		B.이메일
		,		B.사업단명, B.본부명,  B.지점명, B.센터명, B.팀명
		,		B.현주소우편번호 AS 우편번호, B.현주소1 AS 주소, B.현주소2 AS 주소상세
		,		B.재직구분
		,		B.재직구분명

		,		A.본사_진행상태 AS 진행상태
		,		A.신청일자
		,		'' AS 신청구분
		,		@산재구분 AS 산재구분
		,		LEFT(A.본사_승인완료일, 6) AS 처리대상월
		
		,		'' AS 비고

		,		'' AS 기타사유
		,		'' AS 미신청사유
		,		'' AS 보류사유
		,		'' AS 보류신청사유
		,		CASE WHEN ISNULL(A.입사일자,'') = '' THEN B.입사일자
				ELSE A.입사일자
				END AS 입직_이직일자 
		,		'' AS 이직사유
		,		'' AS 직종코드

		,		'' AS 본사승인사원코드
		,		'' AS 본사처리일자
	

		,		'' AS 적용제외
		,		'' AS 팩스발송일자
		,		0 AS CHK
		FROM	사원_후보자_영업사원 AS A WITH (NOLOCK)
		INNER JOIN	
				사원마스터V AS B WITH (NOLOCK) 
		ON B.사원코드 = A.사원코드
		INNER JOIN
		        F_ORG_TopDown(@점포코드) AS T
		ON      B.직상점포코드 = T.점포코드

		WHERE	A.본사_진행상태 = '01'
		AND		NOT EXISTS (
				SELECT	1 
				FROM	사원_산재보험관리 C
				WHERE	A.사원코드 = C.사원코드
		)
		AND		(
					CASE WHEN	ISNULL(@신청구분,'') = '' 
					THEN		1
					ELSE		0
					END
				) = 1
					
		AND		A.사원코드 LIKE @사원코드 + '%'			
			
		
		ORDER BY 진행상태

	END -- 산재구분 01 : 입직

	IF @산재구분 = '02'
	BEGIN

		SELECT	A.사원코드
		,		B.사원명
		,		B.주민번호
		,		B.휴대폰1+B.휴대폰2+B.휴대폰3 AS 휴대전화
		,		B.이메일
		,		B.사업단명, B.본부명,  B.지점명, B.센터명, B.팀명
		,		B.현주소우편번호 AS 우편번호, B.현주소1 AS 주소, B.현주소2 AS 주소상세
		,		B.재직구분
		,		B.재직구분명

		,		A.진행상태
		,		ISNULL(A.신청일자,C.사업단_승인일자) AS 신청일자
		,		A.신청구분
		,		A.산재구분
		,		A.처리대상월
		,		A.비고

		,		A.기타사유
		,		A.미신청사유
		,		A.보류사유
		,		A.보류신청사유
		,		CASE WHEN ISNULL(A.입직_이직일자,'') = '' THEN B.입사일자
				ELSE A.입직_이직일자
				END AS 입직_이직일자 
		,		A.이직사유
		,		A.직종코드

		,		A.본사승인사원코드
		,		A.본사처리일자
	

		,		A.적용제외
		,		A.팩스발송일자
		,		0 AS CHK
		FROM	사원_산재보험관리 AS A WITH (NOLOCK)
		INNER JOIN	사원마스터V AS B WITH (NOLOCK) ON B.사원코드 = A.사원코드
		INNER JOIN
		        F_ORG_TopDown(@점포코드) AS T
		ON      B.직상점포코드 = T.점포코드
		LEFT OUTER JOIN 
				사원_해촉자관리 C
		ON		A.사원코드 = C.사원코드 AND C.본사_처리상태 = '02'
		WHERE	A.산재구분 = @산재구분
		AND		(CASE	WHEN @일자구분 = '01' THEN A.입직_이직일자 
						WHEN @일자구분 = '02' THEN A.본사처리일자
						WHEN @일자구분 = '03' THEN A.신청일자
				END)
		BETWEEN ISNULL(@조회시작일,'18000101') AND ISNULL(@조회종료일,'99991231')
--		AND		A.신청일자 BETWEEN @조회시작일 AND @조회종료일
		AND		(
					CASE WHEN	ISNULL(@신청구분,'') = '' 
					THEN		1
					ELSE		A.신청구분
					END
				) = (
					CASE WHEN	ISNULL(@신청구분,'') = '' 
					THEN		1
					ELSE		@신청구분
					END
				)
				
		AND		A.사원코드 LIKE @사원코드 + '%'		
		AND		(CASE	WHEN @일자구분 = '01' THEN A.입직_이직일자 
						WHEN @일자구분 = '02' THEN A.본사처리일자
						WHEN @일자구분 = '03' THEN A.신청일자
				END)
		BETWEEN ISNULL(@조회시작일,'18000101') AND ISNULL(@조회종료일,'99991231')
	
		UNION ALL

		SELECT	A.사원코드
		,		A.사원명
		,		A.주민번호
		,		A.휴대폰1+A.휴대폰2+A.휴대폰3 AS 휴대전화
		,		A.이메일
		,		A.사업단명, A.본부명,  A.지점명, A.센터명, A.팀명
		,		A.현주소우편번호 AS 우편번호, A.현주소1 AS 주소, A.현주소2 AS 주소상세
		,		A.재직구분
		,		A.재직구분명

		,		'01' AS 진행상태
		,		C.사업단_승인일자 AS 신청일자
		,		'01' AS 신청구분
		,		@산재구분 AS 산재구분
		,		'' AS 처리대상월
		,		'' AS 비고
		,		'' AS 기타사유
		,		'' AS 미신청사유
		,		'' AS 보류사유
		,		'' AS 보류신청사유
		,		CASE WHEN ISNULL(A.퇴직일자,'') = '' THEN A.해촉일자
				ELSE A.퇴직일자
				END AS 입직_이직일자 
		,		'' AS 이직사유
		,		'' AS 직종코드

		,		'' AS 본사승인사원코드
		,		'' AS 본사처리일자


		,		'' AS 적용제외
		,		'' AS 팩스발송일자
		,		0 AS CHK
		FROM	사원마스터V AS A WITH (NOLOCK)
		INNER JOIN
		        F_ORG_TopDown(@점포코드) AS T
		ON      A.직상점포코드 = T.점포코드
		INNER JOIN 
				사원_해촉자관리 C
		ON		A.사원코드 = C.사원코드
		AND		isnull(C.사업단_처리상태,'') = '02'
		AND		isnull(C.본사_처리상태,'') <> '03'
		WHERE	A.재직구분 = '002'
		AND		(CASE	WHEN @일자구분 = '01' THEN C.최종해촉일
				--		WHEN @일자구분 = '02' THEN B.본사처리일자
						WHEN @일자구분 = '03' THEN C.사업단_승인일자
				END)
		BETWEEN ISNULL(@조회시작일,'18000101') AND ISNULL(@조회종료일,'99991231')
		AND		NOT EXISTS (
				SELECT	1 
				FROM	사원_산재보험관리 C
				WHERE	A.사원코드 = C.사원코드
		)
		AND		(
					CASE WHEN	ISNULL(@신청구분,'') = '' 
					THEN		1
					ELSE		0
					END
				) = 1
		AND		A.사원코드 LIKE @사원코드 + '%'
		ORDER BY 진행상태 DESC
	END -- 산재구분 02 : 이직

	IF @산재구분 = '03' 
	BEGIN
		SELECT	A.처리대상월
		,		A.처리일자
		,		A.신청구분
		,		A.제목
		,		A.파일명1
		,		'/FILE/Insa/WCInsuranceS/'+A.파일명1 AS 파일경로1
		,		A.파일명2
		,		'/FILE/Insa/WCInsuranceS/'+A.파일명2 AS 파일경로2
		,		A.파일명3
		,		'/FILE/Insa/WCInsuranceS/'+A.파일명3 AS 파일경로3
		,		A.비고
		,		CONVERT(VARCHAR(8),A.등록일자,112) AS 등록일자
		,		'03' AS 산재구분
		FROM 사원_산재보험업로드 A

		WHERE ISNULL(A.제목,'') LIKE ISNULL(@제목,'') + '%'

	END -- 산재구분 03 : 관리자 업로드


	IF @산재구분 = '04'
	BEGIN
		SELECT	A.신청일자
		,		A.사원코드
		,		B.사원명
		,		A.신청구분
		,		A.입직_이직일자
		,		B.사업단명
		,		B.본부명
		,		B.지점명
		,		B.센터명
		,		A.본사승인사원코드
		,		A.본사처리일자
		,		A.보류사유
		,		A.처리대상월
		,		A.진행상태
		,		A.적용제외
		,		A.팩스발송일자
		,		A.비고
		,		'04' AS 산재구분
		,		0 AS CHK
		,		CONVERT(VARCHAR(8),DATEADD(DAY,90,A.입직_이직일자),112) AS 신청기한

				
		FROM	사원_산재보험관리 A
		INNER JOIN 
			사원마스터V AS B
		ON	A.사원코드 = B.사원코드


		WHERE	A.산재구분 = '01' -- 입직
		AND		A.진행상태 = '03' -- 본사승인
		AND		(CASE	WHEN @일자구분 = '01' THEN A.입직_이직일자 
						WHEN @일자구분 = '02' THEN A.본사처리일자
						WHEN @일자구분 = '03' THEN A.신청일자
				END)
		BETWEEN ISNULL(@조회시작일,'18000101') AND ISNULL(@조회종료일,'99991231')
	END -- 산재구분 04 : 적용제외화면 / 입직, 본사승인건만
	


END
