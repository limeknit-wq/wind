-- Type: SQL_SCALAR_FUNCTION

/******************************************************************
-- 작성일		: 2019.02.27
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 위촉차월수 계산

-- select dbo.UFN_GET_위촉차월수('000017','20190227')
******************************************************************/ 
CREATE FUNCTION [dbo].[UFN_GET_위촉차월수]
(
 @사원코드 	AS  VARCHAR(10) = ''
,@기준일자	AS  VARCHAR(8)  = ''
)
RETURNS INT
AS
BEGIN
    DECLARE @위촉차월수 INT = 0;

   --기준일자 없을 경우 오늘날자 기준
   IF @기준일자 = '' SET @기준일자 = CONVERT(VARCHAR(8),GETDATE(),112);

   --기준일자가 6자리 인 경우
   IF DATALENGTH(LTRIM(RTRIM(@기준일자))) = 6 SET @기준일자 = @기준일자+'01';

   --1.사원정보 조회(메가 : 입사일자 = 위촉일자 임)
   SELECT @위촉차월수 =
          (CASE WHEN ISNULL(B.내근여부,'') = 'T' 
	            THEN (CASE WHEN ISNULL(A.입사일자,'') = '' THEN 0
				           ELSE DATEDIFF(M, A.입사일자,@기준일자)+1
				           END)
			    ELSE
                     (CASE WHEN ISNULL(A.입사일자,'') = '' THEN 0
				           ELSE DATEDIFF(M, A.입사일자,@기준일자)+1
				           END)
			    END)
      FROM 사원마스터 A (NOLOCK)
           LEFT OUTER JOIN 사원_상세1 B (NOLOCK) ON A.사원코드 = B.사원코드 
     WHERE A.사원코드 = @사원코드
      ;

   /*
   SELECT @위촉차월수 =
          (CASE WHEN ISNULL(B.내근여부,'') = 'T' 
	            THEN (CASE WHEN ISNULL(A.입사일자,'') = '' THEN 0
				           ELSE DATEDIFF(M, A.입사일자,@기준일자)+1
				           END)
			    ELSE
                     (CASE WHEN ISNULL(A.위촉일자,'') = '' THEN 0
				           ELSE DATEDIFF(M, A.위촉일자,@기준일자)+1
				           END)
			    END)
      FROM 사원마스터 A (NOLOCK)
           LEFT OUTER JOIN 사원_상세1 B (NOLOCK) ON A.사원코드 = B.사원코드 
     WHERE A.사원코드 = @사원코드
      ;
   */

   /*
   SELECT @위촉차월수 =
          (CASE WHEN ISNULL(B.내근여부,'') = 'T' 
	            THEN (CASE WHEN ISNULL(A.입사일자,'') = '' THEN 0
				           ELSE DATEDIFF( M, A.입사일자, 
					                         (CASE WHEN ISNULL(A.퇴직일자,'') = '' THEN @기준일자
								                   ELSE (CASE WHEN A.퇴직일자 >= @기준일자 THEN @기준일자 ELSE A.퇴직일자 END) 
				                                   END) )+1
				           END)
			    ELSE 
			        	   DATEDIFF( M, A.위촉일자, 
						                    (CASE WHEN ISNULL(A.해촉일자,'') = '' THEN @기준일자  
											      ELSE (CASE WHEN A.해촉일자 >= @기준일자 THEN @기준일자 ELSE A.해촉일자 END) 
				                                  END) )+1
				        
			    END)
      FROM 사원마스터 A (NOLOCK)
           LEFT OUTER JOIN 사원_상세1 B (NOLOCK) ON A.사원코드 = B.사원코드 
     WHERE A.사원코드 = @사원코드
      ;
     */

     RETURN ISNULL(@위촉차월수,0);
END

