/*
 -- 지사손익 : 시책 부분 수정 저장
 -- IC,KIM
*/ 
CREATE proc [dbo].[P_JisaProfitPgm_지사손익_02_시책부분_저장]
  @구분         AS nvarchar(1) = 'U'  
, @업적년월     AS NVARCHAR(8)
, @지사         AS NVARCHAR(10)
, @지점         AS NVARCHAR(10)

, @시책총금액   AS NUMERIC(13, 0)
, @지사시상     AS NUMERIC(13, 0)
, @지사수령액   AS NUMERIC(13, 0) 
, @지점지급율   AS NUMERIC(6, 2)
, @지점수령액   AS NUMERIC(13, 0)
, @지역시상     AS NUMERIC(13, 0)
, @FP시상       AS NUMERIC(13, 0)
, @지점지급총액 AS NUMERIC(13, 0)
, @기지급액     AS NUMERIC(13, 0)
, @최종지급액   AS NUMERIC(13, 0)
, @비고         as nvarchar(500)
, @등록사원코드 AS VARCHAR(10) = 'ADMIN' 
as
 set nocount on

  if @구분 ='D' 
     delete 지사손익_시책 where 업적년월 = @업적년월 and 지사 = @지사 and 지점 =@지점 
  
  if @구분 ='U'
     update a 
	   set  
		  시책총금액   = @시책총금액 
		, 지사시상     = @지사시상
		, 지사수령액   = @지사수령액
		, 지점지급율   = @지점지급율
		, 지점수령액   = @지점수령액
		, 지역시상     = @지역시상
		, FP시상       = @FP시상
		, 지점지급총액 = @지점지급총액
		, 기지급액     = @기지급액
		, 최종지급액   = @최종지급액
		, 비고         = @비고
		, 수정사원코드 = @등록사원코드
		, 수정일자 = getdate()

	  from 지사손익_시책 a
 	 where 업적년월 = @업적년월
	   and 지사 = @지사
	   and 지점 = @지점 

	   
