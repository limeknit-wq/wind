
/***************************************************************
-- 작성일	:	2016.04.27
-- 작성자	:	B.S.H
-- 설명		:	지사수수료 건별조회 (InComeContractPgm.xfdl 화면 사용) 

-- 변경이력	: 
-- 참고사항	: 

-- 신 PROC : EXEC [GaSysII]..[P_InComeContractPgm_지사수수료_건별조회] '201603', '0000000001', 'L','ISR101', 0, 100, '19000101','20160430','','','','C01,C02,C03,C04,C05,C06,C07,C08,C09,C10,C11,C12,C13','01','ADMIN'
-- 신 PROC : EXEC [GaSysII]..[P_InComeContractPgm_지사수수료_건별조회] '201603', '0000000001', 'L','ISR101', 0, 100, '19000101','20160430','','','',NULL,'01','ADMIN'

-- Drop Proc P_InComeContractPgm_지사수수료_건별조회
***************************************************************/

CREATE PROC [dbo].[P_InComeContractPgm_지사수수료_건별조회_팀별]  
 @업적년월		AS VARCHAR(10),	
 @점포코드   	AS VARCHAR(10),  --조회하고자 하는 조직코드
 @보험사구분    AS VARCHAR(10),  --전체(C)/생보(L)/손보(N)
 @보험사코드	AS VARCHAR(10),  --생손보전체(ISR000),생보전체(ISR100),손보전체(ISR200) OR 보험사코드
 @시작회차		AS SMALLINT,      
 @종료회차		AS SMALLINT,
 @계약시작일자	AS VARCHAR(8),
 @계약종료일자	AS VARCHAR(8),
 @증권번호  	AS VARCHAR(20),
 @조회시작년월	AS VARCHAR(6),
 @조회종료년월	AS VARCHAR(6),
 @계약상태	    AS VARCHAR(100) = '',  --S00(전체),C01(신규),C02(유지),C03(갱신),C04(분납),C05(추징),C06(해지),C07(환급),C08(환수),C09(부활),C10(감액),C11(승환),C12(증액),C13(일반/화재/일시납),C14(분급)
 @조회구분	    AS VARCHAR(10),        --01:조회, 02:구간조회(원수사코드 OR 증권번호 필요) -> 증권번호 조회시 조직 필요 없음.
 @작업자		AS VARCHAR(10)
AS  
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON; 

--************************  임시 테이블 생성 (시작)  ************************
--
--************************  임시 테이블 생성 (끝)  ************************

IF ISNULL(@보험사코드,'') = '' SET @보험사코드 = 'ISR000'
IF ISNULL(@계약상태,'') = ''   SET @계약상태 = ''
IF ISNULL(@증권번호,'') = ''   SET @증권번호 = '%'

BEGIN  
   
   /******************************************************************************************************
                                      1. 결과 조회 (시작)    
    ******************************************************************************************************/
   --1.검색조건 원수사조회
   SELECT CD_CODE, NM_CODE, NM_REMARK, NO_SORT, STR_RELATION1, STR_RELATION2
     INTO #보험사코드
     FROM SY_HRCODE 
    WHERE CL_CODE = 'IS01' 
	  AND YN_USE = 'T' 
	  AND CD_CODE <> '*'	
	  AND   CASE WHEN @보험사구분 = 'C' THEN '1' ELSE STR_RELATION2 END  --원수사구분(전체(C)/생보(L)/손보(N))
		 =	CASE WHEN @보험사구분 = 'C' THEN '1' ELSE @보험사구분   END
      AND   CASE WHEN (@보험사코드 = 'ISR000' OR @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200') THEN '1' ELSE CD_CODE     END  --원수사 선택
		 =	CASE WHEN (@보험사코드 = 'ISR000' OR @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200') THEN '1' ELSE @보험사코드 END

   CREATE CLUSTERED INDEX IS_IDX ON #보험사코드(CD_CODE)

   --2.결과조회
   IF @조회구분 = '01'  --조회 (증권번호 및 조회시작년월, 조회종료년월 사용하지 않음)
   BEGIN
       SELECT AA.업적년월,   AA.점포코드,   AA.보험사코드,     
	          AA.증권번호,  --그리드용
			  ''''+AA.증권번호 AS 증권번호CSV,  --CSV용
	          AA.납입회차,   AA.계약구분정보, AA.계약상세정보, AA.FP코드,     AA.계약일자,   AA.계약자명,      AA.피보험자명, AA.상품명, 
         	  AA.납입방법,   AA.최종월도,   AA.입금건수,       AA.보험료,     AA.환산성적,   ABS(AA.환수성적) AS 환수성적,      AA.부활성적,     			  
			  (CASE WHEN AA.성과지급율 = 0 THEN '' ELSE CONVERT(VARCHAR(10),AA.성과지급율) END) AS 성과지급율,
			  AA.성과수수료, AA.모집유지수수료, AA.기타수수료, AA.환수수수료, AA.일반수수료,   AA.수수료합계, AA.FP금액, 
			  --원장이름(검증용)
              AA.비고,       AA.원장건수,   AA.증권번호건수,   AA.보험료최소값,   AA.보험료최대값, AA.보험료합계, AA.성적최소값, AA.성적최대값, AA.성적합계,

         	  AA.회사코드,   AA.채널,       AA.본부,           AA.사업단,     AA.지사,       AA.지점,          AA.팀,           AA.점포코드01, AA.점포코드02, AA.점포코드03, AA.점포코드04,     	      
			  AA.보험사명,   AA.점포명,     CC.사원명 AS FP명, AA.본부명,     AA.지사명,     AA.지점명,        AA.팀명,
			  GG.NM_CODE AS 계약구분정보명
         FROM (
               SELECT A.업적년월,   A.점포코드,   A.보험사코드,     A.증권번호,   A.납입회차,   A.계약구분정보, A.계약상세정보, 
			          A.FP코드,     A.계약일자,   A.계약자명,       A.피보험자명, A.상품명, 
                	  A.납입방법,   A.최종월도,   A.입금건수,       A.보험료,     A.환산성적,   A.환수성적,     A.부활성적, 
					  A.성과지급율, A.성과수수료, A.모집유지수수료, A.기타수수료, A.환수수수료, A.일반수수료,   A.수수료합계, A.FP금액,
					  
					  --원장이름(검증용)
		              A.비고,       A.원장건수,   A.증권번호건수,   A.보험료최소값,   A.보험료최대값, A.보험료합계, A.성적최소값, A.성적최대값, A.성적합계,

                	  A.회사코드,   A.채널,       A.본부,           A.사업단,     A.지사,       A.지점,         A.팀,           A.점포코드01, A.점포코드02, A.점포코드03, A.점포코드04,
     			      B.점포명,     B.본부명,     B.지사명,         B.지점명,     B.팀명,
					  C.NM_CODE AS 보험사명
                 FROM Pay_증권번호별수수료 A (NOLOCK)     		        
     		          INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON (CASE WHEN A.FP코드 = '' THEN A.점포코드 ELSE A.팀 END) = B.점포코드
                      INNER JOIN #보험사코드 C ON A.보험사코드 = C.CD_CODE
                WHERE A.업적년월 = @업적년월
				  AND A.증권번호 LIKE @증권번호
     		      AND A.납입회차 BETWEEN @시작회차 AND @종료회차
				  AND A.계약일자 BETWEEN @계약시작일자 AND @계약종료일자
				  AND A.계약구분정보 IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@계약상태,',')) --S00(전체),C01(신규),C02(유지),C03(갱신),C04(분납),C05(추징),C06(해지),C07(환급),C08(환수),C09(부활),C10(감액),C11(승환),C12(증액),C13(일반/화재/일시납),C14(분급)
     	      ) AA	               
     	      LEFT OUTER JOIN 사원마스터 CC (NOLOCK) ON AA.FP코드   = CC.사원코드
     	      LEFT OUTER JOIN SY_HRCODE  GG (NOLOCK) ON AA.계약구분정보 = GG.CD_CODE AND GG.CL_CODE = 'IS74' AND GG.CD_CODE <> '*'
        ORDER BY AA.업적년월, AA.점포코드, AA.팀, AA.보험사코드, AA.증권번호, AA.납입회차, AA.계약구분정보
	END
   ELSE  --02:구간조회(증권번호 조회시 -> 조직은 사용하지 않는다.)
   BEGIN
        IF ISNULL(@증권번호,'') = '' 
		BEGIN
              SELECT AA.업적년월,   AA.점포코드,   AA.보험사코드,     
	                 AA.증권번호,  --그리드용
			         ''''+AA.증권번호 AS 증권번호CSV,  --CSV용

					 AA.납입회차,   AA.계약구분정보, AA.계약상세정보, AA.FP코드,     AA.계약일자,   AA.계약자명,      AA.피보험자명, AA.상품명, 
               	     AA.납입방법,   AA.최종월도,   AA.입금건수,       AA.보험료,     AA.환산성적,   ABS(AA.환수성적) AS 환수성적,      AA.부활성적,     	  	             
					 (CASE WHEN AA.성과지급율 = 0 THEN '' ELSE CONVERT(VARCHAR(10),AA.성과지급율) END) AS 성과지급율,
					 AA.성과수수료, AA.모집유지수수료, AA.기타수수료, AA.환수수수료, AA.일반수수료,   AA.수수료합계, AA.FP금액,
			         --원장이름(검증용)
                     AA.비고,       AA.원장건수,   AA.증권번호건수,   AA.보험료최소값,   AA.보험료최대값, AA.보험료합계, AA.성적최소값, AA.성적최대값, AA.성적합계,

               	     AA.회사코드,   AA.채널,       AA.본부,           AA.사업단,     AA.지사,       AA.지점,          AA.팀,           AA.점포코드01, AA.점포코드02, AA.점포코드03, AA.점포코드04,                     
					 AA.보험사명,   AA.점포명,     CC.사원명 AS FP명, AA.본부명,     AA.지사명,     AA.지점명,        AA.팀명,
					 GG.NM_CODE AS 계약구분정보명
               FROM (
                     SELECT A.업적년월,   A.점포코드,   A.보험사코드,     A.증권번호,   A.납입회차,   A.계약구분정보, A.계약상세정보, A.FP코드,   A.계약일자,   A.계약자명,   A.피보험자명, A.상품명, 
                	        A.납입방법,   A.최종월도,   A.입금건수,       A.보험료,     A.환산성적,   A.환수성적,     A.부활성적, 
					        A.성과지급율, A.성과수수료, A.모집유지수수료, A.기타수수료, A.환수수수료, A.일반수수료,   A.수수료합계, A.FP금액,  
					        --원장이름(검증용)
		                    A.비고,       A.원장건수,   A.증권번호건수,   A.보험료최소값,   A.보험료최대값, A.보험료합계, A.성적최소값, A.성적최대값, A.성적합계,
                	        A.회사코드,   A.채널,       A.본부,           A.사업단,         A.지사,         A.지점,       A.팀,         A.점포코드01, A.점포코드02, A.점포코드03, A.점포코드04,
     			            B.점포명,     B.본부명,     B.지사명,         B.지점명,         B.팀명,
							C.NM_CODE AS 보험사명
                       FROM Pay_증권번호별수수료 A (NOLOCK)           		          
           		            INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON (CASE WHEN A.FP코드 = '' THEN A.점포코드 ELSE A.팀 END) = B.점포코드
                            INNER JOIN #보험사코드 C ON A.보험사코드 = C.CD_CODE
                      WHERE A.업적년월 BETWEEN @조회시작년월 AND @조회종료년월					    
           		        AND A.납입회차 BETWEEN @시작회차 AND @종료회차
						AND A.계약일자 BETWEEN @계약시작일자 AND @계약종료일자
						AND A.계약구분정보 IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@계약상태,',')) --S00(전체),C01(신규),C02(유지),C03(갱신),C04(분납),C05(추징),C06(해지),C07(환급),C08(환수),C09(부활),C10(감액),C11(승환),C12(증액),C13(일반/화재/일시납),C14(분급)
           	      ) AA	                   
           	      LEFT OUTER JOIN 사원마스터 CC (NOLOCK) ON AA.FP코드   = CC.사원코드
           	      LEFT OUTER JOIN SY_HRCODE  GG (NOLOCK) ON AA.계약구분정보 = GG.CD_CODE AND GG.CL_CODE = 'IS74' AND GG.CD_CODE <> '*'
              ORDER BY AA.업적년월, AA.점포코드, AA.팀, AA.보험사코드, AA.증권번호, AA.납입회차, AA.계약구분정보
	    END
		ELSE   --02:구간조회(증권번호 조회시 -> 조직은 사용하지 않는다.)
	    BEGIN
              SELECT AA.업적년월,   AA.점포코드,   AA.보험사코드,     
			  	     AA.증권번호,  --그리드용
			         ''''+AA.증권번호 AS 증권번호CSV,  --CSV용
			         AA.납입회차,   AA.계약구분정보, AA.계약상세정보, AA.FP코드,     AA.계약일자,   AA.계약자명,      AA.피보험자명, AA.상품명, 
               	     AA.납입방법,   AA.최종월도,   AA.입금건수,       AA.보험료,     AA.환산성적,   ABS(AA.환수성적) AS 환수성적,      AA.부활성적,     
	  	             (CASE WHEN AA.성과지급율 = 0 THEN '' ELSE CONVERT(VARCHAR(10),AA.성과지급율) END) AS 성과지급율,
					 AA.성과수수료, AA.모집유지수수료, AA.기타수수료, AA.환수수수료, AA.일반수수료,   AA.수수료합계,  AA.FP금액,
			         --원장이름(검증용)
                     AA.비고,       AA.원장건수,   AA.증권번호건수,   AA.보험료최소값,   AA.보험료최대값, AA.보험료합계, AA.성적최소값, AA.성적최대값, AA.성적합계,

               	     AA.회사코드,   AA.채널,       AA.본부,           AA.사업단,     AA.지사,       AA.지점,          AA.팀,           AA.점포코드01, AA.점포코드02, AA.점포코드03, AA.점포코드04,
                     AA.보험사명,   BB.점포명,     CC.사원명 AS FP명, DD.점포명 AS 본부명, EE.점포명 AS 지사명, FF.점포명 AS 지점명, HH.점포명 AS 팀명,
					 GG.NM_CODE AS 계약구분정보명
               FROM (
                     SELECT A.업적년월,   A.점포코드,   A.보험사코드,     A.증권번호,   A.납입회차,   A.계약구분정보, A.계약상세정보, A.FP코드,   A.계약일자,   A.계약자명,   A.피보험자명, A.상품명, 
                	        A.납입방법,   A.최종월도,   A.입금건수,       A.보험료,     A.환산성적,   A.환수성적,     A.부활성적, 
					        A.성과지급율, A.성과수수료, A.모집유지수수료, A.기타수수료, A.환수수수료, A.일반수수료,   A.수수료합계,  A.FP금액, 
					        --원장이름(검증용)
		                    A.비고,       A.원장건수,   A.증권번호건수,   A.보험료최소값,   A.보험료최대값, A.보험료합계, A.성적최소값, A.성적최대값, A.성적합계,
                	        A.회사코드,   A.채널,       A.본부,           A.사업단,         A.지사,         A.지점,       A.팀,         A.점포코드01, A.점포코드02, A.점포코드03, A.점포코드04,
     			            C.NM_CODE AS 보험사명
                       FROM Pay_증권번호별수수료 A (NOLOCK)           		        
                            INNER JOIN #보험사코드 C ON A.보험사코드 = C.CD_CODE
                      WHERE A.업적년월 BETWEEN @조회시작년월 AND @조회종료년월
					    AND A.증권번호 = @증권번호
           		        AND A.납입회차 BETWEEN @시작회차 AND @종료회차
						AND A.계약구분정보 IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@계약상태,',')) --S00(전체),C01(신규),C02(유지),C03(갱신),C04(분납),C05(추징),C06(해지),C07(환급),C08(환수),C09(부활),C10(감액),C11(승환),C12(증액),C13(일반/화재/일시납),C14(분급)
           	      ) AA	 
                  LEFT OUTER JOIN 점포마스터 BB (NOLOCK) ON AA.점포코드 = BB.점포코드
           	      LEFT OUTER JOIN 사원마스터 CC (NOLOCK) ON AA.FP코드   = CC.사원코드
           	      LEFT OUTER JOIN 점포마스터 DD (NOLOCK) ON AA.본부     = DD.점포코드
           	      LEFT OUTER JOIN 점포마스터 EE (NOLOCK) ON AA.지사     = EE.점포코드
           	      LEFT OUTER JOIN 점포마스터 FF (NOLOCK) ON AA.지점     = FF.점포코드
				  LEFT OUTER JOIN 점포마스터 HH (NOLOCK) ON AA.팀       = HH.점포코드
           	      LEFT OUTER JOIN SY_HRCODE  GG (NOLOCK) ON AA.계약구분정보 = GG.CD_CODE AND GG.CL_CODE = 'IS74' AND GG.CD_CODE <> '*'
              ORDER BY AA.업적년월, AA.점포코드, AA.팀, AA.보험사코드, AA.증권번호, AA.납입회차, AA.계약구분정보
	    END
	END
   /******************************************************************************************************
                                      6. 결과 조회 (끝)
    ******************************************************************************************************/

END


