-- =============================================
-- Author:		김정기
-- Create date: 2019.10.07
-- Description:	
-- =============================================
CREATE PROCEDURE [dbo].[P_FpNewMember_executives_사원후보자_임직원조회]
	@점포코드			VARCHAR(10)	= ''
	,@신청시작일자		VARCHAR(8)	= ''
	,@신청종료일자		VARCHAR(8)	= ''
	,@진행상태			VARCHAR(10)	= ''
	,@신청자_사원코드	VARCHAR(10)	= ''
	
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	A.일련번호
			, A.신청일자
			, A.신청자_사원코드
			, A.진행상태
			, A.사업단_승인완료일
			, A.사업단_승인자
			, A.사업단_미승인사유
			, A.본사_승인완료일
			, A.본사_승인자
			, A.본사_미승인사유
			, A.직상점포
			, A.성명
			, A.사원코드
			, A.주민번호앞
			, A.주민번호뒤
			, A.증명사진_파일명
			, A.증명사진_파일경로
			, A.영문명
			, A.직급코드
			, A.직책코드
			, A.권한코드
			, A.우편번호
			, A.주소
			, A.주소상세
			, A.휴대폰1
			, A.휴대폰2
			, A.휴대폰3
			, A.이메일
			, A.소득구분
			, A.유치사원
			, A.실제생일
			, A.생일음양
			, A.내외국인
			, A.국적
			, A.체류정보
			, A.개명여부
			, A.개명전이름
			, A.장애인구분
	FROM	사원_후보자_임직원 AS A
	--INNER JOIN 
	--		사원마스터V AS B
	--ON		A.신청자_사원코드 = B.사원코드
	--INNER JOIN
	--		F_ORG_TOPDOWN(@점포코드) AS DEPT
	--ON		B.직상점포코드 = DEPT.점포코드 
	WHERE	A.신청일자 BETWEEN @신청시작일자 AND @신청종료일자
	AND		ISNULL(A.진행상태,'') LIKE ISNULL(진행상태,'')+'%' 
	AND		A.신청자_사원코드 LIKE ISNULL(@신청자_사원코드,'')+'%' 
	ORDER BY A.등록일자 DESC

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
