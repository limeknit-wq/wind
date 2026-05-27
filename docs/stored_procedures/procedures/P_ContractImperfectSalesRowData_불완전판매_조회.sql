
-- =============================================
-- Author:		박지영
-- Create date: 2020.01.06
-- Description:	불완전판매 조회


-- select * from 리스크_불완전판매
-- EXEC P_ContractImperfectSalesRowData_불완전판매_조회 '0000000000', '', '', '20000101', '99991231', '', '', ''
-- =============================================


-- 생성
CREATE PROCEDURE [dbo].[P_ContractImperfectSalesRowData_불완전판매_조회]
(
	@점포코드			varchar(10)		= ''
	,@보험사코드		varchar(10)		= ''
	,@증권번호			varchar(50)		= ''
	,@시작일자			varchar(8)		= ''
	,@종료일자			varchar(8)		= ''
	,@관련사원코드		varchar(10)		= ''
	,@보종				varchar(100)	= '' -- 보장/저축/종신
	,@불판사유코드		varchar(10)		= ''
	,@보험사구분		varchar(10)		= ''
	,@매칭여부			VARCHAR(10)		= '' -- 전체/Y:매칭/N:비매칭
)   
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	CREATE TABLE #불완전판매(
		  접수번호		BIGINT
		, 처리일자		VARCHAR(10)
		, 불판사유코드  VARCHAR(10)
		, 사업단명		VARCHAR(100)
		, 본부명		VARCHAR(100)
		, 지점명		VARCHAR(100)
		, 관련사원코드  VARCHAR(10)
		, 사원명		VARCHAR(100)
		, 입사일		VARCHAR(10)
		, 퇴사일		VARCHAR(10)
		, 재직구분		VARCHAR(10)
		, 증권번호		VARCHAR(50)
		, 보험사코드	VARCHAR(10)
		, 보종		  	VARCHAR(20)
		, 보종구분		VARCHAR(20)
		, 보험료		NUMERIC(18,0)
		, 회차		  	INT
		, 계약자		VARCHAR(100)
		, 계약일자		VARCHAR(10)
		, 계약상태		VARCHAR(100)
		, 상품명		VARCHAR(100)
		, 모집인		VARCHAR(100)
		, 수금인		VARCHAR(100)
		, 매칭여부		VARCHAR(1) default 'N'
		, 비매칭확정	VARCHAR(1) 
		, 비고		  	VARCHAR(200)
	)

	-- 관련사원코드가 있는 경우
	INSERT INTO #불완전판매(
		  접수번호, 처리일자, 불판사유코드, 사업단명, 본부명, 지점명
		  , 관련사원코드, 사원명, 입사일, 퇴사일, 재직구분
		  , 증권번호, 보험사코드, 비매칭확정, 비고		 
	)
	SELECT	 A.접수번호
			,A.처리일자
			,A.불판사유코드
			, B.사업단명 AS 사업단명
			, B.본부명 AS 본부명
			, B.지점명 AS 지점명
			, A.관련사원코드
			, B.사원명 AS 사원명
			, B.입사일자	
			, B.퇴직일자
			, B.재직구분명
			, A.증권번호
			, A.보험사코드
			, CASE WHEN ISNULL(A.비매칭확정,'N') = 'Y' THEN '1' ELSE '0' END AS 비매칭확정
			, A.비고
	FROM 리스크_불완전판매 AS A
	INNER JOIN
			사원마스터v AS B
	ON		A.관련사원코드 = B.사원코드
	INNER JOIN
			F_ORG_TopDown(@점포코드) F 
	on		B.직상점포코드 = F.점포코드
	INNER JOIN
			SY_HRCODE HR
	ON		A.보험사코드 = HR.CD_CODE
	AND		HR.CL_CODE = 'IS01'
	AND		HR.STR_RELATION2 LIKE @보험사구분+'%'
	WHERE	A.처리일자 BETWEEN @시작일자 AND @종료일자
	AND		A.증권번호 LIKE '%'+@증권번호+'%'	
	AND		A.보험사코드 LIKE @보험사코드+'%'
	AND		A.관련사원코드 LIKE @관련사원코드 +'%'
	AND		A.불판사유코드 LIKE @불판사유코드+'%'

	IF @점포코드 = '0000000000'
	BEGIN
		-- 관련사원코드가 없는 경우
		INSERT INTO #불완전판매(
			  접수번호, 처리일자, 불판사유코드, 사업단명, 본부명, 지점명
			  , 관련사원코드, 사원명, 입사일, 퇴사일, 재직구분
			  , 증권번호, 보험사코드, 비매칭확정, 비고		 
		)
		SELECT	 A.접수번호
				,A.처리일자
				,A.불판사유코드
				, '' AS 사업단명
				, '' AS 본부명
				, '' AS 지점명
				, A.관련사원코드
				, '' AS 사원명
				, '' AS 입사일
				, '' AS 퇴사일
				, '' AS 재직구분
				, A.증권번호
				, A.보험사코드
				, CASE WHEN ISNULL(A.비매칭확정,'N') = 'Y' THEN '1' ELSE '0' END AS 비매칭확정
				, A.비고

		FROM 리스크_불완전판매 AS A
		INNER JOIN
				계약마스터2V AS C
		ON		A.증권번호 = C.증권번호
		INNER JOIN
				SY_HRCODE HR
		ON		A.보험사코드 = HR.CD_CODE
		AND		HR.CL_CODE = 'IS01'
		AND		HR.STR_RELATION2 LIKE @보험사구분+'%'
		WHERE	A.처리일자 BETWEEN @시작일자 AND @종료일자
		AND		A.증권번호 LIKE '%'+@증권번호+'%'	
		AND		A.보험사코드 LIKE @보험사코드+'%'
		AND		A.불판사유코드 LIKE @불판사유코드+'%'
		AND		ISNULL(A.관련사원코드,'') = ''
	END

	UPDATE	A
	SET		  A.보종		= B.중분류 -- 보종 -> 중분류 변경
			, A.보종구분	= CASE WHEN B.보종코드 IN ('생보장', '생정', '손보장', '손재') THEN '보장'
								   WHEN B.보종코드 IN ('생변연', '생연', '생연저', '생변저', '생저', '생저연', '손연', '손저') THEN '저축'
								   WHEN B.보종코드 IN ('생종', '생CI', '생변종') THEN '종신'
								   ELSE ''
							  END
			, 보험료		= B.실보험료
			, 회차			= B.최종납입회차
			, 계약자		= B.계약자명 
			, 계약일자		= B.계약일자
			, 계약상태		= B.계약상태명
			, 상품명		= B.상품명
			, 모집인		= B.모집_사원명
			, 수금인		= B.수금_사원명
			, 매칭여부		= 'Y'
	FROM	#불완전판매 A
	INNER JOIN
			계약마스터2V B (NOLOCK)		-- 2024.02.06 유정목 수정 : 보종 -> 중분류 (계약마스터V -> 2V)
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호


	SELECT	'0' AS CHK
			,*
			,CASE WHEN 매칭여부 = 'N' THEN '보유계약없음' ELSE '' END AS 비매칭사유  
	FROM	#불완전판매
	WHERE	보종구분 LIKE @보종 +'%'
	AND		매칭여부 LIKE @매칭여부 +'%'
	ORDER BY 처리일자 desc,접수번호 desc

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
