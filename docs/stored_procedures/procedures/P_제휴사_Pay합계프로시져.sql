
-- exec P_제휴사_Pay합계프로시져 '현대라이프','202612'   
-- select * from pay_abl생명 where 업적년월 = '201912'
CREATE procedure [dbo].[P_제휴사_Pay합계프로시져]
	@테이블명	varchar(100)='',
	@마감일자   varchar(10) =''
as

declare @본문 varchar(max), @파라메터 varchar(2000), @필드명 varchar(1000)

   
select @본문 = 'select count(*) CNT, '

-- 테이블의 필드명
--※ MEGA GA 사용 : 지급용_XXXXXX : 수입수수료는 제외(지급에서만 사용됨)
DECLARE BB CURSOR FOR 
select 'sum(['+a.name+']) '+a.name+','
  from sys.columns a, sysobjects b
 where a.object_id = b.id
   and a.user_type_id = 108  -- 필드타입 numeric 인것만
   and b.name = 'Pay_'+@테이블명  
   and a.name not in ('보험료','환산보험료','일련번호','효율성적','DGAP','태아월납보험료','태아일시납보험료','태아월납수정P','태아일시납수정P') 
   and a.name NOT LIKE '지급용%'
   and (
        @테이블명 <> '현대라이프' 
        or a.name not in (
            '효율커미션', '보장성우대', '계약관리', '운영지원', 
            '분급커미션', '계약관리환수', '임차지원', '유보커미션', 
            '보장성', '기타', '사무실운영'
        )
      );
OPEN BB;
	     		  
FETCH BB INTO  @필드명;
	     
while @@fetch_status <> -1
begin

   select @본문 = @본문 + @필드명;
   FETCH BB INTO  @필드명;
	     
end
	     
CLOSE BB;
deallocate BB;  	   


select @본문 = left(@본문, LEN(@본문)-1)+' from Pay_'+@테이블명+'(nolock) where 업적년월 = '+@마감일자

print @본문
--select @본문   
exec(@본문)

