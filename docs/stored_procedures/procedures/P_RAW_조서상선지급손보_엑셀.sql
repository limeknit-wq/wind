
/******************************************************
-- 작성일	:	2019.05.03
-- 작성자	:	B.S.H
-- 설명		:	엑셀 업로드 화면 

-- 변경이력	: 
-- 참고사항	: 
     1.TABLE : RAW_조서상선지급손보_엑셀
	 2.엑셀업로드 : 기존 자료 삭제후 저장(UPDATE 없음)

	 3.구분명 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS330'

-- Drop Proc P_RAW_조서상선지급손보_엑셀

-- EXEC P_RAW_조서상선지급손보_엑셀 'S','201901','',0,0,0,0,0,0,'ADMIN'
*******************************************************/
CREATE PROCEDURE [dbo].[P_RAW_조서상선지급손보_엑셀]
  @MOD		      AS VARCHAR(2)
 ,@지급년월	      AS VARCHAR(6)  = '' 
 ,@사원코드	      AS VARCHAR(10) = ''
 ,@KB손보         AS NUMERIC(18, 0) = 0
 ,@동부화재	      AS NUMERIC(18, 0) = 0
 ,@메리츠화재     AS NUMERIC(18, 0) = 0
 ,@한화손보	      AS NUMERIC(18, 0) = 0
 ,@현대해상	      AS NUMERIC(18, 0) = 0
 ,@삼성화재	      AS NUMERIC(18, 0) = 0
 ,@등록사원코드	  AS VARCHAR(10) = ''
AS
BEGIN
	
	SET NOCOUNT ON;

    IF REPLACE(@KB손보,',','') = ''      SET @KB손보     = 0; 
    IF REPLACE(@동부화재,',','') = ''    SET @동부화재	 = 0; 
    IF REPLACE(@메리츠화재,',','') = ''  SET @메리츠화재 = 0; 
    IF REPLACE(@한화손보,',','') = ''    SET @한화손보	 = 0;
    IF REPLACE(@현대해상,',','') = ''    SET @현대해상	 = 0;
    IF REPLACE(@삼성화재,',','') = ''    SET @삼성화재	 = 0;

	--1.저장
	IF @MOD = 'I'
	BEGIN
		 INSERT INTO RAW_조서상선지급손보_엑셀 
			   (지급년월,사원코드,KB손보,동부화재,메리츠화재,한화손보,현대해상,삼성화재
			   ,등록자,등록일자)
		 VALUES (
				 @지급년월				
				,@사원코드
                ,@KB손보
                ,@동부화재
                ,@메리츠화재
                ,@한화손보
                ,@현대해상
                ,@삼성화재

				,@등록사원코드
				,GETDATE()	
		        )
	END--END IF @MOD = 'IU'

	--2.삭제시
	ELSE IF @MOD = 'D'
	BEGIN
		 DELETE FROM RAW_조서상선지급손보_엑셀 WHERE 지급년월 = @지급년월;
	END

	--3.조회시
	ELSE IF @MOD = 'S'
	BEGIN
		 SELECT A.지급년월
		       ,A.사원코드,B.사원명
		       ,A.KB손보,A.동부화재,A.메리츠화재,A.한화손보,A.현대해상,A.삼성화재			   
			   ,A.등록자,C.사원명 AS 등록자명
               ,A.등록일자
		   FROM RAW_조서상선지급손보_엑셀 A (NOLOCK)
		        INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
				LEFT OUTER JOIN 사원마스터 C (NOLOCK) ON A.등록자 = C.사원코드
		  WHERE A.지급년월 = @지급년월
		  ;
	END
   
END



