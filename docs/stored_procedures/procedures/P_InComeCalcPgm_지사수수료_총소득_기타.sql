
/***************************************************************/
-- 작성일	:	2016.03.19
-- 작성자	:	B.S.H
-- 설명		:	원수사별 전체 총소득 자료저장
-- 변경이력	:	

-- 구 PROC : EXEC USP_InCome_ISR105Calculate_Save06 'U','201510','AAAA','ISR101','ADMIN'
-- 신 PROC : EXEC [GaSysII]..[P_InComeCalcPgm_지사수수료_총소득_기타] '201510', 'AAAA', 'ISR105','BATCH', 'COMPANY', 'ADMIN'
-- drop Proc [P_InComeCalcPgm_지사수수료_총소득_기타]
/***************************************************************/

/****************************************************************
                  0.설명 (시작)
 ****************************************************************/
/*
 @작업구분 : BATCH(일괄작업) / INDIVIDUAL(개별작업) / SPECIAL(특정수수료항목) / REDIST(재분배작업)
 @작업내용 : JISA(지사) / COMPANY(회사)

 -1. 일괄정산(BATCH), REDIST(재분배작업), 특정수수료항목 정산(SPECIAL) 작업시 
     => 수수료항목 계산 : 지사 + 회사전체 
	 => 총소득     계산 : 지사 + 회사전체 

 -2. INDIVIDUAL(개별작업) 작업시 
     => 수수료항목 계산 : 지사
	 => 총소득     계산 : 지사 
*/
/****************************************************************
                  0.설명 (끝)
*****************************************************************/

CREATE PROC [dbo].[P_InComeCalcPgm_지사수수료_총소득_기타]
 @업적년월         VARCHAR(6),
 @점포코드         VARCHAR(10),
 @보험사코드       VARCHAR(10),
 @작업구분         VARCHAR(10),  --BATCH(일괄작업) / INDIVIDUAL(개별작업) / SPECIAL(특정수수료항목) / REDIST(재분배작업) (※재분배 인 경우 -> 동부생명:판매촉진수수료)
 @작업내용         VARCHAR(10),  --JISA(지사) / COMPANY(회사)
 @작업자	       VARCHAR(10)	
AS

--지급총액을 구하기 위한 변수
DECLARE	@INCOMESUM	AS	NUMERIC(18,0),	--수수료 총액
		@RETURNSUM	AS	NUMERIC(18,0)	--환수 총액
;

--************************** TEMPORARY TABLE CREATE (START) ****************************
CREATE TABLE #TMPRST(
 CD_COMPANY  NVARCHAR(10)  NOT NULL,
 CD_TEAM     NVARCHAR(10)  NOT NULL,
 FPCD        NVARCHAR(20)  NOT NULL, 
 --CONTACTNO   NVARCHAR(20)  NOT NULL, 
 INCOMESUM	 NUMERIC(18,0) DEFAULT 0,  --소득
 RETURNSUM1  NUMERIC(18,0) DEFAULT 0,  --환수
 RETURNSUM2  NUMERIC(18,0) DEFAULT 0   --공제
);

CREATE TABLE #RESULT(
 CD_COMPANY  NVARCHAR(10)  NOT NULL,
 CD_TEAM     NVARCHAR(10)  NOT NULL,
 FPCD        NVARCHAR(20)  NOT NULL, 
 --CONTACTNO   NVARCHAR(20)  NOT NULL, 
 INCOMESUM	 NUMERIC(18,0) DEFAULT 0,  --소득
 RETURNSUM1  NUMERIC(18,0) DEFAULT 0,  --환수
 RETURNSUM2  NUMERIC(18,0) DEFAULT 0   --공제
);

CREATE NONCLUSTERED INDEX  RESULT_IDX on #RESULT(CD_COMPANY, CD_TEAM, FPCD);
--************************** TEMPORARY TABLE CREATE (END) ****************************

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

-- 지급 총액만 구해 등록한다.
SET @INCOMESUM = 0;
SET @RETURNSUM = 0;
	
/**********************************************************************************************************************
                                   1.소득정산 총소득 계산 (시작)
 **********************************************************************************************************************/
	IF (@작업구분 = 'INDIVIDUAL')
        /****************************************************************************************************
	                               1.INDIVIDUAL(개별작업) 작업 (시작)

	     파라미터값(@점포코드) 점포코드 1개만 처리함 (소속사 및 회사 포함)		 
	     @작업내용 : JISA(지사), COMPANY(회사) => 구분하지 않음
	     ****************************************************************************************************/
	    BEGIN
		    --1. 소득/공제 전체 SUM
			/***************************************************************************/
	        IF @점포코드 = '0000000001'
	        	BEGIN
	         	    -- 회사
	         	    INSERT #TMPRST(CD_COMPANY, CD_TEAM, FPCD, /*CONTACTNO,*/ INCOMESUM, RETURNSUM2)
	        	    SELECT A.CD_COMPANY, A.CD_TEAM, A.FPCD, /*A.CONTACTNO,*/ 
                           ISNULL(SUM(CASE WHEN A.INITEMGBCD = 'C02' THEN A.CONTACTAMT ELSE 0 END), 0) AS INCOMESUM,  --소득
                           ISNULL(SUM(CASE WHEN A.INITEMGBCD = 'C04' THEN A.CONTACTAMT ELSE 0 END), 0) AS RETURNSUM2  --공제
	         	      --FROM IS_INCOMERESULT_증권번호 A (NOLOCK)
					  FROM IS_INCOMERESULT_FP A (NOLOCK)
					       INNER JOIN IS_INCOMEITEMCODE B (NOLOCK)
						   ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD AND B.YN_INCOMESUM_COMP = 'T'
	         	     WHERE A.ACCYYMM    = @업적년월
	         	       AND A.CD_COMPANY = @점포코드
	         	       AND A.ISRCORPCD  = @보험사코드
	         	       AND A.INITEMGBCD IN ('C02','C04')
	         	     GROUP BY A.CD_COMPANY, A.CD_TEAM, A.FPCD--, A.CONTACTNO
	         	    ;
	        	END
	        ELSE
	        	BEGIN
	         	    -- 지사
	         	    INSERT #TMPRST(CD_COMPANY, CD_TEAM, FPCD, /*CONTACTNO,*/ INCOMESUM, RETURNSUM2)
	        	    SELECT A.CD_COMPANY, A.CD_TEAM, A.FPCD, /*A.CONTACTNO,*/ 
                           ISNULL(SUM(CASE WHEN A.INITEMGBCD = 'C02' THEN A.CONTACTAMT ELSE 0 END), 0) AS INCOMESUM,  --소득
                           ISNULL(SUM(CASE WHEN A.INITEMGBCD = 'C04' THEN A.CONTACTAMT ELSE 0 END), 0) AS RETURNSUM2  --공제
	         	      --FROM IS_INCOMERESULT_증권번호 A (NOLOCK)
					  FROM IS_INCOMERESULT_FP A (NOLOCK)
					       INNER JOIN IS_INCOMEITEMCODE B (NOLOCK)
						   ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD AND B.YN_INCOMESUM_JISA = 'T'
	         	     WHERE A.ACCYYMM    = @업적년월
	         	       AND A.CD_COMPANY = @점포코드
	         	       AND A.ISRCORPCD  = @보험사코드
	         	       AND A.INITEMGBCD IN ('C02','C04')
	         	     GROUP BY A.CD_COMPANY, A.CD_TEAM, A.FPCD--, A.CONTACTNO
	         	    ;
	        	END
            /***************************************************************************/
		END		
        /****************************************************************************************************
	                               1.INDIVIDUAL(개별작업) 작업 (끝)

	     파라미터값(@점포코드) 점포코드 1개만 처리함 (소속사 및 회사 포함)		 
	     @작업내용 : JISA(지사), COMPANY(회사) => 구분하지 않음
	     ****************************************************************************************************/
	ELSE   
        /****************************************************************************************************
	                2.일괄정산(BATCH), 특정수수료항목 정산(SPECIAL), REDIST(재분배작업) 작업 (시작)
	     
	     @작업내용 : JISA(지사)    => 각각의 지사(소속사) 일괄처리
	                 COMPANY(회사) => 회사코드 1개만 처리
	     ****************************************************************************************************/
	    BEGIN
		    IF (@작업내용 = 'JISA') --각각의 지사(소속사) 일괄처리
			   BEGIN
	         	    -- 지사 [각각의 지사(소속사) 일괄처리]
		            --1. 소득/공제 전체 SUM
			        /***************************************************************************/	         	    
					INSERT #TMPRST(CD_COMPANY, CD_TEAM, FPCD, /*CONTACTNO,*/ INCOMESUM, RETURNSUM2)
	        	    SELECT A.CD_COMPANY, A.CD_TEAM, A.FPCD, /*A.CONTACTNO,*/ 
                           ISNULL(SUM(CASE WHEN A.INITEMGBCD = 'C02' THEN A.CONTACTAMT ELSE 0 END), 0) AS INCOMESUM,  --소득
                           ISNULL(SUM(CASE WHEN A.INITEMGBCD = 'C04' THEN A.CONTACTAMT ELSE 0 END), 0) AS RETURNSUM2  --공제	         	    
	         	      --FROM IS_INCOMERESULT_증권번호 A (NOLOCK)
					  FROM IS_INCOMERESULT_FP A (NOLOCK)
					       INNER JOIN IS_INCOMEITEMCODE B (NOLOCK)
						   ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD AND B.YN_INCOMESUM_JISA = 'T'
	         	     WHERE A.ACCYYMM    = @업적년월
					   AND A.CD_COMPANY <> '0000000001'
	         	       AND A.ISRCORPCD  = @보험사코드
	         	       AND A.INITEMGBCD IN ('C02','C04')
	         	     GROUP BY A.CD_COMPANY, A.CD_TEAM, A.FPCD--, A.CONTACTNO
	         	    ;
					/***************************************************************************/
			   END
            ELSE         --회사(COMPANY)코드 1개만 처리
			   BEGIN
			   
		            --1. 소득/공제 전체 SUM
			        /***************************************************************************/
	         	    INSERT #TMPRST(CD_COMPANY, CD_TEAM, FPCD, /*CONTACTNO,*/ INCOMESUM, RETURNSUM2)
	        	    SELECT A.CD_COMPANY, A.CD_TEAM, A.FPCD, /*A.CONTACTNO,*/  
                           ISNULL(SUM(CASE WHEN A.INITEMGBCD = 'C02' THEN A.CONTACTAMT ELSE 0 END), 0) AS INCOMESUM,  --소득
                           ISNULL(SUM(CASE WHEN A.INITEMGBCD = 'C04' THEN A.CONTACTAMT ELSE 0 END), 0) AS RETURNSUM2  --공제	  
	         	      --FROM IS_INCOMERESULT_증권번호 A (NOLOCK)
					  FROM IS_INCOMERESULT_FP A (NOLOCK)
					       INNER JOIN IS_INCOMEITEMCODE B (NOLOCK)
						   ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD AND B.YN_INCOMESUM_COMP = 'T'
	         	     WHERE A.ACCYYMM    = @업적년월
	         	       AND A.CD_COMPANY = '0000000001'
	         	       AND A.ISRCORPCD  = @보험사코드
	         	       AND A.INITEMGBCD IN ('C02','C04')
	         	     GROUP BY A.CD_COMPANY, A.CD_TEAM, A.FPCD--, A.CONTACTNO
	         	    ;
					/***************************************************************************/
			   END
		END
        /****************************************************************************************************
	                2.일괄정산(BATCH), 특정수수료항목 정산(SPECIAL), REDIST(재분배작업) 작업 (끝)
	     
	     @작업내용 : JISA(지사)    => 각각의 지사(소속사) 일괄처리
	                 COMPANY(회사) => 회사코드 1개만 처리
	     ****************************************************************************************************/


     --전체 집계 합 저장
	 /***************************************************************************/
	 INSERT #RESULT(CD_COMPANY, CD_TEAM, FPCD, /*CONTACTNO,*/ INCOMESUM, RETURNSUM1, RETURNSUM2)
	 SELECT CD_COMPANY, CD_TEAM, FPCD, /*CONTACTNO,*/ 
	        SUM(INCOMESUM) AS INCOMESUM, 
			SUM(RETURNSUM1) AS RETURNSUM1, 
			SUM(RETURNSUM2) AS RETURNSUM2
	   FROM #TMPRST
      GROUP BY CD_COMPANY, CD_TEAM, FPCD--, CONTACTNO
	/***************************************************************************/
/**********************************************************************************************************************
                                   1.소득정산 총소득 계산 (끝)
 **********************************************************************************************************************/


/**********************************************************************************************************************
                           2.소득정산 총소득(증권번호/FP(계약관리자)/팀별) 저장 (시작)
 **********************************************************************************************************************/	
     -- MetLife GA : 사용하지 않음 (※2019.01.24 백성흠)
	 --2-1.[IS_INCOMERESULT_증권번호] 증권번호별 총액등록 (INSERT)
	 /*
	 INSERT INTO IS_INCOMETOTAL_증권번호(ACCYYMM, CD_COMPANY, ISRCORPCD, CD_TEAM, FPCD, CONTACTNO	  
                                        ,PAYTOTAL   --지급총액(소득금액 - 공제금액)
                                        ,INCOMEAMT	 --소득금액
                                        ,RETURNAMT	 --공제금액
                                        
                                        ,NO_REGIST, DT_REGIST, NO_MODIFY, DT_MODIFY
								       ) 
		SELECT @업적년월, A.CD_COMPANY, @보험사코드, A.CD_TEAM, A.FPCD, A.CONTACTNO
			  ,A.INCOMESUM + A.RETURNSUM1 + A.RETURNSUM2   --지급총액[소득금액 + 공제금액(-표시됨)]
	          ,A.INCOMESUM                                 --소득금액
		      ,(A.RETURNSUM1 + A.RETURNSUM2)               --공제금액
			  		 
			  ,@작업자, GETDATE(), @작업자, GETDATE()
	    FROM  #RESULT A
		;
     */

     --2-2.[IS_INCOMETOTAL_FP] FP별 총액등록 (INSERT)
	 INSERT INTO IS_INCOMETOTAL_FP(ACCYYMM, CD_COMPANY, ISRCORPCD, CD_TEAM, FPCD
                                   ,PAYTOTAL   --지급총액(소득금액 - 공제금액)
                                   ,INCOMEAMT	 --소득금액
                                   ,RETURNAMT	 --공제금액
                                   
                                   ,NO_REGIST, DT_REGIST, NO_MODIFY, DT_MODIFY
								   ) 
		SELECT @업적년월, A.CD_COMPANY, @보험사코드, A.CD_TEAM, A.FPCD
			  ,SUM(A.INCOMESUM + A.RETURNSUM1 + A.RETURNSUM2)   --지급총액[소득금액 + 공제금액(-표시됨)]
	          ,SUM(A.INCOMESUM)                                 --소득금액
		      ,SUM(A.RETURNSUM1 + A.RETURNSUM2)                --공제금액
			  		 
			  ,@작업자, GETDATE(), @작업자, GETDATE()
	    FROM  #RESULT A
		GROUP BY A.CD_COMPANY, A.CD_TEAM, A.FPCD
		;

     -- MetLife GA : 사용하지 않음 (※2019.01.24 백성흠)
     --2-3.[IS_INCOMETOTAL_팀] 팀별 총액등록 (INSERT)
	 /*
	 INSERT INTO IS_INCOMETOTAL_팀(ACCYYMM, CD_COMPANY, ISRCORPCD, CD_TEAM
                                   ,PAYTOTAL   --지급총액(소득금액 - 공제금액)
                                   ,INCOMEAMT	 --소득금액
                                   ,RETURNAMT	 --공제금액
                                   
                                   ,NO_REGIST, DT_REGIST, NO_MODIFY, DT_MODIFY
								   ) 
		SELECT @업적년월, A.CD_COMPANY, @보험사코드, A.CD_TEAM
			  ,SUM(A.INCOMESUM + A.RETURNSUM1 + A.RETURNSUM2)   --지급총액[소득금액 + 공제금액(-표시됨)]
	          ,SUM(A.INCOMESUM)                                 --소득금액
		      ,SUM(A.RETURNSUM1 + A.RETURNSUM2)                --공제금액
			  		 
			  ,@작업자, GETDATE(), @작업자, GETDATE()
	    FROM  #RESULT A
		GROUP BY A.CD_COMPANY, A.CD_TEAM
		;
     */
/**********************************************************************************************************************
                           2.소득정산 총소득(증권번호/FP(계약관리자)/팀별) 저장 (끝)
 **********************************************************************************************************************/
END

