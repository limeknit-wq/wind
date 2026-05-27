
-- 신전산 MegaNet 반영 완료 
-- =============================================
-- Author:		정경윤
-- Create date: 2017.10.24
-- Description:	수수료계약업로드_수입_조회

-- EXEC P_수수료계약업로드_수입_조회 'S' ,'201709' ,'0000003' ,'M210004' ,'' ,'' ,'10000'
-- EXEC P_수수료계약업로드_수입_조회 'S','20170930','0000003','M210004','', '', '' 
-- EXEC dbo.P_수수료계약업로드_수입_조회'S',N'202001',N'0000000005',N'admin',N'',N'',N'',''
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료계약업로드_수입_조회] (
	 @GBN		 VARCHAR(2)  = 'S' --조회
	,@적용월	 VARCHAR(8)  = ''
	,@본부코드	 VARCHAR(20) = ''
	,@등록자	 VARCHAR(15) = ''	
	,@사원코드	 VARCHAR(15) = ''
	,@증권번호	 VARCHAR(50) = ''
	,@보험사구분 VARCHAR(10) = ''
	,@보험사코드 VARCHAR(15) = ''
)

AS
BEGIN
	SET NOCOUNT ON;

    SET @적용월 =	 LEFT(@적용월, 6)

	SELECT	CD_CODE 보험사코드,NM_CODE 보험사명,STR_RELATION2 보험사구분
	INTO	#보험사코드
	FROM	SY_HRCODE (nolock)
	WHERE	CL_CODE = 'IS01'
	AND		CD_CODE LIKE @보험사코드 +'%'
	--AND		YN_USE = 'T'
	AND		STR_RELATION2 LIKE @보험사구분 +'%'

	delete from #보험사코드 where 보험사코드 = '*'

	IF @본부코드 = '0000000003' -- 메가리치
	BEGIN 
		--2017.11.24 보험사명을 보험사코드로 매칭 
		IF EXISTS (SELECT TOP 1 'X'
				   FROM		수수료계약업로드_수입_메가리치 AS A (NOLOCK)
					INNER JOIN 
							#보험사코드 AS B
					ON		case when A.보험사 = '현대라이프' then '푸본현대생명' else A.보험사 end = B.보험사명
					WHERE	A.적용월 = @적용월
					AND		A.등록자 = @등록자
					AND		A.보험사 NOT LIKE 'ISR%'
		)BEGIN
			UPDATE	A 
			SET		A.보험사 = B.보험사코드
			FROM	수수료계약업로드_수입_메가리치 AS A (NOLOCK)
			INNER JOIN 
					#보험사코드 AS B
			ON		case when A.보험사 = '현대라이프' then '푸본현대생명' else A.보험사 end = B.보험사명
			WHERE	A.적용월 = @적용월
			AND		A.등록자 = @등록자
			AND		A.보험사 NOT LIKE 'ISR%'
		END

		SELECT	 A.적용월
				,B.사업단	AS 본부코드 
				,B.사업단	AS 본부명
				,B.본부		AS 지사코드
				,B.본부명	AS 지사명
				,B.지점		AS 지점코드
				,B.지점명
				,B.팀		AS 팀코드
				,B.팀명
				,A.수금사원
				,B.사원명
				,A.수수료직급
				,A.계약일자
				,A.보험사	AS 보험사코드 
				,C.보험사명 AS 보험사
				,A.증권번호
				,A.상품종류
				,A.보험료
				,A.환산보험료
				,A.환산2차
				,A.환산3차
				,A.효율성적
				,A.상품명
				,A.납입방법
				,A.납입기간
				,A.계약상태
				,A.상태변경일자
				,A.종납회차
				,A.지급구분
				,A.분급회차
				,A.수입수수료
				,A.환수율
				,A.등록자
		FROM	수수료계약업로드_수입_메가리치 AS A (NOLOCK)
		LEFT OUTER JOIN
				사원마스터V	AS B (NOLOCK)
		ON		A.수금사원 = B.사원코드
		AND		B.사업단 = @본부코드 
		INNER JOIN
				#보험사코드 AS C
		ON		A.보험사 = C.보험사코드 		
		WHERE	A.등록자 = @등록자 
		AND		A.적용월 = @적용월
		AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE A.수금사원 END)
		      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
        AND		(CASE WHEN @증권번호 = '' THEN '1' ELSE A.증권번호 END)
		      = (CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호 END)
	END
    ELSE IF @본부코드 = '0000004683' -- 메가에프, 2021-09-25 추가
	BEGIN 
		--2017.11.24 보험사명을 보험사코드로 매칭 
		IF EXISTS (SELECT TOP 1 'X'
				   FROM		수수료계약업로드_수입_메가에프 AS A (NOLOCK)
					INNER JOIN 
							#보험사코드 AS B
					ON		case when A.보험사 = '현대라이프' then '푸본현대생명' else A.보험사 end = B.보험사명
					WHERE	A.적용월 = @적용월
					AND		A.등록자 = @등록자
					AND		A.보험사 NOT LIKE 'ISR%'
		)BEGIN
			UPDATE	A 
			SET		A.보험사 = B.보험사코드
			FROM	수수료계약업로드_수입_메가에프 AS A (NOLOCK)
			INNER JOIN 
					#보험사코드 AS B
			ON		case when A.보험사 = '현대라이프' then '푸본현대생명' else A.보험사 end = B.보험사명
			WHERE	A.적용월 = @적용월
			AND		A.등록자 = @등록자
			AND		A.보험사 NOT LIKE 'ISR%'
		END

		SELECT	 A.적용월
				,B.사업단	AS 본부코드 
				,B.사업단	AS 본부명
				,B.본부		AS 지사코드
				,B.본부명	AS 지사명
				,B.지점		AS 지점코드
				,B.지점명
				,B.팀		AS 팀코드
				,B.팀명
				,A.수금사원
				,B.사원명
				,A.수수료직급
				,A.계약일자
				,A.보험사	AS 보험사코드 
				,C.보험사명 AS 보험사
				,A.증권번호
				,A.상품종류
				,A.보험료
				,A.환산보험료
				,A.환산2차
				,A.환산3차
				,A.효율성적
				,A.상품명
				,A.납입방법
				,A.납입기간
				,A.계약상태
				,A.상태변경일자
				,A.종납회차
				,A.지급구분
				,A.분급회차
				,A.수입수수료
				,A.환수율
				,A.등록자
		FROM	수수료계약업로드_수입_메가에프 AS A (NOLOCK)
		LEFT OUTER JOIN
				사원마스터V	AS B (NOLOCK)
		ON		A.수금사원 = B.사원코드
		AND		B.사업단 = @본부코드 
		INNER JOIN
				#보험사코드 AS C
		ON		A.보험사 = C.보험사코드 		
		WHERE	A.등록자 = @등록자 
		AND		A.적용월 = @적용월
		AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE A.수금사원 END)
		      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
        AND		(CASE WHEN @증권번호 = '' THEN '1' ELSE A.증권번호 END)
		      = (CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호 END)
	END
	ELSE
	BEGIN
		--2017.11.24 보험사명을 보험사코드로 매칭 
		IF EXISTS (SELECT TOP 1 'X'
				   FROM		수수료계약업로드_수입 AS A (NOLOCK)
					INNER JOIN 
							#보험사코드 AS B
					ON		case when A.보험사 = '현대라이프' then '푸본현대생명' else A.보험사 end = B.보험사명
					WHERE	A.적용월 = @적용월
					AND		A.등록자 = @등록자
					AND		A.보험사 NOT LIKE 'ISR%'
		)BEGIN
			UPDATE	A 
			SET		A.보험사 = B.보험사코드
			FROM	수수료계약업로드_수입 AS A (NOLOCK)
			INNER JOIN 
					#보험사코드 AS B
			ON		case when A.보험사 = '현대라이프' then '푸본현대생명' else A.보험사 end = B.보험사명
			WHERE	A.적용월 = @적용월
			AND		A.등록자 = @등록자
			AND		A.보험사 NOT LIKE 'ISR%'
		END

		SELECT	 A.적용월
				,B.사업단	AS 본부코드 
				,B.사업단	AS 본부명
				,B.본부		AS 지사코드
				,B.본부명	AS 지사명
				,B.지점		AS 지점코드
				,B.지점명
				,B.팀		AS 팀코드
				,B.팀명
				,A.수금사원
				,B.사원명
				,A.수수료직급
				,A.계약일자
				,A.보험사	AS 보험사코드 
				,C.보험사명 AS 보험사
				,A.증권번호
				,A.상품종류
				,A.보험료
				,A.환산보험료
				,A.환산2차
				,A.환산3차
				,A.효율성적
				,A.상품명
				,A.납입방법
				,A.납입기간
				,A.계약상태
				,A.상태변경일자
				,A.종납회차
				,A.지급구분
				,A.분급회차
				,A.수입수수료
				,A.환수율
				,A.등록자
		FROM	수수료계약업로드_수입 AS A (NOLOCK)
		LEFT OUTER JOIN
				사원마스터V	AS B (NOLOCK)
		ON		A.수금사원 = B.사원코드
		AND		B.사업단 = @본부코드 
		INNER JOIN
				#보험사코드 AS C
		ON		A.보험사 = C.보험사코드 		
		WHERE	A.등록자 = @등록자 
		AND		A.적용월 = @적용월
        AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE A.수금사원 END)
		      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
        AND		(CASE WHEN @증권번호 = '' THEN '1' ELSE A.증권번호 END)
		      = (CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호 END)
	END

END

