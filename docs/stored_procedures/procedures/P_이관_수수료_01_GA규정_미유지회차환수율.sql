

/***********************************************************************
                         GA규정 자료 이관

 1.내용 : 제오스페이스 DB --> MFS 이관 (GA규정)
 2.기준 테이블 : 
 3.타켓 테이블 : 

 9.작업일자/자 : 2019.02.12 백성흠

 10.기타 참고사항
 -- select *  from SY_HRCODE	S2 (NOLOCK)  where	S2.CL_CODE = 'IS22'  --보종내용
 
 -- EXEC P_이관_수수료_01_GA규정_미유지회차환수율
************************************************************************/
CREATE PROC [dbo].[P_이관_수수료_01_GA규정_미유지회차환수율]
AS
SET NOCOUNT ON;

BEGIN
 
 /************************************************************************
                    1.상품구분별 회차별환수율 이관 (시작)
  ProductGubunID : 1(보장),2(장기),3(저축),4(종신),5(연금)
 *************************************************************************/
 CREATE TABLE #tmp_ProductGubun(
   CompanyID       int,
   InsureID        int,
   ProductGubunID  int,
   RATE01          numeric(10,4) default 0,
   RATE02          numeric(10,4) default 0,
   RATE03          numeric(10,4) default 0,
   RATE04          numeric(10,4) default 0,
   RATE05          numeric(10,4) default 0,
   RATE06          numeric(10,4) default 0,
   RATE07          numeric(10,4) default 0,
   RATE08          numeric(10,4) default 0,
   RATE09          numeric(10,4) default 0,
   RATE10          numeric(10,4) default 0,
   RATE11          numeric(10,4) default 0,
   RATE12          numeric(10,4) default 0,
   RATE13          numeric(10,4) default 0,
   RATE14          numeric(10,4) default 0,
   RATE15          numeric(10,4) default 0,
   RATE16          numeric(10,4) default 0,
   RATE17          numeric(10,4) default 0,
   RATE18          numeric(10,4) default 0,
   RATE19          numeric(10,4) default 0,
   RATE20          numeric(10,4) default 0,
   RATE21          numeric(10,4) default 0,
   RATE22          numeric(10,4) default 0,
   RATE23          numeric(10,4) default 0,
   RATE24          numeric(10,4) default 0,
   GUBUN           varchar(20),
   생손보구분      varchar(1)
 )
 --0. 속도때문에 이관후 작업...
 TRUNCATE TABLE FAV5_RETURNRATE_TABLE_F30;
 
 --1.생보 : 장기(2)없음 -> 임시저장
 INSERT #tmp_ProductGubun(CompanyID,InsureID,ProductGubunID,GUBUN,생손보구분
                         ,RATE01,RATE02,RATE03,RATE04,RATE05,RATE06,RATE07,RATE08,RATE09,RATE10
						 ,RATE11,RATE12,RATE13,RATE14,RATE15,RATE16,RATE17,RATE18,RATE19,RATE20
						 ,RATE21,RATE22,RATE23,RATE24)
 SELECT A.CompanyID,A.InsureID,A.ProductGubunID,B.GUBUN,'L'
       ,SUM(CASE WHEN PaymentTime =  1 THEN A.Rate ELSE 0 END) AS RATE01
       ,SUM(CASE WHEN PaymentTime =  2 THEN A.Rate ELSE 0 END) AS RATE02
       ,SUM(CASE WHEN PaymentTime =  3 THEN A.Rate ELSE 0 END) AS RATE03
       ,SUM(CASE WHEN PaymentTime =  4 THEN A.Rate ELSE 0 END) AS RATE04
       ,SUM(CASE WHEN PaymentTime =  5 THEN A.Rate ELSE 0 END) AS RATE05
       ,SUM(CASE WHEN PaymentTime =  6 THEN A.Rate ELSE 0 END) AS RATE06
       ,SUM(CASE WHEN PaymentTime =  7 THEN A.Rate ELSE 0 END) AS RATE07
       ,SUM(CASE WHEN PaymentTime =  8 THEN A.Rate ELSE 0 END) AS RATE08
       ,SUM(CASE WHEN PaymentTime =  9 THEN A.Rate ELSE 0 END) AS RATE09
       ,SUM(CASE WHEN PaymentTime = 10 THEN A.Rate ELSE 0 END) AS RATE10

       ,SUM(CASE WHEN PaymentTime = 11 THEN A.Rate ELSE 0 END) AS RATE11
       ,SUM(CASE WHEN PaymentTime = 12 THEN A.Rate ELSE 0 END) AS RATE12
       ,SUM(CASE WHEN PaymentTime = 13 THEN A.Rate ELSE 0 END) AS RATE13
       ,SUM(CASE WHEN PaymentTime = 14 THEN A.Rate ELSE 0 END) AS RATE14
       ,SUM(CASE WHEN PaymentTime = 15 THEN A.Rate ELSE 0 END) AS RATE15
       ,SUM(CASE WHEN PaymentTime = 16 THEN A.Rate ELSE 0 END) AS RATE16
       ,SUM(CASE WHEN PaymentTime = 17 THEN A.Rate ELSE 0 END) AS RATE17
       ,SUM(CASE WHEN PaymentTime = 18 THEN A.Rate ELSE 0 END) AS RATE18
       ,SUM(CASE WHEN PaymentTime = 19 THEN A.Rate ELSE 0 END) AS RATE19
       ,SUM(CASE WHEN PaymentTime = 20 THEN A.Rate ELSE 0 END) AS RATE20

       ,SUM(CASE WHEN PaymentTime = 21 THEN A.Rate ELSE 0 END) AS RATE21
       ,SUM(CASE WHEN PaymentTime = 22 THEN A.Rate ELSE 0 END) AS RATE22
       ,SUM(CASE WHEN PaymentTime = 23 THEN A.Rate ELSE 0 END) AS RATE23
       ,SUM(CASE WHEN PaymentTime = 24 THEN A.Rate ELSE 0 END) AS RATE24
  FROM Met_JEO..FP_COM_InsureClawBack A
       INNER JOIN MET_JEO..FP_COM_INSURE B ON A.INSUREID = B.INSUREID  AND B.USEYN = 'Y'  AND B.GUBUN <> 'Damage' 
	                                        AND ProductGubunID <> 2  --생보는 '장기' 없음.
 WHERE A.ClosingID = 0
 GROUP BY A.CompanyID,A.InsureID,A.ProductGubunID,B.GUBUN

 --2.생보 : [FP_COM_InsureClawBack -> FAV5_RETURNRATE_TABLE_F30] 자료 이관 저장 
 INSERT INTO FAV5_RETURNRATE_TABLE_F30(CD_DEPT, ISRCORPCD, CD_PAYTYPE, KAPPLY_YYMM, GB_FILTER, 적용년월시작, 적용년월종료, 보종코드, RATE01, RATE02, RATE03, RATE04, RATE05, RATE06, RATE07
               ,RATE08, RATE09, RATE10, RATE11, RATE12, RATE13, RATE14, RATE15, RATE16, RATE17, RATE18, RATE19, RATE20, RATE21, RATE22, RATE23, RATE24
			   ,RATE25, RATE26, RATE27, RATE28, RATE29, RATE30, RATE31, RATE32, RATE33, RATE34, RATE35, RATE36
			   ,NO_REGIST, DT_REGIST, NO_MODIFY, DT_MODIFY)
 SELECT '0000000001' AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,S1.CD_CODE  AS 보험사코드
		,'' AS CD_PAYTYPE
		,'' AS KAPPLY_YYMM
		,'' AS GB_FILTER

        ,'201603'    AS 적용년월시작
        ,'999912'    AS 적용년월종료
		
		,S2.CD_CODE  AS 보종코드		
		,RATE01,RATE02,RATE03,RATE04,RATE05,RATE06,RATE07,RATE08,RATE09,RATE10
        ,RATE11,RATE12,RATE13,RATE14,RATE15,RATE16,RATE17,RATE18,RATE19,RATE20
        ,RATE21,RATE22,RATE23,RATE24
		,0 AS RATE25,0 AS RATE26,0 AS RATE27,0 AS RATE28,0 AS RATE29,0 AS RATE30,0 AS RATE31,0 AS RATE32,0 AS RATE33,0 AS RATE34,0 AS RATE35,0 AS RATE36
		
		,'ADMIN'     AS 등록자
		,GETDATE()   AS 등록일자
		,'ADMIN'     AS 수정자
		,GETDATE()   AS 수정일자
 FROM #tmp_ProductGubun A
      INNER JOIN SY_HRCODE S1 (NOLOCK) ON CONVERT(VARCHAR(2),A.InsureID) = S1.STR_RELATION7  AND S1.CL_CODE = 'IS01'  --보험사코드
	  INNER JOIN SY_HRCODE S2 (NOLOCK) ON A.생손보구분 = S2.STR_RELATION6  AND S2.CL_CODE = 'IS22'  --보종별지급율
	                                     AND S2.STR_RELATION5 = 'T' AND S2.CD_CODE NOT IN ('일반','자차')  --일반/자동차 제외
										 AND CONVERT(VARCHAR(2),A.ProductGubunID) = S2.STR_RELATION7   --MFS보종구분코드 매칭
  WHERE A.생손보구분 = 'L'
 -- AND S1.CD_CODE = 'ISR107'

 
 --3.생보 : [FP_COM_InsureClawBack -> FAV5_RETURNRATE_TABLE_F30] 자료 이관 저장 
 -- 생단,생실,생금,생변,생변종 : 보종 추가
 INSERT INTO FAV5_RETURNRATE_TABLE_F30(CD_DEPT, ISRCORPCD, CD_PAYTYPE, KAPPLY_YYMM, GB_FILTER, 적용년월시작, 적용년월종료, 보종코드, RATE01, RATE02, RATE03, RATE04, RATE05, RATE06, RATE07
               ,RATE08, RATE09, RATE10, RATE11, RATE12, RATE13, RATE14, RATE15, RATE16, RATE17, RATE18, RATE19, RATE20, RATE21, RATE22, RATE23, RATE24
			   ,RATE25, RATE26, RATE27, RATE28, RATE29, RATE30, RATE31, RATE32, RATE33, RATE34, RATE35, RATE36
			   ,NO_REGIST, DT_REGIST, NO_MODIFY, DT_MODIFY)
 SELECT '0000000001' AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,S1.CD_CODE  AS 보험사코드
		,'' AS CD_PAYTYPE
		,'' AS KAPPLY_YYMM
		,'' AS GB_FILTER

        ,'201603'    AS 적용년월시작
        ,'999912'    AS 적용년월종료
		
		,S2.CD_CODE  AS 보종코드		
		,RATE01,RATE02,RATE03,RATE04,RATE05,RATE06,RATE07,RATE08,RATE09,RATE10
        ,RATE11,RATE12,RATE13,RATE14,RATE15,RATE16,RATE17,RATE18,RATE19,RATE20
        ,RATE21,RATE22,RATE23,RATE24
		,0 AS RATE25,0 AS RATE26,0 AS RATE27,0 AS RATE28,0 AS RATE29,0 AS RATE30,0 AS RATE31,0 AS RATE32,0 AS RATE33,0 AS RATE34,0 AS RATE35,0 AS RATE36
		
		,'ADMIN'     AS 등록자
		,GETDATE()   AS 등록일자
		,'ADMIN'     AS 수정자
		,GETDATE()   AS 수정일자
 FROM #tmp_ProductGubun A
      INNER JOIN SY_HRCODE S1 (NOLOCK) ON CONVERT(VARCHAR(2),A.InsureID) = S1.STR_RELATION7  AND S1.CL_CODE = 'IS01'  --보험사코드
	  INNER JOIN SY_HRCODE S2 (NOLOCK) ON A.생손보구분 = S2.STR_RELATION6  AND S2.CL_CODE = 'IS22'  --보종별지급율
	                                     AND S2.STR_RELATION5 = 'T' AND S2.CD_CODE NOT IN ('일반','자차')  --일반/자동차 제외
										 AND ISNULL(S2.STR_RELATION7,'') = ''   --MFS보종구분코드 매칭
  WHERE A.생손보구분 = 'L'
    AND A.ProductGubunID = 1  --보장을 기준으로 자료 생성

 DROP TABLE #tmp_ProductGubun;
 /************************************************************************
                    1.상품구분별 회차별환수율 이관 (끝)
 *************************************************************************/
 
 --1.손보 : 자료 없음
/*
 INSERT #tmp_ProductGubun(CompanyID,InsureID,ProductGubunID,Rate,GUBUN,생손보구분)
 SELECT A.CompanyID,A.InsureID,A.ProductGubunID,A.Rate,B.GUBUN,'N'
  FROM Met_JEO..FP_COM_InsureClawBack A
       INNER JOIN MET_JEO..FP_COM_INSURE B ON A.INSUREID = B.INSUREID  AND B.USEYN = 'Y'  AND B.GUBUN = 'Damage' 
	                                        --AND ProductGubunID = 2  --손보는 '장기'만 존재함
 WHERE A.ClosingID = 0
*/ 

--3.손보 : [FP_COM_InsureProductGubun -> FAV5_ISRBOJONG_KRATE] 자료 이관 저장 
/*
 INSERT INTO FAV5_ISRBOJONG_KRATE(점포코드, 적용년월시작, 적용년월종료, 보험사코드, 보종코드, 조정율, 보험사수정율, 등록자, 등록일자)
 SELECT '0000000001' AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,'201501'    AS 적용년월시작
        ,'999912'    AS 적용년월종료
		,S1.CD_CODE  AS 보험사코드
		,S2.CD_CODE  AS 보종코드		
		,A.Rate      AS 조정율
		,1.0         AS 보험사수정율  --Default Value
		,'ADMIN'     AS 등록자
		,GETDATE()   AS 등록일자
 FROM #tmp_ProductGubun A
      INNER JOIN SY_HRCODE S1 (NOLOCK) ON CONVERT(VARCHAR(2),A.InsureID) = S1.STR_RELATION7  AND S1.CL_CODE = 'IS01'  --보험사코드
	  INNER JOIN SY_HRCODE S2 (NOLOCK) ON A.생손보구분 = S2.STR_RELATION6  AND S2.CL_CODE = 'IS22'  --보종별지급율
	                                     AND S2.STR_RELATION5 = 'T' AND S2.CD_CODE NOT IN ('일반','자차')  --일반/자동차 제외
  WHERE A.생손보구분 = 'N'
*/

END


