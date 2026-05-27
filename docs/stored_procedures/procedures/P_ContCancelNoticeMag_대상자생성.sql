-- =============================================
-- Author:		김정기
-- Create date: 2019.01.25
-- Description:	계약해지통보관리_대상자생성

-- exec P_ContCancelNoticeMag_대상자생성 N'0000000001',N'201907',N'ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContCancelNoticeMag_대상자생성]
	 @점포코드		VARCHAR(10)	= ''
	, @기준년월		VARCHAR(6) = ''
	, @등록사원코드 VARCHAR(10) = ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		-- DECLARE 
		-- 	@한달전	 VARCHAR(10) = ''
		-- 	,@해촉예정일 VARCHAR(10) = ''
		-- 
		-- SET  @한달전 = CONVERT(VARCHAR(10),DATEADD(MM,-1,GETDATE()),112)
		-- 
		-- IF CONVERT(INT,RIGHT(@한달전,2)) BETWEEN 1 AND 14
		-- BEGIN 
		-- 
		-- 	SET @해촉예정일 = LEFT(@한달전,6)+'01'
		-- 
		-- END ELSE IF CONVERT(INT,RIGHT(@한달전,2)) BETWEEN 15 AND 31
		-- BEGIN
		-- 
		-- 	SET @해촉예정일 = LEFT(@한달전,6)+'15'
		-- 
		-- END

	--0.데이터삭제
	DELETE FROM 사원_계약해지통보 WHERE 기준년월 = @기준년월 AND 등록구분 = '최저업적대상자'

	--1.TEMP테이블 집계
	SELECT	'' AS 선택
			--대상자 정보
			, A.사원코드							
			, B.사원명
			, B.본부명
			, B.지점명
			, B.주민번호
			, B.위촉일자
			, B.직책코드
			--멘토정보
			, B.Mentor사번
			, B.Mentor성명
			--MP정보
			, B.MP사번
			, B.MP성명
			, A.기준년월
			--, @해촉예정일 AS 해촉예정일 
			, A.해촉예정일 AS 해촉예정일--최저업적대상자에서 입력된 해촉예정일... 김수정팀장님 요청
			, dbo.[F_공휴일제외_날자함수](A.해촉예정일, -5, 'N') AS 소명일
			--, ISNULL(C.해촉예정일,'') AS 해촉예정일
			--, ISNULL(C.소명일,'') AS 소명일
			, '01' AS 해지통보사유
			, '01' AS 상태
			, A.업적구분 AS 등록구분
			, ISNULL(C.승인사원코드,'') AS 승인사원코드
			, ISNULL(C.해지승인일자,'') AS 해지승인일자
			, 'N' AS 발행여부
			, ISNULL(C.발행일자,'') AS 발행일자
			, ISNULL(C.발행자_사원코드,'') AS 발행자_사원코드
			, 'N' AS 인사반영여부
			, '' AS 발신자_우편번호
			, '' AS 발신자_주소
			, B.현주소우편번호 AS 수신자_우편번호
			, B.현주소1+ ' ' +B.현주소2 AS 수신자_주소
	INTO	#TEMP최저업적대상
	FROM	사원_최저업적대상  AS A
	LEFT OUTER JOIN
			사원_계약해지통보 AS C 
	ON		A.기준년월 = C.기준년월
	AND		A.사원코드 = C.사원코드 
	INNER JOIN 
			사원마스터v AS B (NOLOCK) 
	ON		A.사원코드 = B.사원코드 
	INNER JOIN 
			F_ORG_TOPDOWN(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	WHERE	A.기준년월 = @기준년월
	AND		A.업적구분 = '최저업적대상자'
	AND		A.해촉유예 = 'N'
	
	--2.계약해지통보 테이블에 인서트
	INSERT INTO 사원_계약해지통보(
			기준년월, 사원코드, 해촉예정일, 소명일, 해지통보사유, 상태, 등록구분, 승인사원코드, 해지승인일자
			, 발행여부, 발행일자, 발행자_사원코드, 인사반영여부, 등록사원코드, 수정사원코드
	)
	SELECT	기준년월, 사원코드, 해촉예정일 ,소명일, 해지통보사유, 상태, 등록구분, 승인사원코드, 해지승인일자
			, 발행여부, 발행일자, 발행자_사원코드, 인사반영여부, @등록사원코드, ''
	FROM	#TEMP최저업적대상

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
