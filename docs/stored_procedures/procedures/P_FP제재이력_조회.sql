

-- =============================================
-- Author:		김진영
-- Create date: <2019-01-23>
-- Description:	<Description,,>
-- SELECT * from 사원_제재이력관리
-- SELECT top 100 RM성명, MP성명,* from 사원마스터V
-- exec P_FP제재이력_조회 null, null, '','','0000000001','','t','t','t','t','t','t','t','t'
-- update 사원_제재이력관리 set 상위MGR상이 = '' where 상위MGR상이 is null
--insert into 사원_제재이력관리(접수일자, 사원코드, 세부사항, 제재양정, 위반세부) values ('20190121', '150930', '테스트데이터입니다.', '02', '02')
-- =============================================
CREATE PROCEDURE [dbo].[P_FP제재이력_조회]
	@조회시작월			varchar(6)='',
	@조회종료월			varchar(6)='',
	@사원코드			varchar(10)='',
	@상위MGR상이		varchar(1)='',
	@점포코드			varchar(10)='',
--	@누적점수용사원코드	varchar(10)='',
	@제재기관구분		varchar(2)='',
	@주의				varchar(1)='',
	@경고				varchar(1)='',
	@영정1				varchar(1)='',
	@영정2				varchar(1)='',
	@해임				varchar(1)='',
	@해촉				varchar(1)='',
	@면책				varchar(1)='',
	@영정3				varchar(1)=''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	select @조회시작월 = isnull(@조회시작월, '200101')
	select @조회종료월 = isnull(@조회종료월, '999912')

	 -- drop table #tmp_FP
	  create table #tmp_FP(
	   사원코드    varchar(10), 
	   직전일년    int default 0,
	   누적점수    int default 0
	   --최종처분이후누적점수  int default 0
	 )
	 -- 직책별, 사원코드별로, 집계
	INSERT INTO #TMP_FP(사원코드, 누적점수)

	SELECT A.사원코드,ISNULL(SUM(A.제재점수),0) AS 누적점수
	FROM 사원_제재이력관리 A(NOLOCK)
	INNER JOIN (select 원심_일련번호,사원코드,MAX(조치일자) AS 조치일자 from 사원_제재이력관리 group by 원심_일련번호,사원코드) B ON B.조치일자 = A.조치일자 AND B.원심_일련번호 = A.원심_일련번호
	WHERE ISNULL(A.조치일자,'') <> ''
	GROUP BY A.사원코드

	UPDATE A SET 직전일년 = 직전일년누적
	FROM #TMP_FP A
	INNER JOIN (
	SELECT B.사원코드,ISNULL(SUM(B.제재점수),0) 직전일년누적 FROM #TMP_FP A
	INNER JOIN 사원_제재이력관리 B ON A.사원코드 = B.사원코드 AND B.조치일자 BETWEEN CONVERT(VARCHAR(8),DATEADD(YEAR,-1,GETDATE()),112) AND CONVERT(VARCHAR(8),GETDATE(),112)
	INNER JOIN (select 원심_일련번호,사원코드,MAX(조치일자) AS 조치일자 from 사원_제재이력관리 group by 원심_일련번호,사원코드) C ON C.조치일자 = B.조치일자 AND C.원심_일련번호 = B.원심_일련번호
	GROUP BY B.사원코드) B ON A.사원코드 = B.사원코드

	
	-- #TMP_FP 끝

    SELECT	a.일련번호
			,a.원심_일련번호
			,a.접수일자
			,a.사원코드
			, b.사원명
			, b.본부명
			, b.지점명
			, b.직책
			, b.위촉일자
			, b.해촉일자
			, b.재직구분명
			
			, a.제재기관구분
			, a.제재기관코드

			, a.위반기간시작일 , a.위반기간종료일
			, a.위반세부
			, a.비고
			, a.구분
			, a.제재양정항목
			, a.정지시작일, a.정지종료일
			, a.영윤위제재양정항목
			, a.세부사항
			, a.조항
			, a.경감여부
			, a.증권번호
			, '' AS 증번건수
			, a.상위MGR상이
			, a.LMS통지
			, a.제재확정일
			, a.조치일자
			, a.위원회개최일
			, a.제재시효만료일
			, a.제재점수
			, a.재심의여부
			, a.귀속영윤위월
			, a.최종여부
			, a.금융사고여부

			, a.Mentor AS 멘토코드
			, mentorM.사원명 AS 멘토명
			, a.MP
			, MPM.사원명 AS 지점장명
			, a.EP
			, EPM.사원명 AS	본부장명
			, b.Mentor사번 AS 마스터Mentor
			, b.MP사번 AS 마스터MP
			, b.EP사번 AS 마스터EP
			
			, TMP.직전일년 AS 직전1년제재점수
			, TMP.누적점수 AS 총제재점수

	FROM 사원_제재이력관리 a
	inner join 사원마스터V b on a.사원코드 = b.사원코드
	LEFT OUTER join 사원마스터V mentorM on a.Mentor = mentorM.사원코드
	LEFT OUTER JOIN 사원마스터V MPM on a.MP = MPM.사원코드
	LEFT OUTER JOIN 사원마스터V EPM on a.EP = EPM.사원코드
	inner join F_ORG_TopDown(@점포코드) c on c.점포코드 = b.직상점포코드
	LEFT OUTER JOIN  #tmp_FP TMP ON a.사원코드 = TMP.사원코드

	WHERE a.사원코드 LIke @사원코드 + '%'
	AND a.귀속영윤위월 BETWEEN @조회시작월 AND @조회종료월
	AND a.상위MGR상이 LIke @상위MGR상이 + '%'
	AND a.제재기관구분 LIKE @제재기관구분 +'%' 
	AND (영윤위제재양정항목 = (CASE WHEN @주의 = 't' THEN '01' ELSE '' END)
	OR		영윤위제재양정항목 = (CASE WHEN @경고 = 't' THEN '02' ELSE '' END)
	OR		영윤위제재양정항목 = (CASE WHEN @영정1 = 't' THEN '03' ELSE '' END)
	OR		영윤위제재양정항목 = (CASE WHEN @영정2 = 't' THEN '04' ELSE '' END)
	OR		영윤위제재양정항목 = (CASE WHEN @해임 = 't' THEN '05' ELSE '' END)
	OR		영윤위제재양정항목 = (CASE WHEN @해촉 = 't' THEN '06' ELSE '' END)
	OR		영윤위제재양정항목 = (CASE WHEN @면책 = 't' THEN '07' ELSE '' END)
	OR		영윤위제재양정항목 = (CASE WHEN @영정3 = 't' THEN '08' ELSE '' END)
	)

	ORDER BY a.원심_일련번호,c.순서3, 사원코드,구분 , a.위반기간시작일 desc

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

