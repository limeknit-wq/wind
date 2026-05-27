-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.13
-- Description:	준법/리스크/정보보호 체크리스트 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_LawRiskInfoProCheckList_정보보호체크_조회]
@TABINDEX       AS NVARCHAR(1)
, @점포코드		AS NVARCHAR(10)
, @년도			AS NVARCHAR(4)
, @분기			AS NVARCHAR(1)

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @TABINDEX = '0'
	BEGIN
		-- 담당자
		SELECT  T2.년도        
		,       T2.분기        
		,       T2.소속지점코드

		,       T2.책임자사원코드
		,       T2.책임자사원명 
		,       T2.책임자직책   


		,       T2.관리자사원코드
		,       T2.관리자사원명
		,       T2.관리자직책
	

		,       T2.담당자사원코드
		,       T2.담당자사원명
		,       T2.담당자직책


		,       T2.점검일자      

		FROM    리스크_정보보호담당자    T2  -- 준법리스크정보보호 체크 담당자
		
		WHERE   T2.년도				=   @년도
		AND     T2.분기				=   @분기
		AND     T2.소속지점코드		=   @점포코드

		-- 리스트
		SELECT  T1.년도                       
		,       T1.분기
		,		CD.본부명
		,		CD.지사명
		,		CD.지점명
		,       T1.소속지점코드                      
		,		CD.설립승인일
		,       ''						AS 점포구분-- cd.점포구분 -- IS21

		,       T1.문항번호                         
		,       T1.문항구분1
		,       T1.문항구분2
		,       T1.점검사항문장
		,       T1.점검결과
		,       T1.비고
	
		FROM    리스크_정보보호체크결과				T1
				INNER JOIN F_ORG_TopDown(@점포코드) CD	ON T1.소속지점코드 = CD.점포코드 AND CD.점포영업유무 = 'T'
		  
		WHERE   T1.년도	= @년도
		AND     T1.분기	= @분기

		--AND     CD.점포영업유무 = 'T'
		ORDER BY CD.순서3
	

	END

	ELSE IF @TABINDEX = '1'
	BEGIN
		SELECT  T1.년도                                      
        ,       T1.분기
        ,       CD.본부명                                    
        ,       CD.지사명                                    
        ,       T1.소속지점코드                              
        ,       CD.지점명

        ,       (CASE WHEN ISDATE( T1.점검일자 ) = 1 THEN 1 ELSE 0 END) AS  완료

        ,       (CASE WHEN T2.점검결과_A > 0 THEN 'O' ELSE 'X' END)	AS  점검결과_A
        ,       (CASE WHEN T2.점검결과_B > 0 THEN 'O' ELSE 'X' END)	AS  점검결과_B
        ,       (CASE WHEN T2.점검결과_C > 0 THEN 'O' ELSE 'X' END)	AS  점검결과_C

        ,       (CASE WHEN T2.점검결과_A > 0 THEN 1 ELSE 0 END)     AS  점검결과_CNT_A
        ,       (CASE WHEN T2.점검결과_B > 0 THEN 1 ELSE 0 END)		AS  점검결과_CNT_B
        ,       (CASE WHEN T2.점검결과_C > 0 THEN 1 ELSE 0 END)		AS  점검결과_CNT_C

        ,       T1.책임자직책
        ,       T1.책임자사원코드                                    
        ,       T1.책임자사원명
        ,       HPD1.휴대전화1 + '-' + HPD1.휴대전화2 + '-' + HPD1.휴대전화3		AS  책임자휴대전화

        ,       T1.관리자직책
        ,       T1.관리자사원코드
        ,       T1.관리자사원명
        ,       HPD2.휴대전화1 + '-' + HPD2.휴대전화2 + '-' + HPD2.휴대전화3		AS  관리자휴대전화

        ,       T1.담당자직책
        ,       T1.담당자사원코드
        ,       T1.담당자사원명
        ,       HPD3.휴대전화1 + '-' + HPD3.휴대전화2 + '-' + HPD3.휴대전화3		AS  담당자휴대전화

        FROM    리스크_정보보호담당자						T1
				INNER JOIN F_ORG_TopDown(@점포코드)			CD		ON T1.소속지점코드 = CD.점포코드

                --책임자
                LEFT OUTER JOIN 사원_상세1                  HPD1    ON  HPD1.사원코드     = T1.책임자사원코드

                --관리자
                LEFT OUTER JOIN 사원_상세1                  HPD2    ON  HPD2.사원코드     = T1.관리자사원코드

                --담당자
                LEFT OUTER JOIN 사원_상세1                  HPD3    ON  HPD3.사원코드     = T1.담당자사원코드

                LEFT OUTER JOIN (
                                SELECT  년도
                                ,       분기
                                ,       소속지점코드

                                ,       COUNT(CASE WHEN 점검결과 = 'A' THEN 1 END )   AS 점검결과_A
                                ,       COUNT(CASE WHEN 점검결과 = 'B' THEN 1 END )   AS 점검결과_B
                                ,       COUNT(CASE WHEN 점검결과 = 'C' THEN 1 END )   AS 점검결과_C

                                FROM    리스크_정보보호체크결과
                                WHERE   1=1
                                GROUP BY 년도
                                ,       분기
                                ,       소속지점코드
                                )                           T2  ON  T1.년도			= T2.년도
                                                                AND T1.분기			= T2.분기
                                                                AND T1.소속지점코드 = T2.소속지점코드

        WHERE   T1.년도    =   @년도
        AND     T1.분기    =   @분기

        ORDER BY CD.순서3
	END
END

