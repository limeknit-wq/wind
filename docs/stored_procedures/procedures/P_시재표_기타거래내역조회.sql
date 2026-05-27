
  -- P_시재표_기타거래내역조회 's','201912','0000000000', '201910','201912'

CREATE proc [dbo].[P_시재표_기타거래내역조회]
@구분        varchar(1) = 's',
@결재년월    varchar(6) = '', 
@점포코드    varchar(10) = '', 
@시작년월    varchar(8) = '',
@종료년월    varchar(8) = ''
as
  set nocount on;

  declare @MSG varchar(100);

  if isnull(@점포코드,'') = '0000000000'
     set @점포코드 = ''
	  
   
 if @구분 = 's'
  select  결재년월
		, 사용일자
		, 계정과목
		, 거래처명
		, 사용금액
		, 적요
		, 카드번호
		, a.점포코드
		, a.등록사원코드
		, a.등록일자
		, a.수정사원코드
		, a.수정일자
		, b.점포명 as 본부명   
		, a.일련번호
    from 시재표_기타거래내역 a 
    inner join 점포마스터 b on a.점포코드 = b.점포코드 
   where a.결재년월 =  @결재년월
     and a.점포코드 like  @점포코드+'%'

 if @구분 = 'a' 
  select 결재년월
		, 사용일자
		, 계정과목
		, 거래처명
		, 사용금액
		, 적요
		, 카드번호
		, a.점포코드
		, a.등록사원코드
		, a.등록일자
		, a.수정사원코드
		, a.수정일자
		, b.점포명 as 본부명   
		, a.일련번호   
    from 시재표_기타거래내역 a 
    inner join 점포마스터 b on a.점포코드 = b.점포코드 
   where 사용일자 between @시작년월 and @종료년월
     and a.점포코드 like  @점포코드+'%' 

 if @구분 = 'd'  begin  -- 시재년월, 점포코드 건 전체 삭제
  
     
    -- 본사마감 체크
	    if exists(select 1 from 마감마스터_통장시재표 where 마감년월 =@결재년월 and 점포코드 = @점포코드  and 시재구분='기타' and 본사마감 = 'T')
		begin
			select @MSG = '[' + @결재년월 +  '] 해당월의 [본사] 시재표작업이 마감되었습니다. !! ';

			RAISERROR(@MSG, 16, -1)
			RETURN
		end
     -- 점포마감 체크
	    if exists(select 1 from 마감마스터_통장시재표 where 마감년월 =@결재년월 and 점포코드 = @점포코드  and 시재구분='기타' and 점포마감 = 'T')
		begin
			select @MSG = '[' + @결재년월 +  '] 해당월의 [사업단] 시재표작업이 마감되었습니다. 먼저 마감해제 하세요 !! ';

			RAISERROR(@MSG, 16, -1)
			RETURN
		end

     -- 삭제처리
     delete A from 시재표_기타거래내역 A
	  where 결재년월 = @결재년월 and 점포코드 = @점포코드 
	
  end	
	
 if @구분 = 't'   -- 통계처리...

  select 결재년월, convert(varchar(8),a.등록일자,112) 업로드일자, b.점포명 as 본부명, 
         count(*) 업로드건수 
    from 시재표_기타거래내역 a
	 inner join 점포마스터 b on a.점포코드 = b.점포코드
   where 결재년월 = @결재년월
   group by 결재년월, convert(varchar(8),a.등록일자,112) , b.점포명  