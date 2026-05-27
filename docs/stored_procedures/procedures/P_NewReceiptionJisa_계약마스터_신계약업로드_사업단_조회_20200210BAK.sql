-- =============================================
-- Author:		김정기
-- Create date: 2020.01.10
-- Description:	계약등록_사업단 업로드
-- 변경사항:	

-- exec P_NewReceiptionJisa_계약마스터_신계약업로드_사업단_조회 '0000000006','20200114','','',''
-- exec P_NewReceiptionJisa_계약마스터_신계약업로드_사업단_조회 '0000000006',N'20200115',N'',N'',N'',N''
-- exec P_NewReceiptionJisa_계약마스터_신계약업로드_사업단_조회 '0000000006',N'20200115',N'',N'',N'',N'BJ'
-- =============================================
Create PROCEDURE [dbo].[P_NewReceiptionJisa_계약마스터_신계약업로드_사업단_조회_20200210BAK](
	@사업단				VARCHAR(10)		= ''
	, @작업일자			VARCHAR(8)		= ''
	, @모집인사원코드	VARCHAR(10)		= ''
	, @제휴사			VARCHAR(10)		= ''
	, @증권번호			VARCHAR(50)		= ''
	, @비매칭항목		VARCHAR(2)		= ''			

)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
		@모집사원코드	VARCHAR(10) = ''

	set @비매칭항목 = ISNULL(@비매칭항목,'')
		
	--SELECT	A.사업단
	--		, A.작업일자
	--		, A.제휴사
	--		, A.증권번호
	--		, A.모집사용인코드
	--		, A.상품명
	--		, A.보종코드
	--		, A.상품종류
	--		, A.계약상태
	--		, A.납입보험료
	--		, A.환산보험료
	--		, A.계약일자
	--		, A.이체일자
	--		, A.수금방법
	--		, A.납입방법
	--		, A.납입기간
	--		, A.최종납입월도
	--		, A.최종납입일자
	--		, A.납입회차
	--		, A.계약자
	--		, A.계약자휴대폰
	--		, A.피보험자
	--		, A.피보험자휴대폰
	--		, A.사업자등록번호
	--		, A.계약반영여부
	--		, A.미매칭_사원코드
	--		, A.미매칭_보종
	--		, A.미매칭_계약상태
	--FROM	계약마스터_GA_신계약업로드 AS A
	--LEFT OUTER JOIN
	--		사원_사용인코드 AS C
	----ON		A.모집사용인코드 = C.사용인코드
	--ON		A.모집사용인코드 = C.사원코드
	--AND		A.제휴사 = C.보험사코드
	--AND		CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN 위촉일자 AND 해촉일자
	--INNER JOIN
	--		사원마스터V AS B
	--ON		C.사원코드 = B.사원코드
	--INNER JOIN 
	--		F_ORG_TOPDOWN('0000000006') AS DT
	--ON		B.직상점포코드 = DT.점포코드
	--WHERE	A.작업일자		= '20200114'
	--AND		CASE WHEN @모집인사원코드 = '' THEN '1' ELSE B.사원코드	END
	--=		CASE WHEN @모집인사원코드 = '' THEN '1' ELSE @모집인사원코드	END
	--AND		CASE WHEN @제휴사 = '' THEN '1' ELSE A.제휴사	END
	--=		CASE WHEN @제휴사 = '' THEN '1' ELSE @제휴사 END
	--AND		CASE WHEN @증권번호 = '' THEN '1' ELSE A.증권번호	END
	--=		CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호	END




	SELECT	'0' AS 체크
	--		,'접수' AS 접수정산
	--		,'신계약' AS 업로드구분
			,A.증권번호
			,A.제휴사 AS 보험사코드
			,DBO.UFN_GET_NMCODE('IS01', A.제휴사) AS 보험사명
			,B.사업단
			,B.본부
			,B.지점
			,B.센터 
			,B.팀
	        ,ISNULL(B.사업단명, '←비매칭조직') AS 사업단명
			,ISNULL(B.본부명, '') AS 본부명
			,ISNULL(B.지점명, '') AS 지점명
			,ISNULL(B.센터명, '') AS 센터명
			,ISNULL(B.팀명, '') AS 팀명
		--	,M.모집사용인코드 as 모집인사용인코드
			,ISNULL(A.모집사원코드, '←비매칭사용인코드') AS 모집인사원코드
			,ISNULL(B.사원명, '←비매칭사원코드') AS 모집사원명
			--,ISNULL(A.보험가입금액, 0) AS 보험가입금액
			,ISNULL(A.납입보험료, 0) AS 보험료
			,ISNULL(A.환산보험료, 0) AS 실보험료
			--,ISNULL(A.월납P, 0) AS 월납P
			--,ISNULL(A.월납환산P, 0) AS 월납환산P
			--,ISNULL(A.보험사환산P_1차년도, 0) AS 보험사환산P_1차년도
			--,ISNULL(A.환산P_1차년도, 0) AS 환산P_1차년도
			--,ISNULL(A.MC_1차년도, 0) AS MC_1차년도
			,A.계약일자
			,A.상품명
			,A.보종코드
			,DBO.UFN_GET_NMCODE('IS22', A.보종코드) AS 보험종목
			,A.납입방법 as 납입방법
			,A.납입기간 as 납입기간
			--,A.보험기간
			--,A.모바일계약여부
			,A.계약자 AS 계약자명
			,A.피보험자 AS 주피보험자명
			,A.이체일자 as 이체일 
			--,A.계약상태_원수사
			,A.계약상태
			,ISNULL(DBO.UFN_GET_NMCODE('IS139', A.계약상태), '←비매칭계약상태') AS 계약상태명
			,A.계약상세상태
			,M.계약반영여부
			,'' 계약미반영사유
	INTO	#결과
	FROM	계약마스터_GA_신계약업로드 AS M (NOLOCK)
	LEFT OUTER JOIN
			계약마스터_GA AS A(NOLOCK) 
	ON		M.제휴사 = A.제휴사 
	AND		M.증권번호 = A.증권번호  
	LEFT OUTER JOIN
			사원마스터V AS B
	ON		A.모집사원코드 = B.사원코드
	INNER JOIN 
			F_ORG_TOPDOWN(@사업단) AS DT
	ON		B.직상점포코드 = DT.점포코드
	WHERE	M.작업일자		= @작업일자
	AND		CASE WHEN @모집인사원코드 = '' THEN '1' ELSE B.사원코드	END
	=		CASE WHEN @모집인사원코드 = '' THEN '1' ELSE @모집인사원코드	END
	AND		CASE WHEN @제휴사 = '' THEN '1' ELSE M.제휴사	END
	=		CASE WHEN @제휴사 = '' THEN '1' ELSE @제휴사 END
	AND		CASE WHEN @증권번호 = '' THEN '1' ELSE M.증권번호	END
	=		CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호	END		 
	ORDER BY DT.순서3, A.제휴사, A.모집사원코드, A.	계약일자 DESC						


	IF @비매칭항목 = ''
	BEGIN
		SELECT * FROM #결과 AS A WHERE (
											ISNULL(A.보종코드, '') IN ('', '없음')
											OR
											ISNULL(A.본부, '') = ''
											OR
											A.납입방법 NOT IN ('월납', '2월납', '3월납', '6월납', '8월납', '연납', '일시납', '36회납','년납')
											OR
											ISNULL(A.계약상태, '') = ''
										)
	END ELSE IF @비매칭항목 = 'BJ'
	BEGIN
		SELECT * FROM #결과 AS A WHERE ISNULL(A.보종코드, '') IN ('', '없음')
	END ELSE IF @비매칭항목 = 'HU'
	BEGIN
		SELECT * FROM #결과 AS A WHERE ISNULL(A.본부, '') = ''
	END


	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END