-- =============================================
-- Author:      김정기
-- Create date: 2019.04.10
-- Description: BCM수금이관 콤보드롭시 조회

-- 테스트 쿼리
-- select 증권번호,count(*)
-- From 수수료공유자 AS A
-- INNER JOIN
-- 		사원마스터v AS SA (NOLOCK) 
-- ON		A.사원코드 = SA.사원코드
-- AND		SA.재직구분 in ('001','100')
-- AND		A.사원코드 <> '000161'
-- where 공유율 NOT IN (0,100)
-- AND		A.수금사원코드 = '000055'
-- Group by 증권번호
-- order by A.증권번호

-- exec P_BcmCollectEscalation_BCM수금이관_QFP사원불러오기 N'000055',N'ISR112',N'0011353618',NULL,N'0000000767',N'0000000588'
-- select * From 계약마스터 where 증권번호 = '0011353618'
-- select * From 수수료공유자 where 증권번호 = '0011353618'
-- select * From 계약마스터_보유계약V where 증권번호 = '0011353618'
-- 테스트 쿼리

-- exec P_BcmCollectEscalation_BCM수금이관_QFP사원불러오기 N'000104',N'ISR101',N'217027009788',NULL,N'0000000765',N'0000000688'
-- exec P_BcmCollectEscalation_BCM수금이관_QFP사원불러오기 N'000039',N'ISR103',N'113328950',N'000039',N'0000000767',N'0000000341'

-- =============================================
CREATE PROCEDURE [dbo].[P_BcmCollectEscalation_BCM수금이관_QFP사원불러오기]
	@수금사원코드	VARCHAR(10) = ''
	,@보험사코드	VARCHAR(10) = ''
	,@증권번호		VARCHAR(50) = ''
	,@Mentor사번	VARCHAR(10) = ''
	,@본부			VARCHAR(10) = ''
	,@지점			VARCHAR(10) = ''
AS
BEGIN
    SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	--DROP TABLE #TMP_QFPORDER
	--DROP TABLE #TMP_QFP
	--DROP TABLE #TMPC_S
	--DROP TABLE #TMP_MENTOR
	--DROP TABLE #TMP_RetentionOrder
	--DROP TABLE #TMP_RetentionOrder_2
	--DROP TABLE #결과
	
	set @Mentor사번 = ISNULL(@Mentor사번,'')

	CREATE TABLE #TMP_QFPORDER(
	 사원코드	 VARCHAR(10)
	 ,보험사코드 VARCHAR(10)
	 ,사용인코드 VARCHAR(20)
	 ,증권번호	 VARCHAR(50)
	 ,공유율     NUMERIC(5,2) DEFAULT 0
	 ,위촉차월	 INT DEFAULT 0
	 ,월평균NMC  NUMERIC(18, 0) DEFAULT 0
	 ,유지율     NUMERIC(5,2) DEFAULT 0
	 ,구분		 VARCHAR(10)
	)
	
	--기준년도,기준반기 최고값 가져오기
	SELECT	  MAX(기준년도) AS 기준년도
			, MAX(기준반기) AS 기준반기
			, 사원코드
			, 위촉차월
			, 월평균NMC
			, 유지율
			, 영윤위결과
			, QFP대상여부
			--, 등록구분
	INTO	#TMP_사원_블루계약_QFP
	FROM	사원_블루계약_QFP
	WHERE	기준년도 = '2019'	-- 하드 코딩하였습니다. 2019.08.06 (08.09일날 배현숙부장님이 담당팀과 협업후 말씀해주시면 변경해야함)
	AND		기준반기 = '7'		-- 하드 코딩하였습니다. 2019.08.06 (08.09일날 배현숙부장님이 담당팀과 협업후 말씀해주시면 변경해야함)
	GROUP BY 사원코드
			, 위촉차월
			, 월평균NMC
			, 유지율
			, 영윤위결과
			, QFP대상여부
			--, 등록구분


	--1. 보험을 받을수있는사람만 추출
	SELECT	A.사원코드
			,SA.사원명
			,SA.본부
			,SA.본부명
			,SA.지점
			,SA.지점명
			,B.보험사코드
			,B.사용인코드
			, '' AS 증권번호
			,A.위촉차월
			,A.월평균NMC
			,A.유지율
	INTO	#TMP_QFP -- DROP TABLE #TMP_QFP
	FROM	#TMP_사원_블루계약_QFP AS A (NOLOCK)
	INNER JOIN
			사원_사용인코드 AS B (NOLOCK)
	ON		A.사원코드 = B.사원코드
	AND		ISNULL(B.사용인코드,'') <> ''
	AND		B.해촉일자 = '99991231'
	/*INNER JOIN
			계약마스터V AS C
	ON		A.사원코드 = C.수금사원코드
	AND		C.계약상태 IN ('C01','C07')*/
	INNER JOIN
			사원마스터v AS SA (NOLOCK) 
	ON		A.사원코드 = SA.사원코드
	AND		SA.재직구분 in ('001','100')
	WHERE	B.보험사코드 = @보험사코드
	AND		A.사원코드 <> @수금사원코드--본인빼기
	AND		SA.지점 = @지점 --해촉사원에 지점만가져오기...
	AND		A.QFP대상여부 = 'Y'
	ORDER BY 사원코드

	INSERT INTO #TMP_QFPORDER (사원코드, 보험사코드,사용인코드,증권번호,공유율,유지율,구분)
	SELECT 사원코드, 보험사코드, 사용인코드, 증권번호,0,유지율, 'QFP' 
	FROM #TMP_QFP
	

	--QFP 대상자 증권번호 가져오기
	SELECT	A.사원코드
			,A.본부
			,A.본부명
			,A.지점
			,A.지점명
			,A.보험사코드
			,A.사용인코드
			,B.증권번호 AS 증권번호
			,A.유지율
			,B.공유율
			,ROW_NUMBER() OVER( ORDER BY B.공유율 DESC, A.유지율 DESC, A.월평균NMC DESC, A.위촉차월 DESC ) AS 우선순위
	INTO	#TMPC_S추출
	FROM	#TMP_QFP AS A
	LEFT OUTER JOIN
			계약마스터_보유계약V AS B
	ON		A.사원코드 = B.모집_사원코드
	AND		B.보험사코드 = @보험사코드
	AND		B.증권번호	 = @증권번호



	--2. C/S 공유계약이 있는지
	SELECT	A.사원코드
			,A.보험사코드
			,A.사용인코드
			,A.증권번호
			,A.유지율
			,A.공유율
			,A.우선순위
	INTO	#TMPC_S결과
	FROM	#TMPC_S추출 AS A
	WHERE	A.증권번호 = @증권번호
	AND		A.보험사코드 = @보험사코드
	AND		A.사원코드 <> @수금사원코드


	INSERT INTO #TMP_QFPORDER (사원코드, 보험사코드,사용인코드,증권번호,공유율,유지율,구분)
	SELECT 사원코드, 보험사코드, 사용인코드, 증권번호,공유율,유지율, 'C/S' 
	FROM #TMPC_S결과


	--3. 멘토가있는지

	SELECT	A.사원코드 AS Mentor사번
			,A.사원명
			,A.본부
			,A.본부명
			,A.지점
			,A.지점명
			,A.보험사코드
			,A.사용인코드
			,A.증권번호
			,A.유지율
			--,C.사용인코드	
	INTO	#TMP_MENTOR
	FROM	#TMP_QFP AS A
	INNER JOIN
			사원마스터V AS B
	ON		A.사원코드 = B.사원코드
	LEFT OUTER JOIN
			사원_사용인코드 AS C
	ON		A.사원코드  = C.사원코드
	AND		ISNULL(A.사용인코드,'') <> ''
	AND		C.해촉일자 = '99991231'
	WHERE	A.사원코드 = @MENTOR사번
	AND		C.보험사코드 = @보험사코드

	INSERT INTO #TMP_QFPORDER (사원코드, 보험사코드,사용인코드,증권번호,공유율,유지율,구분)
	SELECT Mentor사번, '', 사용인코드, '',0,0, 'Mentor'
	FROM #TMP_MENTOR


	DELETE FROM -- C/S추출 결과 QFP추출결과중 동일한 사번이있으면 최하위 QFP삭제
	    #TMP_QFPORDER
	FROM
	    #TMP_QFPORDER AS aa
	INNER JOIN 
	    #TMPC_S결과 AS bb
	ON
	    bb.사원코드 = aa.사원코드
	WHERE 
		AA.구분= 'QFP'

	DELETE FROM -- #TMP_MENTOR 결과 QFP추출결과중 동일한 사번이있으면 최하위 QFP삭제
	    #TMP_QFPORDER
	FROM
	    #TMP_QFPORDER AS aa
	INNER JOIN 
	    #TMP_MENTOR AS bb
	ON
	    bb.Mentor사번 = aa.사원코드
	WHERE 
		AA.구분= 'QFP'
	

	--순서 정하기
	--1. C/S계약있는경우
	--2. 멘토인경우
	--3. 유지율이 높은경우
	--로 순서카운트
	select	A.*
			,case 구분 when 'C/S' then 1
					   when 'Mentor' then 2
					   else 3 end AS 순서
	INTO	#결과 
	From	#TMP_QFPORDER AS A


	SELECT  TOP 10 A.사원코드,B.사원명,A.보험사코드,A.사용인코드,A.증권번호,A.공유율,A.유지율,A.구분,A.순서,C.월평균NMC,C.위촉차월--,C.등록구분
	FROM	#결과 AS A
	INNER JOIN
			사원마스터V AS B
	ON		A.사원코드 = B.사원코드
	LEFT OUTER JOIN
			사원_블루계약_QFP AS C
	ON		A.사원코드 = C.사원코드
	AND		기준년도 = '2019'		-- 하드 코딩하였습니다. 2019.08.06 (08.09일날 배현숙부장님이 담당팀과 협업후 말씀해주시면 변경해야함)
	AND		기준반기 = '7'			-- 하드 코딩하였습니다. 2019.08.06 (08.09일날 배현숙부장님이 담당팀과 협업후 말씀해주시면 변경해야함)
	--ORDER BY  C.등록구분 DESC, A.순서 ASC, A.공유율 DESC, A.유지율 DESC,C.월평균NMC DESC, C.위촉차월 DESC --수기등록이 제일 위에 나와야해서 등록구분 추가
	ORDER BY  A.순서 ASC, A.공유율 DESC, A.유지율 DESC,C.월평균NMC DESC, C.위촉차월 DESC --수기등록이 제일 위에 나와야해서 등록구분 추가


	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END



