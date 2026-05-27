
-- =============================================
-- Author:		오종민
-- Create date: 2019.04.05
-- Description:	성적 및 유지율 계산

-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201906', 'ISR101', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201906', 'ISR107', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201906', 'ISR103', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201906', 'ISR108', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201906', 'ISR106', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201906', 'ISR121', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201907', 'ISR112', ''

-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201905', 'ISR101', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201905', 'ISR107', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201905', 'ISR103', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201905', 'ISR108', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201905', 'ISR106', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201905', 'ISR121', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201905', 'ISR112', ''

-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201904', 'ISR101', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201904', 'ISR107', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201904', 'ISR103', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201904', 'ISR108', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201904', 'ISR106', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201904', 'ISR121', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201904', 'ISR112', ''

-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201903', 'ISR101', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201903', 'ISR107', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201903', 'ISR103', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201903', 'ISR108', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201903', 'ISR106', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201903', 'ISR121', ''
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', '201903', 'ISR112', ''

-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'S', '201902', 'ISR103', '000377'
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'S', '201902', 'ISR103', '000465'
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'S', '201902', 'ISR103', '000060'
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'S', '201902', 'ISR108', '000017'
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'S', '201902', 'ISR112', '000346'
-- EXEC P_ScoreKeepRatePer_성적및유지율_집계 'S', '201905', 'ISR112', '000346'

/*
	산출년월 201905일 때..
	
	신계약, 보험료, 환산P, MC등은 2019년 04월 기준 계약이 집계 대상이 됨.. (신계약, MC등 집계 기준)
	환수성적은 2019년 05월까지 마감한 계약상태가 기준이 됨..
*/
-- =============================================
CREATE PROCEDURE [dbo].[P_ScoreKeepRatePer_성적및유지율_집계](
	@작업구분		VARCHAR(10)	= '' -- I : 데이터 생성, S : 검증용 조회
	,@산출년월		VARCHAR(6)	= ''
	,@보험사코드	VARCHAR(10)	= ''
	,@사원코드		VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
		@산출전년월		VARCHAR(6)	= ''
		,@산출후년월	VARCHAR(6)	= ''
		,@마감아이디    int = 0


	-- 기존 인트라 기준으로 맞추기 위해 @산출년월 - 1
	SET	@산출년월	= CONVERT(VARCHAR(6), DATEADD(MONTH, -1, @산출년월 + '01'), 112)

	SET	@산출전년월	= (CASE WHEN @산출년월 = '' THEN '' ELSE CONVERT(VARCHAR(6), DATEADD(MONTH, -1, CONVERT(DATE, @산출년월 + '01')), 112) END)
	SET @산출후년월	= CONVERT(VARCHAR(6), DATEADD(MONTH, 1, @산출년월 + '01'), 112)

    --계약마감테이블 참조
	-------------------------------------------------------------------//시작	 
	SELECT @마감아이디 = isnull((CASE WHEN 계약마감 = 'Y' THEN 마감아이디 ELSE 0 END),0)
	  FROM 마감마스터
	 WHERE 업적년월 = @산출년월
	-------------------------------------------------------------------//끝

	CREATE TABLE #유지율(
		산출년월					VARCHAR(6)
		,보험사코드					VARCHAR(10)
		,사원코드					VARCHAR(10)

		,신계약건수					FLOAT			DEFAULT 0
		,보험료						NUMERIC(18, 0)	DEFAULT 0
		,초회환산P					NUMERIC(18, 0)	DEFAULT 0
		,보험사성적					NUMERIC(18, 0)	DEFAULT 0
		,MC							NUMERIC(18, 0)	DEFAULT 0
		,본인계약MC					NUMERIC(18, 0)	DEFAULT 0
		,계약월_본인계약MC			NUMERIC(18, 0)	DEFAULT 0
		,부활성적					NUMERIC(18, 0)	DEFAULT 0
		,본인계약부활성적			NUMERIC(18, 0)	DEFAULT 0
		,NMC						NUMERIC(18, 0)	DEFAULT 0
		,본인계약제외NMC			NUMERIC(18, 0)	DEFAULT 0
		,성적이월NMC				NUMERIC(18, 0)	DEFAULT 0
		,본인계약NMC				NUMERIC(18, 0)	DEFAULT 0
		,마감후청약철회성적			NUMERIC(18, 0)	DEFAULT 0
		,환수성적					NUMERIC(18, 0)	DEFAULT 0
		,본인계약제외환수성적		NUMERIC(18, 0)	DEFAULT 0
		,본인계약환수성적			NUMERIC(18, 0)	DEFAULT 0
		,자동차						NUMERIC(18, 0)	DEFAULT 0
		,일반						NUMERIC(18, 0)	DEFAULT 0

		,전월NMC					NUMERIC(18, 0)	DEFAULT 0
		,전월본인계약제외NMC		NUMERIC(18, 0)	DEFAULT 0
		,전월본인계약NMC			NUMERIC(18, 0)	DEFAULT 0
		,전월환수성적				NUMERIC(18, 0)	DEFAULT 0
		,전월본인계약환수성적		NUMERIC(18, 0)	DEFAULT 0
		,전월본인계약제외환수성적	NUMERIC(18, 0)	DEFAULT 0

		,응당6모집					NUMERIC(18, 0)	DEFAULT 0
		,응당6유지					NUMERIC(18, 0)	DEFAULT 0
		,응당6유지율				NUMERIC(18, 1)	DEFAULT 0.0
		,확정13모집					NUMERIC(18, 0)	DEFAULT 0
		,확정13유지					NUMERIC(18, 0)	DEFAULT 0
		,확정13유지율				NUMERIC(18, 1)	DEFAULT 0.0
		,확정25모집					NUMERIC(18, 0)	DEFAULT 0
		,확정25유지					NUMERIC(18, 0)	DEFAULT 0
		,확정25유지율				NUMERIC(18, 1)	DEFAULT 0.0
		,모집13						NUMERIC(18, 0)	DEFAULT 0
		,유지13						NUMERIC(18, 0)	DEFAULT 0
		,유지율13					NUMERIC(18, 1)	DEFAULT 0.0
		,모집25						NUMERIC(18, 0)	DEFAULT 0
		,유지25						NUMERIC(18, 0)	DEFAULT 0
		,유지율25					NUMERIC(18, 1)	DEFAULT 0.0
		,모집37						NUMERIC(18, 0)	DEFAULT 0
		,유지37						NUMERIC(18, 0)	DEFAULT 0
		,유지율37					NUMERIC(18, 1)	DEFAULT 0.0
		,모집49						NUMERIC(18, 0)	DEFAULT 0
		,유지49						NUMERIC(18, 0)	DEFAULT 0
		,유지율49					NUMERIC(18, 1)	DEFAULT 0.0
		,모집61						NUMERIC(18, 0)	DEFAULT 0
		,유지61						NUMERIC(18, 0)	DEFAULT 0
		,유지율61					NUMERIC(18, 1)	DEFAULT 0.0
	)

	IF @작업구분 = 'I'
	BEGIN
		-- 해당 산출년월 집계 내역 삭제
		DELETE	A
		FROM	계약_유지율_보험사별 AS A
		WHERE	산출년월 = @산출년월
		AND		(CASE WHEN @보험사코드 = '' THEN '1' ELSE 보험사코드 END)
		=		(CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END)
		--AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE 사원코드 END)
		--=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)

		-- 매트 확정 유지율 자료 등록..., 
		-- 1. 기자료 삭제
		delete from  계약_유지율_보험사항목별 where 산출년월 = @산출년월 and 보험사코드 = 'ISR112' and   유지율구분 like '확정%'
		-- 2. 신규등록, 메트것만...받은거..2~25회 확정분.
		 insert into 계약_유지율_보험사항목별(산출년월, 사원코드, 보험사코드, 유지율구분, 모집고, 유지고, 유지율)
		  select 산출년월, 사원코드,'ISR112' as 보험사코드, 유지율구분, 모집고, 유지고, 유지율
		   from Interface_계약_유지율_보험사항목별 where 산출년월 = @산출년월
	END

	-- 1. 유지율 데이터 산출(모집고, 유지고를 구하기 위함)
	SELECT	산출년월, 사원코드, 보험사코드, 유지율구분, 모집고, 유지고, 유지율
	INTO	#계약_유지율_보험사항목별
	FROM	계약_유지율_보험사항목별
	WHERE	산출년월 BETWEEN @산출전년월 AND @산출년월
	AND		보험사코드 = @보험사코드

	-- 2. 사원 기초 데이터 생성
	INSERT INTO #유지율(산출년월, 보험사코드, 사원코드)
	SELECT	@산출년월, B.CD_CODE AS 보험사코드, A.사원코드
	FROM	사원마스터 AS A
	INNER JOIN
			SY_HRCODE AS B
	ON		1 = 1
	AND		B.CL_CODE = 'IS01'
	AND		B.YN_USE = 'T'
	AND		(B.CD_CODE LIKE 'ISR1%' OR B.CD_CODE LIKE 'ISR2%')   --생보/손보 모두 포함
	WHERE	A.사원코드 <> 'ADMIN'
	AND		(CASE WHEN @보험사코드 = '' THEN '1' ELSE B.CD_CODE END)
	=		(CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END)
	--AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
	--=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)


	/*
		3. 계약 관련 집계
	*/
	-- 1) 신계약 건수 집계
	/*
		계약월 = 산출월
		보종 : 자차, 일반 제외한 모든 보종의 계약
		계약상태 : 청약철회를 제외한 모든 계약상태인 계약
	*/
	UPDATE	A
	SET		신계약건수 = ISNULL((	
									SELECT	COUNT(*)
									FROM	수수료공유자 AS SH
									INNER JOIN
											계약마스터 AS G
									ON		SH.보험사코드 = G.보험사코드
									AND		SH.증권번호 = G.증권번호
									AND		LEFT(G.계약일자, 6) = @산출년월
									AND		G.보종코드 NOT IN ('자차', '일반')
									AND		ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
									INNER JOIN
											계약상태이력 AS H
									ON		G.보험사코드 = H.보험사코드
									AND		G.증권번호 = H.증권번호
									AND		@산출후년월 BETWEEN LEFT(H.시작일자, 6) AND LEFT(H.종료일자, 6)
									--AND		H.계약상태  <> 'C02'  --청약철회(C02)
									  -- 익월 15일 정산마감반영분까지만 적용  
									  -- 추가 2019.07.30 kic , 매트청약철회건 반영때문에 추가
									AND    not ( H.계약상태 IN ('C02','C04') and H.시작일자 <=  case when H.보험사코드 ='ISR112' then @산출후년월+'16' else H.시작일자 end ) 
									AND		H.일련번호 = (
															SELECT	MAX(A.일련번호)
															FROM	계약상태이력 AS A
															WHERE	A.보험사코드 = H.보험사코드
															AND		A.증권번호 = H.증권번호
															AND		@산출후년월 BETWEEN LEFT(A.시작일자, 6) AND LEFT(A.종료일자, 6)
														)
									WHERE	SH.보험사코드 = A.보험사코드
									AND		SH.사원코드 = A.사원코드
								), 0)
	FROM	#유지율 AS A

	-- 2) 보험료 및 MC 집계
	/*
		계약월 = 산출월
		보종 : 자차, 일반 제외한 모든 보종의 계약
		계약상태 : 해지, 실효, 해약, 대체계약, 마감후철회, 감액을 제외한 모든 계약상태인 계약
	*/
	UPDATE	A
	SET		보험료 = B.보험료
			,초회환산P = B.초회환산P
			,보험사성적 = B.보험사성적
			,MC = B.MC
			,본인계약MC = B.본인계약MC
	FROM	#유지율 AS A
	INNER JOIN
			(
				SELECT	SH.보험사코드
						,SH.사원코드
						,SUM(FLOOR(H.납입보험료 * (SH.공유율 / 100))) AS 보험료
						,SUM(FLOOR((CASE	G.납입주기	WHEN '월납'		THEN H.납입보험료
														WHEN '2월납'	THEN FLOOR(H.납입보험료 / 2)
														WHEN '3월납'	THEN FLOOR(H.납입보험료 / 3)
														WHEN '4월납'	THEN FLOOR(H.납입보험료 / 4)
														WHEN '6월납'	THEN FLOOR(H.납입보험료 / 6)
														WHEN '8월납'	THEN FLOOR(H.납입보험료 / 8)
														WHEN '36회납'	THEN FLOOR(H.납입보험료 / 36)
														WHEN '연납'		THEN FLOOR(H.납입보험료 / 12)
														WHEN '년납'		THEN FLOOR(H.납입보험료 / 12)
														WHEN '일시납'	THEN FLOOR(H.납입보험료 / 100)
												ELSE 0 END) * (SH.공유율 / 100))) AS 초회환산P
						,SUM(H.MC_1차년도) AS 보험사성적
						--,SUM(FLOOR(B.MC_1차년도 * (SH.공유율 / 100))) AS 보험사성적
						,SUM(FLOOR(H.MC_1차년도 * (SH.공유율 / 100))) AS MC
						,SUM(FLOOR((CASE WHEN G.본인계약정보 = 1 THEN H.MC_1차년도 * (SH.공유율 / 100) ELSE 0 END))) AS 본인계약MC
				FROM	수수료공유자 AS SH
				INNER JOIN
						계약마스터 AS G
				ON		SH.보험사코드 = G.보험사코드
				AND		SH.증권번호 = G.증권번호
				AND		LEFT(G.계약일자, 6) = @산출년월
				AND		G.보종코드 NOT IN ('자차', '일반')
				AND		ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
				INNER JOIN
						계약상태이력 AS H
				ON		G.보험사코드 = H.보험사코드
				AND		G.증권번호 = H.증권번호
				AND		H.계약상태 NOT IN ('C05', 'C07', 'C08', 'C11', 'C12')
				-- 추가 2019.07.30 kic , 매트청약철회건 반영때문에 추가
				  AND  not  ( H.계약상태  = case when H.보험사코드 = 'ISR112' then 'C02' else '' end
				                 and H.시작일자 >= case when H.보험사코드 = 'ISR112' then @산출후년월+'16' else H.시작일자 end) 
				AND		H.계약상세상태 <> '004'
				WHERE	(CASE WHEN @보험사코드 = '' THEN '1' ELSE SH.보험사코드 END)
				=		(CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END)
				--AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE SH.사원코드 END)
				--=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)				
				GROUP BY SH.보험사코드, SH.사원코드
			) AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.사원코드 = B.사원코드

	-- 3) 자동차 보험료 집계
	UPDATE	A
	SET		자동차 = B.납입보험료
	FROM	#유지율 AS A
	INNER JOIN
			(
				SELECT	SH.보험사코드, SH.사원코드
						,SUM(H.납입보험료 * (SH.공유율 / 100)) AS 납입보험료
				FROM	수수료공유자 AS SH
				INNER JOIN
						계약마스터 AS G
				ON		SH.보험사코드 = G.보험사코드
				AND		SH.증권번호 = G.증권번호
				AND		LEFT(G.계약일자, 6) = @산출년월
				AND		G.보종코드 = '자차'
				AND		ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
				INNER JOIN
						계약상태이력 AS H
				ON		G.보험사코드 = H.보험사코드
				AND		G.증권번호 = H.증권번호
				AND		H.계약상태 NOT IN ('C05','C08','C12')
				AND		H.계약상세상태 <> '004'
				WHERE	(CASE WHEN @보험사코드 = '' THEN '1' ELSE SH.보험사코드 END)
				=		(CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END)
				--AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE SH.사원코드 END)
				--=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
				GROUP BY SH.보험사코드, SH.사원코드
			) AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.사원코드 = B.사원코드

	-- 4) 일반 보험료 집계
	UPDATE	A
	SET		일반 = B.납입보험료
	FROM	#유지율 AS A
	INNER JOIN
			(
				SELECT	SH.보험사코드, SH.사원코드
						,SUM(H.납입보험료 * (SH.공유율 / 100)) AS 납입보험료
				FROM	수수료공유자 AS SH
				INNER JOIN
						계약마스터 AS G
				ON		SH.보험사코드 = G.보험사코드
				AND		SH.증권번호 = G.증권번호
				AND		LEFT(G.계약일자, 6) = @산출년월
				AND		G.보종코드 = '일반'
				AND		ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
				INNER JOIN
						계약상태이력 AS H
				ON		G.보험사코드 = H.보험사코드
				AND		G.증권번호 = H.증권번호
				AND		H.계약상태 NOT IN ('C05','C08','C12')
				AND		H.계약상세상태 <> '004'
				WHERE	(CASE WHEN @보험사코드 = '' THEN '1' ELSE SH.보험사코드 END)
				=		(CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END)
				--AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE SH.사원코드 END)
				--=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
				GROUP BY SH.보험사코드, SH.사원코드
			) AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.사원코드 = B.사원코드


	/*******************************************************************************
		4. 성적 관련 집계 (시작)
	********************************************************************************/
	-- 1) 환수성적용 데이터 집계
	---------------------------------------------------------------------------//시작
	--변경 소스
	-- 동양생명(ISR103) : 환수성적 기준일자 14일자 조정(14일날 성적변경된 증번(114446569) ->2009.06.14일자 변경건 환수성적 반영)
	-- 삼성생명(ISR108) : 환수성적 기준일자 14일자 조정(14일날 성적변경된 증번(00041000003922214) ->2009.06.14일자 변경건 환수성적 반영)
	-- 미래에셋생명(ISR106) : 환수성적 기준일자 15일자 조정(14일날 성적변경된 증번(8004441017,8004441063) -> 2009.06.14일자 변경건 환수성적 미반영)
	-- 메트라이프  (ISR112) : 환수성적 기준일자 15일자 조정(14일날 성적변경된 증번(0012624122,...)        -> 2009.06.14일자 변경건 환수성적 미반영)

	-- 변경소스 : 과거 인트라에서 변경일자와  스마트시스템에서 변경일자 상이함.
	--           따라서, 스마트 시스템에서는 청약철회(C02),반송(C04)건에 대해서 15일까지는 환수성적 미반영,  16일 이후부터는 환수성적 반영
	SELECT	H.보험사코드
			,H.증권번호
			,H.MC_1차년도
			+ (
			   CASE	WHEN H.계약상태 = 'C02'   
					THEN (CASE WHEN (H.보험사코드 NOT IN ('ISR112')) AND (LEFT(H.시작일자,6) <> LEFT(B.계약일자,6) AND RIGHT(H.시작일자,2) >= '16') THEN 0							   
							   ELSE ISNULL((SELECT MC_1차년도 FROM 계약상태이력 
							                 WHERE 보험사코드 = H.보험사코드 AND 증권번호 = H.증권번호 
											  AND 회차 = 1 AND 계약상태 = 'C01' AND 계약상세상태 = '001'), 0)
							   END)
					ELSE
					    (CASE WHEN H.계약상태 = 'C08'  --해약
						      THEN (CASE WHEN (H.보험사코드 = 'ISR121' AND B.납입주기 = '일시납') AND (LEFT(H.시작일자,6) <> LEFT(B.계약일자,6) AND RIGHT(H.시작일자,2) >= '15') 
							             THEN ISNULL((SELECT MC_1차년도 FROM 계약상태이력 
							                           WHERE 보험사코드 = H.보험사코드 AND 증권번호 = H.증권번호 
											             AND 회차 = 1 AND 계약상태 = 'C01' AND 계약상세상태 = '001'), 0)
                                         ELSE 0
										 END)
						      ELSE 0
							  END)
					END) AS MC_1차년도
	INTO	#환수성적
	FROM	계약상태이력 AS H
	        INNER JOIN 계약마스터 AS B ON H.증권번호 = B.증권번호 AND H.보험사코드 = B.보험사코드
			                             AND ISNULL(B.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
										 AND B.계약일자 >= '20160601'  --※ MFS 시작일 이후 계약건부터 적용(※2019.08.26 백성흠)
	AND		(H.계약상태 IN ('C02', 'C05', 'C07', 'C08', 'C11') OR H.계약상세상태 = '002')
	WHERE	(CASE WHEN @보험사코드 = '' THEN '1' ELSE H.보험사코드 END)
	=		(CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END)
	AND		H.회차 < 25
	AND     H.마감아이디 = @마감아이디	

	--반송(C04) 추가 : 메트라이프(ISR112) 어떻게 될지 몰라서 해당 로직 추가함(※2019.08.20 백성흠)
	INSERT #환수성적(보험사코드,증권번호,MC_1차년도)
	SELECT	H.보험사코드
			,H.증권번호
			,H.MC_1차년도
			+ (
			   CASE WHEN (LEFT(H.시작일자,6) <> LEFT(B.계약일자,6) AND RIGHT(H.시작일자,2) >= '16') 
			        THEN 0					           
				    ELSE ISNULL((SELECT MC_1차년도 FROM 계약상태이력 
							      WHERE 보험사코드 = H.보험사코드 AND 증권번호 = H.증권번호 
								    AND 회차 = 1 AND 계약상태 = 'C01' AND 계약상세상태 = '001'), 0)
					END) AS MC_1차년도
	FROM	계약상태이력 AS H
	        INNER JOIN 계약마스터 AS B ON H.증권번호 = B.증권번호 AND H.보험사코드 = B.보험사코드
			                             AND ISNULL(B.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
										 AND B.계약일자 >= '20160601'  --※ MFS 시작일 이후 계약건부터 적용(※2019.08.26 백성흠)
	AND		(H.계약상태 = 'C04')
	WHERE	(CASE WHEN @보험사코드 = '' THEN '1' ELSE H.보험사코드 END)
	=		(CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END)
	AND     H.보험사코드 <> 'ISR112'  --메트라이프 제외
	AND		H.회차 < 25
	AND     H.마감아이디 = @마감아이디
	---------------------------------------------------------------------------//끝
	 

	-- 2) 환수성적 집계
	UPDATE	A
	SET		환수성적 = B.환수성적
	FROM	#유지율 AS A
	INNER JOIN
			(
				SELECT	SH.보험사코드
						,SH.사원코드
						,CONVERT(NUMERIC(18, 0), FLOOR(SUM(H.MC_1차년도 * (SH.공유율 / 100)))) AS 환수성적
				FROM	수수료공유자 AS SH
				INNER JOIN
						계약마스터 AS G
				ON		SH.보험사코드 = G.보험사코드
				AND		SH.증권번호 = G.증권번호
				AND		ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
				INNER JOIN
						#환수성적 AS H
				ON		G.보험사코드 = H.보험사코드
				AND		G.증권번호 = H.증권번호
				WHERE	(CASE WHEN @보험사코드 = '' THEN '1' ELSE SH.보험사코드 END)
				=		(CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END)
				--AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE SH.사원코드 END)
				--=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
				GROUP BY SH.보험사코드, SH.사원코드
			) AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.사원코드 = B.사원코드

	-- 3) 본인계약환수성적 집계
	UPDATE	A
	SET		본인계약환수성적 = B.본인계약환수성적
	FROM	#유지율 AS A
	INNER JOIN
			(
				SELECT	SH.보험사코드
						,SH.사원코드
						,CONVERT(NUMERIC(18, 0), FLOOR(SUM(B.MC_1차년도 * (SH.공유율 / 100)))) AS 본인계약환수성적
				FROM	수수료공유자 AS SH
				INNER JOIN
						계약마스터 AS G
				ON		SH.보험사코드 = G.보험사코드
				AND		SH.증권번호 = G.증권번호
				AND		G.본인계약정보 = 1
				AND		ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
				INNER JOIN
						#환수성적 AS B
				ON		G.보험사코드 = B.보험사코드
				AND		G.증권번호 = B.증권번호
				WHERE	(CASE WHEN @보험사코드 = '' THEN '1' ELSE SH.보험사코드 END)
				=		(CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END)
				--AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE SH.사원코드 END)
				--=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
				GROUP BY SH.보험사코드, SH.사원코드
				HAVING SUM(B.MC_1차년도) <> 0
			) AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.사원코드 = B.사원코드

	-- 4) 부활성적 집계
	UPDATE	A
	SET		부활성적 = B.MC_1차년도
	FROM	#유지율 AS A
	INNER JOIN
			(
				SELECT	SH.보험사코드
						,SH.사원코드
						,SUM(FLOOR(H.MC_1차년도 * (SH.공유율 / 100))) AS MC_1차년도
				FROM	수수료공유자 AS SH
				INNER JOIN
						계약마스터 AS G
				ON		SH.보험사코드 = G.보험사코드
				AND		SH.증권번호 = G.증권번호
				AND		ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
				AND     G.계약일자 >= '20160601'  --※ MFS 시작일 이후 계약건부터 적용(※2019.08.26 백성흠)
				INNER JOIN
						계약상태이력 AS H
				ON		G.보험사코드 = H.보험사코드
				AND		G.증권번호 = H.증권번호
				AND		H.계약상태 = 'C01'
				AND		H.계약상세상태 = '004'
				AND     H.마감아이디 = @마감아이디
				
				AND		H.일련번호 = (
										SELECT	MAX(일련번호)
										FROM	계약상태이력 AS A
										WHERE	A.보험사코드 = H.보험사코드
										AND		A.증권번호 = H.증권번호
										and     A.마감아이디 = @마감아이디
									)
				WHERE	(CASE WHEN @보험사코드 = '' THEN '1' ELSE SH.보험사코드 END)
				=		(CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END)
				--AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE SH.사원코드 END)
				--=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
				GROUP BY SH.보험사코드, SH.사원코드
			) AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.사원코드 = B.사원코드

	-- 5) 본인계약부활성적 집계
	UPDATE	A
	SET		본인계약부활성적 = B.MC_1차년도
	FROM	#유지율 AS A
	INNER JOIN
			(
				SELECT	SH.보험사코드
						,SH.사원코드
						,SUM(FLOOR(H.MC_1차년도 * (SH.공유율 / 100))) AS MC_1차년도
				FROM	수수료공유자 AS SH
				INNER JOIN
						계약마스터 AS G
				ON		SH.보험사코드 = G.보험사코드
				AND		SH.증권번호 = G.증권번호
				AND		G.본인계약정보 = 1
				AND		ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
				AND     G.계약일자 >= '20160601'  --※ MFS 시작일 이후 계약건부터 적용(※2019.08.26 백성흠)
				INNER JOIN
						계약상태이력 AS H
				ON		G.보험사코드 = H.보험사코드
				AND		G.증권번호 = H.증권번호
				AND		H.계약상태 = 'C01'
				AND		H.계약상세상태 = '004'
				AND     H.마감아이디 = @마감아이디
				AND		H.일련번호 = (
										SELECT	MAX(일련번호)
										FROM	계약상태이력 AS A
										WHERE	A.보험사코드 = H.보험사코드
										AND		A.증권번호 = H.증권번호
										and     A.마감아이디 = @마감아이디
									)
				WHERE	(CASE WHEN @보험사코드 = '' THEN '1' ELSE SH.보험사코드 END)
				=		(CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END)
				--AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE SH.사원코드 END)
				--=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
				GROUP BY SH.보험사코드, SH.사원코드
			) AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.사원코드 = B.사원코드

	-- 6) 마감후청약철회성적 집계
	UPDATE	A
	SET		마감후청약철회성적 = B.마감후청약철회성적
	FROM	#유지율 AS A
	INNER JOIN
			(
				SELECT	SH.보험사코드
						,SH.사원코드
						,SUM(FLOOR(H.MC_1차년도 * (SH.공유율 / 100))) AS 마감후청약철회성적
				FROM	수수료공유자 AS SH
				INNER JOIN
						계약마스터 AS G
				ON		SH.보험사코드 = G.보험사코드
				AND		SH.증권번호 = G.증권번호
				AND		ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
				AND     G.계약일자 >= '20160601'  --※ MFS 시작일 이후 계약건부터 적용(※2019.08.26 백성흠)
				INNER JOIN
						계약상태이력 AS H
				ON		G.보험사코드 = H.보험사코드
				AND		G.증권번호 = H.증권번호
				AND		H.계약상태 = 'C12'
				AND     H.마감아이디 = @마감아이디
				WHERE	(CASE WHEN @보험사코드 = '' THEN '1' ELSE SH.보험사코드 END)
				=		(CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END)
				--AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE SH.사원코드 END)
				--=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
				GROUP BY SH.보험사코드, SH.사원코드
			) AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.사원코드 = B.사원코드
	/*******************************************************************************
		4. 성적 관련 집계 (끝)
	********************************************************************************/


	/*
		5. NMC 관련 집계
	*/
	/*
	UPDATE	A
	SET		MC = B.MC
			,본인계약MC = B.본인계약MC
			,부활성적 = B.부활성적
			,본인계약부활성적 = B.본인계약부활성적
			,환수성적 = B.환수성적
			,본인계약환수성적 = B.본인계약환수성적
			,마감후청약철회성적 = B.마감후청약철회성적
	FROM	#유지율 AS A
	INNER JOIN
			계약_유지율_보험사별 AS B
	ON		A.산출년월 = B.산출년월
	AND		A.보험사코드 = B.보험사코드
	AND		A.사원코드 = B.사원코드
	*/

	-- 1) 전월NMC, 전월환수성적 집계
	UPDATE	A
	SET		전월NMC = B.NMC
			,전월본인계약제외NMC = B.본인계약제외NMC
			,전월본인계약NMC = B.본인계약NMC
			,전월환수성적 = B.환수성적
			,전월본인계약환수성적 = B.본인계약환수성적
			,전월본인계약제외환수성적 = B.본인계약제외환수성적
	FROM	#유지율 AS A
	INNER JOIN
			계약_유지율_보험사별 AS B
	ON		CONVERT(VARCHAR(6), DATEADD(MONTH, -1, CONVERT(DATE, A.산출년월 + '01')), 112) = B.산출년월
	AND		A.보험사코드 = B.보험사코드
	AND		A.사원코드 = B.사원코드

	-- 2) 본인계약NMC 집계
	UPDATE	A
	SET		본인계약NMC = 본인계약MC + 본인계약부활성적 + 전월본인계약환수성적
	FROM	#유지율 AS A

	-- 3) NMC 집계 (누적 NMC를 계산한 것.. 그래서 전월의 NMC를 -인 경우만 누적시킴)
	UPDATE	A
	SET		NMC = MC + 부활성적 + 마감후청약철회성적 + 전월환수성적 + (CASE WHEN 전월NMC < 0 THEN 전월NMC ELSE 0 END)
	FROM	#유지율 AS A

	-- 4) 성적이월NMC 집계 (당월 NMC 계산)
	UPDATE	A
	SET		성적이월NMC = (CASE	WHEN 전월NMC < 0 THEN NMC + ABS(전월NMC) ELSE NMC END)
	FROM	#유지율 AS A

	-- 5) 본인계약제외NMC 집계
	UPDATE	A
	SET		본인계약제외NMC	= 본인계약부활성적 + (성적이월NMC - 본인계약NMC) + (CASE WHEN 전월본인계약제외NMC < 0 THEN 전월본인계약제외NMC ELSE 0 END)
	FROM	#유지율 AS A

	-- 6) 본인계약제외환수성적 집계 (환수성적에서 본인계약환수성적을 뺌)
	UPDATE	A
	SET		본인계약제외환수성적 = 환수성적 - 본인계약환수성적
	FROM	#유지율 AS A


	/*
		6. 유지율 관련 집계
	*/
	-- 1) 모집, 유지 UPDATE
	UPDATE	A
	SET		응당6모집 = B.응당6모집
			,응당6유지 = B.응당6유지
			,모집13 = B.모집13
			,유지13 = B.유지13
			,모집25 = B.모집25
			,유지25 = B.유지25
			,모집37 = B.모집37
			,유지37 = B.유지37
			,모집49 = B.모집49
			,유지49 = B.유지49
			,모집61 = B.모집61
			,유지61 = B.유지61
	FROM	#유지율 AS A
	INNER JOIN
			(
				SELECT	보험사코드, 사원코드
						,SUM(ISNULL((CASE WHEN 유지율구분 IN ('응당2','응당3','응당4','응당5','응당6') THEN 모집고 ELSE 0 END),0)) AS 응당6모집
						,SUM(ISNULL((CASE WHEN 유지율구분 IN ('응당2','응당3','응당4','응당5','응당6') THEN 유지고 ELSE 0 END),0)) AS 응당6유지
						,SUM(ISNULL((CASE WHEN 유지율구분 = '확정13' THEN 모집고 ELSE 0 END),0)) AS 모집13
						,SUM(ISNULL((CASE WHEN 유지율구분 = '확정13' THEN 유지고 ELSE 0 END),0)) AS 유지13
						,SUM(ISNULL((CASE WHEN 유지율구분 = '확정25' THEN 모집고 ELSE 0 END),0)) AS 모집25
						,SUM(ISNULL((CASE WHEN 유지율구분 = '확정25' THEN 유지고 ELSE 0 END),0)) AS 유지25
						,SUM(ISNULL((CASE WHEN 유지율구분 = '확정37' THEN 모집고 ELSE 0 END),0)) AS 모집37
						,SUM(ISNULL((CASE WHEN 유지율구분 = '확정37' THEN 유지고 ELSE 0 END),0)) AS 유지37
						,SUM(ISNULL((CASE WHEN 유지율구분 = '확정49' THEN 모집고 ELSE 0 END),0)) AS 모집49
						,SUM(ISNULL((CASE WHEN 유지율구분 = '확정49' THEN 유지고 ELSE 0 END),0)) AS 유지49
						,SUM(ISNULL((CASE WHEN 유지율구분 = '확정61' THEN 모집고 ELSE 0 END),0)) AS 모집61
						,SUM(ISNULL((CASE WHEN 유지율구분 = '확정61' THEN 유지고 ELSE 0 END),0)) AS 유지61
				FROM	#계약_유지율_보험사항목별
				WHERE	산출년월 = @산출년월
				GROUP BY 보험사코드, 사원코드
			) AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.사원코드 = B.사원코드

	-- 2) 확정13, 25 모집, 유지 UPDATE
	UPDATE	A
	SET		확정13모집 = B.확정13모집
			,확정13유지 = B.확정13유지
			,확정25모집 = B.확정25모집
			,확정25유지 = B.확정25유지
	FROM	#유지율 AS A
	INNER JOIN
			(
				SELECT	보험사코드, 사원코드
						,SUM(ISNULL((CASE WHEN 유지율구분 IN (
																'확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10','확정11','확정12','확정13'
															) THEN 모집고 ELSE 0 END),0)) AS 확정13모집
						,SUM(ISNULL((CASE WHEN 유지율구분 IN (
																'확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10','확정11','확정12','확정13'
															) THEN 유지고 ELSE 0 END),0)) AS 확정13유지
						,SUM(ISNULL((CASE WHEN 유지율구분 IN (
																'확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10','확정11','확정12','확정13'
																,'확정14','확정15','확정16','확정17','확정18','확정19','확정20','확정21','확정22','확정23','확정24','확정25'
															) THEN 모집고 ELSE 0 END),0)) AS 확정25모집
						,SUM(ISNULL((CASE WHEN 유지율구분 IN (
																'확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10','확정11','확정12','확정13'
																,'확정14','확정15','확정16','확정17','확정18','확정19','확정20','확정21','확정22','확정23','확정24','확정25'
															) THEN 유지고 ELSE 0 END),0)) AS 확정25유지
				FROM	계약_유지율_보험사항목별
				WHERE	산출년월 = @산출전년월
				GROUP BY 보험사코드, 사원코드
			) AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.사원코드 = B.사원코드

	-- 3) 유지율 계산
	UPDATE	A
	SET		응당6유지율		= (CASE	WHEN 응당6유지 = 0 AND 응당6모집 = 0
									THEN
										100
									ELSE
										(CASE	WHEN 응당6유지 = 0 OR 응당6모집 = 0
												THEN
													0
												ELSE
													ROUND(((응당6유지 / 1000) / (응당6모집 / 1000)) * 100, 1, 1)
												END)
									END)
			,확정13유지율	= (CASE	WHEN 확정13유지 = 0 AND 확정13모집 = 0
									THEN
										100
									ELSE
										(CASE	WHEN 확정13유지 = 0 OR 확정13모집 = 0
												THEN
													0
												ELSE
													ROUND(((확정13유지 / 1000) / (확정13모집 / 1000)) * 100, 1, 1)
												END)
									END)
			,확정25유지율	= (CASE	WHEN 확정25유지 = 0 AND 확정25모집 = 0
									THEN
										100
									ELSE
										(CASE	WHEN 확정25유지 = 0 OR 확정25모집 = 0
												THEN
													0
												ELSE
													ROUND(((확정25유지 / 1000) / (확정25모집 / 1000)) * 100, 1, 1)
												END)
									END)
			,유지율13		= (CASE	WHEN 유지13 = 0 AND 모집13 = 0
									THEN
										100
									ELSE
										(CASE	WHEN 유지13 = 0 OR 모집13 = 0
												THEN
													0
												ELSE
													ROUND(((유지13 / 1000) / (모집13 / 1000)) * 100, 1, 1)
												END)
									END)
			,유지율25		= (CASE	WHEN 유지25 = 0 AND 모집25 = 0
									THEN
										100
									ELSE
										(CASE	WHEN 유지25 = 0 OR 모집25 = 0
												THEN
													0
												ELSE
													ROUND(((유지25 / 1000) / (모집25 / 1000)) * 100, 1, 1)
												END)
									END)
			,유지율37		= (CASE	WHEN 유지37 = 0 AND 모집37 = 0
									THEN
										100
									ELSE
										(CASE	WHEN 유지37 = 0 OR 모집37 = 0
												THEN
													0
												ELSE
													ROUND(((유지37 / 1000) / (모집37 / 1000)) * 100, 1, 1)
												END)
									END)
			,유지율49		= (CASE	WHEN 유지49 = 0 AND 모집49 = 0
									THEN
										100
									ELSE
										(CASE	WHEN 유지49 = 0 OR 모집49 = 0
												THEN
													0
												ELSE
													ROUND(((유지49 / 1000) / (모집49 / 1000)) * 100, 1, 1)
												END)
									END)
			,유지율61		= (CASE	WHEN 유지61 = 0 AND 모집61 = 0
									THEN
										100
									ELSE
										(CASE	WHEN 유지61 = 0 OR 모집61 = 0
												THEN
													0
												ELSE
													ROUND(((유지61 / 1000) / (모집61 / 1000)) * 100, 1, 1)
												END)
									END)
	FROM	#유지율 AS A


	/*
		7. 결과 산출
	*/
	-- 21)-1. DATA INSERT
	IF @작업구분 = 'I'
	BEGIN
		INSERT INTO 계약_유지율_보험사별(산출년월, 사원코드, 보험사코드
				,신계약건수, 보험료, 초회환산P, 보험사성적, MC, 본인계약MC, 부활성적, 본인계약부활성적, NMC, 본인계약제외NMC, 성적이월NMC, 본인계약NMC, 마감후청약철회성적, 환수성적
				,본인계약제외환수성적, 본인계약환수성적, 자동차, 일반
				,응당6모집고, 응당6유지고, 응당6유지율, 확정13모집, 확정13유지, 확정13유지율, 확정25모집, 확정25유지, 확정25유지율
				,모집13, 유지13, 유지율13, 모집25, 유지25, 유지율25, 모집37, 유지37, 유지율37, 모집49, 유지49, 유지율49, 모집61, 유지61, 유지율61)
		SELECT	산출년월, 사원코드, 보험사코드
				,신계약건수, 보험료, 초회환산P, 보험사성적, MC, 본인계약MC, 부활성적, 본인계약부활성적, NMC, 본인계약제외NMC, 성적이월NMC, 본인계약NMC, 마감후청약철회성적, 환수성적
				,본인계약제외환수성적, 본인계약환수성적, 자동차, 일반
				,응당6모집, 응당6유지, 응당6유지율, 확정13모집, 확정13유지, 확정13유지율, 확정25모집, 확정25유지, 확정25유지율
				,모집13, 유지13, 유지율13, 모집25, 유지25, 유지율25, 모집37, 유지37, 유지율37, 모집49, 유지49, 유지율49, 모집61, 유지61, 유지율61
		FROM	#유지율
	END

	-- 21)-2. 최종결과 실제 데이터와 비교 조회
	ELSE
	BEGIN
		-- 원데이터
		SELECT	'실제' AS 구분, 산출년월, 사원코드, 보험사코드
				,신계약건수, 보험료, 초회환산P, 보험사성적, MC, 본인계약MC, 부활성적, 본인계약부활성적, NMC, 본인계약제외NMC, 성적이월NMC, 본인계약NMC, 마감후청약철회성적, 환수성적
				,본인계약제외환수성적, 본인계약환수성적, 자동차, 일반
				,응당6모집고, 응당6유지고, 응당6유지율, 확정13모집, 확정13유지, 확정13유지율, 확정25모집, 확정25유지, 확정25유지율
				,모집13, 유지13, 유지율13, 모집25, 유지25, 유지율25, 모집37, 유지37, 유지율37, 모집49, 유지49, 유지율49, 모집61, 유지61, 유지율61
		FROM	계약_유지율_보험사별
		WHERE	산출년월 = @산출년월
		AND		(CASE WHEN @보험사코드 = '' THEN '1' ELSE 보험사코드 END)
		=		(CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드 END)
		--AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE 사원코드 END)
		--=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
		UNION ALL
		-- 최종데이터
		SELECT	'산출' AS 구분, 산출년월, 사원코드, 보험사코드
				,신계약건수, 보험료, 초회환산P, 보험사성적, MC, 본인계약MC, 부활성적, 본인계약부활성적, NMC, 본인계약제외NMC, 성적이월NMC, 본인계약NMC, 마감후청약철회성적, 환수성적
				,본인계약제외환수성적, 본인계약환수성적, 자동차, 일반
				,응당6모집, 응당6유지, 응당6유지율, 확정13모집, 확정13유지, 확정13유지율, 확정25모집, 확정25유지, 확정25유지율
				,모집13, 유지13, 유지율13, 모집25, 유지25, 유지율25, 모집37, 유지37, 유지율37, 모집49, 유지49, 유지율49, 모집61, 유지61, 유지율61
		FROM	#유지율
		ORDER BY 산출년월 DESC
	END

	DROP TABLE #계약_유지율_보험사항목별;
	DROP TABLE #환수성적;
	DROP TABLE #유지율;

	 

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

