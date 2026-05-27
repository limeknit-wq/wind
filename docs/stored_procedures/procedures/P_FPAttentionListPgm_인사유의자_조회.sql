-- =============================================
-- Author:		오종민
-- Create date: 2017.11.29
-- Description:	인사 유의자 조회
-- select * from 사원_인사유의자관리V
-- select * from 사원_입사신청서
-- select * from 사원마스터V where 사원명 = '김진영'
-- exec P_FPAttentionListPgm_인사유의자_조회 '0000000001','','01','20190301','20190325'
-- =============================================
CREATE PROCEDURE [dbo].[P_FPAttentionListPgm_인사유의자_조회](
	@점포코드		varchar(10)	= ''
	, @사원코드		varchar(10)	= ''
	, @최종결과		varchar(2)	= ''
	, @작업시작일자	varchar(8)	= ''
	, @작업종료일자	varchar(8)	= ''
)

AS
BEGIN
	SET NOCOUNT ON;

	select @사원코드 = isnull(@사원코드, '')
	select @최종결과 = isnull(@최종결과, '')

	-- select 특별위촉여부, * from 사원마스터v  where 사원코드 ='002106'


	SELECT	A.일련번호,
			A.사원코드,
			A.사원명,
			인사유의등록일자,
			M.본부명,
			M.지점명,
			M.팀명,
			M.주민번호,
			M.위촉일자,
			M.재직상세,
			M.해촉일자,
			A.보험사명,
			A.보험사코드,
			A.유의내용,
			A.사전통보,
			A.최종결과,
			A.비고,
			B.일련번호 AS 입사자_일련번호
		

	FROM 사원_인사유의자관리V A
	INNER JOIN 사원마스터V M ON A.사원코드 = M.사원코드
	LEFT OUTER JOIN 사원_입사신청서 B ON B.입사자_사원코드 = A.사원코드
	INNER JOIN F_ORG_TOPDOWN(@점포코드) C ON C.점포코드 = M.직상점포코드

	WHERE	인사유의등록일자 between @작업시작일자 and @작업종료일자
	AND		A.사원코드 LIKE ISNULL(@사원코드,'') + '%'
	AND		 ( A.최종결과 LIKE ISNULL(@최종결과,'') + '%')   

	UNION

	SELECT	A.일련번호,
			입사자_사원코드,
			입사자_성명,
			A.인사유의등록일자,
			M.본부명,
			M.지점명,
			M.팀명,
			M.주민번호,
			M.위촉일자,
			M.재직상세,
			M.해촉일자,
			A.보험사명,
			A.보험사코드,
			A.유의내용,
			A.사전통보,
			A.최종결과,
			A.비고,
			B.일련번호 AS 입사자_일련번호
	
	FROM 사원_입사신청서 B
	LEFT OUTER JOIN 사원_인사유의자관리V A ON A.사원코드 = B.입사자_사원코드
	LEFT OUTER JOIN 사원마스터V M ON B.입사자_사원코드 = M.사원코드
	INNER JOIN F_ORG_TOPDOWN(@점포코드) C ON C.점포코드 = M.직상점포코드
		
	WHERE	인사유의등록일자 between @작업시작일자 and @작업종료일자
	AND B.입사자_사원코드 LIKE ISNULL(@사원코드,'') + '%'
	AND A.최종결과 LIKE ISNULL(@최종결과,'') + '%'
	AND (위촉제한_신용리스크 = 'Y'
	OR		위촉제한_보험업법위반 = 'Y'
	OR		위촉제한_보험사이동 = 'Y'
	OR		위촉제한_직전년도소득 = 'Y'
	OR		위촉제한_보증보험 = 'N')
	 

END
