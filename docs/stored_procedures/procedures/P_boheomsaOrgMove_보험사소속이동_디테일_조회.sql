-- =============================================
-- Author:		김정기
-- Create date: 2019.12.16
-- Description:	보험사소속이동 디테일 조회


-- exec P_boheomsaOrgMove_보험사소속이동_디테일_조회 '219'

 --select * From 사원_보험사소속이동상세 where 사원코드 = 'M830537'
-- =============================================
CREATE PROCEDURE [dbo].[P_boheomsaOrgMove_보험사소속이동_디테일_조회](
	@신청일련번호	INT			= 0
	,@신청상태구분	VARCHAR(10)	= ''
	,@신청상태		VARCHAR(3)	= ''
	,@점포코드		VARCHAR(10)		= ''
)
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	A.일련번호
			, A.신청일련번호
			, '0' AS 선택
			, A.신청일자
			, B.사업단명
			, B.본부명
			, B.지점명
			, B.센터명
			, B.팀명
			, A.사원코드
			, B.사원명
			, B.주민번호
			, C.사용인코드
			, A.현소속지점코드
			--, G.관리지점명 AS 현소속지점명
			, CONVERT(VARCHAR(100),'') AS 현소속지점명
			, A.변경후지점코드
			--, H.관리지점명 AS 변경후지점명
			, CONVERT(VARCHAR(100),'') AS 변경후지점명
			, A.동일사업단여부
			, A.동일사업단사유
			, ISNULL(A.사업단_처리상태,'')		AS 사업단_처리상태
			, ISNULL(A.사업단_처리상태일자,'')  AS 사업단_처리상태일자
			, ISNULL(A.사업단_처리내용,'')		AS 사업단_처리내용
			, ISNULL(A.본사_처리상태,'')		AS 본사_처리상태
			, ISNULL(A.본사_처리상태일자,'')	AS 본사_처리상태일자
			, ISNULL(A.본사_처리내용,'')		AS 본사_처리내용
			, F.보험사코드
			, F.차수
	INTO	#보험사소속이동_기초데이터
	FROM	사원_보험사소속이동상세 AS A
	INNER JOIN
			사원마스터V AS B	
	ON		A.사원코드 = B.사원코드 
	LEFT OUTER JOIN
			사원_인사일정표 AS F
	ON		A.신청일련번호 = F.일련번호
	AND		F.일정구분 = 'C'
	LEFT OUTER JOIN 
			사원_사용인코드 AS C (NOLOCK)
	ON		A.사원코드 = C.사원코드
	AND		C.보험사코드 = F.보험사코드
	AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN C.위촉일자 AND C.해촉일자
	INNER JOIN
			F_ORG_TopDown(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	--LEFT OUTER JOIN
	--		점포마스터_현시점V AS D
	--ON		B.직상점포코드 = D.점포코드
	--AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN D.시작년월 AND D.종료년월
	--LEFT OUTER JOIN
	--		점포_원수사등록지사코드 AS G
	--ON		D.점포코드 = G.점포코드	
	--AND		A.현소속지점코드 = G.등록지사코드
	--LEFT OUTER JOIN
	--		점포마스터_현시점V AS E
	--ON		B.직상점포코드 = E.점포코드
	--AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN E.시작년월 AND E.종료년월
	--LEFT OUTER JOIN
	--		점포_원수사등록지사코드 AS H
	--ON		E.점포코드 = H.점포코드
	--AND		A.변경후지점코드 = H.등록지사코드
	WHERE	A.신청일련번호 = @신청일련번호
	AND		CASE	WHEN ISNULL(@신청상태구분,'') = ''
					THEN
						'1'
					ELSE
						CASE	WHEN ISNULL(@신청상태구분,'') = 'HU261'
								THEN
									A.사업단_처리상태
								ELSE
									A.본사_처리상태
								END
					END
	=		CASE	WHEN ISNULL(@신청상태구분,'') = ''
					THEN
						'1'
					ELSE
						ISNULL(@신청상태,'')
					END


	UPDATE	A
	SET		현소속지점명 = ''
			,변경후지점명 = C.협회신고명
	FROM	#보험사소속이동_기초데이터 AS A
	INNER JOIN
            (
			    SELECT	B.보험사코드, B.등록지사코드, A.협회신고명
				FROM	점포마스터_현시점V AS A (NOLOCK)
				INNER JOIN
						점포_원수사등록지사코드 AS B (NOLOCK)
				ON		A.점포코드 = B.점포코드
			  ) AS C 
    ON      A.보험사코드     = C.보험사코드
    AND     A.변경후지점코드 = C.등록지사코드


	SELECT * FROM #보험사소속이동_기초데이터

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END