-- =============================================
-- Author:		오종민
-- Create date: 2016.08.17
-- Description:	장기 보유계약 업로드(선택한 것만 올림) 반영

-- EXEC P_ContractUpload_보유계약_반영 '20190328', 'ISR112', '기존방식', 'ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_보유계약_반영](
	@작업일자		VARCHAR(8)	= ''
	, @보험사코드	VARCHAR(15)	= ''
	, @반영구분		VARCHAR(30)	= ''
	, @등록사원코드	VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
		@n계약상태반영여부		VARCHAR(1)
		,@n계약일자반영여부		VARCHAR(1)
		,@n모집인코드반영여부	VARCHAR(1)
		,@n수금인코드반영여부	VARCHAR(1)
		,@n계약자반영여부		VARCHAR(1)
		,@n주피보험자반영여부	VARCHAR(1)
		,@n상품명반영여부		VARCHAR(1)
		,@n납입방법반영여부		VARCHAR(1)
		,@n보험가입금액반영여부	VARCHAR(1)
		,@n모바일계약반영여부	VARCHAR(1)

	SELECT @작업일자	= CONVERT(VARCHAR(8), GETDATE(), 112)
	SELECT @보험사코드	= ISNULL(@보험사코드, '')


	-- 업로드한 데이터 중에 각 항목 반영 여부에 대한 값 불러오기
	SELECT	업로드구분, 계약구분, 컬럼명, 반영여부
	INTO	#계약_보유계약업로드반영여부
	FROM	계약_보유계약업로드반영여부
	WHERE	업로드구분 = '보유계약(선택)'
	AND		계약구분 = '장기'
	AND		보험사코드 = @보험사코드

	-- 업로드한 데이터 중에 각 항목 반영 여부 값 설정
	SELECT	@n계약상태반영여부		= 반영여부 FROM #계약_보유계약업로드반영여부 WHERE 컬럼명 = '계약상태'
	SELECT	@n계약일자반영여부		= 반영여부 FROM #계약_보유계약업로드반영여부 WHERE 컬럼명 = '계약일자'
	SELECT	@n모집인코드반영여부	= 반영여부 FROM #계약_보유계약업로드반영여부 WHERE 컬럼명 = '모집인코드'
	SELECT	@n수금인코드반영여부	= 반영여부 FROM #계약_보유계약업로드반영여부 WHERE 컬럼명 = '수금인코드'
	SELECT	@n계약자반영여부		= 반영여부 FROM #계약_보유계약업로드반영여부 WHERE 컬럼명 = '계약자'
	SELECT	@n주피보험자반영여부	= 반영여부 FROM #계약_보유계약업로드반영여부 WHERE 컬럼명 = '주피보험자'
	SELECT	@n상품명반영여부		= 반영여부 FROM #계약_보유계약업로드반영여부 WHERE 컬럼명 = '상품명'
	SELECT	@n납입방법반영여부		= 반영여부 FROM #계약_보유계약업로드반영여부 WHERE 컬럼명 = '납입방법'
	SELECT	@n보험가입금액반영여부	= 반영여부 FROM #계약_보유계약업로드반영여부 WHERE 컬럼명 = '보험가입금액'
	SELECT	@n모바일계약반영여부	= 반영여부 FROM #계약_보유계약업로드반영여부 WHERE 컬럼명 = '모바일계약'

	
    -- 2023-12-19 나진화부장, 사용인코드 매칭 시 살아있는 것 선매칭 후 전체매칭
	-- 모집인사원코드 일괄 UPDATE -- 현시점
	UPDATE	A
	SET		모집인사원코드	= ISNULL(JC1.사원코드, '')
	FROM	계약_보유계약업로드 AS A
	INNER JOIN
			사원_사용인코드 AS JC1
	ON		A.보험사코드 = JC1.보험사코드
	AND		A.모집인사용인코드 = JC1.사용인코드
    AND     JC1.해촉일자 = '99991231'
	WHERE	A.작업일자 = @작업일자
	AND		A.보험사코드 = @보험사코드
	AND		A.수정사원코드 = @등록사원코드
	AND		ISNULL(모집인사용인코드, '') <> ''

    -- 모집인사원코드 일괄 UPDATE -- 전체시점
	UPDATE	A
	SET		모집인사원코드	= ISNULL(JC1.사원코드, '')
	FROM	계약_보유계약업로드 AS A
	INNER JOIN
			사원_사용인코드 AS JC1
	ON		A.보험사코드 = JC1.보험사코드
	AND		A.모집인사용인코드 = JC1.사용인코드
	WHERE	A.작업일자 = @작업일자
	AND		A.보험사코드 = @보험사코드
	AND		A.수정사원코드 = @등록사원코드
	AND		ISNULL(모집인사용인코드, '') <> ''
    AND     ISNULL(A.모집인사원코드,'') = ''

	-- 수금인사원코드 일괄 UPDATE -- 현시점
	UPDATE	A
	SET		수금인사원코드	= ISNULL(JC2.사원코드, '')
	FROM	계약_보유계약업로드 AS A
	INNER JOIN
			사원_사용인코드 AS JC2
	ON		A.보험사코드 = JC2.보험사코드
	AND		A.수금인사용인코드 = JC2.사용인코드
    AND     JC2.해촉일자 = '999912331'
	WHERE	A.작업일자 = @작업일자
	AND		A.보험사코드 = @보험사코드
	AND		A.수정사원코드 = @등록사원코드
	AND		ISNULL(수금인사용인코드, '') <> ''

    -- 수금인사원코드 일괄 UPDATE -- 전체시점
    UPDATE	A
	SET		수금인사원코드	= ISNULL(JC2.사원코드, '')
	FROM	계약_보유계약업로드 AS A
	INNER JOIN
			사원_사용인코드 AS JC2
	ON		A.보험사코드 = JC2.보험사코드
	AND		A.수금인사용인코드 = JC2.사용인코드
	WHERE	A.작업일자 = @작업일자
	AND		A.보험사코드 = @보험사코드
	AND		A.수정사원코드 = @등록사원코드
	AND		ISNULL(수금인사용인코드, '') <> ''
    AND     ISNULL(A.수금인사원코드,'') = ''

	-- 납입방법 일괄 UPDATE
	UPDATE	A
	SET		납입방법 = ISNULL(B.계약상태, '')
	FROM	계약_보유계약업로드 AS A
	INNER JOIN
			계약_계약상태값관리 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.납입방법 = B.원수사계약상태
	AND		B.구분 = '납방'
	WHERE	A.작업일자 = @작업일자
	AND		A.보험사코드 = @보험사코드
	AND		A.수정사원코드 = @등록사원코드


	-- 계약 업로드 데이터 수집
	SELECT	A.보험사코드, A.증권번호
			,A.원수사계약상태
			,ISNULL(B.계약상태, '') AS 계약상태
			,ISNULL(B.계약상세, '') AS 계약상세상태
			,(CASE WHEN ISNULL(A.소멸일자, '') = '' THEN @작업일자 ELSE A.소멸일자 END) AS 소멸일자 -- 소멸일자가 없는 경우는 작업한 당일로 지정
			,A.유지회차
			,A.익월환수금액
			,A.당월환수금액
			,A.부활금액
			,(CASE WHEN ISNULL(G.조정율, 0) = 0 THEN 1 ELSE G.조정율 END) AS 조정율
			,G.상품코드
			,A.계약일자
			,A.모집인사용인코드
			,A.모집인사원코드
			,A.수금인사용인코드
			,A.수금인사원코드
			,A.계약자명
			,A.주피보험자
			,A.보종코드
			,A.상품명
			,A.납입방법
			,A.보험가입금액
			,A.모바일계약여부

			,CONVERT(NUMERIC(18, 0), 0) AS 납입보험료
			,(
				SELECT	H.납입보험료
				FROM	계약상태이력 AS H
				WHERE	H.보험사코드 = A.보험사코드
				AND		H.증권번호 = A.증권번호
				AND		H.계약상태 = 'C01'
				AND		H.계약상세상태 = '001'
				AND		H.일련번호 = (
										SELECT	MAX(일련번호)
										FROM	계약상태이력
										WHERE	보험사코드 = H.보험사코드
										AND		증권번호 = H.증권번호
										AND		계약상태 = 'C01'
										AND		계약상세상태 = '001'
									)
			) AS 정상_납입보험료
			,(
				CASE	WHEN (SELECT COUNT(*) FROM 계약상태이력 WHERE 보험사코드 = A.보험사코드 AND 증권번호 = A.증권번호 AND 계약상태 = 'C12') = 0
						THEN
							(
								SELECT	SUM(H.납입보험료)
								FROM	계약상태이력 AS H
								WHERE	H.보험사코드 = A.보험사코드
								AND		H.증권번호 = A.증권번호
							)
						ELSE
							(
								SELECT	SUM(H.납입보험료)
								FROM	계약상태이력 AS H
								WHERE	H.보험사코드 = A.보험사코드
								AND		H.증권번호 = A.증권번호
								AND		H.일련번호 < (
														SELECT	일련번호
														FROM	계약상태이력
														WHERE	보험사코드 = H.보험사코드
														AND		증권번호 = H.증권번호
														AND		계약상태 = 'C12'
													)
							)
						END
			) AS 마감후철회이전_납입보험료_합산
			,CONVERT(NUMERIC(18, 0), 0) AS 보험사환산P_1차년도
			,CONVERT(NUMERIC(18, 0), 0) AS 환산P_1차년도
			,CONVERT(NUMERIC(18, 0), 0) AS MC_1차년도
			,(
				SELECT	H.보험사환산P_1차년도
				FROM	계약상태이력 AS H
				WHERE	H.보험사코드 = A.보험사코드
				AND		H.증권번호 = A.증권번호
				AND		H.계약상태 = 'C07'
				AND		H.일련번호 = (
										SELECT	MAX(일련번호)
										FROM	계약상태이력
										WHERE	보험사코드 = H.보험사코드
										AND		증권번호 = H.증권번호
										AND		계약상태 = 'C07'
									)
			) AS 실효_보험사환산P_1차년도
			,(
				CASE	WHEN (SELECT COUNT(*) FROM 계약상태이력 WHERE 보험사코드 = A.보험사코드 AND 증권번호 = A.증권번호 AND 계약상태 = 'C12') = 0
						THEN
							(
								SELECT	SUM(H.보험사환산P_1차년도)
								FROM	계약상태이력 AS H
								WHERE	H.보험사코드 = A.보험사코드
								AND		H.증권번호 = A.증권번호
							)
						ELSE
							(
								SELECT	SUM(H.보험사환산P_1차년도)
								FROM	계약상태이력 AS H
								WHERE	H.보험사코드 = A.보험사코드
								AND		H.증권번호 = A.증권번호
								AND		H.일련번호 < (
														SELECT	일련번호
														FROM	계약상태이력
														WHERE	보험사코드 = H.보험사코드
														AND		증권번호 = H.증권번호
														AND		계약상태 = 'C12'
													)
							)
						END
			) AS 마감후철회이전_보험사환산P_1차년도_합산
			,(
				SELECT	H.보험사환산P_1차년도
				FROM	계약상태이력 AS H
				WHERE	H.보험사코드 = A.보험사코드
				AND		H.증권번호 = A.증권번호
				AND		H.계약상태 = 'C11'
				AND		H.일련번호 = (
										SELECT	MAX(일련번호)
										FROM	계약상태이력
										WHERE	보험사코드 = H.보험사코드
										AND		증권번호 = H.증권번호
										AND		계약상태 = 'C11'
									)
			) AS 대체계약_보험사환산P_1차년도

			,A.계약반영여부
			,A.계약미반영사유
			,'Y' AS 모집인FP코드매칭여부
			,'Y' AS 수금인FP코드매칭여부
	INTO	#보유계약업로드
	FROM	계약_보유계약업로드 AS A
	LEFT OUTER JOIN
			계약_계약상태값관리 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.원수사계약상태 = B.원수사계약상태
	AND		B.구분 = '계약'
	INNER JOIN SY_HRCODE C ON C.CL_CODE = 'IS139' AND B.계약상태 = C.CD_CODE AND C.YN_USE = 'T'
	INNER JOIN
			계약마스터 AS G
	ON		A.보험사코드 = G.보험사코드
	AND		A.증권번호 = G.증권번호
	WHERE	A.작업일자 = @작업일자
	AND		A.보험사코드 = @보험사코드
	AND		A.수정사원코드 = @등록사원코드

	CREATE NONCLUSTERED INDEX idx_01 on #보유계약업로드(증권번호, 보험사코드);

	-- 계약상태에 따라 금액 계산 UPDATE (납입보험료, 실납입보험료, 보험사환산P_1차년도)
	UPDATE	A
	SET		납입보험료				=	(CASE	WHEN 계약상태 = 'C05'
												THEN
													-- 해지인 경우 정상의 납입보험료 반영 (-숫자)
													-ABS(정상_납입보험료)
												WHEN 계약상태 = 'C12'
												THEN
													-- 마감후철회인 경우 이전 납입보험료 합산 반영
													-ABS(마감후철회이전_납입보험료_합산)
												ELSE
													0
												END)
			,보험사환산P_1차년도	=	(CASE	WHEN 계약상태 = 'C01'
												THEN
													(CASE	WHEN 계약상세상태 = '002'
															THEN
																-- 감액인 경우 업로드한 금액으로 반영 (-숫자)
																-ABS(CASE	WHEN ISNULL(익월환수금액, 0) = 0
																			THEN
																				당월환수금액
																			ELSE
																				익월환수금액
																			END)
															WHEN 계약상세상태 = '003'
															THEN
																-- 증액인 경우 업로드한 금액으로 반영 (+숫자)
																ABS(CASE	WHEN ISNULL(익월환수금액, 0) = 0
																			THEN
																				당월환수금액
																			ELSE
																				익월환수금액
																			END)
															ELSE
																-- 부활의 경우 실효 금액을 반영
																ABS(실효_보험사환산P_1차년도)
															END)
												WHEN 계약상태 = 'C12'
												THEN
													-- 마감후철회인 경우 이전 보험사1차년환산 합산 반영
													-ABS(마감후철회이전_보험사환산P_1차년도_합산)
												WHEN 계약상태 = 'C15'
												THEN
													-- 대체취소인 경우 이전 대체계약의 보험사1차년환산 반영 (+숫자)
													ABS(대체계약_보험사환산P_1차년도)
												ELSE
													-ABS(CASE	WHEN ISNULL(익월환수금액, 0) = 0
																THEN
																	당월환수금액
																ELSE
																	익월환수금액
																END)
												END)
	FROM	#보유계약업로드 AS A
	
	-- MC_1차년도 UPDATE
	UPDATE	A
	SET		MC_1차년도    = 보험사환산P_1차년도 * 조정율
	       ,환산P_1차년도 = 보험사환산P_1차년도 * 조정율
	FROM	#보유계약업로드 AS A

	-- 모집인FP코드가 입력되어있고, 해당 FP코드가 존재하지 않는 코드일 경우
	UPDATE	A
	SET		모집인FP코드매칭여부 = 'N'
	FROM	#보유계약업로드 AS A
	WHERE	ISNULL(모집인사용인코드, '') <> ''
	AND		ISNULL(모집인사원코드, '') = ''

	-- 수금인FP코드가 입력되어있고, 해당 FP코드가 존재하지 않는 코드일 경우
	UPDATE	A
	SET		수금인FP코드매칭여부 = 'N'
	FROM	#보유계약업로드 AS A
	WHERE	ISNULL(수금인사용인코드, '') <> ''
	AND		ISNULL(수금인사원코드, '') = ''

	-- 계약상태 DATA 반영
	IF @n계약상태반영여부 = '1'
	BEGIN
		/*
		SELECT	B.계약상태, DBO.UFN_GET_NMCODE('IS139', B.계약상태) AS 계약상태명, B.계약상세상태, DBO.UFN_GET_NMCODE('IS139_C01', B.계약상세상태) AS 계약상세상태명
				,SUM(B.납입보험료) AS 납입보험료, SUM(B.납입보험료) AS 실납입보험료, SUM(B.보험사환산P_1차년도) AS 보험사환산P_1차년도, SUM(B.MC_1차년도) AS MC_1차년도
				,COUNT(*) AS 갯수
		FROM	계약상태이력 AS A
		INNER JOIN
				#보유계약업로드 AS B
		ON		A.보험사코드 = B.보험사코드
		AND		A.증권번호 = B.증권번호
		AND		A.회차 = B.유지회차
		AND		A.계약상태 = B.계약상태
		GROUP BY B.계약상태, B.계약상세상태
		*/

		-- 같은 회차에 계약상태와 동일한 자료가 있는 경우 기존 자료를 UPDATE
		-- (계약상태의 값이 없거나, 유지회차가 없는 경우는 제외)
		UPDATE	A
		SET		납입보험료 = B.납입보험료
				,실납입보험료 =	B.납입보험료
				,보험사환산P_1차년도 = B.보험사환산P_1차년도
				,보험사환산P_2차년도 = B.보험사환산P_1차년도
				,보험사환산P_3차년도 = B.보험사환산P_1차년도				
				,환산P_1차년도	= B.환산P_1차년도
				,환산P_2차년도	= B.환산P_1차년도
				,환산P_3차년도	= B.환산P_1차년도
				,MC_1차년도	= B.MC_1차년도
				,MC_2차년도	= B.MC_1차년도
				,MC_3차년도	= B.MC_1차년도
		FROM	계약상태이력 AS A
		INNER JOIN
				#보유계약업로드 AS B
		ON		A.보험사코드 = B.보험사코드
		AND		A.증권번호 = B.증권번호
		AND		A.회차 = B.유지회차
		AND		A.계약상태 = B.계약상태
		WHERE	ISNULL(B.유지회차, 0) <> 0
		AND		B.계약상태 <> ''

		-- 같은 회차에 계약상태와 동일한 자료가 없는 경우 이전 이력 종료 처리 및 신규 이력 INSERT
		-- (계약상태의 값이 없거나, 유지회차가 없는 경우는 제외)
		UPDATE	A
		SET		종료일자 = CONVERT(VARCHAR(8), DATEADD(DAY, -1, B.소멸일자), 112)
		FROM	계약상태이력 AS A
		INNER JOIN
				#보유계약업로드 AS B
		ON		A.보험사코드 = B.보험사코드
		AND		A.증권번호 = B.증권번호
		AND		A.종료일자 = '99991231'
		AND		A.일련번호 = (
								SELECT	MAX(일련번호)
								FROM	계약상태이력
								WHERE	보험사코드 = A.보험사코드
								AND		증권번호 = A.증권번호
								AND		시작일자 <= B.소멸일자
							)
		WHERE	NOT EXISTS (
								SELECT	'X'
								FROM	계약상태이력
								WHERE	보험사코드 = B.보험사코드
								AND		증권번호 = B.증권번호
								AND		회차 = B.유지회차
								AND		계약상태 = B.계약상태	
							)
		AND		ISNULL(B.유지회차, 0) <> 0
		AND		B.계약상태 <> ''

		-- 계약상태의 값이 없거나, 유지회차가 없는 경우는 INSERT 하지 않음
		INSERT INTO 계약상태이력(보험사코드, 증권번호, 시작일자, 종료일자, 상품코드, 회차
				,계약상태, 계약상세상태, 납입보험료, 실납입보험료, 보험사환산P_1차년도, 보험사환산P_2차년도, 보험사환산P_3차년도
				,환산P_1차년도, 환산P_2차년도, 환산P_3차년도, MC_1차년도, MC_2차년도, MC_3차년도
				,등록사원코드, 수정사원코드)
		SELECT	보험사코드
				,증권번호
				,소멸일자 AS 시작일자
				,'99991231' AS 종료일자
				,상품코드
				,유지회차 AS 회차
				,계약상태
				,계약상세상태
				,납입보험료
				,납입보험료 AS 실납입보험료
				,보험사환산P_1차년도
				,보험사환산P_1차년도 AS 보험사환산P_2차년도
				,보험사환산P_1차년도 AS 보험사환산P_3차년도
				,환산P_1차년도
				,환산P_1차년도 AS 환산P_2차년도
				,환산P_1차년도 AS 환산P_3차년도
				,MC_1차년도
				,MC_1차년도 AS MC_2차년도
				,MC_1차년도 AS MC_3차년도
				,@등록사원코드 AS 등록사원코드
				,@등록사원코드 AS 수정사원코드
		FROM	#보유계약업로드 AS A
		WHERE	NOT EXISTS (
								SELECT	'X'
								FROM	계약상태이력
								WHERE	보험사코드 = A.보험사코드
								AND		증권번호 = A.증권번호
								AND		회차 = A.유지회차
								AND		계약상태 = A.계약상태
							)
		AND		ISNULL(A.유지회차, 0) <> 0
		AND		A.계약상태 <> ''
	END

	-- 계약마스터에 금액 UPDATE를 위해 집계 데이터 생성
	-- (계약상태의 값이 없거나, 유지회차가 없는 경우는 합산하지 않음)
	SELECT	보험사코드, 증권번호
			,SUM(납입보험료) AS 원보험료
			,SUM(납입보험료) AS 실보험료
			,SUM(보험사환산P_1차년도) AS 월납환산P
			,SUM(보험사환산P_1차년도) AS 보험사환산P_1차년도
			,SUM(보험사환산P_1차년도) AS 보험사환산P_2차년도
			,SUM(보험사환산P_1차년도) AS 보험사환산P_3차년도
			,SUM(환산P_1차년도) AS 환산P_1차년도
			,SUM(환산P_1차년도) AS 환산P_2차년도
			,SUM(환산P_1차년도) AS 환산P_3차년도
			,SUM(MC_1차년도) AS MC_1차년도
			,SUM(MC_1차년도) AS MC_2차년도
			,SUM(MC_1차년도) AS MC_3차년도
	INTO	#보유계약_총집계성적
	FROM	#보유계약업로드
	WHERE	ISNULL(유지회차, 0) <> 0
	AND		계약상태 <> ''
	GROUP BY 보험사코드, 증권번호

	-- 보유 계약의 데이터 Update
	UPDATE	A
	SET		/* 계약상태 관련 UPDATE 처리 */
			계약상태			= (CASE	WHEN @n계약상태반영여부 = '1'
										THEN
											(CASE	WHEN @반영구분 = '기존방식'
													THEN
														(CASE	WHEN ISNULL(B.계약상태, '') = '' OR ISNULL(B.계약상태, '') = 'C11'
																THEN
																	A.계약상태
																ELSE
																	B.계약상태
																END)
													ELSE
														ISNULL(B.계약상태, '')
													END)
										ELSE
											A.계약상태
										END)

			,계약상태_원수사		= (CASE	WHEN @n계약상태반영여부 = '1'
												THEN
													(CASE	WHEN @반영구분 = '기존방식'
															THEN
																(CASE	WHEN ISNULL(B.원수사계약상태, '') = ''
																		THEN
																			A.계약상태_원수사
																		ELSE
																			B.원수사계약상태
																		END)
															ELSE
																ISNULL(B.원수사계약상태, '')
															END)
												ELSE
													A.계약상태_원수사
												END)

			,계약상세상태		= (CASE	WHEN @n계약상태반영여부 = '1'
												THEN
													(CASE	WHEN @반영구분 = '기존방식'
															THEN
																(CASE	WHEN ISNULL(B.계약상세상태, '') = '' OR ISNULL(B.계약상태, '') = 'C11'
																		THEN
																			A.계약상세상태
																		ELSE
																			B.계약상세상태
																		END)
															ELSE
																ISNULL(B.계약상세상태, '')
															END)
												ELSE
													A.계약상세상태
												END)

			,소멸일자				= (CASE	WHEN @n계약상태반영여부 = '1'
											THEN
												(CASE	WHEN @반영구분 = '기존방식'
														THEN
															(CASE	WHEN ISNULL(B.소멸일자, '') = ''
																	THEN
																		A.소멸일자
																	ELSE
																		B.소멸일자
																	END)
														ELSE
															ISNULL(B.소멸일자, '')
														END)
											ELSE
												A.소멸일자
											END)

			-- 보험료 및 성적 반영 부분은 계약상태 변경 시 빈 값을 넣는 경우가 없으므로, "반영구분" 옵션을 무시함.
			,원보험료				= (CASE	WHEN @n계약상태반영여부 = '1'
											THEN
												H.원보험료
											ELSE
												A.원보험료
											END)

			,실보험료				= (CASE	WHEN @n계약상태반영여부 = '1'
											THEN
												H.실보험료
											ELSE
												A.실보험료
											END)

			,월납P					= (CASE	WHEN @n계약상태반영여부 = '1'
											THEN
												(CASE	납입주기	WHEN '월납'		THEN H.실보험료
																	WHEN '2월납'	THEN FLOOR(H.실보험료 / 2)
																	WHEN '3월납'	THEN FLOOR(H.실보험료 / 3)
																	WHEN '4월납'	THEN FLOOR(H.실보험료 / 4)
																	WHEN '6월납'	THEN FLOOR(H.실보험료 / 6)
																	WHEN '8월납'	THEN FLOOR(H.실보험료 / 8)
																	WHEN '36회납'	THEN FLOOR(H.실보험료 / 36)
																	WHEN '연납'		THEN FLOOR(H.실보험료 / 12)
																	WHEN '년납'		THEN FLOOR(H.실보험료 / 12)
																	WHEN '일시납'	THEN FLOOR(H.실보험료 / 100)
																	ELSE 0 END)
											ELSE
												A.월납P
											END)

			,월납환산P				= (CASE	WHEN @n계약상태반영여부 = '1'
											THEN
												H.월납환산P
											ELSE
												A.월납환산P
											END)

			,보험사환산P_1차년도	= (CASE	WHEN @n계약상태반영여부 = '1'
											THEN
												H.보험사환산P_1차년도
											ELSE
												A.보험사환산P_1차년도
											END)

			,보험사환산P_2차년도	= (CASE	WHEN @n계약상태반영여부 = '1'
											THEN
												H.보험사환산P_2차년도
											ELSE
												A.보험사환산P_2차년도
											END)

			,보험사환산P_3차년도	= (CASE	WHEN @n계약상태반영여부 = '1'
											THEN
												H.보험사환산P_3차년도
											ELSE
												A.보험사환산P_3차년도
											END)

			,환산P_1차년도				= (CASE	WHEN @n계약상태반영여부 = '1'
											THEN
												H.환산P_1차년도
											ELSE
												A.환산P_1차년도
											END)

			,환산P_2차년도				= (CASE	WHEN @n계약상태반영여부 = '1'
											THEN
												H.환산P_2차년도
											ELSE
												A.환산P_2차년도
											END)

			,환산P_3차년도				= (CASE	WHEN @n계약상태반영여부 = '1'
											THEN
												H.환산P_3차년도
											ELSE
												A.환산P_3차년도
											END)

			,MC_1차년도				= (CASE	WHEN @n계약상태반영여부 = '1'
											THEN
												H.MC_1차년도
											ELSE
												A.MC_1차년도
											END)

			,MC_2차년도				= (CASE	WHEN @n계약상태반영여부 = '1'
											THEN
												H.MC_2차년도
											ELSE
												A.MC_2차년도
											END)

			,MC_3차년도				= (CASE	WHEN @n계약상태반영여부 = '1'
											THEN
												H.MC_3차년도
											ELSE
												A.MC_3차년도
											END)

			/* 수정계약일자 UPDATE 처리 */
			-- 수정계약일자는 수정계약일자를 반영하기 위해 하는 작업이라고 보고, "반영구분" 옵션을 무시함.
			,수정계약일자			= (CASE	WHEN @n계약일자반영여부 = '1'
											THEN
												(CASE	WHEN ISNULL(B.계약일자, '') <> '' AND (A.계약일자 <> B.계약일자)
														THEN
															B.계약일자
														ELSE
															''
														END)
											ELSE
												A.계약일자
											END)
	
			/* 그 외 UPDATE 처리 */
			,모집사용인코드			= (CASE	WHEN @n모집인코드반영여부 = '1'
											THEN
												(CASE	WHEN @반영구분 = '기존방식'
														THEN
															(CASE	WHEN ISNULL(B.모집인사용인코드, '') = ''
																	THEN
																		A.모집사용인코드
																	ELSE
																		B.모집인사용인코드
																	END)
														ELSE
															ISNULL(B.모집인사용인코드, '')
														END)
											ELSE
												A.모집사용인코드
											END)

			,모집사원코드			= (CASE	WHEN @n모집인코드반영여부 = '1'
											THEN
												(CASE	WHEN @반영구분 = '기존방식'
														THEN
															(CASE	WHEN ISNULL(B.모집인사원코드, '') = ''
																	THEN
																		A.모집사원코드
																	ELSE
																		B.모집인사원코드
																	END)
														ELSE
															ISNULL(B.모집인사원코드, '')
														END)
											ELSE
												A.모집사원코드
											END)

			,수금사용인코드			= (CASE	WHEN @n수금인코드반영여부 = '1'
											THEN
												(CASE	WHEN @반영구분 = '기존방식'
														THEN
															(CASE	WHEN ISNULL(B.수금인사원코드, '') = ''
																	THEN
																		A.수금사용인코드
																	ELSE
																		B.수금인사용인코드
																	END)
														ELSE
															ISNULL(B.수금인사용인코드, '')
														END)
											ELSE
												A.수금사용인코드
											END)

			,수금사원코드			= (CASE	WHEN @n수금인코드반영여부 = '1'
											THEN
												(CASE	WHEN @반영구분 = '기존방식'
														THEN
															(CASE	WHEN ISNULL(B.수금인사원코드, '') = ''
																	THEN
																		A.수금사원코드
																	ELSE
																		B.수금인사원코드
																	END)
														ELSE
															ISNULL(B.수금인사원코드, '')
														END)
											ELSE
												A.수금사원코드
											END)

			,계약자명				= (CASE	WHEN @n계약자반영여부 = '1'
											THEN
												(CASE	WHEN @반영구분 = '기존방식'
														THEN
															(CASE	WHEN ISNULL(A.계약자명, '') = ''
																	THEN
																		B.계약자명
																	ELSE
																		(CASE	WHEN ISNULL(B.계약자명, '') <> '' AND CHARINDEX('*', B.계약자명) = 0
																				THEN
																					B.계약자명
																				ELSE
																					A.계약자명
																				END)
																	END)
														ELSE
															B.계약자명
														END)
											ELSE
												A.계약자명
											END)

			,주피보험자명			= (CASE	WHEN @n주피보험자반영여부 = '1'
											THEN
												(CASE	WHEN @반영구분 = '기존방식'
														THEN
															(CASE	WHEN ISNULL(A.주피보험자명, '') = ''
																	THEN
																		B.주피보험자
																	ELSE
																		(CASE	WHEN ISNULL(B.주피보험자, '') <> '' AND CHARINDEX('*', B.주피보험자) = 0
																				THEN
																					B.주피보험자
																				ELSE
																					A.주피보험자명
																				END)
																	END)
														ELSE
															B.주피보험자
														END)
											ELSE
												A.주피보험자명
											END)

			,상품명					= (CASE	WHEN @n상품명반영여부 = '1'
											THEN
												(CASE	WHEN @반영구분 = '기존방식'
														THEN
															(CASE	WHEN ISNULL(B.상품명, '') = ''
																	THEN
																		A.상품명
																	ELSE
																		B.상품명
																	END)
														ELSE
															ISNULL(B.상품명, '')
														END)
											ELSE
												A.상품명
											END)

			,납입주기				= (CASE	WHEN @n납입방법반영여부 = '1'
											THEN
												(CASE	WHEN @반영구분 = '기존방식'
														THEN
															(CASE	WHEN ISNULL(B.납입방법, '') = ''
																	THEN
																		A.납입주기
																	ELSE
																		B.납입방법
																	END)
													ELSE
														ISNULL(B.납입방법, '')
													END)
												ELSE
													A.납입주기
												END)

			,보험가입금액			= (CASE	WHEN @n보험가입금액반영여부 = '1'
											THEN
												(CASE	WHEN @반영구분 = '기존방식'
														THEN
															(CASE	WHEN ISNULL(B.보험가입금액, 0) <= 0
																	THEN
																		A.보험가입금액
																	ELSE
																		B.보험가입금액
																	END)
														ELSE
															ISNULL(B.보험가입금액, 0)
														END)
											ELSE
												A.보험가입금액
											END)

			,모바일계약여부			= (CASE	WHEN @n모바일계약반영여부 = '1'
											THEN
												(CASE	WHEN @반영구분 = '기존방식'
														THEN
															(CASE	WHEN ISNULL(B.모바일계약여부, '') = ''
																	THEN
																		A.모바일계약여부
																	ELSE
																		B.모바일계약여부
																	END)
														ELSE
															B.모바일계약여부
														END)
											ELSE
												A.모바일계약여부
											END)

			,수정사원코드	= @등록사원코드
			,수정일자		= GETDATE()
	FROM	계약마스터 AS A
	INNER JOIN
			#보유계약업로드 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	LEFT OUTER JOIN
			#보유계약_총집계성적 AS H
	ON		B.보험사코드 = H.보험사코드
	AND		B.증권번호 = H.증권번호


	-- 기존 보유계약과 매칭완료된 건은 계약반영여부를 'Y'로 처리
	UPDATE	A
	SET		계약반영여부 = 'Y'
	FROM	#보유계약업로드 AS A
	INNER JOIN
			계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호

	-- 보유계약이 없는 경우 사유 입력
	UPDATE	A
	SET		계약미반영사유 = '[보유계약 미존재]'
	FROM	#보유계약업로드 A
	WHERE	계약반영여부 = 'N'

	-- 계약반영여부와 미반영사유 업로드 테이블에 업데이트
	UPDATE	A
	SET		계약반영여부 = B.계약반영여부
			,계약미반영사유 = B.계약미반영사유
	FROM	계약_보유계약업로드 AS A
	INNER JOIN
			#보유계약업로드 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	WHERE	A.작업일자 = @작업일자

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END