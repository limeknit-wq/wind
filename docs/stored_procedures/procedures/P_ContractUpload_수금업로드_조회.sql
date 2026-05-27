-- =============================================
-- Author:		 
-- Edit date: 2020.01.03
-- Description:	수금업로드 조회

-- SELECT * FROM 계약_수금업로드 WHERE 보험사코드 = 'ISR108' AND 업적년월 = '201710' AND 증권번호 = '1259810110003'
-- EXEC P_ContractUpload_수금업로드_조회 '201612', 'ISR208'
-- EXEC P_ContractUpload_수금업로드_조회 '201801', 'ISR205'
-- EXEC P_ContractUpload_수금업로드_조회 '20200221', 'ISR203','',0
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_수금업로드_조회](
	 @수금반영일자		VARCHAR(8)	= ''
	,@보험사코드	    VARCHAR(15)	= ''
	,@증권번호		    VARCHAR(20)	= ''
	,@구분              int         = 0   -- 0:전체, 1:누락계약건만...
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
		@i		INT
		,@월차	INT

	SELECT @보험사코드	= ISNULL(@보험사코드, '')
	SELECT @증권번호	= ISNULL(@증권번호, '')

	if isnull(@구분,'') = '' set @구분 = 0

	CREATE TABLE #계약_수금업로드(
		체크					VARCHAR(1) 
		,보험사코드				VARCHAR(15)
		,보험사명				VARCHAR(50)
		,증권번호				VARCHAR(50)
		,납입회차				BIGINT			DEFAULT 0
		,반영후_납입회차		BIGINT			DEFAULT 0
		,수금번호				int
		,수금반영일자			VARCHAR(10)
		,증번다건				INT				DEFAULT 0
		,보유증번여부			VARCHAR(50)
		,계약일자				VARCHAR(10)
		,소멸일자				VARCHAR(10)
		,계약자명				VARCHAR(80)
		,주피보험자명			VARCHAR(80)
		,수금인사용인코드		VARCHAR(50)
		,수금인사원코드			VARCHAR(50)
		,수금인사원명			VARCHAR(50)
		,수금인본부명			VARCHAR(100)
		,수금인지점명			VARCHAR(100)
		,수금인팀명				VARCHAR(100)
		,현_수금인사용인코드	VARCHAR(50)
		,현_수금인사원코드		VARCHAR(50)
		,현_수금인사원명		VARCHAR(50)
		,현_수금인본부명		VARCHAR(100)
		,현_수금인지점명		VARCHAR(100)
		,현_수금인팀명			VARCHAR(100)
		,현_모집인사용인코드	VARCHAR(50)
		,현_모집인사원코드		VARCHAR(50)
		,현_모집인사원명		VARCHAR(50)
		,보험료					NUMERIC(18, 0)	DEFAULT 0
		,입금보험료				NUMERIC(18, 0)	DEFAULT 0
		,선수보험료				NUMERIC(18, 0)	DEFAULT 0
		,반영후_입금보험료		NUMERIC(18, 0)	DEFAULT 0
		,월납환산P				NUMERIC(18, 0)	DEFAULT 0
		,MC_1차년도				NUMERIC(18, 0)	DEFAULT 0
		,조정율					FLOAT			DEFAULT 1
		,최종월도				VARCHAR(6)
		,최종입금일				VARCHAR(8)
		,납입방법				VARCHAR(50)
		,반영후_납입방법		VARCHAR(10)
		,수금방법				VARCHAR(50)
		,이체일자				VARCHAR(10)
		,보종코드				VARCHAR(10)
		,상품명					VARCHAR(100)
		,원수사계약상태			VARCHAR(50)
		,반영후_계약상태		VARCHAR(50)
		,반영후_계약상세상태	VARCHAR(50)
		,이전최종월도			VARCHAR(6)
		,계약이관구분			VARCHAR(10)
		,월차					INT				DEFAULT 0
		,중복데이터여부			VARCHAR(1)		DEFAULT 'N'
		,실데이터				VARCHAR(1)
	)


	-- 데이터 집계
	INSERT INTO #계약_수금업로드(체크, 보험사코드, 증권번호, 납입회차, 수금번호
			,수금반영일자, 보험료, 입금보험료, 월납환산P, 최종월도, 최종입금일
			,계약일자, 소멸일자, 계약자명, 주피보험자명, 수금인사용인코드
			,납입방법, 수금방법, 이체일자, 상품명, 선수보험료, 원수사계약상태
			,월차, 실데이터)
	SELECT	'0'	AS 체크 
			,A.보험사코드
			,A.증권번호
			,A.납입회차
			,A.수금번호
			,A.수금반영일자
			,ISNULL(A.보험료, 0) AS 보험료
			,ISNULL(A.입금보험료, 0) AS 입금보험료
			,ISNULL(A.월납환산P, 0) AS 월납환산P

			-- 선수보험료가 있는 경우 입금된 선수보험료 대비만큼 최종월도를 강제 변경함
			,(CASE	WHEN ISNULL(A.선수보험료, 0) = 0
					THEN
						A.최종월도
					ELSE
						CONVERT(VARCHAR(6), DATEADD(MONTH, (A.선수보험료 / A.입금보험료), A.최종월도 + '01'), 112)
					END) AS 최종월도
			,(CASE WHEN ISNULL(A.최종입금일, '') = '' THEN LEFT(A.수금반영일자, 6) + '25' ELSE A.최종입금일 END) AS 최종입금일 -- 최종입금일이 없으면, 업적년월 + 25일
			,A.계약일자
			,A.소멸일자
			,A.계약자명
			,A.주피보험자명
			,A.수금인사용인
			,A.납입방법
			,A.수금방법
			,A.이체일자
			,A.상품명
			,A.선수보험료
			,A.원수사계약상태
			,0 AS 월차
			,'Y' AS 실데이터 
	FROM	계약_수금업로드 AS A(nolock)
	WHERE	A.수금반영일자 =  @수금반영일자
	AND		(CASE WHEN @보험사코드 = ''	THEN '1' ELSE A.보험사코드	END)
	=		(CASE WHEN @보험사코드 = ''	THEN '1' ELSE @보험사코드	END)
	AND		(CASE WHEN @증권번호 = ''	THEN '1' ELSE A.증권번호	END)
	=		(CASE WHEN @증권번호 = ''	THEN '1' ELSE @증권번호		END)
	/*AND		A.일련번호 = (
							SELECT	MAX(일련번호)
							FROM	계약_수금업로드(nolock)
							WHERE	수금반영일자 = A.수금반영일자
							AND		보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
							AND		납입회차 = A.납입회차
						)*/
	--and A.누락계약여부 >=  @구분 
	and A.계약반영여부 = (case when @구분 = 1 then 'N' else A.계약반영여부 end)  -- 1:누락건만,, 

	
	CREATE NONCLUSTERED INDEX idx_01 ON #계약_수금업로드(수금반영일자, 보험사코드, 증권번호, 납입회차, 수금번호);
   
    CREATE NONCLUSTERED INDEX idx_02 ON #계약_수금업로드([보험사코드],[수금인사용인코드]);

	-- 푸르덴셜생명은 선수보험료 데이터가 존재하면, 그에 맞게 예상 납입회차를 더하여 보여줌
	/*IF @보험사코드 = 'ISR121'
	BEGIN
		UPDATE	A
		SET		반영후_납입회차 = (CASE	WHEN ISNULL(A.선수보험료, 0) = 0
											THEN
												A.납입회차
											ELSE
												A.납입회차 + (A.선수보험료 / A.입금보험료)											
											END)
		FROM	#계약_수금업로드 AS A
	END

	-- 최종월도에 맞춰 납입회차 셋팅
	UPDATE	A
	SET		반영후_납입회차 = (CASE	WHEN ISNULL(이전최종납입회차 + DATEDIFF(MONTH, B.이전최종월도 + '01', 최종월도 + '01'), 0) = 0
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
				FROM	계약_수금마스터(nolock)
				WHERE	수금반영일자 <  @수금반영일자 
				  and 보험사코드 = @보험사코드
				  and isdate(최종월도+'01')=1 
				GROUP BY 보험사코드, 증권번호
			) AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	WHERE	A.납입방법 <> '일시납'
	 and    isdate(A.최종월도+'01')=1 
	 */
	/*
	-- 동양생명은 최종월도 기준으로 납입회차를 맞춤..
	IF @보험사코드 IN ('ISR103')
	BEGIN
		UPDATE	A
		SET		반영후_납입회차 = 이전최종납입회차 + DATEDIFF(MONTH, B.이전최종월도 + '01', 최종월도 + '01')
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

		UPDATE	A
		SET		반영후_납입회차 = 납입회차
		FROM	#계약_수금업로드 AS A
		WHERE	반영후_납입회차 = 0
	END
	-- 그 외 보험사들..
	ELSE
	BEGIN
		-- 푸르덴셜생명은 선수보험료 데이터가 존재하면, 그에 맞게 예상 납입회차를 더하여 보여줌
		IF @보험사코드 = 'ISR121'
		BEGIN
			UPDATE	A
			SET		반영후_납입회차 = (CASE	WHEN ISNULL(A.선수보험료, 0) = 0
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
	-- 비월납의 경우 납입회차가 다르게 오는 경우가 있음 [예) 교보생명]
	/*IF @보험사코드 <> 'ISR103'
	BEGIN
		UPDATE	A
		SET		반영후_납입회차 = (CASE	ISNULL(K.계약상태, A.납입방법)	WHEN '월납'		THEN 반영후_납입회차
																		WHEN '2월납'	THEN (반영후_납입회차 * 2)
																		WHEN '3월납'	THEN (반영후_납입회차 * 3)
																		WHEN '4월납'	THEN (반영후_납입회차 * 4)
																		WHEN '6월납'	THEN (반영후_납입회차 * 6)
																		WHEN '8월납'	THEN (반영후_납입회차 * 8)
																		WHEN '36회납'	THEN (반영후_납입회차 * 36)
																		WHEN '연납'		THEN (반영후_납입회차 * 12)
																		WHEN '년납'		THEN (반영후_납입회차 * 12)
																		ELSE 반영후_납입회차 END)
		FROM	#계약_수금업로드 AS A
		LEFT OUTER JOIN
				계약_계약상태값관리 AS K(nolock)
		ON		A.보험사코드 = K.보험사코드
		AND		A.납입방법 = K.원수사계약상태
		AND		K.구분 = '납방'
	END
	*/
	/* 1) 월납에 따른 반영후 납입회차 처리 부분 끝 */

	/* 2) 선납 처리 부분 시작 */
	-- 업로드한 데이터 중에 증번별로 이전 최종월도 데이터 구하기

	/*
	UPDATE	A
	SET		이전최종월도 = B.이전최종월도
			,월차 = DATEDIFF(MONTH, B.이전최종월도 + '01', 최종월도 + '01')
	FROM	#계약_수금업로드 AS A
	INNER JOIN
			(
				SELECT	MAX(최종월도) AS 이전최종월도
						,보험사코드
						,증권번호
				FROM	계약_수금업로드(nolock)
				WHERE	수금반영일자 <  @수금반영일자 
				  and   보험사코드 = @보험사코드
				  and   isdate(최종월도+'01')=1 
				GROUP BY 보험사코드, 증권번호
			) AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	WHERE	A.납입방법 <> '일시납'

	-- 집계한 자료 중에 최대 월차 조회
	SELECT	@월차 = MAX(월차)
	FROM	#계약_수금업로드

	SET		@i = 1

	-- 월납인 계약의 선납 건, 빠진 납입회차 만큼 데이터 생성
	WHILE @i < @월차
	BEGIN
		INSERT INTO #계약_수금업로드(체크, 수금반영일자, 보험사코드, 증권번호, 수금인사용인코드, 납입회차, 반영후_납입회차, 보험료, 입금보험료, 최종월도, 최종입금일, 납입방법
				,이전최종월도, 실데이터)
		SELECT	'0'	AS 체크
				,수금반영일자
				,보험사코드
				,증권번호
				,수금인사용인코드
				,납입회차 - @i AS 납입회차
				,반영후_납입회차 - @i AS 반영후_납입회차
				,보험료
				,입금보험료
				,CONVERT(VARCHAR(6), DATEADD(MONTH, -@i, CONVERT(DATE, 최종월도 + '01')), 112) AS 최종월도
				,최종입금일
				,납입방법
				,이전최종월도
				,'N' AS 실데이터
		FROM	#계약_수금업로드
		WHERE	월차 > @i
		SET @i = @i + 1
	END

	-- 중복 자료는 제거
	DELETE	TBL
	FROM	(
				SELECT	ROW_NUMBER() OVER (PARTITION BY 보험사코드, 증권번호, 반영후_납입회차 ORDER BY 증권번호, 반영후_납입회차) AS ROWNUM
				FROM	#계약_수금업로드
				WHERE	실데이터 = 'N'
			) AS TBL
	WHERE	TBL.ROWNUM > 1

	-- 업로드 생성 데이터에서 중복되는 것은 삭제
	DELETE	A
	FROM	#계약_수금업로드 AS A
	WHERE	실데이터 = 'N'
	AND		EXISTS (
						SELECT	'X'
						FROM	#계약_수금업로드
						WHERE	보험사코드 = A.보험사코드
						AND		증권번호 = A.증권번호
						AND		반영후_납입회차 = A.반영후_납입회차
						AND		실데이터 = 'Y'
					)

	-- 실제 수금이력에 중복되는 이력은 중복데이터로 표시하기 위해 UPDATE
	UPDATE	A
	SET		중복데이터여부 = 'Y'
	FROM	#계약_수금업로드 AS A
	WHERE	EXISTS (
						SELECT	'X'
						FROM	계약_수금마스터
						WHERE	보험사코드 = A.보험사코드
						AND		증권번호 = A.증권번호
						AND		납입회차 = A.반영후_납입회차
					)

					*/
	/* 2) 선납 처리 부분 끝 */

	/* 3) 월납에 따른 반영후 입금보험료 처리 부분 시작 */
	/*UPDATE	A
	SET		반영후_입금보험료 = (CASE	ISNULL(K.계약상태, A.납입방법)	WHEN '월납'		THEN 입금보험료
																		WHEN '2월납'	THEN FLOOR(입금보험료 / 2)
																		WHEN '3월납'	THEN FLOOR(입금보험료 / 3)
																		WHEN '4월납'	THEN FLOOR(입금보험료 / 4)
																		WHEN '6월납'	THEN FLOOR(입금보험료 / 6)
																		WHEN '8월납'	THEN FLOOR(입금보험료 / 8)
																		WHEN '36회납'	THEN FLOOR(입금보험료 / 36)
																		WHEN '연납'		THEN FLOOR(입금보험료 / 12)
																		WHEN '년납'		THEN FLOOR(입금보험료 / 12)
																		ELSE 입금보험료 END)
	FROM	#계약_수금업로드 AS A
	LEFT OUTER JOIN
			계약_계약상태값관리 AS K(nolock)
	ON		A.보험사코드 = K.보험사코드
	AND		A.납입방법 = K.원수사계약상태
	AND		K.구분 = '납방'
	*/
	/* 3) 월납에 따른 반영후 입금보험료 처리 부분 끝 */

	-- 수금사원정보 UPDATE
	UPDATE	A
	SET		수금인사원코드	= B.사원코드
			,수금인사원명	= E.사원명
			,수금인본부명	= E.본부명
			,수금인지점명	= E.지점명
			,수금인팀명		= E.팀명
	FROM	#계약_수금업로드 AS A
	INNER JOIN
			사원_사용인코드 AS B(nolock)
	ON		A.보험사코드 = B.보험사코드
	AND		A.수금인사용인코드 = B.사용인코드
	INNER JOIN
			사원마스터V AS E
	ON		B.사원코드 = E.사원코드

	-- 보유계약 정보 UPDATE
	UPDATE	A
	SET		계약일자				= G.계약일자
			,소멸일자				= G.소멸일자
			,계약자명				= G.계약자명
			,주피보험자명			= G.주피보험자명
			,월납환산P				= G.보험사환산P_1차년도
			,MC_1차년도				= G.MC_1차년도
			,조정율					= G.조정율
			,반영후_납입방법		= G.납입주기
			,수금방법				= G.수금방법
			,이체일자				= G.이체일자
			,보종코드				= G.보종코드
			,상품명					= G.상품명
			,반영후_계약상태		= G.계약상태
			,반영후_계약상세상태	= G.계약상세상태
	FROM	#계약_수금업로드 AS A
	INNER JOIN
			계약마스터 AS G (nolock)
	ON		A.보험사코드 = G.보험사코드
	AND		A.증권번호 = G.증권번호

	-- 보유계약의 모집인, 수금인 정보 가져와서 UPDATE
	/*UPDATE	A
	SET		현_수금인사용인코드		= G.수금사용인코드
			,현_수금인사원코드		= G.수금사원코드
			,현_수금인사원명		= G.수금_사원명
			,현_수금인본부명		= G.수금_본부명
			,현_수금인지점명		= G.수금_지점명
			,현_수금인팀명			= G.수금_팀명
			,현_모집인사용인코드	= G.모집사용인코드
			,현_모집인사원코드		= G.모집사원코드
			,현_모집인사원명		= G.모집_사원명
	FROM	#계약_수금업로드 AS A
	INNER JOIN
			계약마스터V AS G(nolock)
	ON		A.보험사코드 = G.보험사코드
	AND		A.증권번호 = G.증권번호
	*/
	-- 월차 계산
	/*UPDATE	A
	SET		월차 = (CASE WHEN 실데이터 = 'N' THEN DATEDIFF(MONTH, A.이전최종월도 + '01', A.최종월도 + '01') ELSE 월차 END)
	FROM	#계약_수금업로드 AS A
	 */

	-- 보유증번여부 항목에 조건에 따라 계약에 대한 정보 UPDATE
	/*UPDATE	A
	SET		보유증번여부 = ( CASE	WHEN ISNULL(G.증권번호, '') = ''
									THEN
									'증번없음'
									ELSE
							     	(CASE WHEN 수금인사원코드 <> 현_수금인사원코드 THEN '수금인정보상이' ELSE '' END) 
							 END)
	FROM	#계약_수금업로드 AS A
	LEFT OUTER JOIN
			계약마스터 AS G(nolock)
	ON		A.보험사코드 = G.보험사코드
	AND		A.증권번호 = G.증권번호
	*/
	/* 업로드된 데이터가 보유계약이 없는 경우만 정보 UPDATE 처리 부분 시작 */
	-- 보종코드 UPDATE
	UPDATE	A
	SET		보종코드 = ISNULL(P2.보종코드, '없음')
	FROM	#계약_수금업로드 AS A
	LEFT OUTER JOIN
			상품보종마스터 AS P2(nolock)
	ON		A.보험사코드 = P2.보험사코드
	AND		REPLACE(REPLACE(RTRIM(LTRIM(P2.상품명)), ' ', ''), ',', '') = REPLACE(REPLACE(RTRIM(LTRIM(A.상품명)), ' ', ''), ',', '')
	AND     ISNULL(P2.보종코드, '') NOT IN ('없음', '')
	WHERE	ISNULL(A.보유증번여부, '') NOT IN ('', '수금인정보상이')

	-- 조정율 UPDATE
	/*UPDATE	A
	SET		조정율 = B.조정율
	FROM	#계약_수금업로드 AS A
	INNER JOIN
			FAV5_ISRBOJONG_KRATE AS B(nolock)
	ON		A.보험사코드 = B.보험사코드
	AND		A.보종코드 = B.보종코드
	AND		LEFT(A.계약일자, 6) BETWEEN B.적용년월시작 AND B.적용년월종료
	WHERE	ISNULL(A.보유증번여부, '') NOT IN ('', '수금인정보상이')
	*/
	-- MC1차년도 UPDATE
	/*UPDATE	A
	SET		MC_1차년도 = (월납환산P * 조정율)
	FROM	#계약_수금업로드 AS A
	WHERE	ISNULL(A.보유증번여부, '') NOT IN ('', '수금인정보상이')
	*/
	-- 계약상태, 계약상세상태 UPDATE
	/*UPDATE	A
	SET		반영후_납입방법 = (CASE WHEN ISNULL(K.계약상태, '') = '' THEN 납입방법 ELSE K.계약상태 END)
			,반영후_계약상태 = (CASE WHEN ISNULL(K2.계약상태, '') = '' THEN A.원수사계약상태 ELSE K2.계약상태 END)
			,반영후_계약상세상태 = (CASE WHEN ISNULL(K2.계약상세, '') = '' THEN '' ELSE K2.계약상세 END)
	FROM	#계약_수금업로드 AS A
	LEFT OUTER JOIN
			계약_계약상태값관리 AS K(nolock)
	ON		A.보험사코드 = K.보험사코드
	AND		A.납입방법 = K.원수사계약상태
	AND		K.구분 = '납방'
	LEFT OUTER JOIN
			계약_계약상태값관리 AS K2(nolock)
	ON		A.보험사코드 = K2.보험사코드
	AND		A.원수사계약상태 = K2.원수사계약상태
	AND		K.구분 = '계약'
	INNER JOIN SY_HRCODE C ON C.CL_CODE = 'IS139' AND K2.계약상태 = C.CD_CODE AND C.YN_USE = 'T'
	WHERE	ISNULL(A.보유증번여부, '') NOT IN ('', '수금인정보상이')
	*/
	/* 업로드된 데이터가 보유계약이 없는 경우만 정보 UPDATE 처리 부분 끝 */

	-- 같은 업적년월, 보험사, 증권번호, 납입회차 갯수 카운트 UPDATE
	/*UPDATE	A
	SET		증번다건 = (SELECT COUNT(*) FROM 계약_수금업로드(nolock)
	                WHERE 수금반영일자 = A.수금반영일자 AND 보험사코드 = A.보험사코드 AND 증권번호 = A.증권번호 AND 납입회차 = A.납입회차)
	FROM	#계약_수금업로드 AS A
	WHERE	실데이터 = 'Y'
	*/
	-- 결과 리스트 출력
	SELECT	체크
			,수금반영일자
			,보험사코드
			,dbo.UFN_GET_NMCODE('IS01', A.보험사코드) AS 보험사명
			,증권번호
			,납입회차
			,반영후_납입회차 -- 수금 최종 반영 시 반영될 납입회차
			,수금번호 
			,증번다건
			,보유증번여부
			,계약일자
			,소멸일자
			,계약자명
			,주피보험자명
			,수금인본부명
			,수금인지점명
			,수금인팀명
			,수금인사용인코드
			,수금인사원코드
			,수금인사원명
			,현_수금인본부명
			,현_수금인지점명
			,현_수금인팀명
			,현_수금인사용인코드
			,현_수금인사원코드
			,현_수금인사원명
			,현_모집인사용인코드
			,현_모집인사원코드
			,현_모집인사원명
			,보험료
			,입금보험료
			,반영후_입금보험료 -- 수금 최종 반영 시 반영될 입금보험료
			,선수보험료
			,월납환산P
			,MC_1차년도
			,조정율
			,최종월도
			,최종입금일
			,납입방법
			,반영후_납입방법 -- 수금 최종 반영 시 반영될 납입방법
			,수금방법
			,이체일자
			,보종코드
			,상품명
			,원수사계약상태
			,반영후_계약상태 -- 수금 최종 반영 시 반영될 계약상태
			,dbo.UFN_GET_NMCODE('IS139', A.반영후_계약상태) AS 반영후_계약상태명
			,반영후_계약상세상태 -- 수금 최종 반영 시 반영될 계약상세상태
			,dbo.UFN_GET_NMCODE('IS139_' + A.반영후_계약상태, A.반영후_계약상세상태) AS 반영후_계약상세상태명
			,이전최종월도
			,월차
			,실데이터
			,중복데이터여부
			,계약이관구분
	FROM	#계약_수금업로드 AS A
	ORDER BY 보유증번여부 DESC, 증권번호, 납입회차 DESC

	DROP TABLE #계약_수금업로드;

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END