



/******************************************************
-- 작성일	:	2019.05.03
-- 작성자	:	B.S.H
-- 설명		:	엑셀 업로드 화면 

-- 변경이력	: 
-- 참고사항	: 
     1.TABLE : RAW_조서상선지급_엑셀  <-기존 (RAW_조서상선지급생보_엑셀+RAW_조서상선지급손보_엑셀)
	 2.엑셀업로드 : 기존 자료 삭제후 저장(UPDATE 없음)

	 3.구분명 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS330'

-- Drop Proc P_RAW_조서상선지급_엑셀_저장

-- EXEC P_RAW_조서상선지급_엑셀_저장 '201901','',0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'ADMIN'
*******************************************************/
CREATE PROCEDURE [dbo].[P_RAW_조서상선지급_엑셀_저장]
  @지급년월	               AS VARCHAR(6)  = '' 
 ,@사원코드	               AS VARCHAR(10) = ''
 ,@장례서비스			   AS NUMERIC(18, 0) = 0
 ,@장기위촉시상품		   AS NUMERIC(18, 0) = 0
 ,@Fast_Start			   AS NUMERIC(18, 0) = 0
 ,@MET_1810_캠페인		   AS NUMERIC(18, 0) = 0
 ,@푸르덴셜생명			   AS NUMERIC(18, 0) = 0
 ,@한화생명				   AS NUMERIC(18, 0) = 0
 ,@건강검진				   AS NUMERIC(18, 0) = 0
 ,@리쿠르팅지원			   AS NUMERIC(18, 0) = 0
 ,@동양생명				   AS NUMERIC(18, 0) = 0
 ,@삼성생명				   AS NUMERIC(18, 0) = 0
 ,@창립기념				   AS NUMERIC(18, 0) = 0
 ,@Acting_MP			   AS NUMERIC(18, 0) = 0
 ,@강사료		           AS NUMERIC(18, 0) = 0
 ,@출장비		           AS NUMERIC(18, 0) = 0
 ,@미래에셋				   AS NUMERIC(18, 0) = 0
 ,@MMC					   AS NUMERIC(18, 0) = 0
 ,@복리후생				   AS NUMERIC(18, 0) = 0
 ,@Special_Subsidy		   AS NUMERIC(18, 0) = 0
 ,@w_challenge			   AS NUMERIC(18, 0) = 0
 ,@ActingMP_정착지원금	   AS NUMERIC(18, 0) = 0
 ,@MDRT					   AS NUMERIC(18, 0) = 0
 ,@Agency_Growth_Promotion AS NUMERIC(18, 0) = 0
 ,@PB적립금				   AS NUMERIC(18, 0) = 0
 ,@소비자보호_우수지점     AS NUMERIC(18, 0) = 0

 ,@KB손보                  AS NUMERIC(18, 0) = 0   --손보
 ,@동부화재	               AS NUMERIC(18, 0) = 0
 ,@메리츠화재              AS NUMERIC(18, 0) = 0
 ,@한화손보	               AS NUMERIC(18, 0) = 0
 ,@현대해상	               AS NUMERIC(18, 0) = 0
 ,@삼성화재	               AS NUMERIC(18, 0) = 0
 
 ,@등록사원코드	           AS VARCHAR(10) = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	
    IF REPLACE(@장례서비스,',','') = ''              SET @장례서비스			 = 0; 
    IF REPLACE(@장기위촉시상품,',','') = ''          SET @장기위촉시상품		 = 0; 
    IF REPLACE(@Fast_Start,',','') = ''              SET @Fast_Start			 = 0; 
    IF REPLACE(@MET_1810_캠페인,',','') = ''         SET @MET_1810_캠페인		 = 0; 
    IF REPLACE(@푸르덴셜생명,',','') = ''            SET @푸르덴셜생명			 = 0; 
    IF REPLACE(@한화생명,',','') = ''                SET @한화생명				 = 0; 
    IF REPLACE(@건강검진,',','') = ''                SET @건강검진				 = 0; 
    IF REPLACE(@리쿠르팅지원  ,',','') = ''          SET @리쿠르팅지원			 = 0; 
    IF REPLACE(@동양생명,',','') = ''                SET @동양생명				 = 0; 
    IF REPLACE(@삼성생명,',','') = ''                SET @삼성생명				 = 0; 
    IF REPLACE(@창립기념,',','') = ''                SET @창립기념				 = 0; 
    IF REPLACE(@Acting_MP,',','') = ''               SET @Acting_MP			  	 = 0;
    IF REPLACE(@강사료,',','') = ''                  SET @강사료		         = 0; 
    IF REPLACE(@출장비,',','') = ''                  SET @출장비		         = 0; 
    IF REPLACE(@미래에셋,',','') = ''                SET @미래에셋				 = 0; 
    IF REPLACE(@MMC,',','') = ''                     SET @MMC					 = 0; 
    IF REPLACE(@복리후생,',','') = ''                SET @복리후생				 = 0; 
    IF REPLACE(@Special_Subsidy,',','') = ''         SET @Special_Subsidy		 = 0; 
    IF REPLACE(@w_challenge,',','') = ''             SET @w_challenge			 = 0; 
    IF REPLACE(@ActingMP_정착지원금,',','') = ''     SET @ActingMP_정착지원금	 = 0; 
    IF REPLACE(@MDRT,',','') = ''                    SET @MDRT					 = 0; 
    IF REPLACE(@Agency_Growth_Promotion,',','') = '' SET @Agency_Growth_Promotion= 0;
    IF REPLACE(@PB적립금,',','') = ''                SET @PB적립금				 = 0; 
    IF REPLACE(@소비자보호_우수지점,',','') = ''     SET @소비자보호_우수지점    = 0;

    IF REPLACE(@KB손보,',','') = ''      SET @KB손보     = 0; 
    IF REPLACE(@동부화재,',','') = ''    SET @동부화재	 = 0; 
    IF REPLACE(@메리츠화재,',','') = ''  SET @메리츠화재 = 0; 
    IF REPLACE(@한화손보,',','') = ''    SET @한화손보	 = 0;
    IF REPLACE(@현대해상,',','') = ''    SET @현대해상	 = 0;
    IF REPLACE(@삼성화재,',','') = ''    SET @삼성화재	 = 0;

	--1.저장
		 INSERT INTO RAW_조서상선지급_엑셀 
			   (지급년월,사원코드
			   ,장례서비스,장기위촉시상품,Fast_Start,MET_1810_캠페인,푸르덴셜생명,한화생명,건강검진,리쿠르팅지원,동양생명,삼성생명
               ,창립기념,Acting_MP,강사료,출장비,미래에셋,MMC,복리후생,Special_Subsidy,w_challenge,ActingMP_정착지원금
			   ,MDRT,Agency_Growth_Promotion,PB적립금,소비자보호_우수지점
			   ,KB손보,동부화재,메리츠화재,한화손보,현대해상,삼성화재   --손보
			   ,등록자,등록일자)
		 VALUES (
				 @지급년월				
				,@사원코드
                ,@장례서비스			  
                ,@장기위촉시상품		  
                ,@Fast_Start			  
                ,@MET_1810_캠페인		  
                ,@푸르덴셜생명			  
                ,@한화생명				  
                ,@건강검진				  
                ,@리쿠르팅지원			  
                ,@동양생명				  
                ,@삼성생명				  
                ,@창립기념				  
                ,@Acting_MP			  
                ,@강사료		          
                ,@출장비		          
                ,@미래에셋				  
                ,@MMC					  
                ,@복리후생				  
                ,@Special_Subsidy		  
                ,@w_challenge			  
                ,@ActingMP_정착지원금	  
                ,@MDRT					  
                ,@Agency_Growth_Promotion
                ,@PB적립금				  
                ,@소비자보호_우수지점

                ,@KB손보   --손보
                ,@동부화재
                ,@메리츠화재
                ,@한화손보
                ,@현대해상
                ,@삼성화재

				,@등록사원코드
				,GETDATE()	
		        )

END



