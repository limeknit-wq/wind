

/******************************************************
-- 작성일	:	2019.05.03
-- 작성자	:	B.S.H
-- 설명		:	엑셀 업로드 화면 

-- 변경이력	: 
-- 참고사항	: 
     1.기타지급/공제 : RAW_기타공제_엑셀     -> Pay_지급수수료_예외처리_지급공제(구분명 = '기타공제')
	 2.기타지급/공제 : RAW_조서상선지급_엑셀 -> Pay_지급수수료_예외처리_지급공제(구분명 = '조서상선지급(생보)/(손보)')

	 3.구분명 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS330'

-- Drop Proc P_지급수수료_예외처리_지급공제_조회

-- EXEC P_지급수수료_예외처리_지급공제_조회 '201901','전체','','ADMIN'
*******************************************************/
CREATE PROCEDURE [dbo].[P_지급수수료_예외처리_지급공제_조회]
  @지급년월	      AS VARCHAR(6)  = '' 
 ,@작업구분       AS VARCHAR(20)  = ''   --전체,기타공제,조서상선지급
 ,@사원코드	      AS VARCHAR(10) = ''
 ,@등록사원코드	  AS VARCHAR(10) = ''
AS
BEGIN
SET NOCOUNT ON;

DECLARE  @구분코드 VARCHAR(10) = ''
        ,@구분명   VARCHAR(50) = ''


	 --10001(기타공제)
	 IF @작업구분 = '기타공제'  
	 BEGIN
	      SET @구분코드 = '10001'
     END
     ELSE   --10002(조서상선지급(생보)),10003(조서상선지급(손보))
	 BEGIN
	      SET @구분코드 = '10002'
     END

     IF @작업구분 <> '조서상선지급' --전체, 10001(기타공제)
	 BEGIN
	      SELECT A.지급년월
	            ,A.사원코드,B.사원명
	  	        ,A.구분코드
	  	        ,A.구분명
	  	        ,A.과표여부
	  	        ,A.기지급공제여부
	  	        ,A.원천세공제여부
	  	        ,A.지급공제항목
	  	        ,A.지급공제액
	  	        ,A.비고
                     
	  	        ,A.등록자,C.사원명 AS 등록자명
                ,A.등록일자
	        FROM Pay_지급수수료_예외처리_지급공제 A (NOLOCK)
	             INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
	  	         LEFT OUTER JOIN 사원마스터 C (NOLOCK) ON A.등록자 = C.사원코드
	       WHERE A.지급년월 = @지급년월
	         AND (CASE WHEN @작업구분 = '전체' THEN '1' ELSE A.구분코드 END)
	  	       = (CASE WHEN @작업구분 = '전체' THEN '1' ELSE @구분코드  END)
	         AND (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
	  	       = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)
           ORDER BY A.구분코드,A.사원코드
	       ;
    END
    ELSE IF @작업구분 = '조서상선지급' --10002(조서상선지급(생보)),10003(조서상선지급(손보))
	BEGIN
	      SELECT A.지급년월
	            ,A.사원코드,B.사원명
	  	        ,A.구분코드
	  	        ,A.구분명
	  	        ,A.과표여부
	  	        ,A.기지급공제여부
	  	        ,A.원천세공제여부
	  	        ,A.지급공제항목
	  	        ,A.지급공제액
	  	        ,A.비고
                     
	  	        ,A.등록자,C.사원명 AS 등록자명
                ,A.등록일자
	        FROM Pay_지급수수료_예외처리_지급공제 A (NOLOCK)
	             INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
	  	         LEFT OUTER JOIN 사원마스터 C (NOLOCK) ON A.등록자 = C.사원코드
	       WHERE A.지급년월 = @지급년월
	         AND A.구분코드 <> '10001'  --10001(기타공제) 제외
	         AND (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
	  	       = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)
           ORDER BY A.구분코드,A.사원코드
	       ;
    END	

 	  	   
END


