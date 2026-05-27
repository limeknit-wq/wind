-- =============================================
-- Author:		김진영
-- Create date: 2019.10.22
-- Description:	산재보험 신청관리 - 조회
-- exec P_BranchCodeApplication_지점코드신청_조회 '01','0000000000', '20191001', '20191023','','01'
-- SELECT * FROM 점포_보험사지점코드신청_마스터
-- SELECT * FROM 점포_보험사지점코드신청_상세
-- =============================================
CREATE PROCEDURE [dbo].[P_BranchCodeApplication_지점코드신청_조회]
	@화면구분		VARCHAR(2) =''
,	@점포코드		VARCHAR(10) =''
,	@조회시작일		VARCHAR(8) = ''
,	@조회종료일		VARCHAR(8) = ''
,	@신청구분		VARCHAR(10) =''
,	@처리상태		VARCHAR(10) =''
,	@보험사코드		VARCHAR(10) =''
,	@본사미처리건	VARCHAR(2) =''
,	@일자구분		VARCHAR(20) =''

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @화면구분 = '01'
	BEGIN

		SELECT	A.일련번호 
--		,		A.신청구분 
		,		A.점포코드 
		,		A.협회등록코드 AS 지점코드 
		,		A.비고
		,		B.사업단명 AS 채널명
		,		B.본부명
		,		B.지점명 AS 지사명
		,		B.지역코드
		,		B.전화번호 AS 지점전화번호
		,		ISNULL(B.협회등록유무,'F') AS 등록유무
		,		(SELECT COUNT('x') FROM 점포_보험사지점코드신청_상세 C WHERE C.신청일련번호 = A.일련번호 AND C.신청구분 = '01') AS 개설신청건수
		,		(SELECT COUNT(본사처리상태) FROM 점포_보험사지점코드신청_상세 C WHERE 본사처리상태 = '02' AND C.신청일련번호 = A.일련번호 AND C.신청구분 = '01') AS 개설완료건수
		,		(SELECT COUNT(본사처리상태) FROM 점포_보험사지점코드신청_상세 C WHERE 본사처리상태 = '01' AND C.신청일련번호 = A.일련번호 AND C.신청구분 = '01') AS 개설반려건수
		,		(SELECT COUNT(본사처리상태) FROM 점포_보험사지점코드신청_상세 C WHERE 본사처리상태 = '03' AND C.신청일련번호 = A.일련번호 AND C.신청구분 = '01') AS 개설미확인건수
		,		(SELECT COUNT('x') FROM 점포_보험사지점코드신청_상세 C WHERE C.신청일련번호 = A.일련번호 AND C.신청구분 = '02') AS 폐쇄신청건수
		,		(SELECT COUNT(본사처리상태) FROM 점포_보험사지점코드신청_상세 C WHERE 본사처리상태 = '02' AND C.신청일련번호 = A.일련번호 AND C.신청구분 = '02') AS 폐쇄완료건수
		,		(SELECT COUNT(본사처리상태) FROM 점포_보험사지점코드신청_상세 C WHERE 본사처리상태 = '01' AND C.신청일련번호 = A.일련번호 AND C.신청구분 = '02') AS 폐쇄반려건수
		,		(SELECT COUNT(본사처리상태) FROM 점포_보험사지점코드신청_상세 C WHERE 본사처리상태 = '03' AND C.신청일련번호 = A.일련번호 AND C.신청구분 = '02') AS 폐쇄미확인건수
		,		0 AS CHK
		FROM	점포_보험사지점코드신청_마스터 AS A
		INNER JOIN 
				점포마스터V	AS B
		ON		A.점포코드 = B.점포코드
		INNER JOIN
		        F_ORG_TopDown(@점포코드) AS T
		ON      B.점포코드 = T.점포코드

--		WHERE	A.신청구분 LIKE @신청구분 +'%'

	END -- 리스트화면

	IF @화면구분 = '02'
	BEGIN
		
		SELECT	A.상세일련번호
		,		A.신청일련번호
		,		A.신청여부
		,		A.신청구분
		,		ISNULL(A.서류제출여부, 'N') AS 서류제출여부
		,		B.사원명 AS 지점장명
		,		A.지점장사원코드
		,		A.비고
		,		A.보험사코드
		,		A.보험사별상세
		,		A.본사처리내용
		,		A.본사처리상태
		,		A.본사처리완료예정일
		,		A.신청일자
		,		AM.협회등록코드 
	--	,		AM.신청구분
		,		AM.점포코드
		,		JM.사업단명 AS 채널명
		,		JM.본부명
		,		JM.지점명 AS 지사명
		,		JM.전화번호
		,		JM.팩스번호
		,		JM.지역코드
		,		JM.우편번호
		,		JM.주소
		,		JM.협회신고일 AS 협회개설일
		,		CASE WHEN ISNULL(JM.협회폐쇄일,'99991231') ='' THEN '99991231' ELSE JM.협회폐쇄일 END 협회폐쇄일
		,		B.휴대폰1+'-'+B.휴대폰2+'-'+B.휴대폰3  AS 지점장핸드폰
		,		B.주민번호   AS 지점장주민번호
		,		C.사용인코드  AS 지점장위촉코드
		,		JC.등록지사코드 AS 보험사지점코드
		,		AM.일련번호
		,		0 AS CHK

		FROM	점포_보험사지점코드신청_상세 AS A
		
		INNER JOIN 
				점포_보험사지점코드신청_마스터 AS AM
		ON		AM.일련번호 = A.신청일련번호

		INNER JOIN
				점포마스터V AS JM
		ON		AM.점포코드 = JM.점포코드
		
		LEFT OUTER JOIN -- 2025.04.03 LEFT로 변경
				사원마스터v AS B
		ON		A.지점장사원코드 = B.사원코드

		INNER JOIN
		        F_ORG_TopDown(@점포코드) AS T
		ON      AM.점포코드 = T.점포코드

		LEFT OUTER JOIN 
				점포_원수사등록지사코드(NOLOCK) AS JC 
		ON		AM.점포코드 = JC.점포코드 AND A.보험사코드 = JC.보험사코드

		LEFT OUTER JOIN
				사원_사용인코드 AS C
		ON		A.지점장사원코드 = C.사원코드
		AND		A.보험사코드 = C.보험사코드
		AND		CONVERT(VARCHAR(10),GETDATE(),112) BETWEEN C.위촉일자 AND C.해촉일자

		WHERE	A.보험사코드 LIKE @보험사코드 + '%'
		AND		A.신청구분 LIKE @신청구분 +'%'
		AND		(CASE WHEN @본사미처리건 = 'T' THEN ISNULL(A.본사처리상태,'')
				ELSE '1'
				END) = 
				(CASE WHEN @본사미처리건 = 'T' THEN ''
				ELSE '1'
				END
				)
		AND		CASE WHEN @일자구분 = '신청일자' THEN A.신청일자
				WHEN @일자구분 = '완료예정일' THEN A.본사처리완료예정일 END
				BETWEEN @조회시작일 AND @조회종료일

		ORDER BY A.보험사코드

	
		
	END -- 팝업화면

	


END
