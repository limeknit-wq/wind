-- =============================================
-- Author:		손혜진
-- Create date: 2020.05.07
-- Description:	내정보 사진/당월실적/미처리리스트/보수교육 이수기간 조회
-- exec P_SY_메인사원실적정보 'admin','0000000001','00'
-- exec P_SY_메인사원실적정보 'M215501','0000000003','04'
-- =============================================
CREATE PROCEDURE [dbo].[P_SY_메인사원실적정보]
  @사원코드	VARCHAR(10) = ''
, @점포코드	VARCHAR(10) = ''
, @권한코드	VARCHAR(10) = ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	declare @전자서명여부  varchar(1) = 'N';
	set @전자서명여부 = 'N';


	CREATE TABLE #민원데이터(사원코드 VARCHAR(10))

	IF @권한코드 = '99'
	BEGIN
		INSERT INTO #민원데이터(사원코드)
		SELECT	A.관련사원코드
		FROM	리스크_민원관리 A(nolock)
		WHERE	A.관련사원코드 = @사원코드
		AND		A.진행상태 <> 'S04'
	END
	ELSE 
	BEGIN
		INSERT INTO #민원데이터(사원코드)
		SELECT	A.관련사원코드
		FROM	리스크_민원관리V A(nolock)
		INNER JOIN
				F_ORG_TOPDOWN(@점포코드) B 
		ON		A.관련사원_직상점포코드 = B.점포코드 
		WHERE	A.진행상태 <> 'S04'
	END

	CREATE TABLE #모니터링데이터(사원코드 VARCHAR(10))
	/*
	IF @권한코드 = '99'
	BEGIN
		INSERT INTO #모니터링데이터(사원코드)
		SELECT	A.관련사원코드
		FROM	리스크_고액계약미유지 A(nolock)
		WHERE	A.관련사원코드 = @사원코드
		AND		A.진행상태 <> 'S04'
	END
	ELSE 
	BEGIN
		INSERT INTO #모니터링데이터(사원코드)
		SELECT	A.관련사원코드
		FROM	리스크_고액계약미유지V A(nolock)
		INNER JOIN
				F_ORG_TOPDOWN(@점포코드) B 
		ON		A.직상점포코드 = B.점포코드 
		WHERE	A.진행상태 <> 'S04'
	END
	*/
	SELECT	 SUM(CASE WHEN 보험사구분 = 'L' THEN 1 ELSE 0 END) AS 생보건수
			,SUM(CASE WHEN 보험사구분 = 'L' THEN 원보험료 ELSE 0 END) AS 생보료
			,SUM(CASE WHEN 보험사구분 = 'N' THEN 1 ELSE 0 END) AS 손보건수
			,SUM(CASE WHEN 보험사구분 = 'N' THEN 원보험료 ELSE 0 END) AS 손보료
	INTO	#계약실적
	FROM	계약마스터2V A(nolock)
	WHERE	A.모집사원코드 = @사원코드
	AND		계약일자 LIKE CONVERT(VARCHAR(6),GETDATE(),112)+'%'
	AND		A.계약상태 = 'C01'

	
	-- 메가리치 모바일 사인여부 체크
	/*if exists(select '1' from 전자서명 a(nolock)
			 where 사업단코드 ='0000000003' -- 메가리치만
			   and 사원코드 = @사원코드
			   and 전자서명_완료여부 ='Y')
	   begin
	      set @전자서명여부 = 'Y'
	   end 
   */

	SELECT	  A.사원코드
			, A.사원명
			, A.사진
			, CASE WHEN ISNULL(A.MLK사번, 0) = 1 THEN '/EMP/' ELSE '/JEO_EMP/'+CONVERT(VARCHAR,A.사원아이디)+'/PICTURE/' END +A.사진 AS 사진경로
			, ISNULL(B.생보건수,0)	AS 생보건수
			, ISNULL(B.생보료,0)	AS 생보료
			, ISNULL(B.손보건수,0)	AS 손보건수
			, ISNULL(B.손보료,0)	AS 손보료
			, C.이수기간
			, ISNULL(D.민원건수,0) AS 민원건수
			--, ISNULL(E.모니터링건수,0) AS 모니터링건수
			, 0 AS 모니터링건수
			, @전자서명여부 as 전자서명여부
			, A.사업단 as 사업단코드
	FROM	사원마스터V A(nolock)
	LEFT OUTER JOIN
			#계약실적 B
	ON		A.사원코드 = @사원코드
	LEFT OUTER JOIN 
			사원_보수교육관리 C(nolock) 
	ON		A.사원코드 = C.사원코드
	AND		C.이수종료일 = (SELECT MAX(이수종료일) FROM 사원_보수교육관리 (nolock) WHERE 사원코드 = A.사원코드)
	LEFT OUTER JOIN
			(SELECT COUNT(*) AS 민원건수
			 FROM	#민원데이터
			)D
	ON		A.사원코드 = @사원코드
	/*LEFT OUTER JOIN
			(SELECT COUNT(*) AS 모니터링건수
			 FROM	#모니터링데이터
			)E
	ON		A.사원코드 = @사원코드*/
	WHERE	A.사원코드 = @사원코드

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
