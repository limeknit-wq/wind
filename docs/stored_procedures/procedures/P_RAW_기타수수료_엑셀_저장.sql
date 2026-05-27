

/******************************************************
-- 작성일	:	2019.05.03
-- 작성자	:	B.S.H
-- 설명		:	엑셀 업로드 화면 

-- 변경이력	: 
-- 참고사항	: 
     1.TABLE : RAW_기타수수료_엑셀
	 2.엑셀업로드 : 기존 자료 삭제후 저장(UPDATE 없음)

	 3.구분명 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS330'

-- Drop Proc P_RAW_기타수수료_엑셀_저장

-- EXEC P_RAW_기타수수료_엑셀_저장 '201901','000002',1000000,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'ADMIN'
*******************************************************/
CREATE PROCEDURE [dbo].[P_RAW_기타수수료_엑셀_저장]  
  @지급년월	      AS VARCHAR(6)  = '' 
 ,@사원코드	      AS VARCHAR(10) = ''
							 
 ,@기타					     AS NUMERIC(18, 0) = 0
 ,@수금수당					 AS NUMERIC(18, 0) = 0
 ,@경상비					 AS NUMERIC(18, 0) = 0
 ,@FPTC						 AS NUMERIC(18, 0) = 0
 ,@교육수당					 AS NUMERIC(18, 0) = 0
 ,@KB손보시책				 AS NUMERIC(18, 0) = 0
 ,@동부화재시책			     AS NUMERIC(18, 0) = 0
 ,@삼성화재시책			     AS NUMERIC(18, 0) = 0
 ,@현대해상시책			     AS NUMERIC(18, 0) = 0
 ,@메리츠화재시책			 AS NUMERIC(18, 0) = 0
 ,@한화손보시책			     AS NUMERIC(18, 0) = 0
 ,@Mentor_조직_육성_AA		 AS NUMERIC(18, 0) = 0
 ,@복리후생					 AS NUMERIC(18, 0) = 0
 ,@강사료					 AS NUMERIC(18, 0) = 0
 ,@FP추천수당				 AS NUMERIC(18, 0) = 0
 ,@Acting_MP_정착지원금	     AS NUMERIC(18, 0) = 0
 ,@교보생명시책			     AS NUMERIC(18, 0) = 0
 ,@푸르덴셜생명시책			 AS NUMERIC(18, 0) = 0
 ,@한화생명시책			     AS NUMERIC(18, 0) = 0
 ,@동양생명시책			     AS NUMERIC(18, 0) = 0
 ,@삼성생명시책			     AS NUMERIC(18, 0) = 0
 ,@미래에셋시책			     AS NUMERIC(18, 0) = 0
 ,@손보수당조정			     AS NUMERIC(18, 0) = 0
 ,@GB						 AS NUMERIC(18, 0) = 0
 ,@TA						 AS NUMERIC(18, 0) = 0
 ,@CM_Initial_Payment		 AS NUMERIC(18, 0) = 0
 ,@CM_Acting_Bonus			 AS NUMERIC(18, 0) = 0
 ,@CM_Override				 AS NUMERIC(18, 0) = 0
 ,@CM_최저활동비			 AS NUMERIC(18, 0) = 0
 ,@Acting_MP_Referral_Bonus	 AS NUMERIC(18, 0) = 0
 ,@MP자격수당				 AS NUMERIC(18, 0) = 0
 ,@Special_Subsidy			 AS NUMERIC(18, 0) = 0
 ,@팀정착지원금			     AS NUMERIC(18, 0) = 0
 ,@대체계약환수			     AS NUMERIC(18, 0) = 0
 ,@대체계약환수_유지커미션	 AS NUMERIC(18, 0) = 0
 ,@리쿠르팅프로모션지점경진	 AS NUMERIC(18, 0) = 0
 ,@신인성과프로모션			 AS NUMERIC(18, 0) = 0
 ,@미환수상환액			     AS NUMERIC(18, 0) = 0
 ,@수당지급보류			     AS NUMERIC(18, 0) = 0
 ,@시책비_환수			     AS NUMERIC(18, 0) = 0
 ,@MP활동지원비			     AS NUMERIC(18, 0) = 0
 ,@Mentor자격수당			 AS NUMERIC(18, 0) = 0
 ,@MB_분할환수				 AS NUMERIC(18, 0) = 0
 ,@정착지원수수료			 AS NUMERIC(18, 0) = 0
 ,@부임여비					 AS NUMERIC(18, 0) = 0
 ,@Mentoring_Bonus추가지급	 AS NUMERIC(18, 0) = 0
 ,@FP추천수당_분할환수		 AS NUMERIC(18, 0) = 0
 ,@MP후보자_정착지원금		 AS NUMERIC(18, 0) = 0
 ,@Special_Subsidy_Plus		 AS NUMERIC(18, 0) = 0
 ,@본부장활동비              AS NUMERIC(18, 0) = 0
 ,@동행월납Promotion         AS NUMERIC(18, 0) = 0
 ,@MP_Override2              AS NUMERIC(18, 0) = 0
 ,@PB2추가지급               AS NUMERIC(18, 0) = 0
 
 ,@등록사원코드	  AS VARCHAR(10) = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	
	DECLARE  @MSG     VARCHAR(100) = '';

     /**************************************************************************************
	                                1.마감체크 (시작)
     ***************************************************************************************/
    --01.2019.05월 이전 수수료는 집계 불가!
	------------------------------------------------------------------------------------//시작
    IF @지급년월 <= '201905' 
    BEGIN
		RAISERROR('지급년월 [2019.05] 이전 자료 [저장]할 수 없습니다...',16, 1, '', '', '')
		RETURN
    END
	------------------------------------------------------------------------------------//끝

    --02. 마감 체크
	------------------------------------------------------------------------------------//시작
    IF EXISTS(SELECT 'X' 
                FROM SY_마감관리_지사수수료_정산마감 (NOLOCK)
               WHERE 지급년월 = @지급년월
                 AND 보험사코드 = 'EX00020'      --예외처리(기타수수료) : EX00020
				 AND 마감구분 = '지급'
                 AND 수수료정산 = 'T')
    BEGIN
         SET @MSG = '[지급년월 : ' + @지급년월 + ' ] : [예외처리(기타수수료)] 마감처리되었습니다. '
         RAISERROR(@MSG,16, 1, '', '', '')
         RETURN
    END
	------------------------------------------------------------------------------------//끝
     /**************************************************************************************
	                                1.마감체크 (끝)
     ***************************************************************************************/
	
	     --변수 변환
         IF REPLACE(@기타,',','') = ''                     SET @기타					 = 0;					    
         IF REPLACE(@수금수당,',','') = ''                 SET @수금수당				 = 0;
         IF REPLACE(@경상비,',','') = ''                   SET @경상비					 = 0;
         IF REPLACE(@FPTC,',','') = ''                     SET @FPTC					 = 0;
         IF REPLACE(@교육수당,',','') = ''                 SET @교육수당				 = 0;
         IF REPLACE(@KB손보시책,',','') = ''               SET @KB손보시책				 = 0;
         IF REPLACE(@동부화재시책,',','') = ''             SET @동부화재시책			 = 0;
         IF REPLACE(@삼성화재시책,',','') = ''             SET @삼성화재시책			 = 0;
         IF REPLACE(@현대해상시책,',','') = ''             SET @현대해상시책			 = 0;
         IF REPLACE(@메리츠화재시책,',','') = ''           SET @메리츠화재시책			 = 0;
         IF REPLACE(@한화손보시책,',','') = ''             SET @한화손보시책			 = 0;
         IF REPLACE(@Mentor_조직_육성_AA,',','') = ''      SET @Mentor_조직_육성_AA		 = 0;
         IF REPLACE(@복리후생,',','') = ''                 SET @복리후생				 = 0;
         IF REPLACE(@강사료,',','') = ''                   SET @강사료					 = 0;
         IF REPLACE(@FP추천수당,',','') = ''               SET @FP추천수당				 = 0;
         IF REPLACE(@Acting_MP_정착지원금,',','') = ''     SET @Acting_MP_정착지원금	 = 0;
         IF REPLACE(@교보생명시책,',','') = ''             SET @교보생명시책			 = 0;
         IF REPLACE(@푸르덴셜생명시책,',','') = ''         SET @푸르덴셜생명시책		 = 0;
         IF REPLACE(@한화생명시책,',','') = ''             SET @한화생명시책			 = 0;
         IF REPLACE(@동양생명시책,',','') = ''             SET @동양생명시책			 = 0;
         IF REPLACE(@삼성생명시책,',','') = ''             SET @삼성생명시책			 = 0;
         IF REPLACE(@미래에셋시책,',','') = ''             SET @미래에셋시책			 = 0;
         IF REPLACE(@손보수당조정,',','') = ''             SET @손보수당조정			 = 0;
         IF REPLACE(@GB,',','') = ''                       SET @GB						 = 0;
         IF REPLACE(@TA,',','') = ''                       SET @TA						 = 0;
         IF REPLACE(@CM_Initial_Payment,',','') = ''       SET @CM_Initial_Payment		 = 0;
         IF REPLACE(@CM_Acting_Bonus,',','') = ''          SET @CM_Acting_Bonus			 = 0;
         IF REPLACE(@CM_Override,',','') = ''              SET @CM_Override				 = 0;
         IF REPLACE(@CM_최저활동비,',','') = ''            SET @CM_최저활동비			 = 0;
         IF REPLACE(@Acting_MP_Referral_Bonus,',','') = '' SET @Acting_MP_Referral_Bonus = 0;
         IF REPLACE(@MP자격수당,',','') = ''               SET @MP자격수당				 = 0;
         IF REPLACE(@Special_Subsidy,',','') = ''          SET @Special_Subsidy			 = 0;
         IF REPLACE(@팀정착지원금,',','') = ''             SET @팀정착지원금			 = 0;
         IF REPLACE(@대체계약환수,',','') = ''             SET @대체계약환수			 = 0;
         IF REPLACE(@대체계약환수_유지커미션,',','') = ''  SET @대체계약환수_유지커미션	 = 0;
         IF REPLACE(@리쿠르팅프로모션지점경진,',','') = '' SET @리쿠르팅프로모션지점경진 = 0;
         IF REPLACE(@신인성과프로모션,',','') = ''         SET @신인성과프로모션		 = 0;
         IF REPLACE(@미환수상환액,',','') = ''             SET @미환수상환액			 = 0;
         IF REPLACE(@수당지급보류,',','') = ''             SET @수당지급보류			 = 0;
         IF REPLACE(@시책비_환수,',','') = ''              SET @시책비_환수			     = 0;
         IF REPLACE(@MP활동지원비,',','') = ''             SET @MP활동지원비			 = 0;
         IF REPLACE(@Mentor자격수당,',','') = ''           SET @Mentor자격수당			 = 0;
         IF REPLACE(@MB_분할환수,',','') = ''              SET @MB_분할환수				 = 0;
         IF REPLACE(@정착지원수수료,',','') = ''           SET @정착지원수수료			 = 0;
         IF REPLACE(@부임여비,',','') = ''                 SET @부임여비				 = 0;
         IF REPLACE(@Mentoring_Bonus추가지급,',','') = ''  SET @Mentoring_Bonus추가지급	 = 0;
         IF REPLACE(@FP추천수당_분할환수,',','') = ''      SET @FP추천수당_분할환수		 = 0;
         IF REPLACE(@MP후보자_정착지원금,',','') = ''      SET @MP후보자_정착지원금		 = 0;
         IF REPLACE(@Special_Subsidy_Plus,',','') = ''     SET @Special_Subsidy_Plus	 = 0;
         IF REPLACE(@본부장활동비,',','') = ''             SET @본부장활동비             = 0;
		 IF REPLACE(@동행월납Promotion,',','') = ''        SET @동행월납Promotion        = 0;
		 IF REPLACE(@MP_Override2,',','') = ''             SET @MP_Override2             = 0;
	     IF REPLACE(@PB2추가지급,',','') = ''              SET @PB2추가지급              = 0;
	
	     --저장
		 INSERT INTO RAW_기타수수료_엑셀 
			   (지급년월,사원코드
               ,기타, 수금수당, 경상비, FPTC, 교육수당, KB손보시책, 동부화재시책, 삼성화재시책, 현대해상시책, 메리츠화재시책, 한화손보시책
               ,Mentor_조직_육성_AA, 복리후생, 강사료, FP추천수당, Acting_MP_정착지원금, 교보생명시책, 푸르덴셜생명시책, 한화생명시책, 동양생명시책, 삼성생명시책, 미래에셋시책
               ,손보수당조정, GB, TA, CM_Initial_Payment, CM_Acting_Bonus, CM_Override, CM_최저활동비, Acting_MP_Referral_Bonus, MP자격수당, Special_Subsidy, 팀정착지원금, 대체계약환수
               ,대체계약환수_유지커미션, 리쿠르팅프로모션지점경진, 신인성과프로모션, 미환수상환액, 수당지급보류, 시책비_환수, MP활동지원비, Mentor자격수당, MB_분할환수
               ,정착지원수수료, 부임여비, Mentoring_Bonus추가지급, FP추천수당_분할환수, MP후보자_정착지원금, Special_Subsidy_Plus, 본부장활동비
			   ,동행월납Promotion,MP_Override2,PB2추가지급
			   ,등록자,등록일자)
		 VALUES (
				 @지급년월				
				,@사원코드

                ,@기타					    
                ,@수금수당					
                ,@경상비					
                ,@FPTC						
                ,@교육수당					
                ,@KB손보시책				
                ,@동부화재시책			    
                ,@삼성화재시책			    
                ,@현대해상시책			    
                ,@메리츠화재시책			
                ,@한화손보시책			    
                ,@Mentor_조직_육성_AA		
                ,@복리후생					
                ,@강사료					
                ,@FP추천수당				
                ,@Acting_MP_정착지원금	    
                ,@교보생명시책			    
                ,@푸르덴셜생명시책			
                ,@한화생명시책			    
                ,@동양생명시책			    
                ,@삼성생명시책			    
                ,@미래에셋시책			    
                ,@손보수당조정			    
                ,@GB						
                ,@TA						
                ,@CM_Initial_Payment		
                ,@CM_Acting_Bonus			
                ,@CM_Override				
                ,@CM_최저활동비			
                ,@Acting_MP_Referral_Bonus	
                ,@MP자격수당				
                ,@Special_Subsidy			
                ,@팀정착지원금			    
                ,@대체계약환수			    
                ,@대체계약환수_유지커미션	
                ,@리쿠르팅프로모션지점경진	
                ,@신인성과프로모션			
                ,@미환수상환액			    
                ,@수당지급보류			    
                ,@시책비_환수			    
                ,@MP활동지원비			    
                ,@Mentor자격수당			
                ,@MB_분할환수				
                ,@정착지원수수료			
                ,@부임여비					
                ,@Mentoring_Bonus추가지급	
                ,@FP추천수당_분할환수		
                ,@MP후보자_정착지원금		
                ,@Special_Subsidy_Plus		
                ,@본부장활동비
				,@동행월납Promotion
				,@MP_Override2
				,@PB2추가지급

				,@등록사원코드
				,GETDATE()	
		        )
   
END






