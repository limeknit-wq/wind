-- =============================================
-- Author:		김정기
-- Create date: 2019-12-03
-- Description:	보험사소속이동신청 조회

-- EXEC P_boheomsaOrgMove_보험사소속이동_조회 '0',N'MST',N'0000000000',N'201912',N'201912',N'',N''
-- EXEC P_boheomsaOrgMove_보험사소속이동_조회 '0','DT',NULL,NULL,NULL,NULL,N'ISR105',N'2',''

-- =============================================
CREATE PROCEDURE [dbo].[P_boheomsaOrgMove_보험사소속이동_조회]	--		EXEC P_boheomsaOrgMove_보험사소속이동_조회 
	@탭순서				VARCHAR(1)	= ''						--		N'1'
	, @구분				VARCHAR(3)	= ''						--		,N'MST'
	, @점포코드			VARCHAR(10) = ''						--		,N'0000001719'
	, @신청시작년월		VARCHAR(6)	= ''						--		,N'201912'
	, @신청종료년월		VARCHAR(6)	= ''						--		,N'201912'
	, @신청차수			INT			= 0							--		,N''
	, @보험사코드		VARCHAR(10) = ''						--		,N''
	, @신청일련번호		INT			= 0							--		,NULL
	, @사원코드			VARCHAR(10) = ''						--		,''
	, @처리상태			VARCHAR(3)	= ''						--		,N'01'
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SET @신청시작년월	= ISNULL(@신청시작년월,'')	
	SET @신청종료년월	= ISNULL(@신청종료년월,'')	
	SET @신청차수		= ISNULL(@신청차수,'')	
	SET @보험사코드		= ISNULL(@보험사코드,'')
	SET @신청일련번호	= ISNULL(@신청일련번호,'')	
	SET @사원코드		= ISNULL(@사원코드,'')	
	SET @처리상태		= ISNULL(@처리상태,'')


	IF @탭순서 = '0' -- 신청 TAB
	BEGIN
		IF @구분 = 'MST'
		BEGIN
			SELECT	A.신청일련번호
					, A.신청년월
					, A.보험사코드
					, A.신청차수
					, A.마감여부
					, A.마감사원코드
					, A.비고
			FROM	사원_보험사소속이동 AS A
			WHERE	신청년월 BETWEEN @신청시작년월 AND @신청종료년월
			AND		CASE WHEN @신청차수 = '' THEN '1' ELSE A.신청차수	END
			=		CASE WHEN @신청차수 = '' THEN '1' ELSE @신청차수	END
			AND		CASE WHEN @보험사코드 = '' THEN '1' ELSE A.보험사코드	END
			=		CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드	END
		END
		
		IF @구분 = 'DT'
		BEGIN
			SELECT	A.일련번호
					, A.신청일련번호
					, A.신청일자
					, B.채널명
					, B.본부명
					, B.지사명
					, B.지점명
					, B.팀명
					, A.사원코드
					, B.사원명
					, B.주민번호
					, C.사용인코드
					, A.현소속지점코드
					, D.점포명 AS 현소속지점명
					, A.변경후지점코드
					, E.점포명 AS 변경후지점명
					, A.동일사업단여부
					, A.동일사업단사유
					, A.진행상태
					, A.진행처리일자
					, A.처리내용
					, CONVERT(VARCHAR(10),'') AS 보험사코드
			FROM	사원_보험사소속이동상세 AS A
			INNER JOIN
					사원마스터V AS B	
			ON		A.사원코드 = B.사원코드 
			LEFT OUTER JOIN 
					사원_사용인코드 AS C (NOLOCK)
			ON		A.사원코드 = C.사원코드
			AND		C.보험사코드 = 'ISR101'
			AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN C.위촉일자 AND C.해촉일자
			LEFT OUTER JOIN
					점포마스터 AS D
			ON		A.현소속지점코드 = D.점포코드
			LEFT OUTER JOIN
					점포마스터 AS E
			ON		A.변경후지점코드 = E.점포코드
			WHERE	A.신청일련번호 = @신청일련번호	
		END
	END

	IF @탭순서 = '1' -- 승인 TAB
	BEGIN
		SELECT	A.일련번호
				, A.신청일련번호
				, '' AS 선택
				, '' AS No
				, A.신청일자
				, B.채널명
				, B.본부명
				, B.지사명
				, B.지점명
				, B.팀명
				, A.사원코드
				, B.사원명
				, B.주민번호
				, C.사용인코드
				, A.현소속지점코드
				, D.점포명 AS 현소속지점명
				, A.변경후지점코드
				, E.점포명 AS 변경후지점명
				, A.동일사업단여부
				, A.동일사업단사유
				, A.진행상태
				, A.진행처리일자
				, A.처리내용
				, F.보험사코드
				, F.신청차수
				, F.마감여부
		FROM	사원_보험사소속이동상세 AS A
		INNER JOIN
				사원마스터V AS B	
		ON		A.사원코드 = B.사원코드 
		LEFT OUTER JOIN 
				사원_사용인코드 AS C (NOLOCK)
		ON		A.사원코드 = C.사원코드
		AND		C.보험사코드 = 'ISR101'
		AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN C.위촉일자 AND C.해촉일자
		LEFT OUTER JOIN
				점포마스터 AS D
		ON		A.현소속지점코드 = D.점포코드
		LEFT OUTER JOIN
				점포마스터 AS E
		ON		A.변경후지점코드 = E.점포코드
		LEFT OUTER JOIN
				사원_보험사소속이동 AS F
		ON		A.신청일련번호 = F.신청일련번호
		AND		F.마감여부 = 'Y'
		WHERE	신청년월 BETWEEN @신청시작년월 AND @신청종료년월
		AND		CASE WHEN @신청차수		= '' THEN '1' ELSE F.신청차수	END
		=		CASE WHEN @신청차수		= '' THEN '1' ELSE @신청차수	END
		AND		CASE WHEN @보험사코드	= '' THEN '1' ELSE F.보험사코드	END
		=		CASE WHEN @보험사코드	= '' THEN '1' ELSE @보험사코드	END
		AND		CASE WHEN @처리상태		= '' THEN '1' ELSE A.진행상태	END
		=		CASE WHEN @처리상태		= '' THEN '1' ELSE @처리상태	END
		AND		CASE WHEN @사원코드		= '' THEN '1' ELSE A.사원코드	END
		=		CASE WHEN @사원코드		= '' THEN '1' ELSE @사원코드	END
	
	END

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
