

   /*
     - 수수료지사장
	 - 점포별 셋팅.
	 - IC,kim 2018.02.06
	 P_OrgCmpPgm_수수료지사장 'i','0000000010',0,N'120510',N'201801',N'999912',N'ㅇㅇㅇ',N'ADMIN'
   */
   CREATE proc [dbo].[P_OrgCmpPgm_수수료지사장]
	   @구분           varchar(1) = 's',
	   @점포코드       varchar(10) = '',
	   @일련번호       int = 0,
	   @사원코드       varchar(10) = '',
	   @시작년월       varchar(6)  = '',
	   @종료년월       varchar(6)  = '',
	   @변경사유       varchar(200)  = '',
	   @등록사원코드   varchar(10)  = '',
	   @구분코드       varchar(3) = ''
   as
      set nocount on
   

  if @구분 = 's'
   
   select a.일련번호, a.점포코드, a.사원코드, a.시작년월, a.종료년월, a.변경사유, b.사원명, a.구분-- as 구분코드
     from 점포_수수료지사장이력 a(nolock)
     inner join 사원마스터v b(nolock) on a.사원코드 = b.사원코드 
    where a.점포코드 = @점포코드
    order by a.종료년월 desc 
 
 
  if @구분 = 'i' begin
    if (@일련번호 > 0)
	   update a 
			set 시작년월 = @시작년월, 
			    종료년월 = @종료년월 ,
				구분     = @구분코드,
			    변경사유 = @변경사유, 
			    사원코드 = @사원코드 ,
				수정사원코드 = @등록사원코드,
				수정일자 = getdate() 
		   from 점포_수수료지사장이력 a
		  where 점포코드 = @점포코드 
			and 일련번호 = @일련번호
    else begin
			 -- 기자료 있으면, 종료일자 셋팅...
		   update a
			  set 종료년월 = convert(char(6),DATEADD(MONTH,-1,@시작년월+'01'),112),
			      수정사원코드 = @등록사원코드,
				  수정일자 = getdate() 
			 from 점포_수수료지사장이력 a
			where a.점포코드 = @점포코드
			  and a.일련번호 = ( select max(일련번호) from 점포_수수료지사장이력 b
								  where b.점포코드 = a.점포코드)

			 insert into 점포_수수료지사장이력(점포코드,사원코드,시작년월,종료년월,구분,변경사유,등록사원코드)
			 select @점포코드,@사원코드,@시작년월,'999912',@구분코드,@변경사유,@등록사원코드
			  
    end
  end

  if @구분 = 'd'
     delete 점포_수수료지사장이력 where 점포코드 = @점포코드 and 일련번호 = @일련번호 
	  
/*

insert into 점포_수수료지사장이력(점포코드, 사원코드, 시작년월, 종료년월,변경사유)
select 지사, 사원코드 ,'201710','999912',  '신규등록' from 사원마스터v where 수수료지사장여부 ='T'
-- select 사원코드, 지사 ,'201710','999912' from 사원마스터v where 수수료지사장여부 ='F'
*/