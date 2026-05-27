
/*
  통장시재마감관리, 사업단별 마감처리
  IC,Kim
  2018.04.03

  P_마감마스터_통장시재표 's','201912','0000002'
*/
CREATE proc [dbo].[P_마감마스터_통장시재표]
 @구분          varchar(1) = 's',
 @마감년월      varchar(6) = '',
 @점포코드      varchar(10) ='',
 @점포마감      varchar(1) = '',
 @본사마감      varchar(1) = '',
 @작업사원      varchar(10) = '', 
 @시재구분      varchar(20) = '통장',
 @당기순익집계마감   varchar(1) = ''
as
 declare @MSG varchar(100)


 if isnull(@시재구분,'') ='' 
    set @시재구분 = '통장'

 if @구분 = 'i' and exists( select 'x' from 마감마스터_통장시재표 where 마감년월 = @마감년월 and 시재구분 = @시재구분 and 점포코드 = @점포코드 ) 
    set @구분 = 'u'

 if @구분 = 's' begin

   if @시재구분 = '순익' 

       select 시재구분, 마감년월, 당기순익집계마감, a.점포코드,
	          isnull(CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.등록일자)), 120),'') 등록일자,
			  isnull(CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.수정일자)), 120),'') 수정일자 ,
			  ha.사원명 as 등록사원코드, hb.사원명 as 수정사원코드
	     from 마감마스터_통장시재표 a
		  left outer join 사원마스터 ha on a.등록사원코드 = ha.사원코드 
		  left outer join 사원마스터 hb on a.수정사원코드 = hb.사원코드
		  where 마감년월 like @마감년월+'%' and 시재구분 ='순익'
	   order by 마감년월 desc

   else
	 select isnull(b.점포코드,a.점포코드) as 점포코드, a.점포명,
	        isnull(마감년월, @마감년월) 마감년월, 
			isnull(점포마감,'F') as 점포마감, 
			isnull(본사마감,'F') as 본사마감, 
	        ha.사원명 as 등록사원코드,
			isnull(CONVERT(NVARCHAR(22), DATEADD(d, 0, (b.등록일자)), 120),'') 등록일자,
			hb.사원명 as 수정사원코드, 
			isnull(CONVERT(NVARCHAR(22), DATEADD(d, 0, (b.수정일자)), 120),'') 수정일자 ,
			isnull(b.시재구분,@시재구분) 시재구분
	   from 점포마스터 a
	   inner join 마감마스터_통장시재표 b on a.점포코드 = b.점포코드 and 시재구분 = @시재구분 and b.마감년월 = @마감년월
	   left outer join 사원마스터 ha on b.등록사원코드 = ha.사원코드 
	   left outer join 사원마스터 hb on b.수정사원코드 = hb.사원코드
	 -- where @마감년월+'31' between a.등록일자 and 종료일자
	 where a.사용여부 = 'T'

	-- select * from 마감마스터_통장시재표  where 마감년월 ='201912'

 end

 if @구분 = 'k' begin   -- 해당년월 + 사업단 의 마감여부 확인

    if not exists(select 'x' from 마감마스터_통장시재표 where 마감년월 = @마감년월 and 시재구분=@시재구분 and 점포코드 = @점포코드) begin
	   select '' 사업단마감메시지, '' 본사마감메시지, 'F' 점포마감, 'F' 본사마감, @마감년월 as 마감년월
	end
	else
     select  case when 점포마감 = 'T' then '사업단 마감됨' else '' end as 사업단마감메시지, 
	         case when 본사마감 = 'T' then '본사 마감됨' else '' end as   본사마감메시지, 
	         점포마감, 본사마감, 마감년월
	   from 마감마스터_통장시재표
	  where 마감년월 = @마감년월 and 시재구분 = @시재구분 and 점포코드 = @점포코드 --and 점포마감 = 'T'
	   
 end
 
 if @구분 = 'u' begin

     update a 
	    set 점포마감 = isnull(@점포마감,점포마감),
		    본사마감 = isnull(@본사마감,본사마감),
			당기순익집계마감 = isnull(@당기순익집계마감,당기순익집계마감),
			수정일자 = getdate(),
			수정사원코드 = @작업사원
	   from 마감마스터_통장시재표 a
	  where 마감년월 = @마감년월
	    and 시재구분 = @시재구분
	    and 점포코드 = @점포코드 

 end

 if @구분 = 'i' begin

    if @시재구분 = '순익' begin
	   
		 -- 시재년월 체크
		 if len(@마감년월) <> 6
		 begin
			   select @MSG = '[' + @마감년월 +  '] ==> 년월타입이 맞지 않습니다. !! ';
				RAISERROR(@MSG, 16, -1)
				RETURN
		 end

       insert into 마감마스터_통장시재표(마감년월, 점포코드, 시재구분, 당기순익집계마감, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
	  select @마감년월, @점포코드,@시재구분, @당기순익집계마감, @작업사원,getdate(), @작업사원,getdate()
    
	end

    else
      insert into 마감마스터_통장시재표(마감년월, 점포코드, 시재구분, 점포마감, 본사마감, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
	  select @마감년월, @점포코드,@시재구분, @점포마감, @본사마감, @작업사원,getdate(), @작업사원,getdate()
 
 end