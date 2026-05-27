

/***************************************************************/
/*
-- 작성일	:	2016.04.27
-- 작성자	:	B.S.H
-- 설명		:	MG손보 (ISR203) 지사수수료 - 증권번호건별 자료생성
		   
-- 변경이력	:	

-- 전체              PROC : EXEC [GaSysII]..[P_FPInComeCalcDataPgm_MG손보_기초생성] '201603', '0000000001', 0, 36, '20100101', '20160331', '00','ADMIN'
-- 신계약/유지       PROC : EXEC [GaSysII]..[P_FPInComeCalcDataPgm_MG손보_기초생성] '201603', '0000000001', 0, 36, '20100101', '20160331', '01','ADMIN'
-- 환수              PROC : EXEC [GaSysII]..[P_FPInComeCalcDataPgm_MG손보_기초생성] '201603', '0000000001', 0, 36, '20100101', '20160331', '02','ADMIN'
-- 부활              PROC : EXEC [GaSysII]..[P_FPInComeCalcDataPgm_MG손보_기초생성] '201603', '0000000001', 0, 36, '20100101', '20160331', '03','ADMIN'
-- 일반/화재/일시납  PROC : EXEC [GaSysII]..[P_FPInComeCalcDataPgm_MG손보_기초생성] '201603', '0000000001', 0, 36, '20100101', '20160331', '04','ADMIN'


--계약구분정보	코드값 
            C01(신규),C02(유지),C12(증액) => 신계약유지
            C08(환수), C10(감액), C11(승환) => 환수
            C09(부활) => 부활
            C13(일반/화재/일시납) => 일반/화재/일시납
            C14(분급) => FP건별 생성시 제외


-- Drop Proc [P_FPInComeCalcDataPgm_MG손보_기초생성]
*/
/***************************************************************/

CREATE PROC [dbo].[P_FPInComeCalcDataPgm_MG손보_기초생성]    
 @업적년월        VARCHAR(6),
 @점포코드   	  VARCHAR(10),  --작업할 점포(회사 : 0000000001)
 @시작회차		  SMALLINT,      
 @종료회차		  SMALLINT, 
 @계약시작일자	  VARCHAR(8),
 @계약종료일자	  VARCHAR(8),
 @작업구분	      VARCHAR(10),   --[FP수수료 정산자료(본사) 화면에서의 TAB 번호 사용] 00:전체, 01:신계약/유지, 02:환수, 03:부활, 04:일반/화재/일시납, 05:자동차, 06:엑셀자료 
 @작업자	      VARCHAR(10)	
AS  
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

DECLARE
 @보험사코드        VARCHAR(10)

SET @보험사코드 = 'ISR203'

IF @점포코드 = '0000000001' SET @점포코드 = ''
/***********************************************************************
            1.임시테이블 설정 (시작)
 ***********************************************************************/
 CREATE TABLE #결과 (
 업적년월            VARCHAR(6)  NOT NULL,
 점포코드            VARCHAR(10) NOT NULL,
 항목구분코드        VARCHAR(10) NOT NULL,
 항목코드            VARCHAR(10) NOT NULL,
 증권번호            VARCHAR(20) NOT NULL, 
 계약관리자          VARCHAR(10)  DEFAULT '',  --FP코드
 계약구분정보        VARCHAR(20)  DEFAULT '',  --정상/환수/부활
 계약상세정보        VARCHAR(100) DEFAULT '',  --정상/환수/부활/실효후무효건환급…
 
 회차                INT DEFAULT 0,
 금액                NUMERIC(18,0) DEFAULT 0,
 비고				 VARCHAR(100)
)

/***********************************************************************
            1.임시테이블 설정 (끝)
 ***********************************************************************/
 
BEGIN
  /**********************************************************************************************************************
                            1.건별(증권번호) 계약상태 자료 임시 저장 (시작)
   **********************************************************************************************************************/
  --1.부활(C09) 제외 (※단, 계약구분(500)에서는 부활 자료는 참조)
  INSERT INTO #결과(업적년월, 점포코드, 항목구분코드, 항목코드, 증권번호, 계약관리자, 계약구분정보, 계약상세정보, 회차, 금액, 비고)
  SELECT A.업적년월,   --업적년월
         A.점포코드, 
         A.항목구분코드,
         A.항목코드,
         A.증권번호,          
		 A.계약관리자, 
		 A.계약구분정보, 
		 A.계약상세정보,		 
		 A.회차, 
		 A.금액,
		 A.비고
    FROM Pay_MG손보 A WITH (INDEX=IX_업적년월_항목구분코드_항목코드, NOLOCK) 
   WHERE A.업적년월 = @업적년월
     AND A.항목구분코드 = 'C01'
	 AND A.항목코드 LIKE '5%'     --[FP건별사용] 코드값 고정
	 AND ((A.계약구분정보 = 'C09' AND A.항목코드 = '500') OR (A.계약구분정보 <> 'C09'))

  --2.부활(C09) 자료 (502:보험료, 505:부활성적, 508 : 보험사부활액(부활), 510 : 마지막환수금액(부활용))
  INSERT INTO #결과(업적년월, 점포코드, 항목구분코드, 항목코드, 증권번호, 계약관리자, 계약구분정보, 계약상세정보, 회차, 금액, 비고)
  SELECT A.업적년월,
         A.점포코드, 
         A.항목구분코드,
         A.항목코드,
         A.증권번호,          
		 A.계약관리자, 
		 A.계약구분정보, 
		 MAX(A.계약상세정보)  AS 계약상세정보,
		 MIN(A.회차)          AS 회차, 
		 ISNULL( (CASE WHEN A.항목코드 = '502' THEN MAX(A.금액)  --502:보험료
		               WHEN A.항목코드 = '505' THEN MAX(A.금액)  --505:부활성적
			           WHEN A.항목코드 = '508' THEN SUM(A.금액)  --508 : 보험사부활액(부활)
			           WHEN A.항목코드 = '510' THEN SUM(A.금액)  --510 : 마지막환수금액(부활용)
					   ELSE 0
			           END), 0) AS 금액,
		 A.비고
    FROM Pay_MG손보 A (NOLOCK) 
   WHERE A.업적년월 = @업적년월
     AND A.회차 BETWEEN @시작회차 AND @종료회차	 
     AND A.항목구분코드 = 'C01'
	 AND A.항목코드 LIKE '5%'       --[FP건별사용] 코드값 고정
	 AND (A.계약구분정보 = 'C09' AND A.항목코드 <> '500')
   GROUP BY A.업적년월,A.점포코드, A.항목구분코드,A.항목코드,A.증권번호,A.계약관리자,A.계약구분정보,A.비고, A.회차

   CREATE NONCLUSTERED INDEX AA_IDX ON #결과(업적년월, 점포코드, 항목코드,증권번호, 계약구분정보, 항목구분코드, 회차,  계약관리자) INCLUDE ([비고]);

   DELETE FROM #결과 WHERE 증권번호 = '' 
  /**********************************************************************************************************************
                            1.건별(증권번호) 계약상태 자료 임시 저장 (끝)
   **********************************************************************************************************************/

  /**********************************************************************************************************************
                                  1.(신계약/유지) DATA 생성 작업 (시작)
   --@작업구분 => 01:신계약/유지, 02:환수, 03:부활, 04:일반/화재/일시납
   **********************************************************************************************************************/
   IF @작업구분 IN ('00','01','04')  --00:전체, 01:신계약/유지, 04:일반/화재/일시납 생성
   BEGIN
		CREATE NONCLUSTERED INDEX BB_IDX ON #결과 ([항목코드],[증권번호],[계약구분정보],[회차]) INCLUDE ([비고]);

        --1.임시저장
		SELECT ZZ.업적년월, 
		       ZZ.점포코드, 
			   ZZ.계약구분정보,
			   ZZ.계약관리자 AS 사원번호, 
			   @보험사코드   AS 보험사코드,
			   ZZ.증권번호,
			   ZZ.회차,
			   (CASE WHEN ZZ.보종코드 = '일시' OR ZZ.계약구분정보 = 'C13' THEN 'S02' ELSE 'S01' END) AS 장단구분,   --S01(장기), S02(일반/화재) (※일반은 원장기준으로 보유계약의 보종을 참조하지 않음)
		       ZZ.계약구분,
			   ZZ.사원명,     
			   ZZ.계약일자,

			   ZZ.도래회차,
			   ZZ.계약상태,	
			   ZZ.납입방법,	
			   ZZ.상품명, 
			   ZZ.보종코드,
			   ISNULL(ZZ.보험료,0)			AS 보험료,
			   ISNULL(ZZ.환산보험료,0)		AS 환산보험료,
			   ISNULL(ZZ.보험사지급액,0) AS 보험사지급액,
			   
			   ISNULL(ZZ.공통지급율_일반일시납,0) AS 공통지급율_일반일시납,
			   ISNULL(ZZ.공통지급액_일반일시납,0) AS 공통지급액_일반일시납,
			   ISNULL(ZZ.추가지급율_일반일시납,0) AS 추가지급율_일반일시납,
			   ISNULL(ZZ.추가지급액_일반일시납,0) AS 추가지급액_일반일시납,

		       ZZ.정산지급환수타입,
			   ZZ.정산지급환수타입V4,
		       ZZ.정산대상여부,
			   ZZ.정산대상여부V4

         INTO #임시결과_지급
         FROM (        
		       SELECT AA.업적년월, 
		              AA.점포코드, 
		              AA.계약구분정보, 		              
		              
		              (CASE WHEN AA.계약구분정보 = 'C12' THEN AA.계약구분정보
					        ELSE (CASE WHEN AA.회차 = 1 THEN 'C01' ELSE 'C02' END)
							END) AS 계약구분,  --C01(신규),C02(유지),C12(증액)

		       	      AA.계약관리자, 
		       	      AA.증권번호, 
		       	      AA.회차, 		       	      
		       	      SW.사원명,
		              CT.계약일자, 		       	      
                      (CASE WHEN ISDATE(CT.계약일자) = 1 
		       		 	 THEN DATEDIFF(MM, CT.계약일자, AA.업적년월 + '01') + 1
		       		 	 ELSE 0
		       		 	 END ) AS 도래회차,
		       			 	
                      (CASE WHEN
		       			     ( (CASE WHEN ISDATE(CT.계약일자) = 1 
		       			             THEN DATEDIFF(MM, CT.계약일자, AA.업적년월 + '01') + 1
		       			             ELSE ''
		       			             END) - AA.회차 = 0 )
		       			    THEN 'C1'   --정상
		       			    ELSE 'D1'   --연체
		       			    END) AS 계약상태,
		       	   
				      -------------------------------------- 지사수수료 정산시 계산된 항목 [1] (시작)  
					  (AE.비고)				 AS 납입방법,
					  -------------------------------------- 지사수수료 정산시 계산된 항목 [1] (끝)  

		       	      ISNULL(CT.상품명, '')  AS 상품명, 
		              
					  -------------------------------------- 지사수수료 정산시 계산된 항목 [2] (시작)  
					  (AF.비고)				 AS 보종코드,
					  -------------------------------------- 지사수수료 정산시 계산된 항목 [2] (끝)  

					  -- AE.비고 : 납입방법
					  -- AF.비고 : 보종코드
					  (CASE WHEN AF.비고 = '일반'
					        THEN ISNULL(EC.GNR_RATE, 0)
							ELSE
							(CASE WHEN AF.비고 = '일시' OR AE.비고 = '일시납'
								  THEN ISNULL(EC.ONE_RATE, 0)
		                          ELSE 0
								  END)
		                    END) AS 공통지급율_일반일시납,

                      (CASE WHEN AF.비고 = '일반'
					        THEN ISNULL(EC.GNR_RATE, 0) * ISNULL(AD.금액, 0)
							ELSE
							(CASE WHEN AF.비고 = '일시' OR AE.비고 = '일시납'
								  THEN ISNULL(EC.ONE_RATE, 0) * ISNULL(AD.금액, 0)
								  ELSE 0
								  END)
		                    END) AS 공통지급액_일반일시납,

		              0 AS 추가지급율_일반일시납,
		              0 AS 추가지급액_일반일시납,

		              (CASE WHEN AA.계약구분정보 <> 'C13' 
					        THEN ISNULL(BB.CD_PAYTYPE, '') 
						    ELSE 'ZZ'
					        END)  AS 정산지급환수타입,

		              ISNULL(CC.CD_PAYTYPE, '') AS 정산지급환수타입V4,
		              (CASE WHEN CT.계약일자 < ISNULL(EC.APPLY_DATE, '19000101')
		       		        THEN 'F'
		       		        ELSE ISNULL(BB.YN_ACCOUNT, 'T')
		       		        END )					AS 정산대상여부,
					  (CASE WHEN CC.YN_ACCOUNT = 'F'
		       				THEN 'F'
		       				      ELSE CASE WHEN CT.계약일자 >= ISNULL(EC.APPLY_DATE, '19000101')		-- 본사 정산 사용시작일 : EC.APPLY_DATE
		       				 		   THEN 'F'
		       						   ELSE ISNULL(CC.YN_ACCOUNT, 'T')
		       					  END
		       				END)					AS 정산대상여부V4,

			          ---------------------- 지사수수료 정산시 계산된 항목 (시작)  ----------------------
		       	      (AB.금액)   AS 보험료,
					  (AC.금액)   AS 환산보험료,
		       	      (AD.금액)   AS 보험사지급액
		              ---------------------- 지사수수료 정산시 계산된 항목 (끝)  ----------------------
					  		       
                 FROM #결과 AA (NOLOCK)
				      LEFT OUTER JOIN #결과                  AB (NOLOCK) ON AB.항목코드 = '502' AND AB.증권번호 = AA.증권번호 AND AB.계약구분정보 = AA.계약구분정보 AND AB.회차 = AA.회차  --C01_502 : 보험료
					  LEFT OUTER JOIN #결과                  AC (NOLOCK) ON AC.항목코드 = '503' AND AC.증권번호 = AA.증권번호 AND AC.계약구분정보 = AA.계약구분정보 AND AC.회차 = AA.회차  --C01_503 : 환산성적
					  LEFT OUTER JOIN #결과                  AD (NOLOCK) ON AD.항목코드 = '506' AND AD.증권번호 = AA.증권번호 AND AD.계약구분정보 = AA.계약구분정보 AND AD.회차 = AA.회차  --C01_506 : 보험사지급액(신계약/유지)
					  LEFT OUTER JOIN #결과                  AE (NOLOCK) ON AE.항목코드 = '512' AND AE.증권번호 = AA.증권번호 AND AE.계약구분정보 = AA.계약구분정보 AND AE.회차 = AA.회차  --C01_512 : 납입방법
					  LEFT OUTER JOIN #결과                  AF (NOLOCK) ON AF.항목코드 = '513' AND AF.증권번호 = AA.증권번호 AND AF.계약구분정보 = AA.계약구분정보 AND AF.회차 = AA.회차  --C01_513 : 보종
		              LEFT OUTER JOIN 계약마스터	         CT (NOLOCK) ON CT.보험사코드 = @보험사코드 AND CT.증권번호  = AA.증권번호
		         	  LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE  BB (NOLOCK) ON BB.ISRCORPCD  = @보험사코드 AND BB.CONTACTNO = AA.증권번호
					  LEFT OUTER JOIN FAV4_CONTRACT_PAYTYPE  CC (NOLOCK) ON CC.ISRCORPCD  = @보험사코드 AND CC.CONTACTNO = AA.증권번호
		       	      LEFT OUTER JOIN FAV5_BRANCH_ETC_CONFIG EC (NOLOCK) ON EC.CD_DEPT    = AA.점포코드
					  --LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG DD (NOLOCK) ON AA.점포코드 = DD.CD_DEPT
		       	      LEFT OUTER JOIN 사원마스터             SW (NOLOCK) ON SW.사원코드   = AA.계약관리자
	            WHERE AA.항목코드 = '500'	--500 (계약상태)
				  AND ISNULL(AA.계약구분정보,'') IN ('C01','C02','C12','C13')  --C01(신규),C02(유지),C12(증액),C13(일반/화재)
		          AND AA.회차 BETWEEN @시작회차 AND @종료회차
				  AND (CASE WHEN ISDATE(CT.계약일자) = 1 
		       		 	 THEN DATEDIFF(MM, CT.계약일자, AA.업적년월 + '01') + 1
		       		 	 ELSE 0
		       		 	 END ) <= 22		--손보는 도래회차 22회차로 제한 2016.12.05
              ) ZZ
        WHERE ZZ.계약일자 BETWEEN @계약시작일자 AND @계약종료일자


		--2.작업구분에 따라 LOCAL TABLE 및 임시 TABLE 삭제
		---------------------------------------------------------------------------------//시작
		--0.C13(일반/화재) : 506(보험사지급액) = 0인 자료는 삭제 
		--(※ 일반/화재는 유지/환수 구별 할 수 없으므로 506(보험사지급액), 507(보험사환수액)으로 구별함)
		DELETE FROM  #임시결과_지급 WHERE 계약구분정보 = 'C13' AND 보험사지급액 = 0;


        IF @작업구분 ='00'  --00:전체 생성시
        BEGIN
             --1-1.LOCAL TABLE 삭제
             DELETE FROM FAV5_PREMIUM_PAYDATA_LONGSHORT
        	 WHERE ACCYYMM = @업적년월
               AND CD_BRANCH LIKE @점포코드+'%'	   
               AND ISRCORPCD = @보험사코드        	   
        	   --AND ISNULL(CONVERT(SMALLINT, PAIDTIMES), 0) BETWEEN @시작회차 AND @종료회차
               ;

             --1-2.임시 TABLE 삭제
             -- 전체 작업시 삭제하지 않음
        END
        ELSE IF @작업구분 ='01'  --01:신계약/유지 생성시
        BEGIN
             --2-1.LOCAL TABLE 삭제
             DELETE FROM FAV5_PREMIUM_PAYDATA_LONGSHORT
        	 WHERE ACCYYMM = @업적년월
               AND CD_BRANCH LIKE @점포코드+'%'	   
               AND ISRCORPCD = @보험사코드		   
        	   AND LONGSHORT_GB = 'S01'  --S01(장기), S02(일반/화재/일시납)
        	   --AND ISNULL(CONVERT(SMALLINT, PAIDTIMES), 0) BETWEEN @시작회차 AND @종료회차
               ;

             --2-2.임시 TABLE 삭제
             DELETE FROM #임시결과_지급 WHERE 장단구분 = 'S02'; --S02(일반/화재) 삭제
        END
        ELSE IF @작업구분 ='04'  --04:일반/화재/일시납 생성
        BEGIN
             --3-1.LOCAL TABLE 삭제
             DELETE FROM FAV5_PREMIUM_PAYDATA_LONGSHORT
        	 WHERE ACCYYMM = @업적년월
               AND CD_BRANCH LIKE @점포코드+'%'	   
               AND ISRCORPCD = @보험사코드		   
        	   AND LONGSHORT_GB = 'S02'  --S01(장기), S02(일반/화재/일시납)
        	   --AND ISNULL(CONVERT(SMALLINT, PAIDTIMES), 0) BETWEEN @시작회차 AND @종료회차
               ;

             --3-2.임시 TABLE 삭제
             DELETE FROM #임시결과_지급 WHERE 장단구분 = 'S01'; --S01(장기) 삭제
        END
		---------------------------------------------------------------------------------//끝

		--지사, 본사 정산대상 처리
		-----------------------------------------------------//시작	
		UPDATE A
		SET 정산대상여부 = 'F'
		FROM #임시결과_지급 A
		WHERE 정산대상여부V4 = 'T' AND 정산대상여부 = 'T'
		-----------------------------------------------------//끝

		--2.5.회차정리 2016.11.28 김선숙대리
		---------------------------------------------------//시작	
		UPDATE #임시결과_지급
		SET 회차 = 
				CASE
				WHEN 납입방법 <> '월납'
				THEN 도래회차
				ELSE 회차		
				END   	  
		---------------------------------------------------------------------------------//끝

		--2.5.회차정리 2016.10.14 김선숙대리
		---------------------------------------------------//시작
		/*
		UPDATE #임시결과_지급
		SET 회차 = 
				CASE
				WHEN 납입방법 = '2월납'
				THEN 회차*2
				ELSE
					CASE
					WHEN 납입방법 = '3월납'
					THEN 회차*3
					ELSE
						CASE
						WHEN 납입방법 = '6월납'
						THEN 회차*6
						ELSE
							CASE
							WHEN 납입방법 IN ('연납','년납')
							THEN 회차*12
							ELSE
								회차
							END
						END
					END
				END   	  
		*/
		---------------------------------------------------------------------------------//끝

		--3.저장
		---------------------------------------------------//시작	
        INSERT INTO FAV5_PREMIUM_PAYDATA_LONGSHORT 
                    (ACCYYMM
		           , CD_BRANCH
		           , NO_EMP
		           , ISRCORPCD
		           , CONTACTNO
		           , PAIDTIMES
		           , LONGSHORT_GB
		           , CONTRACT_GB
		           , NM_KORNAME
		           , DT_CONTRACT

		           , NEXT_TIMES
		           , CONTRACT_ST
		           , PAY_METHOD
		           , INSUR_NAME
		           , BOJONG_CODE
		           , MON_PREMIUM
		           , ADT_PREMIUM
		           , ISR_CHARGE
		           	 
		           , CMMPAY_RATE
		           , CMMPAY_AMOUNT
		           , ADDPAY_RATE
		           , ADDPAY_AMOUNT
		           	 
		           , CD_PAYTYPE
				   , CD_PAYTYPEV4
		           , YN_TARGET
		           , YN_TARGETV4

		           , NO_REGIST
		           , DT_REGIST
		           , NO_MODIFY
		           , DT_MODIFY)

		SELECT 업적년월, 
		       점포코드, 
			   사원번호, 
			   보험사코드, 
			   증권번호,
			   회차,
			   장단구분,   
		       계약구분,
			   사원명,     
			   계약일자,

			   도래회차,
			   계약상태,	
			   납입방법,	
			   상품명, 
			   보종코드,
			   보험료,
			   환산보험료,  
			   보험사지급액,
			   
			   공통지급율_일반일시납,
			   공통지급액_일반일시납,
			   추가지급율_일반일시납,
			   추가지급액_일반일시납,

		       정산지급환수타입,
			   정산지급환수타입V4,
		       정산대상여부,
			   정산대상여부V4,

			   @작업자,
			   GETDATE(),
			   @작업자,
			   GETDATE()
         FROM #임시결과_지급
		 ;

		 DROP TABLE #임시결과_지급;
		---------------------------------------------------//끝
   END
  /**********************************************************************************************************************
                                  1.(신계약/유지) DATA 생성 작업 (끝)
   --@작업구분 => 01:신계약/유지, 02:환수, 03:부활, 04:일반/화재/일시납
   **********************************************************************************************************************/
   
    
  /**********************************************************************************************************************
                                           2.(환수) DATA 생성 작업 (시작)
   --@작업구분 => 01:신계약/유지, 02:환수, 03:부활, 04:일반/화재/일시납
   **********************************************************************************************************************/
   IF @작업구분 IN ('00','02','04')  --00:전체, 02:환수, 04:일반/화재/일시납 생성
   BEGIN
		CREATE NONCLUSTERED INDEX CC_IDX ON #결과 ([항목코드]) INCLUDE ([업적년월],[점포코드],[증권번호],[계약관리자],[계약구분정보],[회차]);

		--1.임시저장
		SELECT ZZ.업적년월, 
		       ZZ.점포코드, 
			   ZZ.계약구분정보,
			   ZZ.계약관리자 AS 사원번호, 
			   @보험사코드   AS 보험사코드, 
			   ZZ.증권번호, 
			   ZZ.회차,
			   (CASE WHEN ZZ.보종코드 = '일시' OR ZZ.계약구분정보 = 'C13' THEN 'S02' ELSE 'S01' END) AS 장단구분,   --S01(장기), S02(일반/화재) (※일반은 원장기준으로 보유계약의 보종을 참조하지 않음)
			   ZZ.계약구분,
			   ZZ.사원명,
			   ZZ.계약일자, 

			   ZZ.납입방법,	
			   ZZ.상품명,
		       ZZ.보종코드,
			   ISNULL(ZZ.보험료,0)			 AS 보험료,
			   ISNULL(ZZ.환수보험료,0)		 AS 환수보험료,         
			   ISNULL(ZZ.보험사환수액,0)     AS 보험사환수액,
			   ISNULL(ZZ.기지급수수료총액,0) AS 기지급수수료총액,
		       ZZ.정산지급환수타입,
			   ZZ.정산지급환수타입V4,
		       ZZ.정산대상여부,
			   ZZ.정산대상여부V4

         INTO #임시결과_환수
         FROM (        
		       SELECT AA.업적년월, 
		              AA.점포코드, 
		              AA.계약구분정보, 		              
		              (CASE WHEN AA.계약구분정보 = 'C13' THEN 'C08' ELSE AA.계약구분정보 END) AS 계약구분,  --C08(환수), C10(감액), C11(승환)[※일반/화재/일시납(C13) -> 환수(C08)]

		       	      AA.계약관리자, 
		       	      AA.증권번호, 
		       	      AA.회차, 		       	      
		       	      SW.사원명,
		              CT.계약일자, 
		       		  
					  --------------------------------------- 지사수수료 정산시 계산된 항목 [1] (시작)  
					  (AF.비고)				 AS 납입방법,
					  --------------------------------------- 지사수수료 정산시 계산된 항목 [1] (끝)  

		       	      ISNULL(CT.상품명, '')  AS 상품명, 
		              
					  --------------------------------------- 지사수수료 정산시 계산된 항목 [2] (시작)  
					  (AG.비고)				 AS 보종코드,
					  --------------------------------------- 지사수수료 정산시 계산된 항목 [2] (끝)  
		       
		              (CASE WHEN AA.계약구분정보 <> 'C13' 
					        THEN ISNULL(BB.CD_PAYTYPE, '') 
						    ELSE 'ZZ'
					        END)  AS 정산지급환수타입,

		              ISNULL(CC.CD_PAYTYPE, '') AS 정산지급환수타입V4,
		              (CASE WHEN CT.계약일자 < ISNULL(EC.APPLY_DATE, '19000101')
		       		        THEN 'F'
		       		        ELSE ISNULL(BB.YN_ACCOUNT, 'T')
		       		        END )					AS 정산대상여부,
					  (CASE WHEN CC.YN_ACCOUNT = 'F'
		       				THEN 'F'
		       				      ELSE CASE WHEN CT.계약일자 >= ISNULL(EC.APPLY_DATE, '19000101')		-- 본사 정산 사용시작일 : EC.APPLY_DATE
		       				 		   THEN 'F'
		       						   ELSE ISNULL(CC.YN_ACCOUNT, 'T')
		       					  END
		       				END)					AS 정산대상여부V4,

                      --------------------------------------- 지사수수료 정산시 계산된 항목 (시작)  
                      (AB.금액)			AS 보험료,
                      (AC.금액)			AS 환수보험료,   
                      (AD.금액 * -1)    AS 보험사환수액,			-- 김선숙대리 2016.08.05
					  (AE.금액)			AS 기지급수수료총액
                      --------------------------------------- 지사수수료 정산시 계산된 항목 (끝)  
		       
                 FROM #결과 AA (NOLOCK)
                      LEFT OUTER JOIN #결과                  AB (NOLOCK) ON AB.항목코드 = '502' AND AB.증권번호 = AA.증권번호 AND AB.계약구분정보 = AA.계약구분정보 AND AB.회차 = AA.회차  --C01_502 : 보험료
                      LEFT OUTER JOIN #결과                  AC (NOLOCK) ON AC.항목코드 = '504' AND AC.증권번호 = AA.증권번호 AND AC.계약구분정보 = AA.계약구분정보 AND AC.회차 = AA.회차  --C01_504 : 환수성적
                      LEFT OUTER JOIN #결과                  AD (NOLOCK) ON AD.항목코드 = '507' AND AD.증권번호 = AA.증권번호 AND AD.계약구분정보 = AA.계약구분정보 AND AD.회차 = AA.회차  --C01_507 : 보험사환수액(환수)
					  LEFT OUTER JOIN #결과                  AE (NOLOCK) ON AE.항목코드 = '509' AND AE.증권번호 = AA.증권번호 AND AE.계약구분정보 = AA.계약구분정보 AND AE.회차 = AA.회차  --C01_509 : 기지급수수료총액(환수용)
					  LEFT OUTER JOIN #결과                  AF (NOLOCK) ON AF.항목코드 = '512' AND AF.증권번호 = AA.증권번호 AND AF.계약구분정보 = AA.계약구분정보 AND AF.회차 = AA.회차  --C01_512 : 납입방법
					  LEFT OUTER JOIN #결과                  AG (NOLOCK) ON AG.항목코드 = '513' AND AG.증권번호 = AA.증권번호 AND AG.계약구분정보 = AA.계약구분정보 AND AG.회차 = AA.회차  --C01_513 : 보종
		              LEFT OUTER JOIN 계약마스터	         CT (NOLOCK) ON CT.보험사코드 = @보험사코드 AND CT.증권번호  = AA.증권번호
		         	  LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE  BB (NOLOCK) ON BB.ISRCORPCD  = @보험사코드 AND BB.CONTACTNO = AA.증권번호
					  LEFT OUTER JOIN FAV4_CONTRACT_PAYTYPE  CC (NOLOCK) ON CC.ISRCORPCD  = @보험사코드 AND CC.CONTACTNO = AA.증권번호
		       	      LEFT OUTER JOIN FAV5_BRANCH_ETC_CONFIG EC (NOLOCK) ON EC.CD_DEPT    = AA.점포코드
					  --LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG DD (NOLOCK) ON AA.점포코드 = DD.CD_DEPT
		       	      LEFT OUTER JOIN 사원마스터             SW (NOLOCK) ON SW.사원코드   = AA.계약관리자
	            WHERE AA.항목코드 = '500'	--500 (계약상태)
				  AND ISNULL(AA.계약구분정보,'') IN ('C08','C10','C11','C13','C15')  --C08(환수), C10(감액), C11(승환),C13(일반/화재), C15(무효해지)
				  
              ) ZZ
        WHERE ZZ.계약일자 BETWEEN @계약시작일자 AND @계약종료일자


		--### .(환수) 환수보험료 부호 보험사환수액 에 맞게 변경 2016.08.05 김선숙대리 삭제처리 2017.03.23
	  ---------------------------------------------------------------------------------//시작
		--UPDATE ZZ
		--	   SET 환수보험료 =  (CASE WHEN ZZ.보험사환수액 < 0  
		--                         THEN ABS(환수보험료) * -1
		--                         ELSE ABS(환수보험료)
		--                         END) 
		--	  FROM #임시결과_환수                  ZZ
	  ---------------------------------------------------------------------------------//끝


		--2.작업구분에 따라 LOCAL TABLE 및 임시 TABLE 삭제
		---------------------------------------------------------------------------------//시작
		--0.C13(일반/화재) : 507(보험사환수액) = 0인 자료는 삭제 
		--(※ 일반/화재는 유지/환수 구별 할 수 없으므로 506(보험사지급액), 507(보험사환수액)으로 구별함)
		DELETE FROM  #임시결과_환수 WHERE 계약구분정보 = 'C13' AND 보험사환수액 = 0;


        IF @작업구분 ='00'  --00:전체 생성시
        BEGIN
             --1-1.LOCAL TABLE 삭제
             DELETE FROM FAV5_PREMIUM_RETURNDATA_LONGSHORT 
		      WHERE ACCYYMM = @업적년월
	            AND CD_BRANCH LIKE @점포코드+'%'	   
	            AND ISRCORPCD = @보험사코드		        
		      --AND ISNULL(CONVERT(SMALLINT, PAIDTIMES), 0) BETWEEN @시작회차 AND @종료회차  --회차와 관계없이 전체
		        ;

             --1-2.임시 TABLE 삭제
             -- 전체 작업시 삭제하지 않음
        END
        ELSE IF @작업구분 ='02'  --02:환수 생성시
        BEGIN
             --2-1.LOCAL TABLE 삭제
             DELETE FROM FAV5_PREMIUM_RETURNDATA_LONGSHORT 
		      WHERE ACCYYMM = @업적년월
	            AND CD_BRANCH LIKE @점포코드+'%'	   
	            AND ISRCORPCD = @보험사코드
				AND LONGSHORT_GB = 'S01'  --S01(장기), S02(일반/화재/일시납)		        
		      --AND ISNULL(CONVERT(SMALLINT, PAIDTIMES), 0) BETWEEN @시작회차 AND @종료회차  --회차와 관계없이 전체
		        ;

             --2-2.임시 TABLE 삭제
             DELETE FROM #임시결과_환수 WHERE 장단구분 = 'S02'; --S02(일반/화재) 삭제
        END
        ELSE IF @작업구분 ='04'  --04:일반/화재/일시납 생성
        BEGIN
             --3-1.LOCAL TABLE 삭제
             DELETE FROM FAV5_PREMIUM_RETURNDATA_LONGSHORT 
		      WHERE ACCYYMM = @업적년월
	            AND CD_BRANCH LIKE @점포코드+'%'	   
	            AND ISRCORPCD = @보험사코드
				AND LONGSHORT_GB = 'S02'  --S01(장기), S02(일반/화재/일시납)		        
		      --AND ISNULL(CONVERT(SMALLINT, PAIDTIMES), 0) BETWEEN @시작회차 AND @종료회차  --회차와 관계없이 전체
		        ;

             --3-2.임시 TABLE 삭제
             DELETE FROM #임시결과_환수 WHERE 장단구분 = 'S01'; --S01(장기) 삭제
        END
		---------------------------------------------------------------------------------//끝


		--2.5.회차정리 2016.10.14 김선숙대리
		---------------------------------------------------//시작	
		UPDATE #임시결과_환수
		SET 회차 = 
				CASE
				WHEN 납입방법 = '2월납'
				THEN 회차*2
				ELSE
					CASE
					WHEN 납입방법 = '3월납'
					THEN 회차*3
					ELSE
						CASE
						WHEN 납입방법 = '6월납'
						THEN 회차*6
						ELSE
							CASE
							WHEN 납입방법 IN ('연납','년납')
							THEN 회차*12
							ELSE
								회차
							END
						END
					END
				END   	  
		---------------------------------------------------------------------------------//끝

		--지사, 본사 정산대상 처리
		-----------------------------------------------------//시작	
		UPDATE A
		SET 정산대상여부 = 'F'
		FROM #임시결과_환수 A
		WHERE 정산대상여부V4 = 'T' AND 정산대상여부 = 'T'
		-----------------------------------------------------//끝

		--3.저장
		---------------------------------------------------//시작	
        INSERT INTO FAV5_PREMIUM_RETURNDATA_LONGSHORT 
		           ( ACCYYMM
		           , CD_BRANCH
		           , NO_EMP
		           , ISRCORPCD
		           , CONTACTNO
		           , PAIDTIMES
		           , LONGSHORT_GB
		           , CONTRACT_GB		           	 
		           , NM_KORNAME
		           , DT_CONTRACT

		           , PAY_METHOD
		           , INSUR_NAME
		           , BOJONG_CODE		           	 
		           , MON_PREMIUM
		           , RETURN_CVTP
		           , ISR_RETURN
		           , BEFORPAY_TOTAL
		           , CD_PAYTYPE
				   , CD_PAYTYPEV4
		           , YN_TARGET
		           , YN_TARGETV4

		           , NO_REGIST
		           , DT_REGIST
		           , NO_MODIFY
		           , DT_MODIFY
		           )
		SELECT 업적년월, 
		       점포코드, 
			   사원번호, 
			   보험사코드, 
			   증권번호, 
			   회차,
			   장단구분, 
			   계약구분,
			   사원명,
			   계약일자, 

			   납입방법,	
			   상품명,
		       보종코드,
			   보험료,     
			   환수보험료,         
			   보험사환수액,       
			   기지급수수료총액,
		       정산지급환수타입,
			   정산지급환수타입V4,
		       정산대상여부,
			   정산대상여부V4,

			   @작업자,
			   GETDATE(),
			   @작업자,
			   GETDATE()
         FROM #임시결과_환수
		 ;

		 DROP TABLE #임시결과_환수;
		---------------------------------------------------//끝
   END
  /**********************************************************************************************************************
                                           2.(환수) DATA 생성 작업 (끝)
   --@작업구분 => 01:신계약/유지, 02:환수, 03:부활, 04:일반/화재/일시납
   **********************************************************************************************************************/
     

    
  /**********************************************************************************************************************
                                           3.(부활) DATA 생성 작업 (시작)
   --@작업구분 => 01:신계약/유지, 02:환수, 03:부활, 04:일반/화재/일시납
   **********************************************************************************************************************/
   IF @작업구분 IN ('00','03','04')  --00:전체, 03:부활, 04:일반/화재/일시납 생성
   BEGIN
		--1.임시저장	
		SELECT ZZ.업적년월, 
		       ZZ.점포코드, 
			   ZZ.계약구분정보,
			   ZZ.계약관리자 AS 사원번호, 
			   @보험사코드   AS 보험사코드,
			   ZZ.증권번호,
			   ZZ.회차, 
			   (CASE WHEN ZZ.보종코드 = '일시' OR ZZ.계약구분정보 = 'C13' THEN 'S02' ELSE 'S01' END) AS 장단구분,   --S01(장기), S02(일반/화재) (※일반은 원장기준으로 보유계약의 보종을 참조하지 않음)
			   ZZ.사원명,
			   ZZ.계약일자, 
		       ZZ.납입방법,	
			    
			   ZZ.상품명,
			   ZZ.보종코드,
			   ISNULL(ZZ.보험료,0)			AS 보험료,     
			   ISNULL(ZZ.부활환산보험료,0)  	AS 부활환산보험료,   
			   ISNULL(ZZ.보험사부활액,0)   AS 보험사부활액,  
			   ISNULL(ZZ.마지막환수금액,0)      AS 마지막환수금액,		       
		       ZZ.정산대상여부

	     INTO #임시결과_부활
         FROM (        
		       SELECT AA.업적년월, 
		              AA.점포코드, 
		              AA.계약구분정보, 		              
		       	      'C09' AS 계약구분,   --C09(부활)
		       
		       	      AA.계약관리자, 
		       	      AA.증권번호, 
		       	      AA.회차, 		       	      
		       	      SW.사원명,
		              CT.계약일자, 

					  -------------------------------------- 지사수수료 정산시 계산된 항목 [1] (시작)  
					  (AF.비고)				 AS 납입방법,
					  -------------------------------------- 지사수수료 정산시 계산된 항목 [1] (끝)  

		       	      ISNULL(CT.상품명, '')  AS 상품명, 
					  
					  -------------------------------------- 지사수수료 정산시 계산된 항목 [2] (시작)  
					  (AG.비고)				 AS 보종코드,
					  -------------------------------------- 지사수수료 정산시 계산된 항목 [2] (끝)  
		       
		              ISNULL(BB.CD_PAYTYPE, '') AS 정산지급환수타입,
		              --2016.09.05 정산대상건 v5 & v4 정산 로직 변경
					  --(CASE WHEN CT.계약일자 < ISNULL(EC.APPLY_DATE, '19000101')
		       		  --      THEN 'F'
		       		  --      ELSE ISNULL(BB.YN_ACCOUNT, 'T')
		       		  --      END ) AS 정산대상여부,
					  ISNULL(BB.YN_ACCOUNT, 'T')	AS 정산대상여부,

                      -------------------------------------- 지사수수료 정산시 계산된 항목 [3] (시작)  
                      (AB.금액)               AS 보험료,
                      (AC.금액)               AS 부활환산보험료,   
                      (AD.금액)               AS 보험사부활액,
					  (AE.금액)               AS 마지막환수금액
                      -------------------------------------- 지사수수료 정산시 계산된 항목 [3] (끝)  
                 FROM #결과 AA (NOLOCK)
				      LEFT OUTER JOIN #결과                  AB (NOLOCK) ON AB.항목코드 = '502' AND AB.증권번호 = AA.증권번호 AND AB.계약구분정보 = AA.계약구분정보 AND AB.회차 = AA.회차  --C01_502 : 보험료
                      LEFT OUTER JOIN #결과                  AC (NOLOCK) ON AC.항목코드 = '505' AND AC.증권번호 = AA.증권번호 AND AC.계약구분정보 = AA.계약구분정보 AND AC.회차 = AA.회차  --C01_505 : 부활성적
                      LEFT OUTER JOIN #결과                  AD (NOLOCK) ON AD.항목코드 = '508' AND AD.증권번호 = AA.증권번호 AND AD.계약구분정보 = AA.계약구분정보 AND AD.회차 = AA.회차  --C01_508 : 보험사부활액(부활)
					  LEFT OUTER JOIN #결과                  AE (NOLOCK) ON AE.항목코드 = '510' AND AE.증권번호 = AA.증권번호 AND AE.계약구분정보 = AA.계약구분정보 AND AE.회차 = AA.회차  --C01_510 : 마지막환수금액(부활용)
					  LEFT OUTER JOIN #결과                  AF (NOLOCK) ON AF.항목코드 = '512' AND AF.증권번호 = AA.증권번호 AND AF.계약구분정보 = AA.계약구분정보 AND AF.회차 = AA.회차  --C01_512 : 납입방법
					  LEFT OUTER JOIN #결과                  AG (NOLOCK) ON AG.항목코드 = '513' AND AG.증권번호 = AA.증권번호 AND AG.계약구분정보 = AA.계약구분정보 AND AG.회차 = AA.회차  --C01_513 : 보종

		              LEFT OUTER JOIN 계약마스터	         CT (NOLOCK) ON CT.보험사코드 = @보험사코드 AND CT.증권번호  = AA.증권번호
		         	  LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE  BB (NOLOCK) ON BB.ISRCORPCD  = @보험사코드 AND BB.CONTACTNO = AA.증권번호
		       	      LEFT OUTER JOIN FAV5_BRANCH_ETC_CONFIG EC (NOLOCK) ON EC.CD_DEPT    = AA.점포코드
		       	      LEFT OUTER JOIN 사원마스터             SW (NOLOCK) ON SW.사원코드   = AA.계약관리자
	            WHERE AA.항목코드 = '500'	--500 (계약상태)
				  AND ISNULL(AA.계약구분정보,'') = 'C09'  --C09(부활)
		          AND AA.회차 BETWEEN @시작회차 AND @종료회차
              ) ZZ
        WHERE ZZ.계약일자 BETWEEN @계약시작일자 AND @계약종료일자


		--2.작업구분에 따라 LOCAL TABLE 및 임시 TABLE 삭제
		---------------------------------------------------------------------------------//시작
        IF @작업구분 ='00'  --00:전체 생성시
        BEGIN
             --1-1.LOCAL TABLE 삭제
             DELETE FROM FAV5_PREMIUM_REPAYDATA_LONGSHORT 
		      WHERE ACCYYMM = @업적년월
	            AND CD_BRANCH LIKE @점포코드+'%'	   
	            AND ISRCORPCD = @보험사코드		        
		        --AND ISNULL(CONVERT(SMALLINT, PAIDTIMES), 0) BETWEEN @시작회차 AND @종료회차
		        ;

             --1-2.임시 TABLE 삭제
             -- 전체 작업시 삭제하지 않음
        END
        ELSE IF @작업구분 ='03'  --03:부활 생성시
        BEGIN
             --2-1.LOCAL TABLE 삭제
             DELETE FROM FAV5_PREMIUM_REPAYDATA_LONGSHORT 
		      WHERE ACCYYMM = @업적년월
	            AND CD_BRANCH LIKE @점포코드+'%'	   
	            AND ISRCORPCD = @보험사코드
				AND LONGSHORT_GB = 'S01'  --S01(장기), S02(일반/화재/일시납)		        
		        --AND ISNULL(CONVERT(SMALLINT, PAIDTIMES), 0) BETWEEN @시작회차 AND @종료회차
		        ;

             --2-2.임시 TABLE 삭제
             DELETE FROM #임시결과_부활 WHERE 장단구분 = 'S02'; --S02(일반/화재) 삭제
        END
        ELSE IF @작업구분 ='04'  --04:일반/화재/일시납 생성
        BEGIN
             --3-1.LOCAL TABLE 삭제
             DELETE FROM FAV5_PREMIUM_REPAYDATA_LONGSHORT 
		      WHERE ACCYYMM = @업적년월
	            AND CD_BRANCH LIKE @점포코드+'%'	   
	            AND ISRCORPCD = @보험사코드
				AND LONGSHORT_GB = 'S02'  --S01(장기), S02(일반/화재/일시납)		        
		        --AND ISNULL(CONVERT(SMALLINT, PAIDTIMES), 0) BETWEEN @시작회차 AND @종료회차
		        ;

             --3-2.임시 TABLE 삭제
             DELETE FROM #임시결과_부활 WHERE 장단구분 = 'S01'; --S01(장기) 삭제
        END
		---------------------------------------------------------------------------------//끝

		--2.5.회차정리 2016.10.14 김선숙대리
		---------------------------------------------------//시작	
		UPDATE #임시결과_부활
		SET 회차 = 
				CASE
				WHEN 납입방법 = '2월납'
				THEN 회차*2
				ELSE
					CASE
					WHEN 납입방법 = '3월납'
					THEN 회차*3
					ELSE
						CASE
						WHEN 납입방법 = '6월납'
						THEN 회차*6
						ELSE
							CASE
							WHEN 납입방법 IN ('연납','년납')
							THEN 회차*12
							ELSE
								회차
							END
						END
					END
				END   	  
		---------------------------------------------------------------------------------//끝

		--3.저장
		---------------------------------------------------//시작	
        INSERT INTO FAV5_PREMIUM_REPAYDATA_LONGSHORT 
		           ( ACCYYMM
		           , CD_BRANCH
		           , NO_EMP
		           , ISRCORPCD
		           , CONTACTNO
		           , PAIDTIMES
		           , LONGSHORT_GB		           	 
		           , NM_KORNAME
		           , DT_CONTRACT
		           , PAY_METHOD

		           , INSUR_NAME
		           , BOJONG_CODE		           	 
		           , MON_PREMIUM
		           , REPAY_CVTP
		           , ISR_REPAY
		           , LAST_RETURN		           	 
		           , YN_TARGET
		           	 
		           , NO_REGIST
		           , DT_REGIST
		           , NO_MODIFY
		           , DT_MODIFY
		           )
		SELECT 업적년월, 
		       점포코드, 
			   사원번호, 
			   보험사코드,
			   증권번호,
			   회차, 
			   장단구분,
			   사원명,
			   계약일자, 
		       납입방법,	
			   
			   상품명,
			   보종코드,
			   보험료,     
			   부활환산보험료,     
			   보험사부활액,       
			   마지막환수금액,		       
		       정산대상여부,

			   @작업자,
			   GETDATE(),
			   @작업자,
			   GETDATE()
         FROM #임시결과_부활
		 ;

		 DROP TABLE #임시결과_부활;
		---------------------------------------------------//끝
   END
  /**********************************************************************************************************************
                                           3.(부활) DATA 생성 작업 (끝)
   --@작업구분 => 01:신계약/유지, 02:환수, 03:부활, 04:일반/화재/일시납
   **********************************************************************************************************************/

END

