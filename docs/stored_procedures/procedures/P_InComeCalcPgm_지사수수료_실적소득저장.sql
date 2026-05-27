
/***************************************************************/
-- 작성일	:	2016.02.25
-- 작성자	:	B.S.H
-- 설명		:	원수사별 실적/소득 저장 내역 조회 

-- 변경이력	:	
-- 참고사항	: 

-- PROC : EXEC [GaSysII]..[P_InComeCalcPgm_지사수수료_실적소득저장] 'I','201603', '0000000001', 'ISR209', 'C04', '103', 10000, '', 'ADMIN'

-- Drop Proc P_InComeCalcPgm_지사수수료_실적소득저장
/***************************************************************/

CREATE PROC [dbo].[P_InComeCalcPgm_지사수수료_실적소득저장]  
 @MOD				AS NVARCHAR(1)  
,@ACCYYMM			AS NVARCHAR(6)  
,@CD_COMPANY		AS NVARCHAR(10)  
,@ISRCORPCD			AS NVARCHAR(10)  
,@INITEMGBCD		AS NVARCHAR(10)  
,@INITEMCD			AS NVARCHAR(10)  
,@CONTACTAMT		AS NUMERIC(26,8)
,@TEXT_VAL			AS NVARCHAR(50)
  
,@NO_REGIST			AS NVARCHAR(10)    
AS  
  
  
BEGIN  
SET QUOTED_IDENTIFIER ON  
SET NOCOUNT ON  

DECLARE 
  @YN_RATE    AS VARCHAR(1)  = 'F',
  @보험사명	  AS VARCHAR(30) = '',
  @테이블명   AS VARCHAR(30) = '',
  @SQL01      AS VARCHAR(600) = '',
  @SQL02      AS VARCHAR(600) = '',
  @SQL03      AS VARCHAR(600) = '',
  @SQL04      AS VARCHAR(600) = '',
  @SQL05      AS VARCHAR(600) = '',
  @SQL06      AS VARCHAR(600) = '',
  @SQL07      AS VARCHAR(600) = '',
  @SQL08      AS VARCHAR(600) = ''

/***********************************************************************
            1.임시테이블 설정 (시작)
 ***********************************************************************/
CREATE TABLE #지사수수료수기값(
 업적년월       VARCHAR(6), 
 점포코드       VARCHAR(10), 
 항목구분코드   VARCHAR(10),
 항목코드       VARCHAR(10), 
 증권번호       VARCHAR(20), 
 회차           INT DEFAULT 0, 
 계약관리자     VARCHAR(20), 
 계약구분정보   VARCHAR(20), 
 계약상세정보   VARCHAR(100), 
 수정할금액     NUMERIC(26,8) DEFAULT 0,
 자동계산값     NUMERIC(26,8) DEFAULT 0,
 차액           NUMERIC(26,8) DEFAULT 0
)
CREATE NONCLUSTERED INDEX AA_IDX ON #지사수수료수기값(점포코드)

CREATE TABLE #지사수수료정산(
 점포코드       VARCHAR(10), 
 계약관리자     VARCHAR(20),
 금액           NUMERIC(26,8) DEFAULT 0,
 구분           VARCHAR(1),
)
CREATE NONCLUSTERED INDEX BB_IDX ON #지사수수료정산(점포코드)
/***********************************************************************
            1.임시테이블 설정 (끝)
 ***********************************************************************/

    IF @INITEMGBCD = 'C01'  --실적 저장
	   BEGIN
			IF @MOD = 'I'  
				BEGIN  
					INSERT INTO IS_INCOMERESULT  
							(	ACCYYMM  
							,	CD_COMPANY  
							,	ISRCORPCD  
							,	INITEMGBCD  
							,	INITEMCD  
							,	CONTACTAMT  
							,	TEXT_VAL 							

							,	NO_REGIST  
							,	DT_REGIST  
							,	NO_MODIFY  
							,	DT_MODIFY  
							)  
					VALUES	(	@ACCYYMM  
							,	@CD_COMPANY  
							,	@ISRCORPCD  
							,	@INITEMGBCD  
							,	@INITEMCD  							
							,	@CONTACTAMT
							,	@TEXT_VAL
							
							,	@NO_REGIST  
							,	GETDATE()  
							,	@NO_REGIST  
							,	GETDATE()  
							)  
					;  
				END  

			ELSE IF @MOD = 'U'  
				BEGIN  
					UPDATE	IS_INCOMERESULT  
					SET		CONTACTAMT	= @CONTACTAMT  
					,		TEXT_VAL	= @TEXT_VAL

					,		NO_MODIFY	= @NO_REGIST  
					,		DT_MODIFY	= GETDATE()  
					WHERE	ACCYYMM		= @ACCYYMM  
					AND		CD_COMPANY	= @CD_COMPANY  
					AND		ISRCORPCD	= @ISRCORPCD  
					AND		INITEMGBCD	= @INITEMGBCD  
					AND		INITEMCD	= @INITEMCD  
					;  
				END  

			ELSE IF  @MOD = 'D'   
				BEGIN  
					DELETE
					FROM	IS_INCOMERESULT  
					WHERE	ACCYYMM		= @ACCYYMM  
					AND		CD_COMPANY	= @CD_COMPANY  
					AND		ISRCORPCD	= @ISRCORPCD  
					AND		INITEMGBCD	= @INITEMGBCD  
					AND		INITEMCD	= @INITEMCD  
					;  
				END  			
	   END  --END OF (IF @INITEMGBCD = 'C01'  --실적 저장)
    ELSE   --소득(C02),지원(C03),공제(C04) 저장
	   BEGIN
			IF @MOD = 'I'
				BEGIN
					INSERT INTO IS_INCOMEDETAIL
							(	ACCYYMM
							,	CD_COMPANY
							,	ISRCORPCD
							,	INITEMGBCD
							,	INITEMCD
							,	INCOMEAMT							

							,	NO_REGIST
							,	DT_REGIST
							,	NO_MODIFY
							,	DT_MODIFY
							)
					VALUES	(	@ACCYYMM
							,	@CD_COMPANY
							,	@ISRCORPCD
							,	@INITEMGBCD
							,	@INITEMCD
							,	@CONTACTAMT--@INCOMEAMT
														
							,	@NO_REGIST
							,	GETDATE()
							,	@NO_REGIST
							,	GETDATE()
							)
					;
				END
		    ELSE IF @MOD = 'U'
		    	BEGIN
		    		UPDATE	IS_INCOMEDETAIL
		    		SET		INCOMEAMT	= @CONTACTAMT --@INCOMEAMT
		    
		    		,		NO_MODIFY	= @NO_REGIST
		    		,		DT_MODIFY	= GETDATE()
		    		WHERE	ACCYYMM		= @ACCYYMM
		    		AND		CD_COMPANY	= @CD_COMPANY
		    		AND		ISRCORPCD	= @ISRCORPCD
		    		AND		INITEMGBCD	= @INITEMGBCD
		    		AND		INITEMCD	= @INITEMCD
		    		;
		    	END
		    
		    ELSE IF  @MOD = 'D' 
		    	BEGIN
		    		DELETE
		    		FROM	IS_INCOMEDETAIL
		    		WHERE	ACCYYMM		= @ACCYYMM
		    		AND		CD_COMPANY	= @CD_COMPANY
		    		AND		ISRCORPCD	= @ISRCORPCD
		    		AND		INITEMGBCD	= @INITEMGBCD
		    		AND		INITEMCD	= @INITEMCD
		    		;
		    	END
	   END  --END OF (ELSE~)

	  
    /***********************************************************************************
	        Pay_원수사 테이블(증권번호 상세)에 수기 조정된 값 저장 (시작)
	 ***********************************************************************************/


     ---------------------------------------------------------------------//START
     --1.보험사명 설정
     SET @보험사명 = (SELECT LTRIM(RTRIM(STR_RELATION10)) from SY_HRCODE WHERE CD_CODE <> '*' AND CL_CODE = 'IS01' AND CD_CODE = @ISRCORPCD)
	  
     --2.보험사별 테이블명 설정 (※명명규칙 = Pay_보험사명)
     SET @테이블명 = 'Pay_'+@보험사명;
     ---------------------------------------------------------------------//END

	 IF @MOD IN ('I','U')   --입력/수정
	 BEGIN
	      --1.수수료항목이 지급율(T) / 수수료항목(F)인지 체크 -> 지급율(T)이면 증권번호 상세 테이블 반영하지 않음.
	      SELECT @YN_RATE = ISNULL(YN_RATE, 'F')
	        FROM IS_INCOMEITEMCODE 
	       WHERE ISRCORPCD  = @ISRCORPCD
	         AND INITEMGBCD = @INITEMGBCD
	  	     AND INITEMCD   = @INITEMCD

	      --2.INSERT/UPDATE 할 DATA 임시테이블 저장
	      ---------------------------------------------------------------------//START
	      INSERT INTO #지사수수료수기값(업적년월, 점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 수정할금액, 차액)
	      VALUES(@ACCYYMM, @CD_COMPANY, @INITEMGBCD, @INITEMCD, '', 0, @CD_COMPANY, '수기조정값', '수기조정값', @CONTACTAMT, @CONTACTAMT)
	      ---------------------------------------------------------------------//END

          --3.수수료항목이 지급율(T) / 수수료항목(F)인지 체크 -> 지급율(F)이면 증권번호 상세 테이블 반영
		  ----------------------------------------------------------------------------------------------//START
          IF @YN_RATE = 'F' 
		  BEGIN	 
		       --1.선택한 점포코드의 전체 금액 조회
			   --------------------------------------------------------------------------------//START
			   IF @CD_COMPANY <> '0000000001'
			      BEGIN
				       --1-1.선택한 점포코드의 전체 금액 조회(자동계산값)
	                   SELECT @SQL01 =          ' INSERT INTO #지사수수료정산(점포코드, 계약관리자, 금액, 구분) '
	                   SELECT @SQL01 = @SQL01 + ' SELECT 점포코드, '''' AS 계약관리자, ISNULL(SUM(금액),0) AS 금액, ''1'' '
                       SELECT @SQL01 = @SQL01 + '   FROM '+@테이블명+' (NOLOCK) '           
                       SELECT @SQL02 =          '  WHERE 업적년월     = '''+@ACCYYMM +''''	
		               SELECT @SQL02 = @SQL02 + '    AND 점포코드     = '''+@CD_COMPANY +'''' 
                       SELECT @SQL02 = @SQL02 + '    AND 항목구분코드 = '''+@INITEMGBCD +'''' 
		               SELECT @SQL02 = @SQL02 + '    AND 항목코드     = '''+@INITEMCD +''''		 
					   SELECT @SQL02 = @SQL02 + '    AND 계약관리자   <> '''+@CD_COMPANY +''''		 
                       SELECT @SQL02 = @SQL02 + '  GROUP BY 점포코드 '	
                       
					   --1-2.선택한 점포코드의 전체 금액 조회(수기계산값)
	                   SELECT @SQL03 =          ' UNION ALL '  
	                   SELECT @SQL04 =          ' SELECT 점포코드, 계약관리자, ISNULL(금액,0) AS 금액, ''2'' '
                       SELECT @SQL04 = @SQL04 + '   FROM '+@테이블명+' (NOLOCK) '           
                       SELECT @SQL05 =          '  WHERE 업적년월     = '''+@ACCYYMM +''''	
		               SELECT @SQL05 = @SQL05 + '    AND 점포코드     = '''+@CD_COMPANY +'''' 
                       SELECT @SQL05 = @SQL05 + '    AND 항목구분코드 = '''+@INITEMGBCD +'''' 
		               SELECT @SQL05 = @SQL05 + '    AND 항목코드     = '''+@INITEMCD +''''		 
					   SELECT @SQL05 = @SQL05 + '    AND 계약관리자   = '''+@CD_COMPANY +''''        
			      END
			   ELSE   --회사 인경우
			      BEGIN
				       --1-1.선택한 점포코드의 전체 금액 조회(자동계산값)
	                   SELECT @SQL01 =          ' INSERT INTO #지사수수료정산(점포코드, 계약관리자, 금액, 구분) '              
	                   SELECT @SQL01 = @SQL01 + ' SELECT ''0000000001'', '''' AS 계약관리자, ISNULL(SUM(금액),0) AS 금액, ''1'' '
                       SELECT @SQL01 = @SQL01 + '   FROM '+@테이블명+' (NOLOCK) '           
                       SELECT @SQL02 =          '  WHERE 업적년월     = '''+@ACCYYMM +''''			                       
                       SELECT @SQL02 = @SQL02 + '    AND 항목구분코드 = '''+@INITEMGBCD +'''' 
		               SELECT @SQL02 = @SQL02 + '    AND 항목코드     = '''+@INITEMCD +''''	
			           SELECT @SQL02 = @SQL02 + '    AND 계약관리자   <> '''+@CD_COMPANY +''''	

					   --1-2.선택한 점포코드의 전체 금액 조회(수기계산값)
	                   SELECT @SQL03 =          ' UNION ALL '
	                   SELECT @SQL04 =          ' SELECT ''0000000001'', 계약관리자, ISNULL(금액,0) AS 금액, ''2'' '
                       SELECT @SQL04 = @SQL04 + '   FROM '+@테이블명+' (NOLOCK) '           
                       SELECT @SQL05 =          '  WHERE 업적년월     = '''+@ACCYYMM +''''			               
                       SELECT @SQL05 = @SQL05 + '    AND 항목구분코드 = '''+@INITEMGBCD +'''' 
		               SELECT @SQL05 = @SQL05 + '    AND 항목코드     = '''+@INITEMCD +''''		 
					   SELECT @SQL05 = @SQL05 + '    AND 계약관리자   = '''+@CD_COMPANY +''''		 
			      END
               
			   EXEC(@SQL01+@SQL02+@SQL03+@SQL04+@SQL05);			   
			   --------------------------------------------------------------------------------//END

               IF EXISTS (SELECT 점포코드 FROM #지사수수료정산)  --자동계산된 값이 존재하면
     		      BEGIN  
		               --2.전체금액 설정 (수기금액 제외)
			           --------------------------------------------------------------------------------//START
					   UPDATE A
					      SET 자동계산값 = B.금액, 
						      차액       = (A.차액 - ISNULL(B.금액,0))
					     FROM #지사수수료수기값 A
						      LEFT OUTER JOIN #지사수수료정산 B ON A.점포코드 = B.점포코드 AND 구분 = '1'  --자동계산값
					   --------------------------------------------------------------------------------//END
					   
				       IF EXISTS (SELECT 점포코드 FROM #지사수수료정산 WHERE 구분 = '2')  --수기계산값이 존재하면 -> UPDATE
					      BEGIN
				               --2-1.자료 수정 [차액 저장]
                               SELECT @SQL01 =           ' UPDATE A '
                               SELECT @SQL01 =  @SQL01 + '    SET 금액 =  ISNULL(B.차액,0)'
                               SELECT @SQL02 =           '  FROM ' + @테이블명 +' A '
     		                   SELECT @SQL02 =  @SQL02 + '    LEFT OUTER JOIN #지사수수료수기값 B ON A.점포코드 = B.점포코드 AND A.항목구분코드 = B.항목구분코드 AND A.항목코드 = B.항목코드 AND A.계약관리자 = B.계약관리자  ' 
                               SELECT @SQL03 =           '  WHERE A.업적년월     = '''+@ACCYYMM +''''
		                       SELECT @SQL03 =  @SQL03 + '    AND A.점포코드     = '''+@CD_COMPANY +'''' 
                               SELECT @SQL03 =  @SQL03 + '    AND A.항목구분코드 = '''+@INITEMGBCD +'''' 
		                       SELECT @SQL03 =  @SQL03 + '    AND A.항목코드     = '''+@INITEMCD +''''		 
		                       SELECT @SQL03 =  @SQL03 + '    AND A.계약관리자   = '''+@CD_COMPANY +''''    --수기값 입력시 : 계약관리자 = 점포코드
     				      END
                       ELSE   --수기계산값이 없으면 -> INSERT
					      BEGIN
				               --2-1.자료 저장(계약관리자 = 점포코드) : [차액 저장]
     			               SELECT @SQL01 =  ' INSERT INTO  '+@테이블명+ ' (업적년월, 점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 지급율)'
                               SELECT @SQL02 =  ' SELECT 업적년월, 점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, ISNULL(차액,0), 0 '
                               SELECT @SQL03 =  '   FROM #지사수수료수기값 ' 	
     				      END
     				   
					   EXEC(@SQL01+@SQL02+@SQL03);     
     		      END
     		   ELSE     --자동계산된 값이 존재하지 않으면 -> INSERT
     		      BEGIN
					   --2-1.자료 저장(계약관리자 = 점포코드) : 수정된 금액 전체 저장
     			       SELECT @SQL01 =  ' INSERT INTO  '+@테이블명+ ' (업적년월, 점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 지급율)'
                       SELECT @SQL02 =  ' SELECT 업적년월, 점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, ISNULL(수정할금액,0), 0 '
                       SELECT @SQL03 =  '   FROM #지사수수료수기값 ' 					   
     	   		      
					   EXEC(@SQL01+@SQL02+@SQL03);     
     		      END
		  END
          ----------------------------------------------------------------------------------------------//START

	 END
     ELSE IF @MOD = 'D'   --삭제
	 BEGIN
         SELECT @SQL01 =           ' DELETE FROM '+@테이블명        
         SELECT @SQL02 =           '  WHERE 업적년월     = '''+@ACCYYMM +''''
		 SELECT @SQL02 =  @SQL02 + '    AND 점포코드     = '''+@CD_COMPANY +'''' 
         SELECT @SQL02 =  @SQL02 + '    AND 항목구분코드 = '''+@INITEMGBCD +'''' 
		 SELECT @SQL02 =  @SQL02 + '    AND 항목코드     = '''+@INITEMCD +''''   
		 SELECT @SQL02 =  @SQL02 + '    AND 계약관리자   = '''+@CD_COMPANY +''''    --수기값 입력시 : 계약관리자 = 점포코드

		 EXEC(@SQL01+@SQL02);
	 END
    /***********************************************************************************
	        Pay_원수사 테이블(증권번호 상세)에 수기 조정된 값 저장 (끝)
	 ***********************************************************************************/
END  

