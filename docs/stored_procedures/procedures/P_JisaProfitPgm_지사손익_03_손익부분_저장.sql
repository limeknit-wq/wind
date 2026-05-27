/*
 -- 지사손익 : 손익 부분 수정 저장
 -- IC,KIM
*/ 
CREATE proc [dbo].[P_JisaProfitPgm_지사손익_03_손익부분_저장]
  @구분             AS nvarchar(1) = 'U'  
, @업적년월         AS NVARCHAR(8) = ''
, @지사             AS NVARCHAR(10) = ''
, @지점             AS NVARCHAR(10) =''
 
, @본사수령액       AS NUMERIC(13, 0)
, @지점지급액       AS NUMERIC(13, 0)
, @수수료지점공제액 AS NUMERIC(13, 0)
, @시책차익         AS NUMERIC(13, 0)
, @수입총액         AS NUMERIC(13, 0)
, @fp수수료         AS NUMERIC(13, 0)
, @fp시책수수료     AS NUMERIC(13, 0)
, @fp자동차         AS NUMERIC(13, 0)
, @기타경비1        AS NUMERIC(13, 0)
, @지급총계         AS NUMERIC(13, 0)
, @지점1차수익      AS NUMERIC(13, 0)
, @세후지급액       AS NUMERIC(13, 0)
, @기타경비2        AS NUMERIC(13, 0)
, @최종수익         AS NUMERIC(13, 0)
, @비고             as nvarchar(500)
, @등록사원코드     AS VARCHAR(10) = 'ADMIN'   
as
 set nocount on

  if @구분 ='D' 
     delete 지사손익_손익 where 업적년월 = @업적년월 and 지사 = @지사 and 지점 =@지점 
  
  if @구분 ='U'
     update a 
	   set 
		  본사수령액       = @본사수령액
		, 지점지급액       = @지점지급액
		, 수수료지점공제액 = @수수료지점공제액
		, 시책차익         = @시책차익
		, 수입총액         = @수입총액
		, fp수수료         = @fp수수료
		, fp시책수수료     = @fp시책수수료
		, fp자동차         = @fp자동차
		, 기타경비1        = @기타경비1
		, 지급총계         = @지급총계
		, 지점1차수익      = @지점1차수익
		, 세후지급액       = @세후지급액
		, 기타경비2        = @기타경비2
		, 최종수익         = @최종수익 
		, 비고             = @비고
		, 수정사원코드     = @등록사원코드
		, 수정일자         = getdate()
	  from 지사손익_손익 a
 	 where 업적년월 = @업적년월
	   and 지사 = @지사
	   and 지점 = @지점 

	    
