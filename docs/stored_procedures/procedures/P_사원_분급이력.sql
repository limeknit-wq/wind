

/*
--// 사원분급이력 처리
--// 2017.09.12
--   IC,Kim

--  exec P_사원_분급이력 'i','130824','','분급','201704','999912','fdsfsfs','130824'
 select * from  사원_분급이력 

*/
CREATE procedure [dbo].[P_사원_분급이력]
    @작업구분 varchar(1) = 's',
	@사원코드 varchar(20) = '',
	@일련번호 varchar(10) = '',	
	@구분 varchar(10) = '분급',
	@시작년월 varchar(6) = '',
	@종료년월 varchar(6) = '',
	--@변경일자 varchar(10) = '',	
	@비고     varchar(300)='', 
	@등록자   varchar(50) = ''
as

declare @max시작년월  varchar(6), @max종료년월 varchar(6), @Max일련번호 int

if @구분 = '' set @구분 = '분급대상'
--if @변경일자 = '' set @변경일자 = convert(char(8),getdate(),112)

if @작업구분 = 's'
   select * from 사원_분급이력 where 사원코드 = @사원코드 order by 일련번호 desc

if @작업구분 = 'd'
   delete from 사원_분급이력 where 일련번호 = @일련번호


if @작업구분 = 'i' begin   --////////////////////////////////////////////////////////////////////////////////////
	if (@시작년월 > @종료년월 ) begin
		Raiserror(' 종료년월이 시작년월보다 커야 합니다....',16, 1, '', '', '')
		return -1
	end

	if @일련번호 not in ('','0') 
	   update a
		  set 시작년월 = @시작년월, 
			  종료년월 = @종료년월,
			  비고     = @비고,
			  --변경일자 = @변경일자 ,  -- convert(char(8),getdate(),112)	  
			  수정사원코드   = @등록자
		 from 사원_분급이력 a
		where 일련번호 = @일련번호
		  and a.사원코드 = @사원코드
		  
	else 
	  begin
		   -- 기존시작년월,종료년월보다 새로 넣는 시작년월이 커야함
		   if exists (select 'x' from 사원_분급이력 where 사원코드 = @사원코드) begin
			   select @max시작년월 = 시작년월, @max종료년월 = 종료년월, @Max일련번호 = 일련번호 
				 from 사원_분급이력 a
				where a.일련번호 = 
					   ( select max(일련번호) from 사원_분급이력 where 사원코드 = @사원코드 )

				if (@시작년월 < @max시작년월 ) begin
					Raiserror(' 시작년월이 기존 등록된 시작년월 보다 커야 합니다....',16, 1, '', '', '')
					return -1
				end		
				else 
				-- 기존 종료일자 변경...   
				/*      update a
						  set a.종료년월 = convert(char(6),DATEADD(month,-1,@시작년월+'01'),112)
						 from 사원_분급이력 a
						where a.사원코드 = @사원코드
						  and a.일련번호 = ( select max(일련번호) from 사원_분급이력 b
											  where b.사원코드 = a.사원코드)
				  */ 
				   insert 사원_분급이력(사원코드,  구분,    시작년월, 종료년월, 비고 ,   수정사원코드,  등록사원코드)
			       values (@사원코드, @구분,  @시작년월, @종료년월,@비고,  @등록자, @등록자)	
		   end
		   else	  -- 신규등록
			   insert 사원_분급이력
					  (사원코드,  구분,    시작년월, 종료년월, 비고 ,   수정사원코드,  등록사원코드)
			   values (@사원코드, @구분,  @시작년월, @종료년월,@비고,  @등록자, @등록자)    
	  end
end  --///////////////////////////////////////////////////////////////////////////////////////////////////////////