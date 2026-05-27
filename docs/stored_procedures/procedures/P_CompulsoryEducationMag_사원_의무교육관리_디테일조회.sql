

-- =============================================
-- Author:		김진영
-- Create date: <2019-01-25>
-- Description:	<Description,,>
-- SELECT * from 사원_의무교육관리 where 직상점포코드 = '0000000001'
-- select top 100 * from 사원마스터v 
-- delete from 사원_의무교육관리_마스터
-- exec P_CompulsoryEducationMag_사원_의무교육관리_디테일조회 '', '01', '0000000340'
-- insert into 사원_의무교육관리(대상년도, 대상분기, 교육과정, 대상사원코드) values ('2019', '2', '01', '000506')
-- =============================================
CREATE PROCEDURE [dbo].[P_CompulsoryEducationMag_사원_의무교육관리_디테일조회]
@사원코드		varchar(10)='',
@교육구분		varchar(2)='',
@점포코드		varchar(10)='',
@신청년도		varchar(4) ='',
@신청분기		varchar(1) =''

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

--	SELECT m.본부명, m.지점명, m.직책, m.사원명, 대상사원코드 as 사원코드, a.담당Mentor AS 멘토코드
--	, m2.사원명 AS 멘토명
--	, 수료여부, 수료일자, 대상년도, 대상분기, 교육구분, m2.사원명 AS 담당Mentor성명, m.성별, m.본부 as 본부코드, m.지점 as 지점코드
--	,0 AS 선택
--	FROM 사원_의무교육관리 a
--	inner join 사원마스터V m on a.대상사원코드 = m.사원코드
--	left outer join 사원마스터V m2 on a.담당Mentor = m2.사원코드
--	INNER JOIN F_ORG_TOPDOWN(@점포코드) C ON C.점포코드 = M.직상점포코드
--	
--	WHERE 대상사원코드 LIke @사원코드 + '%'
--		AND a.교육구분 LIKE @교육구분 + '%'
--		AND a.대상년도 = @신청년도
--		AND a.대상분기 = @신청분기
	DECLARE @기준일자		VARCHAR(8)

	-- 1. MITC 1과정 ( 분기별, 위촉 2차월 ~ 6차월 이내, Mentee  )
	IF (@교육구분 = '01') BEGIN 
		SET @기준일자 = CASE @신청분기	WHEN '1' THEN @신청년도+'0401'
										WHEN '2' THEN @신청년도+'0701'
										WHEN '3' THEN @신청년도+'1001'
										WHEN '4' THEN CONVERT(VARCHAR(8),DATEADD(YEAR,1,@신청년도),112)
						END	

		SELECT	ISNULL(C.대상년도, @신청년도)	AS 대상년도
		,		ISNULL(C.대상분기, @신청분기)	AS 대상분기
		,		ISNULL(C.교육구분, @교육구분)	AS 교육구분
		,		M.본부명
		,		M.지점명
		,		M.지점 AS 지점코드
		,		M.사원명
		,		M.사원코드
		,		M.Mentor사번 AS 멘토코드
		,		M2.사원명 AS 멘토명
		,		시점_위촉차월
		,		M.직책명_new AS 직책
		,		ISNULL(C.수료여부, '')			AS 수료여부
		,		ISNULL(C.수료일자, '')			AS 수료일자
		,		0 AS 선택

		FROM 사원마스터V M
		INNER JOIN	(
						SELECT 사원코드, DBO.UFN_GET_위촉차월수(사원코드, @기준일자) 시점_위촉차월   
						FROM 사원마스터(NOLOCK)
		) B ON M.사원코드 = B.사원코드
		LEFT OUTER JOIN 사원_의무교육관리 C ON M.사원코드 = C.대상사원코드
		LEFT OUTER JOIN 사원마스터V M2 ON M2.사원코드 = M.Mentor사번

		WHERE M.재직구분 ='001'   -- 위촉자.
		AND ISNULL(M.위촉일자,'') <> ''
		AND M.본부 <> '0000000180'  -- 본사직원 제외...
		AND M.직책코드_NEW = '00025'  -- 직책,  MENTEE : 00025
		AND B.시점_위촉차월 BETWEEN 2 AND 6
		--AND ISNULL(C.대상분기, @신청분기) = @신청분기
		AND @점포코드 = M.지점
	END


	-- 1. MITC 2과정 ( 분기별, 위촉 2차월 ~ 6차월 이내, Mentee  )
	IF (@교육구분 = '02') BEGIN 
		SET @기준일자 = CASE @신청분기	WHEN '1' THEN @신청년도+'0701' 
										WHEN '2' THEN CONVERT(VARCHAR(8),DATEADD(YEAR,1,@신청년도),112)
						END

		SELECT	@신청년도						AS 대상년도
		,		@신청분기						AS 대상분기
--		,		ISNULL(C.교육구분, @교육구분)	AS 교육구분
		,		@교육구분						AS 교육구분
		,		M.본부명
		,		M.지점명
		,		M.지점							AS 지점코드
		,		M.사원명
		,		M.사원코드
		,		M.Mentor사번 AS 멘토코드
		,		M2.사원명 AS 멘토명
		,		@신청분기 신청분기
		,		M.직책명_new AS 직책

		,		시점_위촉차월

		,		CASE	WHEN C.교육구분 <> '02' THEN 'N' 
						WHEN C.교육구분 = '02' THEN ISNULL(C.수료여부, 'N')
						ELSE ISNULL(C.수료여부, '')		
						END AS 수료여부

		,		CASE	WHEN C.교육구분 <> '02' THEN '' 
						WHEN C.교육구분 = '02' THEN ISNULL(C.수료일자, '')	
						ELSE ISNULL(C.수료일자, '')	
						END	AS 수료일자
		,		0 AS 선택

		FROM 사원마스터V M
		INNER JOIN	(
						SELECT 사원코드, DBO.UFN_GET_위촉차월수(사원코드, @기준일자) 시점_위촉차월   
						FROM 사원마스터(NOLOCK)
		) B ON M.사원코드 = B.사원코드
		LEFT OUTER JOIN 사원_의무교육관리 C ON M.사원코드 = C.대상사원코드
		LEFT OUTER JOIN 사원마스터V M2 ON M2.사원코드 = M.Mentor사번

		WHERE M.재직구분 ='001'   -- 위촉자.
		AND ISNULL(M.위촉일자,'') <> ''
		AND M.본부 <> '0000000180'  -- 본사직원 제외...
		AND M.직책코드_NEW = '00025'  -- 직책,  MENTEE : 00025
		AND B.시점_위촉차월 BETWEEN 7 AND 12
		AND EXISTS (
					SELECT 1 FROM 사원_의무교육관리 AA
					WHERE AA.대상사원코드 = M.사원코드
					AND AA.교육구분 = '01'
					AND AA.수료여부 = 'Y'
		)
--		AND (
--				CASE	WHEN EXISTS (
--							SELECT 1 FROM 사원_의무교육관리 AA
--							WHERE AA.대상사원코드 = M.사원코드
--							AND AA.교육구분 = '02'
--						)
--						THEN C.교육구분
--						ELSE @교육구분
--						END
--		) = @교육구분
		AND	C.교육구분 = (
				CASE	WHEN EXISTS (
							SELECT 1 FROM 사원_의무교육관리 AA
							WHERE AA.대상사원코드 = M.사원코드
							AND AA.교육구분 = '02'
						)
						THEN @교육구분
						ELSE '01'
						END
		)
		AND @점포코드 = M.지점
	END

-- 3. Mentor TC ( 반기별, 위임차월 1차월 이후 )
	IF (@교육구분 = '03') BEGIN 
		SET @기준일자 = CASE @신청분기	WHEN '1' THEN @신청년도+'0701' 
										WHEN '2' THEN CONVERT(VARCHAR(8),DATEADD(YEAR,1,@신청년도),112)
						END

		SELECT	@신청년도						AS 대상년도
		,		@신청분기						AS 대상분기
--		,		ISNULL(C.교육구분, @교육구분)	AS 교육구분
		,		@교육구분						AS 교육구분
		,		M.본부명
		,		M.지점명
		,		M.지점							AS 지점코드
		,		M.사원명
		,		M.사원코드
		,		M.Mentor사번 AS 멘토코드
		,		M2.사원명 AS 멘토명
		,		직책위임차월
		
		,		M.직책명_new AS 직책

		,		CASE	WHEN C.교육구분 <> '03' THEN 'N' 
						WHEN C.교육구분 = '03' THEN ISNULL(C.수료여부, 'N')
						WHEN C.교육구분 IS NULL THEN ISNULL(C.수료여부, 'N')		
						END AS 수료여부

		,		CASE	WHEN C.교육구분 <> '03' THEN ''
						WHEN C.교육구분 = '03' THEN ISNULL(C.수료일자, '')
						WHEN C.교육구분 IS NULL THEN ISNULL(C.수료일자, '')	
						END	AS 수료일자
		,		0 AS 선택

		FROM 사원마스터V M
		INNER JOIN	(
						SELECT 사원코드, dbo.UFN_GET_직책차월수(사원코드, '00023', @기준일자) 직책위임차월     
						FROM 사원마스터(NOLOCK)
		) B ON M.사원코드 = B.사원코드
		LEFT OUTER JOIN 사원_의무교육관리 C ON M.사원코드 = C.대상사원코드
		LEFT OUTER JOIN 사원마스터V M2 ON M2.사원코드 = M.Mentor사번

		WHERE M.재직구분 ='001'   -- 위촉자.
		AND ISNULL(M.위촉일자,'') <> ''
		AND M.본부 <> '0000000180'  -- 본사직원 제외...
		AND M.직책코드_NEW = '00025'  -- 직책,  MENTEE : 00025
		AND b.직책위임차월 >= 1
		AND EXISTS (
					SELECT 1 FROM 사원_의무교육관리 AA
					WHERE AA.대상사원코드 = M.사원코드
					AND AA.교육구분 = '02'
					AND AA.수료여부 = 'Y'
		)
		AND C.교육구분 = (
				CASE	WHEN EXISTS (
							SELECT 1 FROM 사원_의무교육관리 AA
							WHERE AA.대상사원코드 = M.사원코드
							AND AA.교육구분 = '03'
						)
						THEN @교육구분
						ELSE '02'
						END
		)
		AND M.지점 = @점포코드
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


END
