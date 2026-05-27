
/***************************************************************
-- 작성일	:	2019.02.13
-- 작성자	:	B.S.H
-- 설명		:	직급 중복 체크

-- Drop Proc P_직급_중복체크

-- EXEC P_직급_중복체크 '직급'  
-- EXEC P_직급_중복체크 '조직'  
***************************************************************/
CREATE PROC [dbo].[P_직급_중복체크]
  @구분    VARCHAR(10)  --직급/조직
AS  
SET NOCOUNT ON;

 DECLARE
	     @회사코드  VARCHAR(10) = '0000000001' --메트라이프금융서비스
		,@시작년월	VARCHAR(6) = '201604'
		,@작업년월	VARCHAR(6) = ''
		,@종료년월	VARCHAR(6) = ''

BEGIN

--로컬 테이블 생성
/*
-- drop table 직급_중복체크
CREATE TABLE 직급_중복체크(
  구분     VARCHAR(10)  null,
  업적년월 VARCHAR(6)  null,
  사원코드 VARCHAR(10) null,
  건수     INT DEFAULT 0
)
*/
CREATE TABLE #결과(
  업적년월 VARCHAR(6)  null,
  사원코드 VARCHAR(10) null,
  건수     INT DEFAULT 0
)

    SELECT @작업년월 = '201601';
    SELECT @종료년월 = CONVERT(VARCHAR(6),GETDATE(),112);
       
 		     
	WHILE (@작업년월 <= @종료년월)
	BEGIN
	     IF @구분 = '직급'
		 BEGIN
	         --1.월별 중복값 체크
		     INSERT #결과(업적년월, 사원코드, 건수)
		     SELECT @작업년월, 사원코드, COUNT(*) CNT
			   FROM 사원_직급변경이력
			  WHERE (@작업년월 BETWEEN LEFT(시작일자,6) AND LEFT(종료일자,6))
			  GROUP BY 사원코드
			  HAVING COUNT(*) > 1
		 END
	     IF @구분 = '조직'
		 BEGIN
	         --1.월별 중복값 체크
		     INSERT #결과(업적년월, 사원코드, 건수)
		     SELECT @작업년월, 사원코드, COUNT(*) CNT
			   FROM 사원점포변경이력
			  WHERE (@작업년월 BETWEEN LEFT(시작년월,6) AND LEFT(종료년월,6))
			  GROUP BY 사원코드
			  HAVING COUNT(*) > 1
		 END
			 --2.다음달      
			 SELECT @작업년월 = CONVERT(VARCHAR(6),DATEADD(MONTH,+1,@작업년월+'01'),112);
	END	

    DELETE FROM 직급_중복체크 WHERE 구분 = @구분;

    INSERT INTO 직급_중복체크(구분, 업적년월, 사원코드, 건수)
	SELECT @구분, 업적년월, 사원코드, 건수
	  FROM #결과
	  
    --SELECT *  FROM 사원_직급변경이력  WHERE 사원코드 = '000145'
    SELECT A.사원코드, MAX(B.사원명) AS 사원명, MIN(A.업적년월) AS 최소_시작년월, MAX(A.업적년월) AS 최대_종료년월
	  FROM 직급_중복체크 A
	       LEFT OUTER JOIN 사원마스터 B ON A.사원코드 = B.사원코드
     WHERE A.구분 = @구분
     GROUP BY A.사원코드
     ORDER BY A.사원코드
END

