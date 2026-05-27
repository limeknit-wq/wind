/*
 -- 지사손익 : 수수료 부분 수정 저장
 -- IC,KIM
*/ 
CREATE proc [dbo].[P_JisaProfitPgm_지사손익_01_수수료부분_저장]
  @구분                 AS nvarchar(1) = 'U'
, @업적년월             AS NVARCHAR(8) = ''
, @지사					AS NVARCHAR(10) = ''
, @지점					AS NVARCHAR(10) = ''

, @본사수령수수료		AS NUMERIC(18, 0) = 0
, @지사수령수수료		AS NUMERIC(18, 0) = 0
, @지사자동차수수료		AS NUMERIC(18, 0) = 0
, @지사소계				AS NUMERIC(18, 0) = 0
, @지점공제율			AS NUMERIC(18, 0) = 0
, @지점공제액			AS NUMERIC(18, 0) = 0
, @지점기본공제액		AS NUMERIC(18, 0) = 0
, @지점공제소계			AS NUMERIC(18, 0) = 0
, @지점지급액			AS NUMERIC(18, 0) = 0
, @기타경비1			AS NUMERIC(18, 0) = 0
, @추가경비1			AS NUMERIC(18, 0) = 0
, @세후금액				AS NUMERIC(18, 0) = 0
, @기타경비2    		AS NUMERIC(18, 0) = 0
, @추가경비2    		AS NUMERIC(18, 0) = 0
, @임차         		AS NUMERIC(18, 0) = 0
, @최종지급수수료		AS NUMERIC(18, 0) = 0
, @비고                 as nvarchar(500)
, @등록사원코드			AS nVARCHAR(10) ='ADMIN'
as
 set nocount on

  if @구분 ='D' 
     delete 지사손익_수수료 where 업적년월 = @업적년월 and 지사 = @지사 and 지점 =@지점 
  
  if @구분 ='U'
     update a 
	   set 
		  본사수령수수료   = @본사수령수수료
		, 지사수령수수료   = @지사수령수수료
		, 지사자동차수수료 = @지사자동차수수료
		, 지사소계         = @지사소계
		, 지점공제율       = @지점공제율
		, 지점공제액       = @지점공제액
		, 지점기본공제액   = @지점기본공제액
		, 지점공제소계     = @지점공제소계
		, 지점지급액       = @지점지급액
		, 기타경비1        = @기타경비1
		, 추가경비1        = @추가경비1
		, 세후금액         = @세후금액
		, 기타경비2        = @기타경비2
		, 추가경비2        = @추가경비2 
		, 임차             = @임차
		, 비고             = @비고
		, 최종지급수수료   = @최종지급수수료 
		, 수정사원코드     = @등록사원코드
		, 수정일자         = getdate()
	  from 지사손익_수수료 a
 	 where 업적년월 = @업적년월
	   and 지사 = @지사
	   and 지점 = @지점 

	   
