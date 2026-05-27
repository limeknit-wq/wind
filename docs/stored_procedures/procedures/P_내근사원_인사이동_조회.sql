-- =============================================
-- Author:      김진영
-- Create date: 2018/10/16
-- Description: 내근사원 관리 - 인사이동

-- SELECT * from 사원_내근_인사이동

-- INSERT INTO 사원_내근_인사이동(사원코드 ,인사발령일자 ,내용 ,발령전 ,발령후 ,비고 ,등록사원코드 ,등록일자)VALUES('admin' ,'관리자' ,'test' ,'test' ,'test','test' ,'관리자' ,GETDATE())
-- EXEC P_내근사원_인사이동_조회 '0000000001','','','','','','2018','','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_내근사원_인사이동_조회]
	@점포코드				AS NVARCHAR(10)
	,@사원명				AS NVARCHAR(20)
	,@사원코드				AS NVARCHAR(10)
	,@위해촉구분			AS NVARCHAR(10)
	,@직책코드				AS NVARCHAR(20)
	,@내역유무				AS NVARCHAR(2)
	,@조회기준년			AS NVARCHAR(4)
	,@사대보험가입여부		AS VARCHAR(1)
	,@장애인여부			AS VARCHAR(1)
	,@고용촉진대상자여부	AS VARCHAR(1)
AS
BEGIN
    SET NOCOUNT ON;
	

  select *  into #결과 
  from  (
	-- 임시테이블생성
    SELECT  B.본부명
            ,ISNULL(B.지사명,'') AS 지사명
            ,ISNULL(B.지점명,'') AS 지점명
            ,B.사원코드,B.사원명,B.입사일자
            ,B.직책 AS 직책명, B.직책코드,B.재직구분명
			,B.재직구분
            ,A.인사발령일자,A.내용,A.발령전,A.발령후,A.비고
			,SD.사대보험가입여부	AS 사대보험가입여부
			,SD.장애인여부			AS 장애인여부
			,SD.고용촉진대상자여부	AS 고용촉진대상자여부
			,datediff(year,B.입사일자,@조회기준년+'1230')+1 근속년수
	--INTO #결과 -- 임시테이블
    FROM    사원마스터V AS B (NOLOCK)
	INNER JOIN	     F_ORG_TopDown(@점포코드) AS C ON B.직상점포코드 = C.점포코드 AND B.내근여부 = 'T'
    LEFT OUTER JOIN  사원_내근_인사이동 AS A (NOLOCK) ON A.사원코드 = B.사원코드    AND ISNULL(left(A.인사발령일자 ,4),'') = @조회기준년 --	like @조회기준년+'%'

	-- LEFT OUTER JOIN  사원_내근_승급상훈 AS A (NOLOCK) ON A.사원코드 = B.사원코드    AND ISNULL(left(A.인사발령일자 ,4),'') = @조회기준년 --	like @조회기준년+'%'

	LEFT OUTER JOIN 사원_상세1 AS SD (NOLOCK)
	ON B.사원코드 = SD.사원코드
	
    WHERE   ISNULL(A.사원코드	,'')			like @사원코드+'%'
	AND		ISNULL(B.사원명		,'')			like @사원명+'%'
	--AND		ISNULL(B.재직구분명	,'')			like @위해촉구분+'%'
	AND		ISNULL(B.직책코드	,'')			like @직책코드+'%'
	AND		SD.사대보험가입여부					like @사대보험가입여부+'%'
	AND		SD.장애인여부						like @장애인여부+'%'
	AND		SD.고용촉진대상자여부				like @고용촉진대상자여부+'%'
    and     not exists(select 'x' from 사원_내근_승급상훈 where 사원코드 = B.사원코드    AND ISNULL(left(인사발령일자 ,4),'') = @조회기준년 ) -- 아래, 승급승훈이 있는사람 제외...

	union all

	 SELECT  B.본부명
            ,ISNULL(B.지사명,'') AS 지사명
            ,ISNULL(B.지점명,'') AS 지점명
            ,B.사원코드,B.사원명,B.입사일자
            ,B.직책 AS 직책명, B.직책코드 ,B.재직구분명
			,B.재직구분
            ,A.인사발령일자,A.내용,A.발령전,A.발령후,A.비고
			,SD.사대보험가입여부	AS 사대보험가입여부
			,SD.장애인여부			AS 장애인여부
			,SD.고용촉진대상자여부	AS 고용촉진대상자여부
			,datediff(year,B.입사일자,@조회기준년+'1230')+1 근속년수
	--INTO #결과 -- 임시테이블
    FROM    사원마스터V AS B (NOLOCK)
	INNER JOIN	     F_ORG_TopDown(@점포코드) AS C ON B.직상점포코드 = C.점포코드 AND B.내근여부 = 'T' 
	inner JOIN  사원_내근_승급상훈 AS A (NOLOCK) ON A.사원코드 = B.사원코드    AND ISNULL(left(A.인사발령일자 ,4),'') = @조회기준년 --	like @조회기준년+'%'
	LEFT OUTER JOIN 사원_상세1 AS SD (NOLOCK)
	ON B.사원코드 = SD.사원코드
	
    WHERE   ISNULL(A.사원코드	,'')			like @사원코드+'%'
	AND		ISNULL(B.사원명		,'')			like @사원명+'%'
	--AND		ISNULL(B.재직구분명	,'')			like @위해촉구분+'%'
	AND		ISNULL(B.직책코드	,'')			like @직책코드+'%'
	AND		SD.사대보험가입여부					like @사대보험가입여부+'%'
	AND		SD.장애인여부						like @장애인여부+'%'
	AND		SD.고용촉진대상자여부				like @고용촉진대상자여부+'%'
	) AA

	ORDER BY 
	AA.직책코드 ,
	AA.사원코드 DESC, AA.사원명
 

	IF @위해촉구분 = '위촉' -- 내역 없음
	 	BEGIN
 	       DELETE FROM #결과
		   where 재직구분명 in ('해촉','퇴직')
		     
	     END
	
	IF @위해촉구분 = '해촉' -- 내역 없음
	 	BEGIN
 	       DELETE FROM #결과
		   where 재직구분명 in ('위촉','재직')
		     
	   END

	   select * FROM #결과
 

	-- select * from 사원_상세1
/*
	IF @내역유무 = 'N' -- 내역 없음
	BEGIN
		DELETE FROM #결과
		FROM #결과 R
		INNER JOIN 사원_내근_인사이동 A (nolock)
		ON R.사원코드 = A.사원코드
	END
	ELSE IF @내역유무 = 'Y' -- 내역 잇음
		DELETE FROM #결과
		WHERE 사원코드 not in (select 사원코드 from 사원_내근_인사이동 A (nolock))
*/
	--DROP TABLE  #결과
	-- 최종결과조회
	--SELECT * FROM #결과

END
