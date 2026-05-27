-- Type: SQL_SCALAR_FUNCTION


/******************************************************************
-- 작성일		: 2020.05.19
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 근무차월수 계산
          (※메가 에서는 위촉일자 = 입사일자 임)

-- select dbo.UFN_GET_근무차월수('F02011260','20200229')
******************************************************************/ 
create FUNCTION [dbo].[UFN_GET_근무차월수]
(
 @사원코드 	AS  VARCHAR(10) = ''
,@기준일자	AS  VARCHAR(8)  = ''
)
RETURNS INT
AS
BEGIN
    DECLARE @근무차월수 INT = 0;

   --기준일자 없을 경우 오늘날자 기준
   IF @기준일자 = '' SET @기준일자 = CONVERT(VARCHAR(8),GETDATE(),112);

   --1.사원정보 조회
   -- 해촉당월 업적까진 위촉자와 동일하게 로직이 타야하고 해촉 다음월 부터 해촉기준으로 로직이 타면됩니다.
   /*
   5월 해촉자인 경우.... 
   5월업적기준 수수료(6월 지급분) 작업시  =>  해당 사원 위촉자
   6월업적기준 수수료(7월 지급분) 작업시  =>  해당 사원 해촉자
   */
   SELECT @근무차월수 = (CASE WHEN ISNULL(A.입사일자,'') = '' 
                              THEN 0
				              ELSE DATEDIFF(M
							               ,ISNULL(A.입사일자,'')
										   ,(CASE WHEN (ISDATE(ISNULL(A.퇴직일자,'')) = 1 AND LEFT(ISNULL(A.퇴직일자,''),6) < LEFT(@기준일자,6))
  										          THEN ISNULL(A.퇴직일자,'') 
										          ELSE @기준일자
												  END)
										   )
				              END)
      FROM 사원마스터 A (NOLOCK)
     WHERE A.사원코드 = @사원코드
      ;

     RETURN ISNULL(@근무차월수,0);
END
