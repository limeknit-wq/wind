/*
  지사분담금 엑셀 일괄 업로드
  2017.10.20
  IC,Kim
*/
CREATE proc [dbo].[P_Pay_지사분담금관리_업로드] 
@업적년월       varchar(8)='',
@점포코드       varchar(10)='',
@사원코드       varchar(10) ='',
@분담금총액     numeric(18,0) = 0,
@등록사원코드   varchar(10)
as
 
  set nocount on;

   declare @MSG varchar(100) 
    
	  if  exists(select 1 from 마감마스터 where 업적년월 =@업적년월 and 지사분담금마감 ='T') 
		BEGIN
				SET @MSG = '업적년월 [ ' + @업적년월 +  ' ]의 지사분담금이 마감처리되었습니다. 관리자에게 문의하세요.';

				RAISERROR(@MSG,16,-1)
				RETURN
		END


  if not exists( select 1 from  Pay_지사분담금관리 where 업적년월 = @업적년월 and 점포코드 = @점포코드) 
  --  없는건 신규 등록 --------------------------------------------------------------------------------------------------
      insert into Pay_지사분담금관리(업적년월, 점포코드, 분담금대상여부,  수수료총액, 정산월초,분담금총액,사원코드, 등록사원코드, 수정사원코드)
	  select @업적년월, @점포코드, 'T' 분담금대상여부,  0 수수료총액, 0 정산월초, @분담금총액,@사원코드, @등록사원코드,@등록사원코드
  else 	 
	-- 분담금 총액만 업데이트...	    
     update a
	    set  
			분담금총액     = @분담금총액 ,
			수정사원코드   = @등록사원코드,
			수정일자       = getdate()
	   from Pay_지사분담금관리 a
	  where 업적년월 = @업적년월
	    and 점포코드 = @점포코드
	 