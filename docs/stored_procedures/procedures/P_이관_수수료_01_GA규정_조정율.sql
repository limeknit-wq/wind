
/***********************************************************************
                         GA규정 자료 이관

 1.내용 : 제오스페이스 DB --> MFS 이관 (GA규정)
 2.기준 테이블 : 
 3.타켓 테이블 : 

 9.작업일자/자 : 2019.02.12 백성흠

 10.기타 참고사항
 -- select *  from SY_HRCODE	S2 (NOLOCK)  where	S2.CL_CODE = 'IS22'  --보종내용
 
 -- EXEC P_이관_수수료_01_GA규정_조정율
************************************************************************/
CREATE PROC [dbo].[P_이관_수수료_01_GA규정_조정율]
AS
SET NOCOUNT ON;

BEGIN
 
 /************************************************************************
                       1.상품구분별조정율 이관 (시작)
  ProductGubunID : 1(보장),2(장기),3(저축),4(종신),5(연금)
 *************************************************************************/
 CREATE TABLE #tmp_ProductGubun(
   CompanyID       int,
   InsureID        int,
   ProductGubunID  int,
   Rate            float,
   GUBUN           varchar(20),
   생손보구분      varchar(1),
   변경여부        VARCHAR(1) DEFAULT 'N',
   적용년월시작    VARCHAR(6),
   적용년월종료    VARCHAR(6)
 )

 --0. 속도때문에 이관후 작업...
 TRUNCATE TABLE FAV5_ISRBOJONG_KRATE;

 --1.손보 : 장기(2)만 존재 -> 임시저장
 INSERT #tmp_ProductGubun(CompanyID,InsureID,ProductGubunID,Rate,GUBUN,생손보구분)
 SELECT A.CompanyID,A.InsureID,A.ProductGubunID,A.Rate,B.GUBUN,'N'
  FROM Met_JEO..FP_COM_InsureProductGubun A
       INNER JOIN MET_JEO..FP_COM_INSURE B ON A.INSUREID = B.INSUREID  AND B.USEYN = 'Y'  AND B.GUBUN = 'Damage' 
	                                        AND ProductGubunID = 2  --손보는 '장기'만 존재함
 WHERE A.ClosingID = 0
 
 --2.생보 : 장기(2)없음 -> 임시저장
---------------------------------------------------------------------------------------//시작
--미래에셋생명 제외(조정율 변경 없음)
 INSERT #tmp_ProductGubun(CompanyID,InsureID,ProductGubunID,Rate,GUBUN,생손보구분)
 SELECT A.CompanyID,A.InsureID,A.ProductGubunID,A.Rate,B.GUBUN,'L'
  FROM Met_JEO..FP_COM_InsureProductGubun A
       INNER JOIN MET_JEO..FP_COM_INSURE B ON A.INSUREID = B.INSUREID  AND B.USEYN = 'Y'  AND B.GUBUN <> 'Damage' 
	                                        AND ProductGubunID <> 2  --생보는 '장기' 없음.
 WHERE A.ClosingID = 0
   AND A.INSUREID <> 3  --미래에셋생명 제외

--미래에셋생명 과거규정(조정율 변경)
 INSERT #tmp_ProductGubun(CompanyID,InsureID,ProductGubunID,Rate,GUBUN,생손보구분,변경여부,적용년월시작,적용년월종료)
 SELECT A.CompanyID,A.InsureID,A.ProductGubunID,A.Rate,B.GUBUN,'L','Y','201603','201903'
  FROM Met_JEO..FP_COM_InsureProductGubun A
       INNER JOIN MET_JEO..FP_COM_INSURE B ON A.INSUREID = B.INSUREID  AND B.USEYN = 'Y'  AND B.GUBUN <> 'Damage' 
	                                        AND ProductGubunID <> 2  --생보는 '장기' 없음.
 WHERE A.ClosingID = 358
   AND A.INSUREID = 3  --미래에셋생명
   
--미래에셋생명 현재적용규정(조정율 변경)
 INSERT #tmp_ProductGubun(CompanyID,InsureID,ProductGubunID,Rate,GUBUN,생손보구분,변경여부,적용년월시작,적용년월종료)
 SELECT A.CompanyID,A.InsureID,A.ProductGubunID,A.Rate,B.GUBUN,'L','Y','201904','999912'
  FROM Met_JEO..FP_COM_InsureProductGubun A
       INNER JOIN MET_JEO..FP_COM_INSURE B ON A.INSUREID = B.INSUREID  AND B.USEYN = 'Y'  AND B.GUBUN <> 'Damage' 
	                                        AND ProductGubunID <> 2  --생보는 '장기' 없음.
 WHERE A.ClosingID = 0
   AND A.INSUREID = 3  --미래에셋생명
 ---------------------------------------------------------------------------------------//끝

--3.손보 : [FP_COM_InsureProductGubun -> FAV5_ISRBOJONG_KRATE] 자료 이관 저장 
 INSERT INTO FAV5_ISRBOJONG_KRATE(점포코드, 적용년월시작, 적용년월종료, 보험사코드, 보종코드, 조정율, 보험사수정율, 등록자, 등록일자)
 SELECT '0000000001' AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,'201603'    AS 적용년월시작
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

 --4.생보 : 미래에셋생명 제외 [FP_COM_InsureProductGubun -> FAV5_ISRBOJONG_KRATE] 자료 이관 저장 
 INSERT INTO FAV5_ISRBOJONG_KRATE(점포코드, 적용년월시작, 적용년월종료, 보험사코드, 보종코드, 조정율, 보험사수정율, 등록자, 등록일자)
 SELECT '0000000001' AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,'201603'    AS 적용년월시작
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
										 AND CONVERT(VARCHAR(2),A.ProductGubunID) = S2.STR_RELATION7   --MFS보종구분코드 매칭
  WHERE A.생손보구분 = 'L'
  AND S1.CD_CODE <> 'ISR106'  --미래에셋생명 제외


 --5.생보 : 미래에셋 생명 : [FP_COM_InsureProductGubun -> FAV5_ISRBOJONG_KRATE] 자료 이관 저장
 --------------------------------------------------------------------------------//시작 
 INSERT INTO FAV5_ISRBOJONG_KRATE(점포코드, 적용년월시작, 적용년월종료, 보험사코드, 보종코드, 조정율, 보험사수정율, 등록자, 등록일자)
 SELECT '0000000001' AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,A.적용년월시작
        ,A.적용년월종료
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
										 AND CONVERT(VARCHAR(2),A.ProductGubunID) = S2.STR_RELATION7   --MFS보종구분코드 매칭
  WHERE A.생손보구분 = 'L'
  AND A.변경여부 = 'Y'
  AND S1.CD_CODE = 'ISR106'
--------------------------------------------------------------------------------//끝

 --6.생단,생실,생금,생변,생변종 : 보종 추가(새롭게 추가되는 보종임)
 -- 기본값 (생보(연금군))과 동일하게 (※중요, 미래에셋생명(InsureID:3) : closingID = 359  사용하지 말것. -> 360 이후로 사용)
 --------------------------------------------------------------------------------//시작 
 INSERT INTO FAV5_ISRBOJONG_KRATE(점포코드, 적용년월시작, 적용년월종료, 보험사코드, 보종코드, 조정율, 보험사수정율, 등록자, 등록일자)
 SELECT '0000000001' AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,'201603'    AS 적용년월시작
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
										 AND ISNULL(S2.STR_RELATION7,'') = ''   --MFS보종구분코드 매칭
  WHERE A.생손보구분 = 'L'
    AND A.ProductGubunID = 5  --[생보(연금군)] 기준으로 자료 생성
 ----------------------------------------------------------------------//끝

 DROP TABLE #tmp_ProductGubun;
 /************************************************************************
                       1.상품구분별조정율 이관 (끝)
 *************************************************************************/

     
END
