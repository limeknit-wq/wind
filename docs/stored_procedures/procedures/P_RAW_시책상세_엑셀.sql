

/******************************************************
-- 작성일	:	2019.05.03
-- 작성자	:	B.S.H
-- 설명		:	엑셀 업로드 화면 

-- 변경이력	: 
-- 참고사항	: 
     1.TABLE : RAW_시책상세_엑셀
	 2.엑셀업로드 : 기존 자료 삭제후 저장(UPDATE 없음)

	 3.구분명 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS330'

-- Drop Proc P_RAW_시책상세_엑셀

-- EXEC P_RAW_시책상세_엑셀 'S','201901','','','','','',0,'ADMIN'
*******************************************************/
CREATE PROCEDURE [dbo].[P_RAW_시책상세_엑셀]
  @MOD		    AS VARCHAR(2)
 ,@지급년월	    AS VARCHAR(6)  = ''
 ,@구분명	    AS VARCHAR(50) = ''  --시책금,시책물품(생보),시책물품(손보)
 ,@사원코드	    AS VARCHAR(10) = ''
 ,@보험사명	    AS VARCHAR(50) = ''
 ,@시상구분	    AS VARCHAR(50) = ''
 ,@시상내역	    AS VARCHAR(100) = ''
 ,@시상금	    AS NUMERIC(18, 0) = 0
 ,@등록사원코드	AS VARCHAR(10) = ''
AS
BEGIN
	
	SET NOCOUNT ON;

	IF @보험사명 = 'undefined' SET @보험사명 = ''
	IF REPLACE(@시상금,',','') = ''  SET @시상금 = 0;

	--1.저장
	IF @MOD = 'I'
	BEGIN
		 INSERT INTO RAW_시책상세_엑셀 
			(지급년월,구분명,사원코드,보험사명,시상구분,시상내역,시상금,등록자,등록일자)
		 VALUES (
				 @지급년월
				,@구분명
				,@사원코드
				,@보험사명
				,@시상구분
				,@시상내역
				,@시상금
				,@등록사원코드
				,GETDATE()	
		        )
	END--END IF @MOD = 'IU'

	--2.삭제시
	ELSE IF @MOD = 'D'
	BEGIN
		 DELETE FROM RAW_시책상세_엑셀 WHERE 지급년월 = @지급년월 AND 구분명 = @구분명;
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
		    AND A.구분명 = @구분명;
	END
   
END

