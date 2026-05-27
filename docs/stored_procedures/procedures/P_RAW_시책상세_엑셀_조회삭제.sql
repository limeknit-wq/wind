


/******************************************************
-- 작성일	:	2019.05.03
-- 작성자	:	B.S.H
-- 설명		:	엑셀 업로드 화면 

-- 변경이력	: 
-- 참고사항	: 
     1.TABLE : RAW_시책상세_엑셀
	 2.엑셀업로드 : 기존 자료 삭제후 저장(UPDATE 없음)

	 3.구분명 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS330'

-- Drop Proc P_RAW_시책상세_엑셀_조회삭제

-- EXEC P_RAW_시책상세_엑셀_조회삭제 'S','201901','시책금','','ADMIN'
*******************************************************/
CREATE PROCEDURE [dbo].[P_RAW_시책상세_엑셀_조회삭제]
  @MOD		    AS VARCHAR(2)  = ''    --S:조회, D:삭제
 ,@지급년월	    AS VARCHAR(6)  = ''
 ,@작업구분	    AS VARCHAR(50) = ''  --시책금,시책물품
 ,@사원코드	    AS VARCHAR(10) = ''
 ,@등록사원코드	AS VARCHAR(10) = ''
AS
BEGIN
	
	SET NOCOUNT ON;

	--1.삭제시
	IF @MOD = 'D'
	BEGIN
		 DELETE FROM RAW_시책상세_엑셀 WHERE 지급년월 = @지급년월 AND 구분명 = @작업구분;

		 IF @작업구분 = '시책금'
		    --00001(시책금)
		    DELETE FROM Pay_지급수수료_예외처리_시책상세 WHERE 지급년월 = @지급년월 AND 구분코드 = '00001' 
         ELSE
		    --00002(시책물품(생보)),00003(시책물품(손보))
		    DELETE FROM Pay_지급수수료_예외처리_시책상세 WHERE 지급년월 = @지급년월 AND 구분코드 <> '00001' 
	END

	--3.조회시
	ELSE IF @MOD = 'S'
	BEGIN
		  SELECT A.지급년월,A.구분명
		        ,A.사원코드,B.사원명
			    ,A.보험사명,A.시상구분,A.시상내역,A.시상금
			    ,A.등록자,C.사원명 AS 등록자명
			    ,A.등록일자
		    FROM RAW_시책상세_엑셀 A (NOLOCK)
		         INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
		         LEFT OUTER JOIN 사원마스터 C (NOLOCK) ON A.등록자 = C.사원코드
		   WHERE A.지급년월 = @지급년월 
		     AND A.구분명 = @작업구분
		     AND (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
		       = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)
            ORDER BY A.보험사명,A.사원코드
	END
   
END


