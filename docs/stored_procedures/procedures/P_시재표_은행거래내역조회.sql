  -- P_시재표_은행거래내역조회 'a','','0000000000','313','201803','201804'

CREATE proc [dbo].[P_시재표_은행거래내역조회]
@구분        varchar(1) = 's',
@시재년월    varchar(6) = '', 
@점포코드    varchar(10) = '',
@계좌번호    varchar(30) = '',
@시작년월    varchar(8) = '',
@종료년월    varchar(8) = ''
as
  set nocount on;

  declare @MSG varchar(100);

  if isnull(@점포코드,'') in ('0000000000','')
     set @점포코드 = ''

  set @계좌번호 = isnull(@계좌번호,'')
   
 if @구분 = 's'
  select a.시재년월,통장코드,계정과목,거래일시,출금액,입금액,잔액,의뢰인,상대계좌번호,상대은행,거래구분,내용,증빙,거래처명,a.점포코드,a.등록사원코드,a.일련번호,b.점포명 as 본부명, a.파일명, a.파일URL 
    from 시재표_은행거래내역 a (nolock)
    inner join 점포마스터 b (nolock) on a.점포코드 = b.점포코드 
   where 시재년월 = @시재년월
     and a.점포코드 like  @점포코드+'%'
	order by a.일련번호
	 --and isdate(left(replace(replace(거래일시,'.',''),'-',''),8)) = 1
	 --and left(replace(replace(거래일시,'.',''),'-',''),8) between @시작년월 and @종료년월

 if @구분 = 'a' 
  select a.시재년월,통장코드,계정과목,거래일시,출금액,입금액,잔액,의뢰인,상대계좌번호,상대은행,거래구분,내용,증빙,거래처명,a.점포코드,a.등록사원코드,a.일련번호,b.점포명 as 본부명 , a.파일명, a.파일URL
    from 시재표_은행거래내역 a 
    inner join 점포마스터 b on a.점포코드 = b.점포코드 
   where --시재년월 between @시작년월 and @종료년월
       a.점포코드 like  @점포코드+'%'	   
	 and isdate(left(replace(replace(거래일시,'.',''),'-',''),8)) = 1
	 and left(replace(replace(거래일시,'.',''),'-',''),8) between @시작년월 and @종료년월
	 and a.통장코드 like  @계좌번호+'%'

 if @구분 = 'd'  begin  -- 시재년월, 점포코드 건 전체 삭제
  
     
    -- 본사마감 체크
	    if exists(select 1 from 마감마스터_통장시재표 where 마감년월 =@시재년월 and 점포코드 = @점포코드  and 시재구분='통장' and 본사마감 = 'T')
		begin
			select @MSG = '[' + @시재년월 +  '] 해당월의 [본사] 시재표작업이 마감되었습니다. !! ';

			RAISERROR(@MSG, 16, -1)
			RETURN
		end
     -- 점포마감 체크
	    if exists(select 1 from 마감마스터_통장시재표 where 마감년월 =@시재년월 and 점포코드 = @점포코드  and 시재구분='통장' and 점포마감 = 'T')
		begin
			select @MSG = '[' + @시재년월 +  '] 해당월의 [사업단] 시재표작업이 마감되었습니다. 먼저 마감해제 하세요 !! ';

			RAISERROR(@MSG, 16, -1)
			RETURN
		end


     delete A from 시재표_은행거래내역 A
	  where 시재년월 = @시재년월 and 점포코드 = @점포코드 
	
  end	
	
 if @구분 = 't'   -- 통계처리...

  select 시재년월, convert(varchar(8),a.등록일자,112) 업로드일자, b.점포명 as 본부명, 
         count(*) 업로드건수 
    from 시재표_은행거래내역 a
	 inner join 점포마스터 b on a.점포코드 = b.점포코드
   where 시재년월 = @시재년월
   group by 시재년월, convert(varchar(8),a.등록일자,112) , b.점포명  