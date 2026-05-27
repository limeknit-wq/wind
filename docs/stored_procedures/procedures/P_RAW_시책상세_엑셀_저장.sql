

/******************************************************
-- 작성일	:	2019.05.03
-- 작성자	:	B.S.H
-- 설명		:	엑셀 업로드 화면 

-- 변경이력	: 
-- 참고사항	: 
     1.TABLE : RAW_시책상세_엑셀
	 2.엑셀업로드 : 기존 자료 삭제후 저장(UPDATE 없음)

	 3.구분명 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS330'

-- Drop Proc P_RAW_시책상세_엑셀_저장

-- EXEC P_RAW_시책상세_엑셀_저장 '201901','시책금','','','','',0,'ADMIN'
*******************************************************/
CREATE PROCEDURE [dbo].[P_RAW_시책상세_엑셀_저장]
  @지급년월	    AS VARCHAR(6)  = ''
 ,@작업구분	    AS VARCHAR(50) = ''  --시책금,시책물품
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
	INSERT INTO RAW_시책상세_엑셀(지급년월,구분명,사원코드,보험사명,시상구분,시상내역,시상금,등록자,등록일자)
	VALUES (
			 @지급년월
			,@작업구분
			,@사원코드
			,@보험사명
			,@시상구분
			,@시상내역
			,@시상금
			,@등록사원코드
			,GETDATE()	
	        )
END

