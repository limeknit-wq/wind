-- =============================================
-- Author:		오종민
-- Create date: 2019.04.11
-- Description:	유지율 구분별 데이터 생성 및 검증용 조회

-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201810', 'ISR101', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201810', 'ISR107', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201810', 'ISR103', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201810', 'ISR108', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201810', 'ISR106', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201810', 'ISR121', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201810', 'ISR112', ''

-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201811', 'ISR101', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201811', 'ISR107', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201811', 'ISR103', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201811', 'ISR108', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201811', 'ISR106', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201811', 'ISR121', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201811', 'ISR112', ''

-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201812', 'ISR101', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201812', 'ISR107', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201812', 'ISR103', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201812', 'ISR108', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201812', 'ISR106', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201812', 'ISR121', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201812', 'ISR112', ''

-- EXEC P_ContractKeepRatePer_유지율_집계 'S', '201901', 'ISR101', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201901', 'ISR101', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201901', 'ISR107', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201901', 'ISR103', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201901', 'ISR108', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201901', 'ISR106', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201901', 'ISR121', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201901', 'ISR112', ''

-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201902', 'ISR101', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201902', 'ISR107', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201902', 'ISR103', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201902', 'ISR108', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201902', 'ISR106', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201902', 'ISR121', ''
-- EXEC P_ContractKeepRatePer_유지율_집계 'I', '201902', 'ISR112', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractKeepRatePer_유지율_집계](
	@작업구분			VARCHAR(10)	= '' -- I : 데이터 생성, S : 검증용 조회
	,@산출년월			VARCHAR(6)	= ''
	,@보험사코드		VARCHAR(10)	= ''
	,@사원코드			VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
		@산출전년월			VARCHAR(6)	= ''
		,@산출후년월		VARCHAR(6)	= ''
		,@산출년			INT			= 0
		,@산출월			INT			= 0
		,@산출후년			INT			= 0
		,@산출후월			INT			= 0
		,@계약마감ID        INT			= 0

		,@i					INT			= 0
		,@응당_계약시작일자	VARCHAR(8)	= ''
		,@응당_계약종료일자	VARCHAR(8)	= ''
		,@확정_계약시작일자	VARCHAR(8)	= ''
		,@확정_계약종료일자	VARCHAR(8)	= ''

	-- 기존 인트라 기준으로 맞추기 위해 @산출년월 - 1
	SET	@산출년월			= CONVERT(VARCHAR(6), DATEADD(MONTH, -1, @산출년월 + '01'), 112)

	SET @산출전년월			= CONVERT(VARCHAR(6), DATEADD(MONTH, -1, @산출년월 + '01'), 112)
	SET @산출후년월			= CONVERT(VARCHAR(6), DATEADD(MONTH, 1, @산출년월 + '01'), 112)
	SET @산출년				= CONVERT(INT, LEFT(@산출년월, 4))
	SET @산출월				= CONVERT(INT, RIGHT(@산출년월, 2))
	SET @산출후년			= CONVERT(INT, LEFT(@산출후년월, 4))
	SET @산출후월			= CONVERT(INT, RIGHT(@산출후년월, 2))

	-- 산출년월 기준 2~25회차까지의 응당 및 확정 계약일자 기준 셋팅
	SET @응당_계약시작일자	= CONVERT(VARCHAR(6), DATEADD(MONTH, -25, @산출년월 + '01'), 112) + '01'
	SET	@응당_계약종료일자	= CONVERT(VARCHAR(8), DATEADD(DAY, -1, @산출년월 + '01'), 112)
	SET @확정_계약시작일자	= CONVERT(VARCHAR(6), DATEADD(MONTH, -25, @산출전년월 + '01'), 112) + '01'
	SET	@확정_계약종료일자	= CONVERT(VARCHAR(8), DATEADD(DAY, -1, @산출전년월 + '01'), 112)

    --계약마감테이블 참조
	-------------------------------------------------------------------//시작
	/*
	SELECT @계약마감ID = (CASE WHEN 계약마감 = 'Y' THEN 마감아이디 ELSE 0 END)
	  FROM 마감마스터
	 WHERE 업적년월 = @산출년월
    */
	-------------------------------------------------------------------//끝

	IF @작업구분 = 'I'
	BEGIN
		-- 해당 산출년월 집계 내역 삭제
		DELETE	A
		FROM	계약_유지율_보험사항목별 AS A
		WHERE	산출년월 = @산출년월
		AND		보험사코드 = @보험사코드
		AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE 사원코드 END)
		=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
	END

	CREATE TABLE #유지율(
		계약시작일자	VARCHAR(8)
		,계약종료일자	VARCHAR(8)
		,산출년월		VARCHAR(6)
		,사원코드		VARCHAR(10)
		,보험사코드		VARCHAR(10)
		,유지회차		INT
		,유지율구분		VARCHAR(50)
		,모집고			NUMERIC(18, 0)	DEFAULT 0
		,유지고			NUMERIC(18, 0)	DEFAULT 0
		,유지율			NUMERIC(18, 1)	DEFAULT 0.0
	)

	-- 1. 응당 2~26회까지의 대상 보유계약 데이터 집계
	SELECT	G.보험사코드
			,G.증권번호
			,G.계약일자
			,ISNULL(G.수정계약일자, '') AS 수정계약일자
			,SH.사원코드
			,SH.공유율
			,G.납입주기 AS 납입방법
			,(@산출후년 - ISNULL(YEAR(G.수정계약일자), YEAR(G.계약일자))) * 12 + @산출후월 - ISNULL(MONTH(G.수정계약일자), MONTH(G.계약일자)) AS 응당경과회차
			,(CASE WHEN G.납입주기 = '일시납' THEN 'Y' ELSE 'N' END) AS 유지고반영여부  -- 일시납 계약은 무조건 유지 대상으로 합산
	INTO	#계약마스터_응당
	FROM	계약마스터 AS G
	INNER JOIN
			수수료공유자 AS SH
	ON		G.보험사코드 = SH.보험사코드
	AND		G.증권번호 = SH.증권번호
	WHERE	SH.보험사코드 = @보험사코드
	AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE SH.사원코드 END)
	=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
	AND		(CASE WHEN ISNULL(G.수정계약일자, '') <> '' THEN G.수정계약일자 ELSE G.계약일자 END) BETWEEN @응당_계약시작일자 AND @응당_계약종료일자
	AND		ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
	AND     G.계약일자 >= '20160601'  --※ MFS 시작일 이후 계약건부터 적용(※2019.08.26 백성흠)

	-- 2. 확정 2~26회까지의 대상 보유계약 데이터 집계
	SELECT	G.보험사코드
			,G.증권번호
			,G.계약일자
			,ISNULL(G.수정계약일자, '') AS 수정계약일자
			,SH.사원코드
			,SH.공유율
			,G.납입주기 AS 납입방법
			,(@산출후년 - ISNULL(YEAR(G.수정계약일자), YEAR(G.계약일자))) * 12 + @산출후월 - ISNULL(MONTH(G.수정계약일자), MONTH(G.계약일자)) AS 확정경과회차
			,CONVERT(INT,0)         AS 최종납입회차
			,CONVERT(VARCHAR(5),'') AS 최종계약상태
			,CONVERT(VARCHAR(5),'') AS 최종계약상세상태
			,(CASE WHEN G.납입주기 = '일시납' THEN 'Y' ELSE 'N' END) AS 유지고반영여부  -- 일시납 계약은 무조건 유지 대상으로 합산
	INTO	#계약마스터_확정
	FROM	계약마스터 AS G
	INNER JOIN
			수수료공유자 AS SH
	ON		G.보험사코드 = SH.보험사코드
	AND		G.증권번호 = SH.증권번호
	WHERE	SH.보험사코드 = @보험사코드
	AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE SH.사원코드 END)
	=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
	AND		(CASE WHEN ISNULL(G.수정계약일자, '') <> '' THEN G.수정계약일자 ELSE G.계약일자 END) BETWEEN @확정_계약시작일자 AND @확정_계약종료일자
	AND		ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
	AND     G.계약일자 >= '20160601'  --※ MFS 시작일 이후 계약건부터 적용(※2019.08.26 백성흠)

	-- 3. 응당 2~26회까지의 수금 데이터 집계 (유지고 기준이 되는 데이터)
	SELECT	P.보험사코드
			,P.증권번호
			,G.사원코드
			,P.납입회차
			,P.최종월도
			,P.최종입금일
			,C.업적년월   AS 마감년월
	INTO	#계약_수금마스터
	FROM	계약_수금마스터 AS P
	INNER JOIN
			#계약마스터_응당 AS G
	ON		P.보험사코드 = G.보험사코드
	AND		P.증권번호 = G.증권번호
	INNER JOIN
			마감마스터 AS C
	ON		P.마감아이디 = C.마감아이디
	

	-- 4. 확정 2~26회까지의 수금 데이터 집계 (유지고 기준이 되는 데이터)
	/*--2019.05.08 확정 유지고에서는 수금 데이터 기준이 필요없으므로, 주석처리함 */
	------------------------------------------------------------------------------//시작
	--1.확정 수금데이터 임시 저장
	SELECT	P.보험사코드
			,P.증권번호
			,G.사원코드
			,P.납입회차
			,P.최종월도
			,P.최종입금일
			,C.업적년월   AS 마감년월
	INTO	#계약_수금마스터_확정
	FROM	계약_수금마스터 AS P
	INNER JOIN
			#계약마스터_확정 AS G
	ON		P.보험사코드 = G.보험사코드
	AND		P.증권번호 = G.증권번호
	INNER JOIN
			마감마스터 AS C
	ON		P.마감아이디 = C.마감아이디

	--2.수금 최종납입회차 저장
	SELECT 보험사코드,증권번호,사원코드,MAX(납입회차) AS 최종납입회차
	  INTO #최종납입회차
	  FROM #계약_수금마스터_확정
     GROUP BY 보험사코드,증권번호,사원코드

	--3.수금 최종납입회차 반영
    UPDATE A
       SET A.최종납입회차 = B.최종납입회차
      FROM #계약마스터_확정 A   
           INNER JOIN #최종납입회차 B ON A.보험사코드 = B.보험사코드 AND A.증권번호 = B.증권번호 AND A.사원코드 = B.사원코드

    DROP TABLE #최종납입회차;
	------------------------------------------------------------------------------//끝
	
	-- 5. 모집고에 대한 MC_1차년도 데이터 집계
	-- 1) 산출년월 기준으로 계약상태가 실효, 해약, 대체계약, 대체취소, 감액, 부활을 제외환 MC를 합산
	-- 2) 산출년월 기준으로 계약상태가 청약철회, 반송, 해지, 마감후철회, 사고소멸인 계약의 MC는 제외함
	SELECT	H.보험사코드
			,H.증권번호
			,SUM(H.MC_1차년도) AS MC_1차년도
	INTO	#계약상태이력_모집
	FROM	계약상태이력 AS H
	WHERE	LEFT(H.시작일자, 6) <= @산출년월
	AND		H.보험사코드 = @보험사코드
	AND		H.계약상태 NOT IN ('C07', 'C08', 'C11', 'C15')
	AND		H.계약상세상태 NOT IN ('002', '004')
	AND		NOT EXISTS (
							SELECT	'X'
							FROM	계약상태이력
							WHERE	보험사코드 = H.보험사코드
							AND		증권번호 = H.증권번호
							AND		LEFT(시작일자, 6) <= @산출년월
							AND		보험사코드 = @보험사코드
							AND		계약상태 IN ('C02', 'C04', 'C05', 'C12', 'C14')
						)
	GROUP BY H.보험사코드, H.증권번호

	-- 6. 유지고에 대한 MC_1차년도 데이터 집계
	-- 1) 산출년월 기준 계약상태가 정상, 감액인 것만 가져오는데.. 정상 외의 성적은 회차 + 1한 미유지 회차에 환수율 만큼 계산하여 합산
	-- 2) 산출년월 기준으로 계약상태가 청약철회, 반송, 해지, 마감후철회, 사고소멸인 계약의 MC는 제외함
	SELECT	H.보험사코드
			,H.증권번호
			,SUM(CASE	WHEN H.계약상태 = 'C01' AND H.계약상세상태 = '001'
						THEN
							H.MC_1차년도
						ELSE
							FLOOR((
									CASE H.회차 + 1	WHEN 2 THEN H.MC_1차년도 / R.RATE02
													WHEN 3 THEN H.MC_1차년도 / R.RATE03
													WHEN 4 THEN H.MC_1차년도 / R.RATE04
													WHEN 5 THEN H.MC_1차년도 / R.RATE05
													WHEN 6 THEN H.MC_1차년도 / R.RATE06
													WHEN 7 THEN H.MC_1차년도 / R.RATE07
													WHEN 8 THEN H.MC_1차년도 / R.RATE08
													WHEN 9 THEN H.MC_1차년도 / R.RATE09
													WHEN 10 THEN H.MC_1차년도 / R.RATE10
													WHEN 11 THEN H.MC_1차년도 / R.RATE11
													WHEN 12 THEN H.MC_1차년도 / R.RATE12
													WHEN 13 THEN H.MC_1차년도 / R.RATE13
													WHEN 14 THEN H.MC_1차년도 / R.RATE14
													WHEN 15 THEN H.MC_1차년도 / R.RATE15
													WHEN 16 THEN H.MC_1차년도 / R.RATE16
													WHEN 17 THEN H.MC_1차년도 / R.RATE17
													WHEN 18 THEN H.MC_1차년도 / R.RATE18
													WHEN 19 THEN H.MC_1차년도 / R.RATE19
													WHEN 20 THEN H.MC_1차년도 / R.RATE20
													WHEN 21 THEN H.MC_1차년도 / R.RATE21
													WHEN 22 THEN H.MC_1차년도 / R.RATE22
													WHEN 23 THEN H.MC_1차년도 / R.RATE23
													WHEN 24 THEN H.MC_1차년도 / R.RATE24
													ELSE 0 END
								) * 100.0)
						END) AS MC_1차년도
	INTO	#계약상태이력_유지
	FROM	계약상태이력 AS H
	INNER JOIN
			계약마스터 AS G
	ON		H.보험사코드 = G.보험사코드
	AND		H.증권번호 = G.증권번호
	AND		ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
	AND     G.계약일자 >= '20160601'  --※ MFS 시작일 이후 계약건부터 적용(※2019.08.26 백성흠)
	INNER JOIN
			FAV5_RETURNRATE_TABLE_F30 AS R
	ON		H.보험사코드 = R.ISRCORPCD
	-- 현재는 모든 보종의 환수율이 동일하고, 보종코드로 매칭 시킬 경우 없는 보종코드도 존재하여 '생보'의 보종코드만 매칭하도록 해놓음..
	AND		R.보종코드 = '생보'
	-- 추후에 보종별로 환수율이 달라진다면, 해당 주석을 해제하고 없는 보종코드가 존재하는 경우 해당 환수율 자료를 생성해줘야 함 (현재 보종코드 '생실'의 환수율 자료 없음)
	--AND		G.보종코드 = R.보종코드
	AND		R.CD_DEPT = '0000000001'
	AND		@산출년월 BETWEEN R.적용년월시작 AND R.적용년월종료
	WHERE	LEFT(H.시작일자, 6) <= @산출년월
	AND		H.보험사코드 = @보험사코드
	AND		H.계약상태 IN ('C01')
	AND		H.계약상세상태 IN ('001', '002')
	AND		NOT EXISTS (
							SELECT	'X'
							FROM	계약상태이력
							WHERE	보험사코드 = H.보험사코드
							AND		증권번호 = H.증권번호
							AND		LEFT(시작일자, 6) <= @산출년월							
							AND		보험사코드 = @보험사코드
							AND		계약상태 IN ('C02', 'C04', 'C05', 'C12', 'C14')
						)
	GROUP BY H.보험사코드, H.증권번호

	-- 7. 확정 유지고 집계 기준 계약상태이력을 집계
	-- 계약상태가 "실효"인 경우는 마감 테이블을 보지 않고, 계약상태이력 시작일자의 익월 2일까지의 최종 계약상태를 보도록 함.. (수금 마감 기준은 익월 2일까지 기준으로 처리하기 때문)
	-- 스마트 전산에서는 : 당월 시작년월까지만 반영함 (※2019.07.22 백성흠)
	SELECT	A.보험사코드, A.증권번호, A.일련번호, A.계약상태, A.계약상세상태,A.시작일자,A.종료일자
			,(CASE	WHEN A.계약상태 IN ('C07','C08')  --IN ('C07')
					THEN (CASE WHEN @산출년월 <= '201906'  --고정값(제오 마지막 계산년월 :2019.06)
					           THEN (CASE WHEN A.시작일자 <= @산출후년월 + '03'  --@산출후년월 + '02'
								          THEN	'Y'	ELSE 'N' END)
                               ELSE (CASE WHEN LEFT(A.시작일자, 6) <= @산출년월
								          THEN	'Y'	ELSE 'N' END)
							   END)
					ELSE
						(CASE	WHEN (SELECT 업적년월 FROM 마감마스터 WHERE A.마감아이디 = 마감아이디) <= @산출년월
								THEN
									'Y'
								ELSE
									'N'
								END)
					END) AS 마감기준여부
	INTO	#계약상태이력_확정유지
	FROM	계약상태이력 AS A
	INNER JOIN
			#계약상태이력_유지 AS H
	ON		A.보험사코드 = H.보험사코드
	AND		A.증권번호 = H.증권번호

	
	--7.계약상태이력 최종값 반영
	--------------------------------------------------//시작
	--7-1.최종계약상태 저장
    SELECT	HK.보험사코드,HK.증권번호, HK.계약상태,HK.계약상세상태
      INTO  #확정유지_최종계약상태
      FROM	#계약상태이력_확정유지 AS HK
     WHERE	HK.마감기준여부 = 'Y'
     AND	HK.일련번호 = (
     						SELECT	TOP 1 (HK2.일련번호)
     						FROM	#계약상태이력_확정유지 AS HK2
     						WHERE	HK2.보험사코드 = HK.보험사코드
     						AND		HK2.증권번호 = HK.증권번호
     						AND		HK2.마감기준여부 = 'Y'
     						ORDER BY 시작일자 DESC, 일련번호 DESC
     					)

	--7-2.최종계약상태 반영
   UPDATE A
      SET A.최종계약상태 = B.계약상태
	     ,A.최종계약상세상태 = B.계약상세상태
    FROM #계약마스터_확정 A   
         INNER JOIN #확정유지_최종계약상태 B ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드

    DROP TABLE #확정유지_최종계약상태;
	--------------------------------------------------//끝

	/*******************************************************************
	           확정유지고 반영 기준값 설정 (시작)
	********************************************************************/
	--1.기존 인트라로직으로 생성(계약상태와 상관없이 납입회차 기준) : ~ 2019.06월 업적기준까지
	--2.스마트 기준(계약상태가 정상일때만 유지고 반영, 납입회차와 상관없음) : 2019.07월 업적 부터
	IF @산출년월 <= '201906'   --고정값.
	BEGIN
	      --1.계약상태 정상이면 : 회차/납회 상관없이 모집고/유지고 반영		 
          UPDATE A
             SET A.유지고반영여부 = 'Y'
            FROM #계약마스터_확정 A   
           WHERE A.납입방법 <> '일시납'
		     AND A.최종계약상태 = 'C01'

		  --2.계약상태 "실효,해약"이면 회차/납회로 계산하여 모집고/유지고 잡힌다고 합니다.
          UPDATE A
             SET A.유지고반영여부 = 'Y'
            FROM #계약마스터_확정 A   
           WHERE A.납입방법 <> '일시납'
		     AND A.최종계약상태 <> 'C01'
		     AND A.확정경과회차 <= (A.최종납입회차 + 1)
	END
	ELSE
	BEGIN
	      -- 비일시납은 마감기준이 되는 계약상태가 정상이거나 부활이면, 유지 대상으로 합산
          UPDATE A
             SET A.유지고반영여부 = 'Y'
            FROM #계약마스터_확정 A   
           WHERE A.납입방법 <> '일시납'
		     AND A.최종계약상태 = 'C01' AND A.최종계약상세상태 IN ('001', '004')
	END	
	/*******************************************************************
	           확정유지고 반영 기준값 설정 (끝)
	********************************************************************/


	/*************************************************************************************
	                 -- 8. 응당 2회~25회까지 개별 데이터 입력 (시작)
	**************************************************************************************/
	SET	@i = 2

	WHILE @i <= 25
	BEGIN
		INSERT INTO #유지율(계약시작일자, 계약종료일자, 산출년월, 사원코드, 보험사코드, 유지회차, 유지율구분, 모집고, 유지고)
		SELECT	CONVERT(VARCHAR(6), DATEADD(MONTH, -@i + 1, @산출년월 + '01'), 112) + '01' AS 계약시작일자
				,(CASE	WHEN @i = 2
						THEN
							@응당_계약종료일자
						ELSE
							CONVERT(VARCHAR(8), DATEADD(DAY, -1, CONVERT(VARCHAR(8), DATEADD(MONTH, -@i + 2, @산출년월 + '01'), 112)), 112)
						END) AS 계약종료일자
				,@산출년월 AS 산출년월
				,사원코드 AS 사원코드
				,보험사코드 AS 보험사코드
				,@i AS 유지회차
				,'응당' + CONVERT(VARCHAR, @i) AS 유지율구분
				,ISNULL((
							SELECT	CONVERT(NUMERIC(18, 0), SUM(FLOOR(H.MC_1차년도 * (G.공유율 / 100))))
							FROM	#계약마스터_응당 AS G
							INNER JOIN
									#계약상태이력_모집 AS H
							ON		G.보험사코드 = H.보험사코드
							AND		G.증권번호 = H.증권번호
							WHERE	G.보험사코드 = A.보험사코드
							AND		G.사원코드 = A.사원코드
							AND		(CASE WHEN ISNULL(G.수정계약일자, '') <> '' THEN G.수정계약일자 ELSE G.계약일자 END)
									BETWEEN
									CONVERT(VARCHAR(6), DATEADD(MONTH, -@i + 1, @산출년월 + '01'), 112) + '01'
									AND
									(CASE	WHEN @i = 2
											THEN
												@응당_계약종료일자
											ELSE
												CONVERT(VARCHAR(8), DATEADD(DAY, -1, CONVERT(VARCHAR(8), DATEADD(MONTH, -@i + 2, @산출년월 + '01'), 112)), 112)
											END)
				), 0) AS 모집고
				,ISNULL((
							SELECT	CONVERT(NUMERIC(18, 0), SUM(FLOOR(H.MC_1차년도 * (G.공유율 / 100))))
							FROM	#계약마스터_응당 AS G
							INNER JOIN
									#계약상태이력_유지 AS H
							ON		G.보험사코드 = H.보험사코드
							AND		G.증권번호 = H.증권번호
							WHERE	G.보험사코드 = A.보험사코드
							AND		G.사원코드 = A.사원코드
							AND		(CASE WHEN ISNULL(G.수정계약일자, '') <> '' THEN G.수정계약일자 ELSE G.계약일자 END)
									BETWEEN
									CONVERT(VARCHAR(6), DATEADD(MONTH, -@i + 1, @산출년월 + '01'), 112) + '01'
									AND
									(CASE	WHEN @i = 2
											THEN
												@응당_계약종료일자
											ELSE
												CONVERT(VARCHAR(8), DATEADD(DAY, -1, CONVERT(VARCHAR(8), DATEADD(MONTH, -@i + 2, @산출년월 + '01'), 112)), 112)
											END)
							AND		(CASE	WHEN G.납입방법 = '일시납'
											THEN
												-- 일시납 계약은 수금 데이터와 상관없이 유지 대상으로 합산
												1
											ELSE
												-- 비일시납 계약은 해당 응당회차에 납입한 수납내역이 산출년월 기준 마감년월 기간에 포함되면, 유지 대상으로 합산
												(
													SELECT	COUNT(*)
													FROM	#계약_수금마스터 AS P
													WHERE	P.보험사코드 = G.보험사코드
													AND		P.증권번호 = G.증권번호
													AND		P.사원코드 = G.사원코드
													AND		P.납입회차 = @i
													AND		P.마감년월 <= @산출년월
												)
											END)
							= 1
				), 0) AS 유지고
		FROM	#계약마스터_응당 AS A
		WHERE	(CASE WHEN ISNULL(수정계약일자, '') <> '' THEN 수정계약일자 ELSE 계약일자 END)
				BETWEEN
				CONVERT(VARCHAR(6), DATEADD(MONTH, -@i + 1, @산출년월 + '01'), 112) + '01'
				AND
				(CASE	WHEN @i = 2
						THEN
							@응당_계약종료일자
						ELSE
							CONVERT(VARCHAR(8), DATEADD(DAY, -1, CONVERT(VARCHAR(8), DATEADD(MONTH, -@i + 2, @산출년월 + '01'), 112)), 112)
						END)
		GROUP BY 보험사코드, 사원코드

		SET @i = @i + 1
	END
	/*************************************************************************************
	                 -- 8. 응당 2회~25회까지 개별 데이터 입력 (끝)
	**************************************************************************************/

	-- 9. 응당 합산데이터 입력
	INSERT INTO #유지율(산출년월, 사원코드, 보험사코드, 유지율구분, 모집고, 유지고)
	SELECT	산출년월
			,사원코드
			,보험사코드
			,'응당2~6' AS 유지율구분
			,SUM(모집고) AS 모집고
			,SUM(유지고) AS 유지고
	FROM	#유지율
	WHERE	유지율구분 LIKE '응당%'
	AND		유지회차 BETWEEN 2 AND 6
	GROUP BY 산출년월, 사원코드, 보험사코드

	UNION ALL

	SELECT	산출년월
			,사원코드
			,보험사코드
			,'응당2~7' AS 유지율구분
			,SUM(모집고) AS 모집고
			,SUM(유지고) AS 유지고
	FROM	#유지율
	WHERE	유지율구분 LIKE '응당%'
	AND		유지회차 BETWEEN 2 AND 7
	GROUP BY 산출년월, 사원코드, 보험사코드

	UNION ALL

	SELECT	산출년월
			,사원코드
			,보험사코드
			,'응당2~8' AS 유지율구분
			,SUM(모집고) AS 모집고
			,SUM(유지고) AS 유지고
	FROM	#유지율
	WHERE	유지율구분 LIKE '응당%'
	AND		유지회차 BETWEEN 2 AND 8
	GROUP BY 산출년월, 사원코드, 보험사코드

	UNION ALL

	SELECT	산출년월
			,사원코드
			,보험사코드
			,'응당2~9' AS 유지율구분
			,SUM(모집고) AS 모집고
			,SUM(유지고) AS 유지고
	FROM	#유지율
	WHERE	유지율구분 LIKE '응당%'
	AND		유지회차 BETWEEN 2 AND 9
	GROUP BY 산출년월, 사원코드, 보험사코드

	UNION ALL

	SELECT	산출년월
			,사원코드
			,보험사코드
			,'응당2~10' AS 유지율구분
			,SUM(모집고) AS 모집고
			,SUM(유지고) AS 유지고
	FROM	#유지율
	WHERE	유지율구분 LIKE '응당%'
	AND		유지회차 BETWEEN 2 AND 10
	GROUP BY 산출년월, 사원코드, 보험사코드

	UNION ALL

	SELECT	산출년월
			,사원코드
			,보험사코드
			,'응당2~11' AS 유지율구분
			,SUM(모집고) AS 모집고
			,SUM(유지고) AS 유지고
	FROM	#유지율
	WHERE	유지율구분 LIKE '응당%'
	AND		유지회차 BETWEEN 2 AND 11
	GROUP BY 산출년월, 사원코드, 보험사코드

	UNION ALL

	SELECT	산출년월
			,사원코드
			,보험사코드
			,'응당2~12' AS 유지율구분
			,SUM(모집고) AS 모집고
			,SUM(유지고) AS 유지고
	FROM	#유지율
	WHERE	유지율구분 LIKE '응당%'
	AND		유지회차 BETWEEN 2 AND 12
	GROUP BY 산출년월, 사원코드, 보험사코드

	UNION ALL

	SELECT	산출년월
			,사원코드
			,보험사코드
			,'응당2~13' AS 유지율구분
			,SUM(모집고) AS 모집고
			,SUM(유지고) AS 유지고
	FROM	#유지율
	WHERE	유지율구분 LIKE '응당%'
	AND		유지회차 BETWEEN 2 AND 13
	GROUP BY 산출년월, 사원코드, 보험사코드

	/*************************************************************************************
	                 -- 10. 확정 2회~25회까지 개별 데이터 입력(시작)
	**************************************************************************************/
	SET	@i = 2

	WHILE @i <= 25
	BEGIN
		INSERT INTO #유지율(계약시작일자, 계약종료일자, 산출년월, 사원코드, 보험사코드, 유지회차, 유지율구분, 모집고, 유지고)
		SELECT	CONVERT(VARCHAR(6), DATEADD(MONTH, -@i + 1, @산출전년월 + '01'), 112) + '01' AS 계약시작일자
				,(CASE	WHEN @i = 2
						THEN
							@확정_계약종료일자
						ELSE
							CONVERT(VARCHAR(8), DATEADD(DAY, -1, CONVERT(VARCHAR(8), DATEADD(MONTH, -@i + 2, @산출전년월 + '01'), 112)), 112)
						END) AS 계약종료일자
				,@산출년월 AS 산출년월
				,사원코드 AS 사원코드
				,보험사코드 AS 보험사코드
				,@i AS 유지회차
				,'확정' + CONVERT(VARCHAR, @i) AS 유지율구분
				,ISNULL((
							SELECT	CONVERT(NUMERIC(18, 0), SUM(FLOOR(H.MC_1차년도 * (G.공유율 / 100))))
							FROM	#계약마스터_확정 AS G
							INNER JOIN
									#계약상태이력_모집 AS H
							ON		G.보험사코드 = H.보험사코드
							AND		G.증권번호 = H.증권번호
							WHERE	G.보험사코드 = A.보험사코드
							AND		G.사원코드 = A.사원코드
							AND		(CASE WHEN ISNULL(G.수정계약일자, '') <> '' THEN G.수정계약일자 ELSE G.계약일자 END)
									BETWEEN
									CONVERT(VARCHAR(6), DATEADD(MONTH, -@i + 1, @산출전년월 + '01'), 112) + '01'
									AND
									(CASE	WHEN @i = 2
											THEN
												@확정_계약종료일자
											ELSE
												CONVERT(VARCHAR(8), DATEADD(DAY, -1, CONVERT(VARCHAR(8), DATEADD(MONTH, -@i + 2, @산출전년월 + '01'), 112)), 112)
											END)
				), 0) AS 모집고
				,ISNULL((
							SELECT	CONVERT(NUMERIC(18, 0), SUM(FLOOR(H.MC_1차년도 * (G.공유율 / 100))))
							FROM	#계약마스터_확정 AS G
							INNER JOIN
									#계약상태이력_유지 AS H
							ON		G.보험사코드 = H.보험사코드
							AND		G.증권번호 = H.증권번호
							WHERE	G.보험사코드 = A.보험사코드
							AND		G.사원코드 = A.사원코드
							AND		(CASE WHEN ISNULL(G.수정계약일자, '') <> '' THEN G.수정계약일자 ELSE G.계약일자 END)
									BETWEEN
									CONVERT(VARCHAR(6), DATEADD(MONTH, -@i + 1, @산출전년월 + '01'), 112) + '01'
									AND
									(CASE	WHEN @i = 2
											THEN
												@확정_계약종료일자
											ELSE
												CONVERT(VARCHAR(8), DATEADD(DAY, -1, CONVERT(VARCHAR(8), DATEADD(MONTH, -@i + 2, @산출전년월 + '01'), 112)), 112)
											END)
                            AND		G.유지고반영여부 = 'Y' --해당 로직 위쪽에 반영되어 있음(참고할것)
				), 0) AS 유지고
		FROM	#계약마스터_확정 AS A
		WHERE	(CASE WHEN ISNULL(수정계약일자, '') <> '' THEN 수정계약일자 ELSE 계약일자 END)
				BETWEEN
				CONVERT(VARCHAR(6), DATEADD(MONTH, -@i + 1, @산출전년월 + '01'), 112) + '01'
				AND
				(CASE	WHEN @i = 2
						THEN
							@확정_계약종료일자
						ELSE
							CONVERT(VARCHAR(8), DATEADD(DAY, -1, CONVERT(VARCHAR(8), DATEADD(MONTH, -@i + 2, @산출전년월 + '01'), 112)), 112)
						END)
		GROUP BY 보험사코드, 사원코드

		SET @i = @i + 1
	END
	/*************************************************************************************
	                 -- 10. 확정 2회~25회까지 개별 데이터 입력(끝)
	**************************************************************************************/

	-- 11. 확정 합산데이터 입력
	INSERT INTO #유지율(산출년월, 사원코드, 보험사코드, 유지율구분, 모집고, 유지고)
	SELECT	산출년월
			,사원코드
			,보험사코드
			,'확정2~13' AS 유지율구분
			,SUM(모집고) AS 모집고
			,SUM(유지고) AS 유지고
	FROM	#유지율
	WHERE	유지율구분 LIKE '확정%'
	AND		유지회차 BETWEEN 2 AND 13
	GROUP BY 산출년월, 사원코드, 보험사코드

	UNION ALL

	SELECT	산출년월
			,사원코드
			,보험사코드
			,'확정2~25' AS 유지율구분
			,SUM(모집고) AS 모집고
			,SUM(유지고) AS 유지고
	FROM	#유지율
	WHERE	유지율구분 LIKE '확정%'
	AND		유지회차 BETWEEN 2 AND 25
	GROUP BY 산출년월, 사원코드, 보험사코드

	-- 12. 집계한 전체 데이터의 유지율 계산
	UPDATE	A
	SET		유지율 = (CASE	WHEN 유지고 = 0 AND 모집고 = 0
							THEN
								100
							ELSE
								(CASE	WHEN 유지고 = 0 OR 모집고 = 0
										THEN
											0
										ELSE
											ROUND(((유지고 / 1000) / (모집고 / 1000)) * 100, 1, 1)
										END)
							END)
	FROM	#유지율 AS A

	IF @작업구분 = 'I'
	BEGIN
		-- 결과 INSERT
		INSERT INTO 계약_유지율_보험사항목별(산출년월, 사원코드, 보험사코드, 유지율구분, 모집고, 유지고, 유지율)
		SELECT	산출년월, 사원코드, 보험사코드, 유지율구분, 모집고, 유지고, 유지율
		FROM	#유지율
		WHERE	(ISNULL(모집고, 0) <> 0 OR ISNULL(유지고, 0) <> 0)
		AND		사원코드 <> ''
		ORDER BY 산출년월, 사원코드
	END
	ELSE
	BEGIN
		-- 그 외에는 산출했을 때 결과 보여줌 (실제 데이터와 비교하기 위함)
		SELECT	계약시작일자, 계약종료일자
				,A.산출년월, A.사원코드, A.보험사코드, A.유지율구분, A.모집고, A.유지고, A.유지율
				,B.모집고 AS 실제모집고
				,B.유지고 AS 실제유지고
				,(A.모집고 - B.모집고) AS 모집고차이
				,(A.유지고 - B.유지고) AS 유지고차이
		FROM	#유지율 AS A
		LEFT OUTER JOIN
				계약_유지율_보험사항목별 AS B
		ON		A.산출년월 = B.산출년월
		AND		A.사원코드 = B.사원코드
		AND		A.보험사코드 = B.보험사코드
		AND		A.유지율구분 = B.유지율구분
		WHERE	(ISNULL(A.모집고, 0) <> 0 OR ISNULL(A.유지고, 0) <> 0)
		AND		A.유지율구분 NOT LIKE '%~%'
		ORDER BY A.산출년월, A.사원코드
	END

	DROP TABLE #계약상태이력_확정유지;
	DROP TABLE #계약상태이력_유지;
	DROP TABLE #계약상태이력_모집;

	DROP TABLE #계약마스터_응당;
	DROP TABLE #계약마스터_확정;
	DROP TABLE #계약_수금마스터;
	DROP TABLE #계약_수금마스터_확정;

	DROP TABLE #유지율;

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
