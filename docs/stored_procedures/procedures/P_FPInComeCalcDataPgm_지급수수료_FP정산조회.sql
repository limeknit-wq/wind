
/***************************************************************
-- 작성일	:	2016.05.15
-- 작성자	:	B.S.H
-- 설명		:	지급수수료 > FP수수료 정산자료조회 (FPInComeCalcDataPgm.xfdl 화면 사용) 

-- 변경이력	:   2016.11.07 V4정산대상여부 추가 BSPARK
-- 참고사항	: 

-- 구 PROC : EXEC [K_TAMS]..[USP_FAPremiumLongShortInsDataV5_Sel01]
-- 신 PROC : EXEC [GaSysII]..[P_FPInComeCalcDataPgm_지급수수료_FP정산조회] '201611', '0000000001', 'ISR000', 0, 36, '19000101', '20161229', '', '', '', '2', '01','F','ADMIN'

-- EXEC P_FPInComeCalcDataPgm_지급수수료_FP정산조회 '201704','0000000001','ISR000',0,36,'19000101','20991231','','','','01',''

-- Drop Proc P_FPInComeCalcDataPgm_지급수수료_FP정산조회
***************************************************************/

CREATE PROC [dbo].[P_FPInComeCalcDataPgm_지급수수료_FP정산조회]  
 @업적년월		AS VARCHAR(10),	
 @점포코드   	AS VARCHAR(10),  --조회하고자 하는 조직코드
 @보험사코드	AS VARCHAR(10),  --생손보전체(ISR000),생보전체(ISR100),손보전체(ISR200) OR 보험사코드
 @시작회차		AS SMALLINT,      
 @종료회차		AS SMALLINT,
 @계약시작일자	AS VARCHAR(8),
 @계약종료일자	AS VARCHAR(8),
 @증권번호  	AS VARCHAR(20),
 @사원코드		AS VARCHAR(20),
 @보종코드	    AS VARCHAR(20),

 --@계약상태	    AS VARCHAR(100) = '',  --S00(전체),C01(신규),C02(유지),C03(갱신),C04(분납),C05(추징),C06(해지),C07(환급),C08(환수),C09(부활),C10(감액),C11(승환),C12(증액),C13(일반/화재/일시납),C14(분급),C15(무효해지)
 @조회구분	    AS VARCHAR(10),        --01:조회, 02:구간조회(원수사코드 OR 증권번호 필요) -> 증권번호 조회시 조직 필요 없음.
 @작업자		AS VARCHAR(10) = ''
AS  
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON; 

BEGIN

--************************  임시 테이블 생성 (시작)  ************************
CREATE TABLE #결과(		-- drop table #결과
업적년월                 VARCHAR(6),
점포코드                 VARCHAR(10), 
보험사코드               VARCHAR(10),
보험사명                 VARCHAR(50),
증권번호                 VARCHAR(20),
회차                     INT DEFAULT 0, 
계약구분정보명			 NVARCHAR(10),
계약상태                 VARCHAR(10),
계약상태명               VARCHAR(50),
상품종류                 VARCHAR(10), 
자동차상세구분			 VARCHAR(50), 
납입방법                 VARCHAR(10), 
일련번호				 BIGINT,
분급대상				 VARCHAR(1),
보험사계약상태           VARCHAR(10),
보험사계약상세상태       VARCHAR(50),
보험사납입방법			 VARCHAR(10),
연체회차                 INT DEFAULT 0,
미유지회차               INT DEFAULT 0,
계약일자                 VARCHAR(8),
원계약청약일자           VARCHAR(8),
상품구분                 VARCHAR(20),
상품명                   VARCHAR(200),
보험료                   NUMERIC(18,0) DEFAULT 0,  
환산보험료               NUMERIC(18,0) DEFAULT 0, 
초년도환산보험료         NUMERIC(18,0) DEFAULT 0, 
보종코드                 VARCHAR(10), 
지급타입				 VARCHAR(20) DEFAULT '', 
K율				         NUMERIC(10,4) DEFAULT 0,
K성적                    NUMERIC(18,0) DEFAULT 0, 
정산성적                 NUMERIC(18,0) DEFAULT 0, 
성과율					 NUMERIC(10,4) DEFAULT 0,
지급율					 NUMERIC(10,4) DEFAULT 0,
환수율					 NUMERIC(10,4) DEFAULT 0,

초회유지수수료           NUMERIC(18,0) DEFAULT 0, 
성과수수료               NUMERIC(18,0) DEFAULT 0, 
부활수수료               NUMERIC(18,0) DEFAULT 0, 
환수수수료               NUMERIC(18,0) DEFAULT 0, 
선지급수수료             NUMERIC(18,0) DEFAULT 0, 

정산대상여부             VARCHAR(1),
마감여부	             VARCHAR(1),
사원번호                 VARCHAR(10),
사원명                   VARCHAR(50),
본부		             VARCHAR(50),
지사		             VARCHAR(50),
지점		             VARCHAR(50),
팀						 VARCHAR(50),
계약자명                 VARCHAR(50),  --원장에 있는 계약자명이 기본값

순서3                    NUMERIC(18,0) DEFAULT 0

)
	
	SELECT CD_CODE, NM_CODE, NM_REMARK, NO_SORT, STR_RELATION1, STR_RELATION2
     INTO #보험사코드
     FROM SY_HRCODE 
    WHERE CL_CODE = 'IS01' 
	  AND YN_USE = 'T' 
	  AND CD_CODE <> '*'	
	  AND   CASE WHEN 'C' = 'C' THEN '1' ELSE STR_RELATION2 END  --원수사구분(전체(C)/생보(L)/손보(N))
		 =	CASE WHEN 'C' = 'C' THEN '1' ELSE 'C'   END
	  AND   CASE WHEN ('ISR000' = 'ISR000' OR 'ISR000' = 'ISR100' OR 'ISR000' = 'ISR200') THEN '1' ELSE CD_CODE     END  --원수사 선택
		 =	CASE WHEN ('ISR000' = 'ISR000' OR 'ISR000' = 'ISR100' OR 'ISR000' = 'ISR200') THEN '1' ELSE 'ISR000' END

	INSERT INTO #결과 (
			업적년월          ,점포코드                 ,보험사코드             ,보험사명                 ,증권번호                 
			,회차             ,계약구분정보명			,계약상태               ,계약상태명               ,상품종류                 			 
			,자동차상세구분	  ,납입방법					,일련번호				,분급대상				  ,보험사계약상태                
			,보험사계약상세상태  ,보험사납입방법	    ,연체회차               ,미유지회차               ,계약일자                          
			,원계약청약일자   ,상품구분					,상품명                 ,보험료					  ,환산보험료				
			,초년도환산보험료 ,보종코드					,지급타입				,K율				      ,K성적		
			,정산성적         ,성과율                   ,지급율					,환수율
			,초회유지수수료   ,성과수수료               ,부활수수료            ,환수수수료                ,선지급수수료
			,정산대상여부	  ,마감여부					,사원번호               ,사원명                   
			,본부		      ,지사						,지점		            ,팀					  ,계약자명                                   
			,순서3            			 	
			)
	   SELECT AA.업적년월,   AA.점포코드,   AA.보험사코드,	AA.보험사명,        AA.증권번호,  
	          AA.납입회차,   GG.NM_CODE AS 계약구분정보명, AA.계약상태,	AA.계약상태명,	AA.상품종류,
			  AA.자동차상세구분,	RTRIM(LTRIM(AA.납입방법)) AS 납입방법,   AA.SEQ, '' AS 분급대상,	AA.보험사계약상태,       
			  AA.보험사계약상세상태,	AA.보험사납입방법,   AA.연체회차,      AA.미유지회차,		AA.계약일자,    
			  AA.원계약청약일자,	AA.상품구분,	 AA.상품명,	    AA.보험료,	AA.환산보험료,
			  AA.초년도환산보험료,	AA.보종코드,	 AA.지급타입,	AA.K율,		AA.K성적,
			  AA.정산성적,          AA.성과율,            AA.지급율,		 AA.환수율,
			  AA.초회유지수수료,    AA.성과수수료,   AA.부활수수료,    AA.환수수수료,                AA.선지급수수료,
			  AA.정산대상여부,		AA.마감여부,	 AA.수금사원,	'' AS 사원명,	
			  AA.본부,			    AA.지사,		 AA.지점,          AA.팀,     AA.계약자, AA.순서3
     	        
			          
         FROM (
               SELECT A.업적년월,		C.직상점포코드 AS 점포코드,			A.보험사코드,	D.NM_CODE AS 보험사명,	A.증권번호,	A.납입회차,			A.계약상태, 
			          A.상품종류,		A.자동차상세구분,	A.납입방법,		A.SEQ,		A.계약상태명,		A.보험사계약상태,	A.보험사계약상세상태,
					  A.보험사납입방법,	A.연체회차,			A.미유지회차,	A.계약일자,	A.원계약청약일자,	A.상품구분,			A.상품명,
					  A.보종코드,		A.지급타입,			A.계약자,		A.피보험자,	A.보험료,			A.환산보험료,		A.초년도환산보험료,
					  A.K율,		    A.K성적,
					  A.정산성적,       A.성과율,           A.지급율,		A.환수율,
					  A.초회유지수수료,    A.성과수수료,   A.부활수수료,    A.환수수수료,                A.선지급수수료,
					  A.최종납입일,		A.연체여부,			A.정산대상여부,	A.마감여부,	
					  C.회사코드,		C.채널,				C.본부,         C.사업단,   C.지사,				C.지점,				C.팀,           
					  C.점포코드01,		C.점포코드02,		C.점포코드03,	C.점포코드04,
					  A.모집사원,		A.수금사원,			A.자료구분,		A.용도구분,
					  E.순서3        	 

                 FROM Pay_증권번호별_환산기초 A WITH(NOLOCK)
					  --INNER JOIN 사원_사용인코드 B (NOLOCK) ON A.수금사원 = B.사용인코드  		  
					  LEFT OUTER JOIN 사원점포변경이력 C (NOLOCK) ON A.사원코드 = C.사원코드 AND @업적년월 between C.시작년월 AND C.종료년월
     		          INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) E ON C.직상점포코드 = E.점포코드
					  --INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON (CASE WHEN @점포레벨 <= '5' THEN A.점포코드 ELSE A.팀 END) = B.점포코드 --5이하는 지점레벨이므로 점포코드로 자료 추출(6이상은 팀이하레벨이므로 팀코드)
                      INNER JOIN #보험사코드 D ON A.보험사코드 = D.CD_CODE
                WHERE A.업적년월 = @업적년월
				  AND A.증권번호 LIKE @증권번호 + '%'
     		      AND A.납입회차 BETWEEN 0 AND 999
				  AND A.계약일자 BETWEEN @계약시작일자 AND @계약종료일자
				  --AND A.계약상태 IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@계약상태,',')) --S00(전체),C01(신규),C02(유지),C03(갱신),C04(분납),C05(추징),C06(해지),C07(환급),C08(환수),C09(부활),C10(감액),C11(승환),C12(증액),C13(일반/화재/일시납),C14(분급),C15(무효해지)
				  
				  AND CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END
				    = CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END

     	      ) AA	 
     	      LEFT OUTER JOIN SY_HRCODE  GG (NOLOCK) ON AA.계약상태   = GG.CD_CODE AND GG.CL_CODE = 'IS74' AND GG.CD_CODE <> '*'

		/*
			      보종코드 설정
        --지급수수료/지급수수료정산(본사)/FPInComeCalcDataPgm (FP수수료 정산자료(본사)) 화면에서
		--[보험사별 건별생성]시  과거 지급타입 매칭 작업함으로 해당 로직 주석처리
		
		UPDATE A
		SET A.보종코드 = B.보종코드
		FROM #결과 A
		LEFT OUTER JOIN 상품보종마스터 B ON 
				REPLACE(REPLACE(A.상품명,' ',''),'-','') = REPLACE(REPLACE(B.상품명,' ',''),'-','')
		WHERE B.보종코드 IS NOT NULL

		UPDATE A
		SET A.보종코드 = '없음'
		FROM #결과 A
		WHERE ISNULL(A.보종코드,'') = '' 
		*/

		/*
			지급타입 설정
        --지급수수료/지급수수료정산(본사)/FPInComeCalcDataPgm (FP수수료 정산자료(본사)) 화면에서
		--[보험사별 건별생성]시  과거 지급타입 매칭 작업함으로 해당 로직 주석처리
		UPDATE A
		SET A.지급타입 = B.CD_PAYTYPE
		from #결과 A
		LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE B ON A.보험사코드 = B.ISRCORPCD AND A.증권번호 = B.CONTACTNO
		WHERE B.CD_PAYTYPE IS NOT NULL
        */
		
		/*
		  --지급수수료/지급수수료정산(본사)/FPInComeCalcDataPgm (FP수수료 정산자료(본사)) 화면에서
		  --[지급타입 연결]시 사용함으로 해당 로직 주석처리
		UPDATE A
		SET A.지급타입 = B.CD_PAYTYPE
		from #결과 A
		LEFT OUTER JOIN FAV5_DEFAULT_PAYTYPE B ON A.보험사코드 = B.ISRCORPCD AND A.보종코드 = B.BOJONG_CODE AND B.CD_DEPT = '0000000001'
		WHERE A.보종코드 <> '없음'
		*/

		/*
			K율, K성적
		
		   --지급수수료/지급수수료정산(본사)/FPInComeCalcDataPgm (FP수수료 정산자료(본사)) 화면에서
		   --[정산성적 계산]시 사용함으로 해당 로직 주석처리
		UPDATE A
		SET A.K율 = B.K_RATE
		from #결과 A
		LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01 B ON B.CD_DEPT = '0000000001' AND A.지급타입 = B.CD_PAYTYPE
		WHERE A.보종코드 <> '없음'
		AND A.계약상태명 = '신규'

		UPDATE A
		SET A.지급율 = CASE ISNULL(CONVERT(SMALLINT, A.회차), 0)
										WHEN 1	THEN B.RATE01 WHEN 2  THEN B.RATE02 WHEN 3  THEN B.RATE03 WHEN 4  THEN B.RATE04 WHEN 5  THEN B.RATE05
										WHEN 6	THEN B.RATE06 WHEN 7  THEN B.RATE07 WHEN 8  THEN B.RATE08 WHEN 9  THEN B.RATE09 WHEN 10 THEN B.RATE10
										WHEN 11 THEN B.RATE11 WHEN 12 THEN B.RATE12 WHEN 13 THEN B.RATE13 WHEN 14 THEN B.RATE14 WHEN 15 THEN B.RATE15
										WHEN 16 THEN B.RATE16 WHEN 17 THEN B.RATE17 WHEN 18 THEN B.RATE18 WHEN 19 THEN B.RATE19 WHEN 20 THEN B.RATE20
										WHEN 21 THEN B.RATE21 WHEN 22 THEN B.RATE22 WHEN 23 THEN B.RATE23 WHEN 24 THEN B.RATE24 WHEN 25 THEN B.RATE25
										WHEN 26 THEN B.RATE26 WHEN 27 THEN B.RATE27 WHEN 28 THEN B.RATE28 WHEN 29 THEN B.RATE29 WHEN 30 THEN B.RATE30
										WHEN 31 THEN B.RATE31 WHEN 32 THEN B.RATE32 WHEN 33 THEN B.RATE33 WHEN 34 THEN B.RATE34 WHEN 35 THEN B.RATE35
										WHEN 36 THEN B.RATE36
										ELSE 1
										END
		from #결과 A
		LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01 B ON B.CD_DEPT = '0000000001' AND A.지급타입 = B.CD_PAYTYPE
		WHERE A.보종코드 <> '없음'
		AND A.계약상태명 = '신규'

		UPDATE A
		SET A.K성적 = A.K율 * A.지급율 * A.환산보험료
		from #결과 A
		LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01 B ON B.CD_DEPT = '0000000001' AND A.지급타입 = B.CD_PAYTYPE
		WHERE A.보종코드 <> '없음'
		AND A.계약상태명 = '신규'
		*/

		--최종결과 조회
		select *
		from #결과
		order by 순서3


END


