-- =============================================
-- Author:		 
-- Create date: 2020.02.27
-- Description:	계약수금 동시 반영에서... 수금최종 반영...

/*
SELECT * FROM 계약_수금마스터 WHERE 업적년월 = '201604' AND 계약반영여부 = 'Y' ORDER BY 증권번호

SELECT	A.계약반영여부, A.계약미반영사유, B.*
FROM	계약_수금마스터 a
		INNER JOIN 계약마스터v b ON A.보험사코드 = B.보험사코드 AND A.증권번호 = B.증권번호
WHERE	업적년월 = '201604'
ORDER BY A.증권번호
*/  
-- EXEC P_ContractUpload_계약수금_동시반영 '20200221', 'ISR203', 'ADMIN'
-- =============================================
create PROCEDURE [dbo].[P_ContractUpload_계약수금_수금반영](
	  @수금반영일자		VARCHAR(8)	= ''
	, @보험사코드	VARCHAR(15) = ''
	, @등록사원코드	VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
		 @i		INT
		,@월차	INT
		,@현재일자 VARCHAR(8) = ''

    SELECT @현재일자 = CONVERT(VARCHAR(8),GETDATE(),112);

	/***********************************************************************
		1.임시테이블 설정 (시작)
	***********************************************************************/
	CREATE TABLE #계약_수금업로드(
		 수금반영일자			VARCHAR(8)
		,보험사코드			VARCHAR(15)
		,증권번호			VARCHAR(50)
		,납입회차			BIGINT			DEFAULT 0
		,일련번호			NUMERIC(18, 0)	DEFAULT 0 
		,보험료				NUMERIC(18, 0)	DEFAULT 0
		,입금보험료			NUMERIC(18, 0)	DEFAULT 0
		,최종월도			VARCHAR(6)
		,최종입금일			VARCHAR(8)
		,납입방법			VARCHAR(50)
		,선수보험료			NUMERIC(18, 0)	DEFAULT 0
		,이전최종월도		VARCHAR(6)
		,월차				INT				DEFAULT 0
		,수금사용인         varchar(30)
		,수금사원코드       varchar(10)    null
		,실데이터			VARCHAR(1)		
		,계약반영여부		VARCHAR(2)		DEFAULT 'N'
		,계약미반영사유		VARCHAR(200)
		,원본_납입회차	    BIGINT			DEFAULT 0
		,수금_계약일자	    VARCHAR(8)
	)

	CREATE NONCLUSTERED INDEX idx_01 ON #계약_수금업로드(수금반영일자, 보험사코드, 증권번호, 납입회차, 일련번호);
	/***********************************************************************
		1.임시테이블 설정 (끝)
	***********************************************************************/

	-- 1) 수금 테이블 초기화
	DELETE	A
	FROM	계약_수금마스터 AS A
	WHERE	수금반영일자 = @수금반영일자
	AND		보험사코드 = @보험사코드
	AND     ISNULL(마감아이디,0) = 0    --마감전 자료만 삭제 가능

	-- 2) 대상 데이터 먼저 생성(중복은 제거하고, 일련번호 MAX 데이터만 가져옴)
	INSERT INTO #계약_수금업로드(수금반영일자, 보험사코드, 증권번호, 납입회차, 일련번호,  보험료, 입금보험료, 최종월도, 최종입금일, 납입방법,  월차, 실데이터, 원본_납입회차, 수금_계약일자,수금사용인 )
	SELECT	A.수금반영일자
			,A.보험사코드
			,A.증권번호
			,A.납입회차
			,A.일련번호 
			,ISNULL(A.보험료, 0) AS 보험료
			,ISNULL(A.입금보험료, 0) AS 입금보험료
			-- 선수보험료가 있는 경우 입금된 선수보험료 대비만큼 최종월도를 강제 변경함
			--,(CASE	WHEN ISNULL(A.선수보험료, 0) = 0
			--		THEN
			,			A.최종월도
			--		ELSE
			--			CONVERT(VARCHAR(6), DATEADD(MONTH, (A.선수보험료 / A.입금보험료), A.최종월도 + '01'), 112)
			--		END) AS 최종월도
			,(CASE WHEN ISNULL(A.최종입금일, '') = '' THEN @현재일자 ELSE A.최종입금일 END) AS 최종입금일 -- 최종입금일이 없으면, 현재일자
			,(CASE WHEN ISNULL(K.계약상태, '') = '' THEN 납입방법 ELSE K.계약상태 END) AS 납입방법
			--,A.선수보험료
			,0   AS 월차
			,'Y' AS 실데이터
			,A.납입회차             AS 원본_납입회차
			,ISNULL(A.계약일자,'')  AS 수금_계약일자 
			,수금인사용인
	FROM	계약_수금업로드 AS A(nolock)
	--left outer join 사원_사용인코드 sa(nolock) on A.수금인사용인 = sa.사용인코드 and sa.보험사코드 = @보험사코드 -- and sa.종료일자 ='99991231'
	LEFT OUTER JOIN
			계약_계약상태값관리 AS K
	ON		A.보험사코드 = K.보험사코드
	AND		A.납입방법 = K.원수사계약상태
	AND		K.구분 = '납방'
	WHERE	A.수금반영일자 = @수금반영일자
	AND		A.보험사코드 = @보험사코드
	AND		A.일련번호 = (
							SELECT	MAX(일련번호)
							FROM	계약_수금업로드(nolock)
							WHERE	수금반영일자 = A.수금반영일자
							AND		보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
							AND		납입회차 = A.납입회차
						)

	

	-- 푸르덴셜생명은 선수보험료 데이터가 존재하면, 그에 맞게 예상 납입회차를 더하여 보여줌
	/*IF @보험사코드 = 'ISR121'
	BEGIN
		UPDATE	A
		SET		납입회차 = (CASE	WHEN ISNULL(A.선수보험료, 0) = 0
									THEN
										A.납입회차
									ELSE
										A.납입회차 + (A.선수보험료 / A.입금보험료)											
									END)
		FROM	#계약_수금업로드 AS A
	END
	*/
	-- 최종월도에 맞춰 납입회차 셋팅
	UPDATE	A
	SET		납입회차 = (CASE	WHEN ISNULL(이전최종납입회차 + DATEDIFF(MONTH, B.이전최종월도 + '01', 최종월도 + '01'), 0) = 0
								THEN
									A.납입회차
								ELSE
									이전최종납입회차 + DATEDIFF(MONTH, B.이전최종월도 + '01', 최종월도 + '01')
								END)
	FROM	#계약_수금업로드 AS A
	INNER JOIN
			(
				SELECT	MAX(납입회차) AS 이전최종납입회차
						,MAX(최종월도) AS 이전최종월도
						,보험사코드
						,증권번호
				FROM	계약_수금마스터 (nolock)
				WHERE	수금반영일자 < @수금반영일자 
				  and   보험사코드 = @보험사코드
				  and   isdate(최종월도+'01')=1 
				GROUP BY 보험사코드, 증권번호
			) AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	WHERE	A.납입방법 <> '일시납'

	-- 동양생명 : 태아건 -> 계약일자 기준으로 납입회차 재설정작업
	/*IF @보험사코드 = 'ISR103'
	BEGIN
          UPDATE A
		     SET A.납입회차 = A.원본_납입회차
            FROM #계약_수금업로드 A
	             INNER JOIN 계약마스터 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드
	       WHERE A.납입회차 > A.원본_납입회차 
	         AND A.수금_계약일자 > B.계약일자
	         AND A.수금_계약일자 <> ''
	END
	*/

	--손보 : 입금보험료 = 0 수납처리 하지 않음(※2019.08.02 백성흠)
	/*IF LEFT(@보험사코드,4) = 'ISR2'
	BEGIN
          DELETE A
            FROM #계약_수금업로드 A
	       WHERE A.입금보험료 = 0
	END
	*/
	/*
	-- 동양생명은 최종월도 기준으로 납입회차를 맞춤..
	IF @보험사코드 = 'ISR103'
	BEGIN
		UPDATE	A
		SET		납입회차 = 이전최종납입회차 + DATEDIFF(MONTH, B.이전최종월도 + '01', 최종월도 + '01')
		FROM	#계약_수금업로드 AS A
		INNER JOIN
				(
					SELECT	MAX(납입회차) AS 이전최종납입회차
							,MAX(최종월도) AS 이전최종월도
							,보험사코드
							,증권번호
					FROM	계약_수금업로드
					WHERE	업적년월 < @업적년월
					GROUP BY 보험사코드, 증권번호
				) AS B
		ON		A.보험사코드 = B.보험사코드
		AND		A.증권번호 = B.증권번호
		WHERE	A.납입방법 <> '일시납'
	END
	-- 그 외 보험사들 중에 선수보험료가 존재하는 경우 (일반적으로 푸르덴셜생명)
	-- 선수보험료 데이터가 존재하면, 그에 맞게 예상 납입회차를 더하여 보여줌
	ELSE
	BEGIN
		-- 푸르덴셜생명은 선수보험료 데이터가 존재하면, 그에 맞게 예상 납입회차를 더하여 보여줌
		IF @보험사코드 = 'ISR121'
		BEGIN
			UPDATE	A
			SET		납입회차 = (CASE	WHEN ISNULL(A.선수보험료, 0) = 0
										THEN
											A.납입회차
										ELSE
											A.납입회차 + (A.선수보험료 / A.입금보험료)											
										END)
			FROM	#계약_수금업로드 AS A
		END
	END
	*/

	/* 1) 월납에 따른 반영후 납입회차 처리 부분 시작 */
	-- 비월납의 경우 납입회차가 다르게 오는 경우가 있음 [예) 교보생명], 교보생명
	--해당로직은 주석처리함(2019.06.26 백성흠)
	/*
	IF @보험사코드 NOT IN ('ISR103','ISR101')
	BEGIN
		UPDATE	A
		SET		납입회차 = (CASE	ISNULL(K.계약상태, A.납입방법)	WHEN '월납'		THEN 납입회차
																	WHEN '2월납'	THEN (납입회차 + 2)--(납입회차 * 2)
																	WHEN '3월납'	THEN (납입회차 + 3)--(납입회차 * 3)
																	WHEN '4월납'	THEN (납입회차 + 4)--(납입회차 * 4)
																	WHEN '6월납'	THEN (납입회차 + 6)--(납입회차 * 6)
																	WHEN '8월납'	THEN (납입회차 + 8)--(납입회차 * 8)
																	WHEN '36회납'	THEN (납입회차 + 36)--(납입회차 * 36)
																	WHEN '연납'		THEN (납입회차 + 12)--(납입회차 * 12)
																	WHEN '년납'		THEN (납입회차 + 12)--(납입회차 * 12)
																	ELSE 납입회차 END)
		FROM	#계약_수금업로드 AS A
		LEFT OUTER JOIN
				계약_계약상태값관리 AS K
		ON		A.보험사코드 = K.보험사코드
		AND		A.납입방법 = K.원수사계약상태
		AND		K.구분 = '납방'
	END
	*/

	/* 1) 월납에 따른 반영후 납입회차 처리 부분 끝 */

	/* 2) 선납 처리 부분 시작 */
	-- 2)-1. 업로드한 데이터 중에 증번별로 이전 최종월도 데이터 구하기

	/*
	UPDATE	A
	SET		이전최종월도 = B.이전최종월도
			,월차 = DATEDIFF(MONTH, B.이전최종월도 + '01', 최종월도 + '01')
	FROM	#계약_수금업로드 AS A
	INNER JOIN
			(
				SELECT	MAX(최종월도) AS 이전최종월도, 보험사코드, 증권번호
				FROM	계약_수금업로드(nolock)
				WHERE	수금반영일자 < @수금반영일자
				 and   보험사코드 = @보험사코드
				 and   isdate(최종월도+'01')=1 
				GROUP BY 보험사코드, 증권번호
			) AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	WHERE	A.납입방법 <> '일시납'

	-- 2)-2. 집계한 자료 중에 최대 월차 조회
	SELECT	@월차 = MAX(월차)
	FROM	#계약_수금업로드

	SET		@i = 1

	-- 2)-3. 빠진 납입회차 만큼 데이터 생성
	WHILE @i < @월차
	BEGIN
		INSERT INTO #계약_수금업로드(수금반영일자, 보험사코드, 증권번호, 납입회차, 보험료, 입금보험료, 최종월도, 최종입금일, 납입방법
				,이전최종월도, 월차, 실데이터)
		SELECT	수금반영일자
				,보험사코드
				,증권번호
				,납입회차 - @i AS 납입회차
				,보험료
				,입금보험료
				,CONVERT(VARCHAR(6), DATEADD(MONTH, -@i, CONVERT(DATE, 최종월도 + '01')), 112) AS 최종월도
				,최종입금일
				,납입방법
				,이전최종월도
				,0 AS 월차
				,'N'
		FROM	#계약_수금업로드
		WHERE	월차 > @i

		SET @i = @i + 1
	END

	-- 중복 자료는 제거
	DELETE	TBL
	FROM	(
				SELECT	ROW_NUMBER() OVER (PARTITION BY 보험사코드, 증권번호, 납입회차 ORDER BY 증권번호, 납입회차) AS ROWNUM
				FROM	#계약_수금업로드
				WHERE	실데이터 = 'N'
			) AS TBL
	WHERE	TBL.ROWNUM > 1


	--손보인 경우에는  업적년월에 여러 회차 납입할 수 있으므로 중복회차 삭제
	IF LEFT(@보험사코드,4) = 'ISR2'
	BEGIN
	      DELETE	TBL
	      FROM	(
	      			SELECT	ROW_NUMBER() OVER (PARTITION BY 보험사코드, 증권번호, 납입회차 ORDER BY 증권번호, 납입회차) AS ROWNUM
	      			FROM	#계약_수금업로드
	      			WHERE	실데이터 = 'Y'
	      		) AS TBL
	      WHERE	TBL.ROWNUM > 1
	END

	-- 업로드 생성 데이터에서 중복되는 것은 삭제
	DELETE	A
	FROM	#계약_수금업로드 AS A
	WHERE	실데이터 = 'N'
	AND		EXISTS (
						SELECT	'X'
						FROM	#계약_수금업로드
						WHERE	보험사코드 = A.보험사코드
						AND		증권번호 = A.증권번호
						AND		납입회차 = A.납입회차
						AND		실데이터 = 'Y'
					)

	-- 실제 수금이력에 중복되는 것은 삭제
	DELETE	A
	FROM	#계약_수금업로드 AS A
	WHERE	EXISTS (
						SELECT	'X'
						FROM	계약_수금마스터(nolock)
						WHERE	보험사코드 = A.보험사코드
						AND		증권번호 = A.증권번호
						AND		납입회차 = A.납입회차
					)

	*/

	/* 2) 선납 처리 부분 끝 */

	/* 3) 월납에 따른 반영후 입금보험료 처리 부분 시작 */
	UPDATE	A
	SET		입금보험료 = (CASE	ISNULL(K.계약상태, A.납입방법)	WHEN '월납'		THEN 입금보험료
																WHEN '2월납'	THEN FLOOR(입금보험료 / 2)
																WHEN '3월납'	THEN FLOOR(입금보험료 / 3)
																WHEN '4월납'	THEN FLOOR(입금보험료 / 4)
																WHEN '6월납'	THEN FLOOR(입금보험료 / 6)
																WHEN '8월납'	THEN FLOOR(입금보험료 / 8)
																WHEN '36회납'	THEN FLOOR(입금보험료 / 36)
																WHEN '연납'		THEN FLOOR(입금보험료 / 12)
																WHEN '년납'		THEN FLOOR(입금보험료 / 12)
																WHEN '일시납'	THEN 입금보험료
																ELSE 0 END)
	FROM	#계약_수금업로드 AS A
	LEFT OUTER JOIN
			계약_계약상태값관리 AS K(nolock)
	ON		A.보험사코드 = K.보험사코드
	AND		A.납입방법 = K.원수사계약상태
	AND		K.구분 = '납방'

	-- 보험료는 그냥 입금보험료와 동일하게 함..
	/*UPDATE	A
	SET		보험료 = 입금보험료
	FROM	#계약_수금업로드 AS A
	*/
	/* 3) 월납에 따른 반영후 입금보험료 처리 부분 끝 */

	-- 수금사원코드 셋팅
	 update a 
	    set 수금사원코드 = sa.사원코드 
	   from #계약_수금업로드 a
	   inner join 사원_사용인코드 sa(nolock) on A.수금사용인 = sa.사용인코드 and sa.보험사코드 = @보험사코드 -- and sa.종료일자 ='99991231'


	-- 4) 수금마스터 Insert 처리
	INSERT INTO 계약_수금마스터(수금반영일자, 보험사코드, 증권번호, 납입회차,   보험료, 입금보험료, 최종월도, 최종입금일,수금인사용인, 수금인사번, 등록사원코드, 수정사원코드)
	SELECT	 수금반영일자  
			,보험사코드
			,증권번호
			,납입회차 
			,보험료
			,입금보험료
			,최종월도
			,최종입금일
			,수금사용인
			,수금사원코드
			,@등록사원코드 AS 등록사원코드
			,@등록사원코드 AS 수정사원코드
	FROM	#계약_수금업로드 AS A
	WHERE	NOT EXISTS (
							SELECT	'X'
							FROM	계약_수금마스터(nolock)
							WHERE	보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
							AND		납입회차 = A.납입회차
						)
	--ORDER BY 증권번호, 납입회차 DESC

	-- 5) 보유계약 항목에 UPDATE 처리 (가장 높은 납입회차로 보유계약의 최종월도, 최종납입일, 납입회차 반영)
	UPDATE	A
	SET		최종납입월도	= (CASE WHEN ISNULL(B.최종월도, '') = '' THEN A.최종납입월도 ELSE B.최종월도 END)
			,최종납입일		= (CASE WHEN ISNULL(B.최종입금일, '') = '' THEN A.최종납입일 ELSE B.최종입금일 END)
			,최종납입회차	= (CASE WHEN ISNULL(B.납입회차, '') = '' THEN A.최종납입회차 ELSE B.납입회차 END)
			,수정사원코드	= @등록사원코드
			,수정일자		= GETDATE()
	FROM	계약마스터 AS A
	INNER JOIN
			#계약_수금업로드 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	AND		B.납입회차 = (
							SELECT	MAX(납입회차)
							FROM	#계약_수금업로드
							WHERE	수금반영일자 = B.수금반영일자
							AND		보험사코드 = B.보험사코드
							AND		증권번호 = B.증권번호
						)

	-- 6) 매칭된 건은 반영여부 'Y'
	UPDATE	A
	SET		계약반영여부 = 'Y'
	FROM	#계약_수금업로드 AS A
	INNER JOIN
			계약마스터 AS B(nolock)
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호

	-- 7) 매칭되지 않은 건은 사유 사항 입력
	UPDATE	A
	SET		계약미반영사유	= '보유계약 비매칭'
	FROM	#계약_수금업로드 AS A
	WHERE	계약반영여부 = 'N'

	-- 8) 계약_수금업로드 테이블에 반영여부 및 계약미반영사유 UPDATE 처리
	UPDATE	A
	SET		계약반영여부	= B.계약반영여부
			,계약미반영사유	= B.계약미반영사유
			,수금인사번 = B.수금사원코드
	FROM	계약_수금업로드 AS A
	INNER JOIN
			#계약_수금업로드 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	AND		A.일련번호 = B.일련번호
	WHERE	A.수금반영일자 = B.수금반영일자

	DROP TABLE #계약_수금업로드;

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END