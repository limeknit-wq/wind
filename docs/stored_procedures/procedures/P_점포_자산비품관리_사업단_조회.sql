-- =============================================
-- Author:		손혜진
-- Create date: 2020.05.29
-- Description:	점포_자산비품관리_사업단_조회
-- SELECT * FROM 점포_자산비품관리_사업단
-- EXEC [dbo].[P_점포_자산비품관리_사업단_조회] '', '0000000000', '', '', '20200301', '20200311'
-- delete from 점포_보험사전산요청
-- update 점포_자산비품관리_사업단 set 보험사전산신청여부 = '' where 구분 = '보험사'
-- =============================================
CREATE PROCEDURE [dbo].[P_점포_자산비품관리_사업단_조회]
(
	 @구분		VARCHAR(10)	= ''
	,@점포코드	VARCHAR(10)	= ''
	,@구분상세	VARCHAR(10)	= ''
	,@항목		VARCHAR(10)	= ''
--	,@시작일자	VARCHAR(8)  = ''
--	,@종료일자	VARCHAR(8)  = ''
	,@구분상세2	VARCHAR(10)  = ''
	,@자산번호	VARCHAR(8)  = ''
	,@상태		VARCHAR(30)  = ''
)   
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT    A.일련번호
			, A.구분
			, A.구분상세
			, A.구분상세2
			, A.항목
			, A.자산번호
			, A.구입년월
			, A.상태
			, A.소속사업단 AS 사용사업단
			, A.사용사원코드
			, B.본부명 AS 사용본부명
			, B.지점명 AS 사용지점명
			, B.사원명 AS 사용사원명
			, A.비고
			, A.담당사원코드
			, C.본부명 AS 담당본부명
			, C.지점명 AS 담당지점명 
			, C.사원명 AS 담당사원명
			, C.사업단 AS 담당사업단
			, A.등록사원코드
			, CONVERT(VARCHAR(10),A.등록일자,112) AS 등록일자
			, A.수정사원코드
			, CONVERT(VARCHAR(10),A.수정일자,112) AS 수정일자

			, A.요청담당자
			, A.요청담당자전화번호
			, A.요청주소_우편번호
			, A.요청주소_기본
			, A.요청주소_상세
			, A.변경주소_우편번호
			, A.변경주소_기본
			, A.변경주소_상세
			, A.보험사전산신청일자
			, 0 AS CHK
			, ISNULL(D.승인상태,'') AS 본사승인상태
			, ISNULL(D.승인일자,'') AS 본사승인일자
	FROM	점포_자산비품관리_사업단 A
	LEFT OUTER JOIN
			사원마스터V C
	ON		A.담당사원코드 = C.사원코드
	INNER JOIN
			F_ORG_TOPDOWN(@점포코드) F 
	ON		C.직상점포코드 = F.점포코드
	LEFT OUTER JOIN
			사원마스터V B
	ON		A.사용사원코드 = B.사원코드	
	LEFT OUTER JOIN
			점포_보험사전산요청 D
	ON		A.일련번호 = D.사업단신청_일련번호
	WHERE	ISNULL(A.구분,'')		LIKE @구분 +'%'
	AND		ISNULL(A.구분상세,'')	LIKE @구분상세 +'%'
	AND		ISNULL(A.구분상세2,'')	LIKE @구분상세2 +'%'
	AND		ISNULL(A.항목,'')		LIKE @항목 +'%'
	AND		ISNULL(A.자산번호,'')	LIKE @자산번호 +'%'
	AND		ISNULL(A.상태,'')		LIKE @상태 +'%'
	--AND	CONVERT(VARCHAR(10),A.등록일자,112) BETWEEN @시작일자 AND @종료일자
	order by 수정일자 desc , 등록일자 desc

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
end
