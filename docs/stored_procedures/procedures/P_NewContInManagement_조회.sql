-- =============================================
-- Author:		김정기
-- Create date: 2019.02.14
-- Description:	신계약입력정지관리

-- exec P_NewContInManagement_조회 '0000000001','201905','','',''

-- =============================================
CREATE PROCEDURE [dbo].[P_NewContInManagement_조회]
	 @점포코드		VARCHAR(10)	= ''	
	, @적용년월		VARCHAR(6)	= ''
	, @사원코드		VARCHAR(10) = ''
	, @입력정지상태 VARCHAR(1)	= ''
	, @등록구분		VARCHAR(3)	= ''
AS
BEGIN

	SET NOCOUNT ON;
   
    set @사원코드 = isnull(@사원코드,'')
	set @입력정지상태 = isnull(@입력정지상태,'')
	set @등록구분 = isnull(@등록구분,'')

	SELECT	A.적용년월
			, A.사원코드
			, A.사원명
			, A.본부명
			, A.지점명
			, A.직책
			, A.권한명
			, A.사용인코드
			, C.신계약입력정지 AS 입력정지상태
			, A.유지율
			, A.유지율1
			, A.유지율2
			, A.미환수수당
			, A.영윤희결과
			, A.입력정지_사유
			, A.입력정지_시작일자
			, A.입력정지_종료일자
			, A.입력정지_작업자
			, A.입력해지_사유
			, A.입력해지_적용일자
			, A.입력해지_작업자
			, A.등록구분
			, CONVERT(VARCHAR(8), GETDATE(),112) AS 현재일자
	FROM	사원_신계약입력정지v AS A
	INNER JOIN 
			사원마스터v AS B (NOLOCK) 
	ON		A.사원코드 = B.사원코드 
	INNER JOIN 
			F_ORG_TopDown(@점포코드) AS DT
	ON		B.직상점포코드  = DT.점포코드
	INNER JOIN
			사원마스터V_상세 AS C
	ON		A.사원코드 = C.사원코드 
	WHERE	A.적용년월		= @적용년월
	AND		A.사원코드		LIKE @사원코드	+ '%'
	AND		isnull(A.입력정지상태,'')	LIKE @입력정지상태 + '%'
	AND		isnull(A.등록구분,'')		LIKE @등록구분 + '%'
	ORDER BY 순서3
END
