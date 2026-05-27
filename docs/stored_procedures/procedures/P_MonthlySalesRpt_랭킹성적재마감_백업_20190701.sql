

/****************************************************************************************
-- 작성일	:	2019.06.04
-- 작성자	:	B.S.H
-- 설명		:	실적관리 - Sales Ranking(인별)

-- 사용하는 화면 : 계약관리 > 실적관리 - Sales Ranking(인별) : NewContractSalesHumanRating.xfdl
-- 참고사항	: 손보기준:장기만 포함(일반,자동차 제외)

-- 변경이력	:	

-- DROP Proc P_MonthlySalesRpt_랭킹성적재마감

-- EXEC P_MonthlySalesRpt_랭킹성적재마감 '201906','ADMIN';
****************************************************************************************/
CREATE PROCEDURE [dbo].[P_MonthlySalesRpt_랭킹성적재마감_백업_20190701]
  @산출년월  VARCHAR(6)  = '',
  @작업자    VARCHAR(10) = ''
AS
SET NOCOUNT ON;

DECLARE  @이전산출년월   VARCHAR(6) = ''
		,@SDate          VARCHAR(10) = ''
		,@EDate          VARCHAR(10) = ''
	    ,@ErrMsg         VARCHAR(100) = '';

   --산출년월 - 1달
   SELECT @이전산출년월 = CONVERT(VARCHAR(6),DATEADD(MM,-1,@산출년월+'01'),112);

   SELECT @SDate = @산출년월+'01'
   SELECT @EDate = CONVERT(VARCHAR(10), DATEADD(DD, -1,DATEADD(MM, 1, @SDate)), 112)
   
   /*
   SELECT @AccClosingID = CASE WHEN 수수료마감 = 'Y' THEN 마감아이디 ELSE 0 END 
     FROM 마감마스터
	WHERE 업적년월 = @산출년월
	*/
 

 --1.과거자료 재집계불가.
 IF @산출년월 <= '201905'
 BEGIN
         SET @ErrMsg = '[산출년월 : ' + @산출년월 + ' ] : '+'이관 데이터는 재집계 할 수 없습니다...'			
         RAISERROR(@ErrMsg,16, 1, '', '', '')
         RETURN
 END
 

/********************************************************************************
                        임시테이블 생성 (시작)
*********************************************************************************/
CREATE TABLE #임시결과(
  [사원코드]        [varchar](10) NULL,  
  [보험사코드]      [varchar](10) NULL,
  [계약건수]        [FLOAT] DEFAULT 0,
  [MC]              [FLOAT] DEFAULT 0,
  [NMC]             [FLOAT] DEFAULT 0,
  [월납P]           [FLOAT] DEFAULT 0,
  [비월납]          [FLOAT] DEFAULT 0,
  [일시납]          [FLOAT] DEFAULT 0,
  [환수성적]        [FLOAT] DEFAULT 0
) 
/********************************************************************************
                        임시테이블 생성 (끝)
*********************************************************************************/
BEGIN

   /**************************************************************************************************
	                1.[각 계약별 Share합] 기준으로 자료 추출 (시작)
   ***************************************************************************************************/	
   SELECT A.증권번호, A.보험사코드, ISNULL(SUM(C.공유율),0) AS 공유율합  --ShareRateReal
    INTO #계약공유율합
    FROM 계약마스터 A (NOLOCK)            
         INNER JOIN 수수료공유자 C (NOLOCK) ON A.증권번호 = C.증권번호 AND A.보험사코드 = C.보험사코드
		 --INNER JOIN SY_HRCODE B(NOLOCK) ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01'
   WHERE ISNULL(A.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
   GROUP BY A.증권번호, A.보험사코드  
   /**************************************************************************************************
	                        1.[보험사별 성적] 기준으로 자료 추출 (끝) 
   ***************************************************************************************************/	
      	
   /**************************************************************************************************
	                        2.[업적년월 기준 : 유지율] 자료 반영 (시작)
   ***************************************************************************************************/	
   INSERT #임시결과(사원코드, 보험사코드, 계약건수, MC, NMC, 월납P, 비월납, 일시납, 환수성적)
   SELECT 
            C.사원코드, 
			A.보험사코드,               
            SUM(CASE WHEN (B.계약상태 = 'C01' AND B.계약상세상태 = '001')  --C01+001:정상
			         THEN CASE WHEN A.보종코드 IN ('자차', '일반') THEN 0 ELSE ISNULL(C.공유율,0) / 100.0 END 
					 ELSE 0 
					 END) 계약건수,

            ISNULL(SUM(CASE WHEN (B.계약상태 = 'C01' AND B.계약상세상태 = '001')  --C01+001:정상 
			                THEN (CASE WHEN A.보종코드 IN ('자차', '일반') THEN 0 
							           ELSE ROUND(B.MC_1차년도 * (ISNULL(C.공유율,0) * 100 / R1.공유율합) / 100,0) 
									   END)
							END), 0) AS MainScore,  -- MC

			ISNULL(SUM(CASE WHEN ((B.계약상태 = 'C01' AND B.계약상세상태 = '001') OR (B.계약상태 = 'C12')) --C01+001:정상, C12:마감후철회
			                THEN (CASE WHEN A.보종코드 IN ('자차', '일반') THEN 0 
							           ELSE ROUND(B.MC_1차년도 * (ISNULL(C.공유율,0) * 100 / R1.공유율합) / 100,0) 
									   END)
						    END), 0) 
			+ ISNULL(MAX(H.환수성적), 0) AS NetMainScore,	-- NMC

            ISNULL(SUM(CASE WHEN A.보종코드 IN ('자차', '일반') THEN 0 
			                ELSE CASE WHEN A.납입주기 = '월납' AND (B.계약상태 = 'C01' AND B.계약상세상태 = '001') --C01+001:정상
							          THEN ROUND(B.납입보험료 * (ISNULL(C.공유율,0) * 100 / R1.공유율합) / 100,0) 
									  ELSE 0 
									  END 
							END), 0) AS 월납,
            ISNULL(SUM(CASE WHEN A.보종코드 IN ('자차', '일반') THEN 0 
			                ELSE CASE WHEN A.납입주기 NOT IN ('월납', '일시납') AND (B.계약상태 = 'C01' AND B.계약상세상태 = '001') --C01+001:정상
							          THEN ROUND(B.납입보험료 * (ISNULL(C.공유율,0) * 100 / R1.공유율합) / 100,0) 
									  ELSE 0 
									  END 
						    END), 0) AS 비월납,
            -- 비월납(일시납과 월납이 아닌것)          
            ISNULL(SUM(CASE WHEN A.보종코드 IN ('자차', '일반') THEN 0 
			                ELSE CASE WHEN A.납입주기 = '일시납' AND (B.계약상태 = 'C01' AND B.계약상세상태 = '001')  --C01+001:정상
							          THEN ROUND(B.납입보험료 * (ISNULL(C.공유율,0) * 100 / R1.공유율합) / 100,0) 
									  ELSE 0 
									  END 
							END), 0) AS 일시납,
			ISNULL(SUM(CASE WHEN (B.계약상태 != 'C12' AND B.MC_1차년도 < 0)   --C12:마감후철회
			                THEN (CASE WHEN A.보종코드 IN ('자차', '일반') THEN 0 
							           ELSE ROUND(B.MC_1차년도 * (ISNULL(C.공유율,0) * 100 / R1.공유율합) / 100,0) 
									   END)
							ELSE 0 
							END), 0) 환수성적

      FROM  계약마스터 A WITH(NOLOCK)
            INNER JOIN 계약상태이력 B WITH(NOLOCK)
                         ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드  
            INNER JOIN 수수료공유자 C WITH(NOLOCK)
                         ON A.증권번호 = C.증권번호 AND A.보험사코드 = C.보험사코드

            INNER JOIN #계약공유율합 AS R1 
                       ON A.증권번호 = R1.증권번호  AND A.보험사코드 = R1.보험사코드

            LEFT OUTER JOIN 계약_랭킹성적재마감 H WITH(NOLOCK) 
		                    ON H.산출년월 = @이전산출년월
		                   AND C.사원코드 = H.사원코드
		                   AND A.보험사코드 = H.보험사코드
		                   AND H.환수성적 < 0
	  WHERE @산출년월 = LEFT(A.계약일자, 6) --B.마감아이디 = 0 --@AccClosingID
		AND (B.회차 < 25 OR B.계약상태 = 'C05')  --C05 : 해지
        AND	A.계약상태 NOT IN ('C02', 'C04')    --C02 : 청약철회, C04 : 반송 제외
		AND ISNULL(A.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
		   ------AND A.PaymentStatusCode NOT IN ('4','9','11')
		   ------A.ContractDate BETWEEN @SDate AND @EDate AND 
		   ------AND A.ContractDate BETWEEN @SDate AND @EDate
		   ------AND A.PaymentStatusCode IN ('1', '10')
		   ------AND B.PaymentStatusCode = '1'
       GROUP BY C.사원코드, A.보험사코드  
   /**************************************************************************************************
	                        2.[업적년월 기준 : 유지율] 자료 반영 (끝)
   ***************************************************************************************************/	


   /**************************************************************************************************
	                        60.최종 결과 저장 (시작)
   ***************************************************************************************************/
   --1.산출년월 자료 삭제
   DELETE FROM 계약_랭킹성적재마감 WHERE 산출년월 = @산출년월;
   
   --2.결과 저장	
   INSERT INTO 계약_랭킹성적재마감(산출년월, 사원코드, 보험사코드, 계약건수, MC, NMC, 월납P, 비월납, 일시납, 환수성적)
   SELECT  @산출년월
		  ,사원코드		  
		  ,보험사코드
		  ,계약건수
		  ,MC
		  ,NMC
		  ,월납P
		  ,비월납
		  ,일시납
		  ,환수성적
     FROM #임시결과
	 where 사원코드 is not null

   --3.(-)결과 저장	
   INSERT INTO 계약_랭킹성적재마감(산출년월, 사원코드, 보험사코드, 계약건수, MC, NMC, 월납P, 비월납, 일시납, 환수성적)
   SELECT  @산출년월
		  ,A.사원코드		  
		  ,A.보험사코드
		  ,0           AS 계약건수
		  ,0           AS MC
		  ,A.환수성적  AS NMC
		  ,0           AS 월납P
		  ,0           AS 비월납
		  ,0           AS 일시납
		  ,0           AS 환수성적
     FROM 계약_랭킹성적재마감 A
	WHERE A.산출년월 = @이전산출년월
	  AND A.환수성적 < 0
	  and A.사원코드 is not null
	  AND NOT EXISTS (SELECT 'X' FROM 계약_랭킹성적재마감 WHERE 산출년월 = @산출년월 AND 사원코드 = A.사원코드 AND 보험사코드 = A.보험사코드)
   /**************************************************************************************************
	                        60.최종 결과 저장 (끝)
   ***************************************************************************************************/	
    

END






