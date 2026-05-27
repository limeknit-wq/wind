



/***************************************************************
-- 작성일	:	2019.05.01
-- 작성자	:	B.S.H
-- 설명		:	미환수자료 조회 
                미환수관리 화면 : (PayRedemptionFPs.xfdl) 

-- 변경이력	: 
-- 참고사항	: 관련테이블(Pay_미환수마스터,Pay_미환수상세)

-- Drop Proc P_경리회계_미환수관리상세조회

-- EXEC P_경리회계_미환수관리상세조회 '201901','000004', '20', 'ADMIN'
***************************************************************/
CREATE PROC [dbo].[P_경리회계_미환수관리상세조회]
  @지급년월         VARCHAR(6)  = '',
  @사원코드	        VARCHAR(10) = '', 
  @작업구분         VARCHAR(10) = '10',  --10:사원에 대한 history, 20 : 한 사원 지급년월에 대한 상환내역 조회, 30 : 지급년월에 상환내역 조회(전체)
  @작업자	        VARCHAR(10)	= '' 
AS  
SET NOCOUNT ON;


BEGIN  
      
   /******************************************************************************************************
                                      9. 결과 조회 (시작)
    ******************************************************************************************************/
   --10:사원에 대한 history
   IF @작업구분 = '10'
   BEGIN
        SELECT A.일련번호,A.지급년월,A.발생년월,A.사원코드
              ,A.미환수구분코드,(B.NM_CODE) AS 미환수구분명
	     	  ,A.상환금액,A.환수금액
              ,A.수수료코드,A.보험사코드,A.증권번호,A.발생일자,A.작업구분,A.비고
	     	  ,A.수정자,C.사원명 AS 수정자명,A.수정일자
	     	  ,A.등록자,D.사원명 AS 등록자명,A.등록일자
	     	  ,(CASE WHEN A.미환수구분코드 = '00000' THEN 'Y' ELSE 'N' END) AS 수정불가여부
          FROM Pay_미환수상세 A (NOLOCK)
	           INNER JOIN SY_HRCODE B (NOLOCK) ON A.미환수구분코드 = B.CD_CODE AND B.CL_CODE = 'SY61'
	     	   LEFT OUTER JOIN 사원마스터 C (NOLOCK) ON A.수정자 = C.사원코드
	     	   LEFT OUTER JOIN 사원마스터 D (NOLOCK) ON A.등록자 = D.사원코드
         WHERE A.사원코드 = @사원코드
         ORDER BY A.지급년월,A.사원코드,A.등록일자
   END

   --20:한 사원 지급년월에 대한 상환내역 조회
   ELSE IF @작업구분 = '20'
   BEGIN
        SELECT A.일련번호,A.지급년월,A.발생년월,E.본부,E.본부명,E.지점,E.지점명,E.위촉일자,E.해촉일자,A.사원코드,E.사원명
              ,A.미환수구분코드,(B.NM_CODE) AS 미환수구분명
	     	  ,A.상환금액,A.환수금액
              ,A.수수료코드,A.보험사코드,A.증권번호,A.발생일자,A.작업구분,A.비고
	     	  ,A.수정자,C.사원명 AS 수정자명,A.수정일자
	     	  ,A.등록자,D.사원명 AS 등록자명,A.등록일자
	     	  ,(CASE WHEN A.미환수구분코드 = '00000' THEN 'Y' ELSE 'N' END) AS 수정불가여부
          FROM Pay_미환수상세 A (NOLOCK)
	           INNER JOIN SY_HRCODE B (NOLOCK) ON A.미환수구분코드 = B.CD_CODE AND B.CL_CODE = 'SY61'
	     	   LEFT OUTER JOIN 사원마스터  C (NOLOCK) ON A.수정자 = C.사원코드
	     	   LEFT OUTER JOIN 사원마스터  D (NOLOCK) ON A.등록자 = D.사원코드
			   LEFT OUTER JOIN 사원마스터V E (NOLOCK) ON A.사원코드 = E.사원코드
         WHERE A.사원코드 = @사원코드
		   AND A.지급년월 = @지급년월
         ORDER BY A.지급년월,A.사원코드,A.등록일자
   END

   --30:지급년월에 상환내역 조회(전체)
   ELSE
   BEGIN
        SELECT A.일련번호,A.지급년월,A.발생년월,A.사원코드
              ,A.미환수구분코드,(B.NM_CODE) AS 미환수구분명
	     	  ,A.상환금액,A.환수금액
              ,A.수수료코드,A.보험사코드,A.증권번호,A.발생일자,A.작업구분,A.비고
	     	  ,A.수정자,C.사원명 AS 수정자명,A.수정일자
	     	  ,A.등록자,D.사원명 AS 등록자명,A.등록일자
	     	  ,(CASE WHEN A.미환수구분코드 = '00000' THEN 'Y' ELSE 'N' END) AS 수정불가여부
          FROM Pay_미환수상세 A (NOLOCK)
	           INNER JOIN SY_HRCODE B (NOLOCK) ON A.미환수구분코드 = B.CD_CODE AND B.CL_CODE = 'SY61'
	     	   LEFT OUTER JOIN 사원마스터 C (NOLOCK) ON A.수정자 = C.사원코드
	     	   LEFT OUTER JOIN 사원마스터 D (NOLOCK) ON A.등록자 = D.사원코드
         WHERE A.지급년월 = @지급년월
        ORDER BY A.지급년월,A.사원코드,A.등록일자
   END
   /******************************************************************************************************
                                      9. 결과 조회 (끝)
    ******************************************************************************************************/	 

END


